import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:talkpuppy/l10n/locales.dart';
import 'package:talkpuppy/models/catalog.dart';
import 'package:talkpuppy/models/model_spec.dart';
import 'package:talkpuppy/services/history_store.dart';
import 'package:talkpuppy/services/model_manager.dart';
import 'package:talkpuppy/services/settings_service.dart';
import 'package:talkpuppy/state/app_controller.dart';
import 'package:talkpuppy/state/app_error.dart';
import 'package:talkpuppy/state/controller_scope.dart';
import 'package:talkpuppy/state/model_upgrade_controller.dart';
import 'package:talkpuppy/ui/widgets/model_upgrade_card.dart';

import '../fakes/fake_recorder_service.dart';
import '../fakes/fake_transcriber.dart';

/// Creates sparse files of the right size: that's all [isDownloaded] checks.
void _install(ModelManager manager, ModelSpec model) {
  final dir = Directory(manager.modelDir(model))..createSync(recursive: true);
  for (final f in model.files) {
    File('${dir.path}/${f.localName}').openSync(mode: FileMode.write)
      ..truncateSync(f.sizeBytes)
      ..closeSync();
  }
}

class _FakeDownloads extends ModelManager {
  _FakeDownloads(super.dir);

  final downloads = <String>[];
  Object? failWith;
  Future<void> Function()? duringDownload;

  @override
  Future<void> download(
    ModelSpec model, {
    required void Function(DownloadProgress progress) onProgress,
  }) async {
    downloads.add(model.id);
    onProgress(
      DownloadProgress(receivedBytes: 1, totalBytes: model.totalSizeBytes),
    );
    if (failWith != null) throw failWith!;
    await duringDownload?.call();
    _install(this, model);
    await rescan();
  }

  /// Refreshes the cached ids and notifies, like the end of a download.
  Future<void> rescan() => delete(
    kModelCatalog.last, // Never installed here.
  );
}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  final old = modelById('parakeet-tdt-0.6b-v3-int8');
  final replacement = replacementFor(old);

  late Directory tempDir;
  late FakeRecorderService recorder;
  late FakeTranscriber transcriber;
  late SettingsService settings;
  late _FakeDownloads modelManager;
  late AppController controller;
  late HistoryStore historyStore;
  late ModelUpgradeController upgrades;

  bool installed(ModelSpec m) =>
      Directory(modelManager.modelDir(m)).existsSync();

  /// Starts the app with [models] on disk and [selected] chosen.
  Future<void> launch({
    required List<ModelSpec> models,
    required ModelSpec selected,
  }) async {
    for (final m in models) {
      _install(modelManager, m);
    }
    await modelManager.rescan();
    settings.selectedModelId = selected.id;
    await controller.init();
    upgrades = ModelUpgradeController(
      controller: controller,
      settings: settings,
      modelManager: modelManager,
    );
    await upgrades.reconcile();
  }

  setUp(() async {
    tempDir = Directory.systemTemp.createTempSync('talkpuppy_upgrade_');
    SharedPreferences.setMockInitialValues({'autoCopy': false});
    settings = await SettingsService.create();
    historyStore = HistoryStore(Directory('${tempDir.path}/history'));
    modelManager = _FakeDownloads(Directory('${tempDir.path}/models'));
    recorder = FakeRecorderService();
    transcriber = FakeTranscriber();
    controller = AppController(
      recorder: recorder,
      transcriber: transcriber,
      historyStore: historyStore,
      settings: settings,
      modelManager: modelManager,
      vadModelPath: 'unused-in-tests.onnx',
      useWakelock: false,
      stopTail: Duration.zero,
    );
  });

  tearDown(() => tempDir.deleteSync(recursive: true));

  test('every retired model leads to an offered one', () {
    final ids = kKnownModels.map((m) => m.id);
    expect(ids.toSet(), hasLength(ids.length));
    for (final m in kRetiredModels) {
      expect(m.replacedBy, isNotNull);
      expect(kModelCatalog, contains(replacementFor(m)));
    }
    expect(kModelCatalog.where((m) => m.replacedBy != null), isEmpty);
  });

  test('offline: the retired model keeps working, nothing downloads', () async {
    await launch(models: [old], selected: old);
    expect(upgrades.visible, isTrue);
    expect(modelManager.downloads, isEmpty);
    expect(settings.selectedModelId, old.id);
    expect(controller.canRecord, isTrue);

    upgrades.dismiss();
    expect(upgrades.visible, isFalse);
    expect(installed(old), isTrue);
  });

  test('start downloads, switches and then deletes the old model', () async {
    await launch(models: [old], selected: old);
    await upgrades.start();
    expect(modelManager.downloads, [replacement.id]);
    expect(settings.selectedModelId, replacement.id);
    expect(transcriber.currentKey, startsWith(replacement.id));
    expect(installed(old), isFalse);
    expect(upgrades.visible, isFalse);
    expect(upgrades.error, isNull);
  });

  test('a failed download leaves the old model in use', () async {
    await launch(models: [old], selected: old);
    modelManager.failWith = ModelDownloadException(DownloadErrorKind.network);
    await upgrades.start();
    expect(upgrades.error, isA<ModelDownloadException>());
    expect(upgrades.isBusy, isFalse);
    expect(settings.selectedModelId, old.id);
    expect(installed(old), isTrue);
    expect(controller.canRecord, isTrue);

    modelManager.failWith = ModelDownloadException(DownloadErrorKind.cancelled);
    await upgrades.start();
    expect(upgrades.error, isNull);
  });

  test('a replacement that does not load is rolled back', () async {
    await launch(models: [old], selected: old);
    transcriber.ensureModelFailures = 1;
    await upgrades.start();
    expect((upgrades.error! as AppError).kind, AppErrorKind.modelLoad);
    expect(settings.selectedModelId, old.id);
    expect(transcriber.currentKey, startsWith(old.id));
    expect(controller.canRecord, isTrue);
    expect(installed(old), isTrue);

    // Trying again doesn't download again.
    await upgrades.start();
    expect(modelManager.downloads, hasLength(1));
    expect(settings.selectedModelId, replacement.id);
    expect(installed(old), isFalse);
  });

  test('waits for a running recording before switching', () async {
    await launch(models: [old], selected: old);
    await controller.startNewRecording();
    final done = upgrades.start();
    await Future<void>.delayed(const Duration(milliseconds: 100));
    expect(modelManager.downloads, hasLength(1));
    expect(settings.selectedModelId, old.id);
    expect(installed(old), isTrue);

    await controller.stopAndTranscribe();
    expect(transcriber.finishedWithKey.single, startsWith(old.id));
    await done;
    expect(settings.selectedModelId, replacement.id);
    expect(installed(old), isFalse);
  });

  test('finishes at the next start if the app was killed', () async {
    await launch(models: [old, replacement], selected: old);
    expect(settings.selectedModelId, replacement.id);
    expect(installed(old), isFalse);
  });

  test('finishes when the replacement came from the models screen', () async {
    await launch(models: [old], selected: old);
    await modelManager.download(replacement, onProgress: (_) {});
    // Only the listener triggers this.
    for (var i = 0; i < 500 && installed(old); i++) {
      await Future<void>.delayed(const Duration(milliseconds: 2));
    }
    expect(settings.selectedModelId, replacement.id);
    expect(installed(old), isFalse);
  });

  test('a load failure is shown even after "Later"', () async {
    await launch(models: [old], selected: old);
    upgrades.dismiss();
    transcriber.ensureModelFailures = 1;
    await modelManager.download(replacement, onProgress: (_) {});
    for (var i = 0; i < 500 && (upgrades.error == null || upgrades.isBusy); i++) {
      await Future<void>.delayed(const Duration(milliseconds: 2));
    }
    expect(settings.selectedModelId, old.id);
    expect(upgrades.visible, isTrue);
    upgrades.dismiss();
    expect(upgrades.visible, isFalse);
  });

  test('old model deleted during the download: the new one is used', () async {
    await launch(models: [old], selected: old);
    modelManager.duringDownload = () async {
      await modelManager.delete(old);
      settings.selectedModelId = null;
      await controller.ensureCurrentModelLoaded();
    };
    await upgrades.start();
    expect(settings.selectedModelId, replacement.id);
    expect(controller.canRecord, isTrue);
  });

  test('waits for the floating button before switching', () async {
    await launch(models: [old], selected: old);
    controller.overlayBusy = true;
    final done = upgrades.start();
    await Future<void>.delayed(const Duration(milliseconds: 50));
    expect(installed(old), isTrue);
    expect(upgrades.canCancel, isFalse);
    controller.overlayBusy = false;
    await done;
    expect(installed(old), isFalse);
  });

  test('another selected model stays selected', () async {
    final whisper = modelById('whisper-base-int8');
    await launch(models: [old, whisper], selected: whisper);
    expect(upgrades.visible, isTrue);
    await upgrades.start();
    expect(settings.selectedModelId, whisper.id);
    expect(installed(old), isFalse);
    expect(installed(replacement), isTrue);
  });

  test('an unfinished download of the old model is cleaned up', () async {
    final dir = Directory(modelManager.modelDir(old))
      ..createSync(recursive: true);
    File('${dir.path}/encoder.int8.onnx.part').writeAsStringSync('x');
    await launch(models: [], selected: old);
    expect(installed(old), isFalse);
    expect(settings.selectedModelId, replacement.id);
    expect(upgrades.visible, isFalse);
  });

  for (final code in kAppLanguages.keys) {
    testWidgets('the card fits a narrow phone in "$code"', (tester) async {
      tester.view.physicalSize = const Size(320, 900);
      tester.view.devicePixelRatio = 1;
      addTearDown(tester.view.reset);
      await tester.runAsync(() => launch(models: [old], selected: old));
      await tester.pumpWidget(
        ControllerScope(
          controller: controller,
          settings: settings,
          historyStore: historyStore,
          modelManager: modelManager,
          modelUpgrades: upgrades,
          child: MaterialApp(
            locale: Locale(code),
            supportedLocales: [for (final c in kAppLanguages.keys) Locale(c)],
            localizationsDelegates: kLocalizationsDelegates,
            home: Scaffold(body: ListView(children: const [ModelUpgradeCard()])),
          ),
        ),
      );
      await tester.pumpAndSettle();
      expect(tester.takeException(), isNull);
      expect(find.textContaining(replacement.displayName), findsOneWidget);
      expect(find.textContaining(old.displayName), findsOneWidget);

      await tester.tap(find.byType(TextButton)); // "Later"
      await tester.pumpAndSettle();
      expect(find.byType(Card), findsNothing);
    });
  }
}
