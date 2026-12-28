import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:talkpuppy/l10n/locales.dart';
import 'package:talkpuppy/models/recording.dart';
import 'package:talkpuppy/ui/widgets/history_list.dart';
import 'package:talkpuppy/ui/widgets/transcript_card.dart';

void main() {
  const channel = MethodChannel('dev.fluttercommunity.plus/share');
  late List<MethodCall> calls;

  setUp(() {
    TestWidgetsFlutterBinding.ensureInitialized();
    calls = [];
    TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
        .setMockMethodCallHandler(channel, (call) async {
          calls.add(call);
          return 'ok';
        });
  });

  Recording recordingOf(String text) {
    final now = DateTime.now();
    return Recording(
      id: 'r',
      createdAt: now,
      updatedAt: now,
      clips: [
        Clip(
          id: 'c',
          wavFileName: 'c.wav',
          text: text,
          language: 'de',
          modelId: 'm',
          durationMs: 1000,
          createdAt: now,
        ),
      ],
    );
  }

  Future<void> pump(WidgetTester tester, Widget child) async {
    // A narrow phone, where the button rows are tightest.
    tester.view.physicalSize = const Size(320, 640);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    await tester.pumpWidget(
      MaterialApp(
        locale: const Locale('en'),
        supportedLocales: [for (final c in kAppLanguages.keys) Locale(c)],
        localizationsDelegates: kLocalizationsDelegates,
        home: Scaffold(body: ListView(children: [child])),
      ),
    );
    await tester.pumpAndSettle();
  }

  Widget card(String text) => TranscriptCard(
    recording: recordingOf(text),
    onCopy: () {},
    onRetranscribe: () {},
  );

  Widget history(String text, {VoidCallback? onCopy}) => HistoryList(
    recordings: [recordingOf(text)],
    onTapCopy: (_) => onCopy?.call(),
    onDelete: (_) {},
    onRetranscribe: (_) {},
  );

  void expectShared(String text) {
    final args = calls.single.arguments as Map;
    expect(args['text'], text);
    expect(args['originWidth'], greaterThan(0));
  }

  testWidgets('the current transcript can be shared', (tester) async {
    await pump(tester, card('Hallo\nWelt'));
    await tester.tap(find.byTooltip('Share'));
    await tester.pump();
    expectShared('Hallo\nWelt');
  });

  testWidgets('history items share their full text, not copy', (tester) async {
    var copied = false;
    await pump(tester, history('Hallo\nWelt', onCopy: () => copied = true));
    await tester.tap(find.byTooltip('Share'));
    await tester.pump();
    expectShared('Hallo\nWelt');
    expect(copied, isFalse);
  });

  testWidgets('tapping a history item expands and collapses it', (
    tester,
  ) async {
    var copied = false;
    final long = '${'Ein langer Satz. ' * 20}\nEnde';
    await pump(tester, history(long, onCopy: () => copied = true));
    expect(find.text(long), findsNothing);
    final collapsed = tester.getSize(find.byType(ListTile)).height;

    await tester.tap(find.byIcon(Icons.expand_more));
    await tester.pumpAndSettle();
    expect(find.text(long), findsOneWidget);
    expect(tester.getSize(find.byType(ListTile)).height, greaterThan(collapsed));

    // The expanded text is taller than this small screen.
    await tester.ensureVisible(find.byIcon(Icons.expand_less));
    await tester.pumpAndSettle();
    await tester.tap(find.byIcon(Icons.expand_less));
    await tester.pumpAndSettle();
    expect(find.text(long), findsNothing);
    expect(tester.getSize(find.byType(ListTile)).height, collapsed);
    expect(copied, isFalse);
  });

  testWidgets('stays expanded when a banner above appears', (tester) async {
    Widget list({required bool banner}) => MaterialApp(
      localizationsDelegates: kLocalizationsDelegates,
      home: Scaffold(
        body: ListView(
          children: [
            if (banner) const Text('banner'),
            HistoryList(
              key: const ValueKey('history'),
              recordings: [recordingOf('Hallo\nWelt')],
              onTapCopy: (_) {},
              onDelete: (_) {},
              onRetranscribe: (_) {},
            ),
          ],
        ),
      ),
    );
    await tester.pumpWidget(list(banner: false));
    await tester.tap(find.byIcon(Icons.expand_more));
    await tester.pumpAndSettle();
    await tester.pumpWidget(list(banner: true));
    await tester.pumpAndSettle();
    expect(find.text('Hallo\nWelt'), findsOneWidget);
  });

  group('continuing a recording', () {
    final first = 'Ein langer erster Teil. ' * 30;

    Clip clip(String text) => Clip(
      id: text,
      wavFileName: 'c.wav',
      text: text,
      language: 'de',
      modelId: 'm',
      durationMs: 1000,
      createdAt: DateTime.now(),
    );

    Widget app(Recording recording) => MaterialApp(
      localizationsDelegates: kLocalizationsDelegates,
      home: Scaffold(
        body: ListView(
          children: [
            TranscriptCard(
              recording: recording,
              onCopy: () {},
              onRetranscribe: null,
            ),
          ],
        ),
      ),
    );

    /// Where [part] starts, relative to the top of the visible text.
    double topOf(WidgetTester tester, Recording recording, String part) {
      final editable = tester
          .state<EditableTextState>(find.byType(EditableText))
          .renderEditable;
      final caret = editable.getLocalRectForCaret(
        TextPosition(offset: recording.text.indexOf(part)),
      );
      final box = find.ancestor(
        of: find.byType(EditableText),
        matching: find.byType(SingleChildScrollView),
      );
      return editable.localToGlobal(caret.topLeft).dy -
          tester.getTopLeft(box.first).dy;
    }

    testWidgets('scrolls to where the new text starts', (tester) async {
      final recording = recordingOf(first);
      await tester.pumpWidget(app(recording));
      await tester.pumpAndSettle();
      expect(topOf(tester, recording, 'Ein'), closeTo(0, 5));

      final added = 'Neu dazu. ${'Und noch viel mehr Text. ' * 30}';
      recording.clips.add(clip(added));
      await tester.pumpWidget(app(recording));
      await tester.pumpAndSettle();
      expect(topOf(tester, recording, 'Neu dazu'), closeTo(0, 5));
    });

    testWidgets('a short addition is visible after a live preview', (
      tester,
    ) async {
      final recording = recordingOf(first)..clips.add(clip('Neu dazu.'));
      await tester.pumpWidget(app(recording));
      await tester.pumpAndSettle();
      expect(topOf(tester, recording, 'Neu dazu'), inInclusiveRange(0, 250));
    });
  });

  testWidgets('nothing to share without text', (tester) async {
    await pump(tester, card(''));
    await tester.tap(find.byTooltip('Share'));
    await tester.pump();
    expect(calls, isEmpty);

    await pump(tester, history(''));
    expect(find.byTooltip('Share'), findsNothing);
  });
}
