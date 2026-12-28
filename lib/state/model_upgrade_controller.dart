import 'dart:async';
import 'dart:io';

import 'package:flutter/foundation.dart';

import '../models/catalog.dart';
import '../models/model_spec.dart';
import '../services/model_manager.dart';
import '../services/settings_service.dart';
import 'app_controller.dart';
import 'app_error.dart';

/// Moves users from retired models ([kRetiredModels]) to their
/// replacements.
///
/// Nothing is downloaded unless the user asks for it ([start]), and the
/// retired model keeps working offline until its replacement is on the
/// device and has been loaded successfully. Only then is it deleted.
///
/// There is no migration state to persist: [reconcile] derives what is left
/// to do from the files on disk and the selected model, so it can run at any
/// time and picks up after the app was killed half-way.
class ModelUpgradeController extends ChangeNotifier {
  ModelUpgradeController({
    required this.controller,
    required this.settings,
    required this.modelManager,
  }) {
    modelManager.addListener(_onModelsChanged);
  }

  final AppController controller;
  final SettingsService settings;
  final ModelManager modelManager;

  bool _dismissed = false;
  bool _starting = false;
  bool _disposed = false;
  Future<void>? _reconciling;

  /// Replacements that didn't load; not retried until the user asks.
  final _failedIds = <String>{};

  /// Progress of a download started here.
  DownloadProgress? progress;

  /// Why the last attempt failed: an [AppError] or whatever the download
  /// threw. Null when there is nothing to report.
  Object? error;

  /// The installed retired model to offer a replacement for (the selected
  /// one first), or null.
  ModelSpec? get retired {
    final installed = kRetiredModels.where(
      (m) => modelManager.downloadedIds.contains(m.id),
    );
    if (installed.isEmpty) return null;
    return installed.firstWhere(
      (m) => m.id == settings.selectedModelId,
      orElse: () => installed.first,
    );
  }

  /// Whether to show the offer. [dismiss] hides it until the next start, or
  /// until there is an [error] to report.
  bool get visible => retired != null && (!_dismissed || error != null);

  /// Whether [cancel] has a download to stop.
  bool get canCancel {
    final old = retired;
    return old != null && modelManager.isDownloading(replacementFor(old));
  }

  /// Downloading (from here or from the models screen) or switching.
  bool get isBusy {
    return _starting || _reconciling != null || canCancel;
  }

  void dismiss() {
    _dismissed = true;
    error = null;
    notifyListeners();
  }

  /// Downloads the replacement for [retired] (resuming a partial download)
  /// and switches over.
  Future<void> start() async {
    final old = retired;
    if (old == null || isBusy) return;
    final replacement = replacementFor(old);
    _failedIds.remove(replacement.id);
    _starting = true;
    progress = null;
    error = null;
    notifyListeners();
    try {
      if (!await modelManager.isDownloaded(replacement)) {
        await modelManager.download(
          replacement,
          onProgress: (p) {
            progress = p;
            _notify();
          },
        );
      }
      await reconcile();
      if (settings.selectedModelId == null) {
        // The old model was selected and got deleted during the download.
        settings.selectedModelId = replacement.id;
        await controller.ensureCurrentModelLoaded();
      }
    } on ModelDownloadException catch (e) {
      if (e.kind != DownloadErrorKind.cancelled) error = e;
    } catch (e) {
      error = e;
    } finally {
      _starting = false;
      progress = null;
      _notify();
    }
  }

  void cancel() {
    final old = retired;
    if (old != null) modelManager.cancelDownload(replacementFor(old));
  }

  /// Brings the device in line with the catalog. Never throws and never
  /// downloads anything.
  Future<void> reconcile() => _reconciling ??= _reconcile().whenComplete(() {
    _reconciling = null;
    _notify();
  });

  Future<void> _reconcile() async {
    for (final old in kRetiredModels) {
      try {
        await _reconcileModel(old, replacementFor(old));
      } catch (e) {
        error = e;
      }
    }
  }

  Future<void> _reconcileModel(ModelSpec old, ModelSpec replacement) async {
    final oldInstalled = await modelManager.isDownloaded(old);
    if (!await modelManager.isDownloaded(replacement)) {
      if (oldInstalled) return; // Keeps working; the UI offers the upgrade.
      // Selected but gone: point at the model that can be installed.
      if (settings.selectedModelId == old.id) {
        settings.selectedModelId = replacement.id;
      }
      // A download that was never finished is of no use any more.
      if (await Directory(modelManager.modelDir(old)).exists()) {
        await modelManager.delete(old);
      }
      return;
    }
    if (_failedIds.contains(replacement.id)) return;

    // Don't switch or delete models under a running recording.
    await _untilIdle();
    if (settings.selectedModelId == old.id) {
      settings.selectedModelId = replacement.id;
      await controller.ensureCurrentModelLoaded();
      final loadFailed =
          settings.selectedModelId == replacement.id && !controller.modelReady;
      if (loadFailed && oldInstalled) {
        error = controller.modelError;
        _failedIds.add(replacement.id);
        settings.selectedModelId = old.id;
        await controller.ensureCurrentModelLoaded();
        return;
      }
      await _untilIdle();
    }
    // The user may have gone back to the old model meanwhile.
    if (settings.selectedModelId == old.id) return;
    await modelManager.delete(old);
  }

  /// Finishes an upgrade whose replacement was downloaded elsewhere (models
  /// screen, onboarding).
  void _onModelsChanged() {
    final ids = modelManager.downloadedIds;
    final ready = kRetiredModels.any((old) {
      final replacement = replacementFor(old);
      return ids.contains(old.id) &&
          ids.contains(replacement.id) &&
          !_failedIds.contains(replacement.id);
    });
    if (ready) unawaited(reconcile());
    _notify();
  }

  Future<void> _untilIdle() async {
    while (controller.isBusy) {
      final changed = Completer<void>();
      void onChange() {
        if (!changed.isCompleted) changed.complete();
      }

      controller.addListener(onChange);
      await changed.future;
      controller.removeListener(onChange);
    }
  }

  void _notify() {
    if (!_disposed) notifyListeners();
  }

  @override
  void dispose() {
    _disposed = true;
    modelManager.removeListener(_onModelsChanged);
    super.dispose();
  }
}
