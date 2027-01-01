import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:talkpuppy/l10n/locales.dart';
import 'package:talkpuppy/services/settings_service.dart';
import 'package:talkpuppy/ui/widgets/voice_keyboard_card.dart';

void main() {
  late SettingsService settings;
  var enabled = false;
  var opened = 0;

  setUp(() async {
    SharedPreferences.setMockInitialValues({});
    settings = await SettingsService.create();
    enabled = false;
    opened = 0;
  });

  Future<void> pump(
    WidgetTester tester, {
    bool supported = true,
    String locale = 'en',
  }) async {
    // A narrow phone, where the button row is tightest.
    tester.view.physicalSize = const Size(320, 640);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    await tester.pumpWidget(
      MaterialApp(
        locale: Locale(locale),
        supportedLocales: [for (final c in kAppLanguages.keys) Locale(c)],
        localizationsDelegates: kLocalizationsDelegates,
        home: Scaffold(
          body: ListView(
            children: [
              VoiceKeyboardCard(
                settings: settings,
                supported: supported,
                isEnabled: () async => enabled,
                openSettings: () async => opened++,
              ),
            ],
          ),
        ),
      ),
    );
    await tester.pumpAndSettle();
  }

  testWidgets('offers to turn the voice keyboard on', (tester) async {
    await pump(tester);
    await tester.tap(find.text('Turn on'));
    expect(opened, 1);
  });

  testWidgets('goes away once it is on', (tester) async {
    await pump(tester);
    enabled = true;
    // Back from the system settings.
    tester.binding.handleAppLifecycleStateChanged(AppLifecycleState.inactive);
    tester.binding.handleAppLifecycleStateChanged(AppLifecycleState.resumed);
    await tester.pumpAndSettle();
    expect(find.byType(Card), findsNothing);
  });

  testWidgets('"Later" hides it for good', (tester) async {
    await pump(tester);
    await tester.tap(find.text('Later'));
    await tester.pumpAndSettle();
    expect(find.byType(Card), findsNothing);
    expect((await SettingsService.create()).voiceKeyboardHintDismissed, isTrue);
  });

  testWidgets('is not shown outside Android', (tester) async {
    await pump(tester, supported: false);
    expect(find.byType(Card), findsNothing);
  });

  for (final language in kAppLanguages.keys) {
    testWidgets('fits a narrow phone in "$language"', (tester) async {
      await pump(tester, locale: language);
      expect(find.byType(Card), findsOneWidget);
      expect(tester.takeException(), isNull);
    });
  }
}
