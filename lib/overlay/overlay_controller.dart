import 'dart:async';
import 'dart:io';
import 'dart:typed_data';

import 'package:path/path.dart' as p;

import '../models/catalog.dart';
import '../models/model_spec.dart';
import '../services/endpoint_detector.dart';
import '../services/model_manager.dart';
import '../services/recorder_service.dart';
import '../services/settings_service.dart';
import '../services/transcriber_service.dart';
import '../state/app_controller.dart'
    show kMinClipDuration, kRecorderStartTimeout;

/// Why an overlay session failed; the native side shows a matching message.
enum OverlayErrorKind {
  noModel,
  modelLoad,
  recorderStart,
  recorderStop,
  transcription,

  /// The app itself is recording or transcribing.
  busy,
}

/// What [OverlayController] reports back to the native side (Kotlin).
/// Implemented by the method-channel bridge; faked in tests.
abstract class OverlayHost {
  /// `recording` once the microphone runs, `speech` when auto-stop hears
  /// the first words, `transcribing` after stop.
  void sessionState(String sessionId, String state);

  /// Microphone level 0..1, roughly every 100 ms while recording.
  void amplitude(String sessionId, double level);

  /// The transcript; empty when nothing was recognized or the clip was too
  /// short to be anything but an accidental tap.
  void result(String sessionId, String text, String language, int durationMs);

  void error(String sessionId, OverlayErrorKind kind, String detail);
}

/// Runs one dictation at a time for the Android front ends outside the app
/// (floating button, voice keyboard, speech recognizer), in the app's engine
/// and with the app's transcriber (and so its loaded model). The native side
/// owns the UI and, where Android needs one, the foreground service (which
/// must be running before [startSession] is called, or Android hands out
/// silence); this class only records and transcribes.
///
/// Unlike [AppController] there is no history or clipboard handling here:
/// the text goes back to the native side, which delivers it.
class OverlayController {
  OverlayController({
    required this.recorder,
    required this.transcriber,
    required this.settings,
    required this.modelManager,
    required this.vadModelPath,
    required this.audioDir,
    required this.host,
    required this.serialize,
    this.onBusyChanged,
    this.isAppBusy,
    this.createSpeechDetector,
  });

  final RecorderService recorder;
  final Transcriber transcriber;
  final SettingsService settings;
  final ModelManager modelManager;
  final String vadModelPath;

  /// Where recordings are written while they're transcribed. They're
  /// deleted right after (these dictations keep no history).
  final Directory audioDir;

  final OverlayHost host;

  /// Runs transcriber work in the app's queue ([AppController.serialized]),
  /// so the app and a dictation never interleave "load model, transcribe".
  final Future<T> Function<T>(Future<T> Function() action) serialize;

  /// Told when a dictation starts and ends; the app blocks its own
  /// recording (and model deletion) meanwhile.
  final void Function(bool busy)? onBusyChanged;

  /// Whether the app is recording or transcribing on its own.
  final bool Function()? isAppBusy;

  /// For sessions that stop on silence (`autoStop`).
  final SpeechDetector Function()? createSpeechDetector;

  _Session? _session;

  /// Whose recording the microphone holds (or held last).
  _Session? _recording;

  /// Tail of the recorder work queue. Starting a microphone takes a while;
  /// a cancel or the next session must not overtake it.
  Future<void> _recorderQueue = Future.value();

  bool get isBusy => _session != null;

  Future<T> _withRecorder<T>(Future<T> Function() action) {
    final result = _recorderQueue.then((_) => action());
    _recorderQueue = result.then((_) {}, onError: (_) {});
    return result;
  }

  Future<void> startSession(String sessionId, {bool autoStop = false}) async {
    final stale = _session;
    // A session the native side already gave up on; drop it.
    if (stale != null) unawaited(_discard(stale));
    if (isAppBusy?.call() ?? false) {
      host.error(sessionId, OverlayErrorKind.busy, '');
      return;
    }
    final session = _session = _Session(sessionId);
    onBusyChanged?.call(true);

    // The app may have changed the model or language since last time.
    await settings.reload();
    final model = await _resolveModel();
    if (_session != session) return;
    if (model == null) {
      _fail(session, OverlayErrorKind.noModel, '');
      await _discard(session);
      return;
    }
    // Load in parallel with recording, so speech right after the tap isn't
    // lost while a large model loads. Errors surface at stop.
    session.modelLoad = _loadModel(model);

    try {
      await audioDir.create(recursive: true);
      await _withRecorder(() => _startRecorder(session, autoStop));
    } catch (e) {
      _fail(session, OverlayErrorKind.recorderStart, '$e');
      await _discard(session);
      return;
    }
    if (_session != session) return;

    session.interruptSub = recorder.interruptions.listen(
      (_) => stopSession(sessionId),
    );
    session.ampSub = recorder.amplitudeStream.listen((dbfs) {
      host.amplitude(sessionId, ((dbfs + 45) / 45).clamp(0, 1).toDouble());
    });
    session.recording = true;
    host.sessionState(sessionId, 'recording');
  }

  /// Must only be called from inside [_withRecorder].
  Future<void> _startRecorder(_Session session, bool autoStop) async {
    if (_session != session) return;
    if (autoStop) {
      session.endpointer = Endpointer(createSpeechDetector!());
    }
    final wavPath = p.join(
      audioDir.path,
      'overlay-${DateTime.now().microsecondsSinceEpoch}.wav',
    );
    session.wavPath = wavPath;
    _recording = session;
    await recorder
        .start(
          wavPath,
          onSamples: autoStop
              ? (samples) => _onSamples(session, samples)
              : null,
        )
        .timeout(
          kRecorderStartTimeout,
          onTimeout: () {
            // Not awaited: a plugin that hangs on start may hang on cancel
            // too.
            unawaited(recorder.cancel().catchError((Object _) {}));
            throw TimeoutException('microphone did not start');
          },
        );
    // Cancelled while the microphone was coming up: close it again.
    if (_session != session) await recorder.cancel();
  }

  void _onSamples(_Session session, Float32List samples) {
    if (_session != session || session.stopping) return;
    for (final event in session.endpointer?.add(samples) ?? const []) {
      switch (event) {
        case EndpointEvent.speechStarted:
          host.sessionState(session.id, 'speech');
        case EndpointEvent.speechEnded:
          unawaited(stopSession(session.id));
        case EndpointEvent.noSpeech:
          // Transcribing silence could only invent words.
          host.result(session.id, '', '', 0);
          unawaited(_discard(session));
      }
    }
  }

  /// Stops and transcribes. Also used for interruptions (call, alarm) and
  /// for silence in auto-stop sessions.
  Future<void> stopSession(String sessionId) async {
    final session = _session;
    if (session == null || session.id != sessionId) return;
    if (!session.recording || session.stopping) return;
    session.stopping = true;
    await session.cancelSubscriptions();
    host.sessionState(sessionId, 'transcribing');

    final Duration duration;
    try {
      duration = await _withRecorder(
        () async => _session == session ? await recorder.stop() : Duration.zero,
      );
    } catch (e) {
      _fail(session, OverlayErrorKind.recorderStop, '$e');
      await _discard(session);
      return;
    }
    if (_session != session) return;

    try {
      if (duration < kMinClipDuration) {
        host.result(sessionId, '', '', duration.inMilliseconds);
        return;
      }
      final loadError = await session.modelLoad;
      // Cancelled while the model was loading.
      if (_session != session) return;
      if (loadError != null) {
        _fail(session, OverlayErrorKind.modelLoad, '$loadError');
        return;
      }
      final TranscriptionResult result;
      try {
        result = await serialize(() {
          // Or while waiting for its turn.
          if (_session != session) throw StateError('cancelled');
          return transcriber.transcribeFile(session.wavPath!);
        });
      } catch (e) {
        _fail(session, OverlayErrorKind.transcription, '$e');
        return;
      }
      if (_session == session) {
        host.result(
          sessionId,
          result.text,
          result.language,
          duration.inMilliseconds,
        );
      }
    } finally {
      await _finish(session);
    }
  }

  /// Drops the recording without a result (long press, panel closed).
  Future<void> cancelSession(String sessionId) async {
    final session = _session;
    if (session == null || session.id != sessionId) return;
    await _discard(session);
  }

  /// The app's selected model, if it's installed. Checked on disk each
  /// time: the app may have downloaded or deleted models since this engine
  /// started.
  Future<ModelSpec?> _resolveModel() async {
    final id = settings.selectedModelId;
    if (id == null) return null;
    final model = modelById(id);
    return await modelManager.isDownloaded(model) ? model : null;
  }

  /// Returns the error instead of throwing, so an unawaited failure can't
  /// become an unhandled async error before stop looks at it.
  Future<Object?> _loadModel(ModelSpec model) async {
    try {
      final language = model.canForceLanguage(settings.defaultLanguage)
          ? settings.defaultLanguage
          : 'auto';
      // Usually a no-op: the app has the same model loaded already.
      await serialize(
        () => transcriber.ensureModel(
          model: model,
          modelDir: modelManager.modelDir(model),
          vadModelPath: vadModelPath,
          forcedLanguage: language,
        ),
      );
      return null;
    } catch (e) {
      return e;
    }
  }

  void _fail(_Session session, OverlayErrorKind kind, String detail) {
    if (_session == session) host.error(session.id, kind, detail);
  }

  Future<void> _discard(_Session session) async {
    // Given up right away; the recorder is cleaned up in its turn.
    if (_session == session) _session = null;
    await session.cancelSubscriptions();
    try {
      await _withRecorder(() async {
        // A session can be dropped twice (cancelled, then failing), by
        // which time a newer one may be recording.
        if (_recording != session) return;
        if (await recorder.isRecording()) await recorder.cancel();
      });
    } catch (_) {
      // Nothing more to do; the file is removed below.
    }
    await _finish(session);
  }

  /// Ends the session and removes its audio.
  Future<void> _finish(_Session session) async {
    if (_session == session) _session = null;
    session.endpointer?.dispose();
    session.endpointer = null;
    // Don't leave a load running unobserved.
    await session.modelLoad;
    final wavPath = session.wavPath;
    if (wavPath != null) {
      try {
        await File(wavPath).delete();
      } on FileSystemException {
        // Already gone.
      }
    }
    if (_session == null) onBusyChanged?.call(false);
  }

  void dispose() {
    _session?.cancelSubscriptions();
    _session?.endpointer?.dispose();
  }
}

class _Session {
  _Session(this.id);

  final String id;
  String? wavPath;
  Future<Object?>? modelLoad;
  Endpointer? endpointer;
  bool recording = false;
  bool stopping = false;
  StreamSubscription<double>? ampSub;
  StreamSubscription<void>? interruptSub;

  Future<void> cancelSubscriptions() async {
    final subs = [ampSub, interruptSub];
    ampSub = null;
    interruptSub = null;
    for (final sub in subs) {
      await sub?.cancel();
    }
  }
}
