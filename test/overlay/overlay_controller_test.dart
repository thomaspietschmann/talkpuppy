import 'dart:async';
import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:talkpuppy/models/catalog.dart';
import 'package:talkpuppy/overlay/overlay_controller.dart';
import 'package:talkpuppy/services/model_manager.dart';
import 'package:talkpuppy/services/settings_service.dart';

import '../fakes/fake_recorder_service.dart';
import '../fakes/fake_speech_detector.dart';
import '../fakes/fake_transcriber.dart';

/// Records what the controller reports to the native side.
class _FakeHost implements OverlayHost {
  final events = <String>[];
  final results = <String>[];
  final errors = <OverlayErrorKind>[];
  final levels = <double>[];

  @override
  void sessionState(String sessionId, String state) =>
      events.add('$sessionId:$state');

  @override
  void amplitude(String sessionId, double level) => levels.add(level);

  @override
  void result(String sessionId, String text, String language, int durationMs) {
    events.add('$sessionId:result');
    results.add(text);
  }

  @override
  void error(String sessionId, OverlayErrorKind kind, String detail) {
    events.add('$sessionId:error');
    errors.add(kind);
  }
}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  late Directory tempDir;
  late FakeRecorderService recorder;
  late FakeTranscriber transcriber;
  late SettingsService settings;
  late ModelManager modelManager;
  late _FakeHost host;
  late OverlayController controller;

  Future<void> installModel(String id) async {
    final model = modelById(id);
    final dir = Directory(modelManager.modelDir(model));
    await dir.create(recursive: true);
    for (final f in model.files) {
      File('${dir.path}/${f.localName}').openSync(mode: FileMode.write)
        ..truncateSync(f.sizeBytes)
        ..closeSync();
    }
  }

  /// Records every transcriber job that went through the shared queue.
  final serializedJobs = <String>[];
  final busyChanges = <bool>[];
  var appBusy = false;
  late FakeSpeechDetector detector;

  Future<void> until(bool Function() condition) async {
    for (var i = 0; i < 500 && !condition(); i++) {
      await Future<void>.delayed(const Duration(milliseconds: 2));
    }
    expect(condition(), isTrue);
  }

  OverlayController build() => OverlayController(
    recorder: recorder,
    transcriber: transcriber,
    settings: settings,
    modelManager: modelManager,
    vadModelPath: 'unused.onnx',
    audioDir: Directory('${tempDir.path}/overlay'),
    host: host,
    serialize: <T>(Future<T> Function() action) {
      serializedJobs.add('job');
      return action();
    },
    onBusyChanged: busyChanges.add,
    isAppBusy: () => appBusy,
    createSpeechDetector: () => detector,
  );

  setUp(() async {
    tempDir = Directory.systemTemp.createTempSync('talkpuppy_overlay_test_');
    SharedPreferences.setMockInitialValues({});
    settings = await SettingsService.create();
    modelManager = ModelManager(Directory('${tempDir.path}/models'));
    await installModel('whisper-tiny-int8');
    settings.selectedModelId = 'whisper-tiny-int8';
    recorder = FakeRecorderService();
    transcriber = FakeTranscriber();
    host = _FakeHost();
    serializedJobs.clear();
    busyChanges.clear();
    appBusy = false;
    detector = FakeSpeechDetector();
    controller = build();
  });

  tearDown(() {
    controller.dispose();
    if (tempDir.existsSync()) tempDir.deleteSync(recursive: true);
  });

  test('records, transcribes and reports the text', () async {
    transcriber.nextText = 'Hallo Welt';
    await controller.startSession('s1');
    expect(recorder.recording, isTrue);
    expect(host.events, ['s1:recording']);
    expect(transcriber.currentKey, 'whisper-tiny-int8|auto');

    await controller.stopSession('s1');
    expect(host.events, ['s1:recording', 's1:transcribing', 's1:result']);
    expect(host.results, ['Hallo Welt']);
    expect(controller.isBusy, isFalse);
  });

  test('deletes the recording afterwards', () async {
    await controller.startSession('s1');
    final wav = File(recorder.lastStartedPath!);
    expect(wav.existsSync(), isTrue);
    await controller.stopSession('s1');
    expect(wav.existsSync(), isFalse);
  });

  test('uses the app language where the model can force it', () async {
    settings.defaultLanguage = 'de';
    await controller.startSession('s1');
    await controller.stopSession('s1');
    expect(transcriber.currentKey, 'whisper-tiny-int8|de');
  });

  test('reports an error when no model is installed', () async {
    settings.selectedModelId = 'parakeet-tdt-0.6b-v3-int8';
    await controller.startSession('s1');
    expect(host.errors, [OverlayErrorKind.noModel]);
    expect(recorder.recording, isFalse);
    expect(controller.isBusy, isFalse);
  });

  test('a too-short clip gives an empty result without transcribing', () async {
    recorder.nextDuration = const Duration(milliseconds: 200);
    await controller.startSession('s1');
    await controller.stopSession('s1');
    expect(host.results, ['']);
    expect(transcriber.transcribeCalls, 0);
  });

  test('a model that fails to load is reported at stop', () async {
    transcriber.ensureModelFailures = 1;
    await controller.startSession('s1');
    await controller.stopSession('s1');
    expect(host.errors, [OverlayErrorKind.modelLoad]);
  });

  test('an interruption (call, alarm) stops and delivers the text', () async {
    transcriber.nextText = 'Bis hierhin';
    await controller.startSession('s1');
    recorder.interrupt();
    for (var i = 0; i < 200 && controller.isBusy; i++) {
      await Future<void>.delayed(const Duration(milliseconds: 2));
    }
    expect(host.results, ['Bis hierhin']);
  });

  test('cancel drops the recording without a result', () async {
    await controller.startSession('s1');
    final wav = File(recorder.lastStartedPath!);
    await controller.cancelSession('s1');
    expect(recorder.recording, isFalse);
    expect(host.results, isEmpty);
    expect(wav.existsSync(), isFalse);
  });

  test('ignores commands for another session', () async {
    await controller.startSession('s1');
    await controller.stopSession('other');
    expect(recorder.recording, isTrue);
    await controller.stopSession('s1');
    expect(host.results, hasLength(1));
  });

  test('loads and transcribes through the app\'s queue', () async {
    await controller.startSession('s1');
    await controller.stopSession('s1');
    // ensureModel + transcribeFile, both serialized with the app's work.
    expect(serializedJobs, hasLength(2));
  });

  test('tells the app while it is busy', () async {
    await controller.startSession('s1');
    expect(busyChanges, [true]);
    await controller.stopSession('s1');
    expect(busyChanges, [true, false]);
  });

  test('busy ends also when the session fails', () async {
    settings.selectedModelId = 'parakeet-tdt-0.6b-v3-int8';
    await controller.startSession('s1');
    expect(busyChanges, [true, false]);
  });

  test('picks up settings the app changed meanwhile', () async {
    await installModel('whisper-base-int8');
    await controller.startSession('s1');
    await controller.stopSession('s1');
    // Written by "the app" (another engine) directly to the store.
    SharedPreferences.setMockInitialValues({
      'flutter.selectedModelId': 'whisper-base-int8',
    });
    await controller.startSession('s2');
    await controller.stopSession('s2');
    expect(transcriber.currentKey, startsWith('whisper-base-int8'));
  });

  group('cancel while starting', () {
    test('before the microphone is asked: it is never opened', () async {
      var starts = 0;
      recorder.onStart = () => starts++;
      final start = controller.startSession('s1');
      await controller.cancelSession('s1');
      await start;
      expect(starts, 0);
      expect(host.events, isEmpty);
      expect(busyChanges.last, isFalse);
    });

    test('while the microphone comes up: it is closed again', () async {
      final gate = recorder.startGate = Completer<void>();
      var starting = false;
      recorder.onStart = () => starting = true;
      final start = controller.startSession('s1');
      await until(() => starting);
      final cancel = controller.cancelSession('s1');
      gate.complete();
      await Future.wait([start, cancel]);
      expect(recorder.recording, isFalse);
      expect(File(recorder.lastStartedPath!).existsSync(), isFalse);
      expect(host.events, isEmpty);
    });

    test('a new session right after keeps its recording', () async {
      final gate = recorder.startGate = Completer<void>();
      var starting = false;
      recorder.onStart = () => starting = true;
      final first = controller.startSession('s1');
      await until(() => starting);
      final cancel = controller.cancelSession('s1');
      final second = controller.startSession('s2');
      gate.complete();
      await Future.wait([first, cancel, second]);

      expect(host.events, ['s2:recording']);
      expect(recorder.recording, isTrue);
      expect(File(recorder.lastStartedPath!).existsSync(), isTrue);
      expect(busyChanges.last, isTrue);
      await controller.stopSession('s2');
      expect(host.results, ['Hallo Welt']);
    });
  });

  test(
    'a cancelled start that fails leaves the next recording alone',
    () async {
      final gate = recorder.startGate = Completer<void>();
      var starting = false;
      recorder.onStart = () => starting = true;
      final first = controller.startSession('s1');
      await until(() => starting);
      final cancel = controller.cancelSession('s1');
      final second = controller.startSession('s2');
      // Only the first microphone start hangs, and then gives up.
      recorder.startGate = null;
      // Let the second session queue its start behind the hanging one.
      await Future<void>.delayed(const Duration(milliseconds: 100));
      gate.completeError(TimeoutException('microphone did not start'));
      await Future.wait([first, cancel, second]);
      await pumpEventQueue();

      expect(host.events, ['s2:recording']);
      expect(recorder.recording, isTrue);
    },
  );

  test('cancel while the model loads: nothing is transcribed', () async {
    final gate = transcriber.loadGate = Completer<void>();
    await controller.startSession('s1');
    final stop = controller.stopSession('s1');
    await pumpEventQueue();
    final cancel = controller.cancelSession('s1');
    gate.complete();
    await Future.wait([stop, cancel]);

    expect(transcriber.transcribeCalls, 0);
    expect(host.results, isEmpty);
    expect(host.errors, isEmpty);
  });

  test('refuses while the app itself is recording', () async {
    appBusy = true;
    await controller.startSession('s1');
    expect(host.errors, [OverlayErrorKind.busy]);
    expect(recorder.recording, isFalse);
    expect(busyChanges, isEmpty);
  });

  group('auto-stop', () {
    test('stops by itself after speech and silence', () async {
      await controller.startSession('s1', autoStop: true);
      recorder.onSamples!(speech(const Duration(seconds: 1)));
      recorder.onSamples!(silence(const Duration(seconds: 3)));
      await until(() => !controller.isBusy);
      expect(host.events, [
        's1:recording',
        's1:speech',
        's1:transcribing',
        's1:result',
      ]);
      expect(host.results, ['Hallo Welt']);
      expect(detector.disposed, isTrue);
    });

    test('without speech gives an empty result, untranscribed', () async {
      await controller.startSession('s1', autoStop: true);
      recorder.onSamples!(silence(const Duration(seconds: 7)));
      await until(() => !recorder.recording);
      expect(host.results, ['']);
      expect(transcriber.transcribeCalls, 0);
    });

    test('is off unless asked for', () async {
      await controller.startSession('s1');
      expect(recorder.onSamples, isNull);
    });
  });
}
