import 'dart:typed_data';

import 'package:sherpa_onnx/sherpa_onnx.dart' as sherpa_onnx;

/// Says whether there is speech in consecutive windows of 16 kHz audio.
abstract class SpeechDetector {
  bool isSpeech(Float32List window);
  void dispose();
}

enum EndpointEvent {
  /// The first speech of the recording.
  speechStarted,

  /// Quiet for long enough after speech: stop and transcribe.
  speechEnded,

  /// Nothing was said at all: give up.
  noSpeech,
}

/// Decides when a dictation that nobody stops by hand is over. Time is
/// counted in samples, not by the clock, so it follows the audio exactly.
class Endpointer {
  Endpointer(
    this._detector, {
    Duration trailingSilence = const Duration(seconds: 2),
    Duration noSpeechTimeout = const Duration(seconds: 6),
  }) : _trailingSamples = _samples(trailingSilence),
       _noSpeechSamples = _samples(noSpeechTimeout);

  static const windowSize = 512;

  static int _samples(Duration d) => d.inMilliseconds * 16;

  final SpeechDetector _detector;
  final int _trailingSamples;
  final int _noSpeechSamples;

  final _window = Float32List(windowSize);
  int _filled = 0;
  int _total = 0;
  int _silent = 0;
  bool _spoke = false;
  bool _done = false;

  /// Takes the next chunk of any size; returns what changed, in order.
  List<EndpointEvent> add(Float32List samples) {
    final events = <EndpointEvent>[];
    var offset = 0;
    while (!_done && offset < samples.length) {
      final missing = windowSize - _filled;
      final available = samples.length - offset;
      final take = available < missing ? available : missing;
      _window.setRange(_filled, _filled + take, samples, offset);
      _filled += take;
      offset += take;
      if (_filled < windowSize) break;
      _filled = 0;
      _total += windowSize;

      if (_detector.isSpeech(_window)) {
        _silent = 0;
        if (!_spoke) {
          _spoke = true;
          events.add(EndpointEvent.speechStarted);
        }
      } else if (_spoke) {
        _silent += windowSize;
        if (_silent >= _trailingSamples) {
          _done = true;
          events.add(EndpointEvent.speechEnded);
        }
      } else if (_total >= _noSpeechSamples) {
        _done = true;
        events.add(EndpointEvent.noSpeech);
      }
    }
    return events;
  }

  void dispose() {
    _done = true;
    _detector.dispose();
  }
}

/// [SpeechDetector] on the bundled Silero VAD. Small enough to run on the
/// calling isolate.
class SileroSpeechDetector implements SpeechDetector {
  SileroSpeechDetector(String modelPath) : _vad = _create(modelPath);

  final sherpa_onnx.VoiceActivityDetector _vad;

  static sherpa_onnx.VoiceActivityDetector _create(String modelPath) {
    sherpa_onnx.initBindings();
    return sherpa_onnx.VoiceActivityDetector(
      config: sherpa_onnx.VadModelConfig(
        sileroVad: sherpa_onnx.SileroVadModelConfig(
          model: modelPath,
          windowSize: Endpointer.windowSize,
        ),
        sampleRate: 16000,
      ),
      bufferSizeInSeconds: 30,
    );
  }

  @override
  bool isSpeech(Float32List window) {
    _vad.acceptWaveform(window);
    final speech = _vad.isDetected();
    // Only the yes/no matters; don't let finished segments pile up.
    while (!_vad.isEmpty()) {
      _vad.pop();
    }
    return speech;
  }

  @override
  void dispose() => _vad.free();
}
