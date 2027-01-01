import 'dart:typed_data';

import 'package:talkpuppy/services/endpoint_detector.dart';

/// Hears speech wherever the audio isn't all zeros.
class FakeSpeechDetector implements SpeechDetector {
  bool disposed = false;

  @override
  bool isSpeech(Float32List window) => window.any((s) => s != 0);

  @override
  void dispose() => disposed = true;
}

Float32List speech(Duration d) =>
    Float32List(d.inMilliseconds * 16)
      ..fillRange(0, d.inMilliseconds * 16, 0.5);

Float32List silence(Duration d) => Float32List(d.inMilliseconds * 16);
