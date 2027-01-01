import 'dart:typed_data';

import 'package:flutter_test/flutter_test.dart';
import 'package:talkpuppy/services/endpoint_detector.dart';

import '../fakes/fake_speech_detector.dart';

void main() {
  late Endpointer endpointer;

  setUp(() => endpointer = Endpointer(FakeSpeechDetector()));

  /// Feeds [audio] in chunks like the microphone's, which don't line up
  /// with the detector's windows.
  List<EndpointEvent> feed(Float32List audio) => [
    for (var i = 0; i < audio.length; i += 1600)
      ...endpointer.add(
        Float32List.sublistView(
          audio,
          i,
          i + 1600 > audio.length ? audio.length : i + 1600,
        ),
      ),
  ];

  test('ends after two seconds of silence following speech', () {
    expect(feed(speech(const Duration(seconds: 1))), [
      EndpointEvent.speechStarted,
    ]);
    expect(feed(silence(const Duration(milliseconds: 1900))), isEmpty);
    expect(feed(silence(const Duration(milliseconds: 200))), [
      EndpointEvent.speechEnded,
    ]);
    // Reported once; nothing follows.
    expect(feed(speech(const Duration(seconds: 1))), isEmpty);
  });

  test('a shorter pause does not end it', () {
    feed(speech(const Duration(seconds: 1)));
    feed(silence(const Duration(milliseconds: 1500)));
    feed(speech(const Duration(seconds: 1)));
    expect(feed(silence(const Duration(milliseconds: 1500))), isEmpty);
  });

  test('gives up when nothing is said for six seconds', () {
    expect(feed(silence(const Duration(milliseconds: 5900))), isEmpty);
    expect(feed(silence(const Duration(milliseconds: 200))), [
      EndpointEvent.noSpeech,
    ]);
  });
}
