import 'package:crm_pos/l10n/app_localizations.dart';
import 'package:crm_pos/providers/locale_provider.dart';
import 'package:crm_pos/screens/welcome_screen.dart';
import 'package:crm_pos/widgets/language_sheet.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../helpers/l10n.dart';

/// The app's MaterialApp language setup (see app.dart), around [home].
class _App extends ConsumerWidget {
  const _App(this.home);

  final Widget home;

  @override
  Widget build(BuildContext context, WidgetRef ref) => MaterialApp(
    locale: ref.watch(localeProvider),
    supportedLocales: l10nLocales,
    localizationsDelegates: l10nDelegates,
    localeResolutionCallback: resolveAppLocale,
    home: home,
  );
}

/// A page with a button that opens the language sheet, and the current
/// direction and title written out.
class _Page extends StatelessWidget {
  const _Page();

  @override
  Widget build(BuildContext context) => Scaffold(
    body: Center(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Text(AppLocalizations.of(context).languageTitle),
          Text('dir: ${Directionality.of(context).name}'),
          TextButton(
            onPressed: () => showLanguageSheet(context),
            child: const Text('open'),
          ),
        ],
      ),
    ),
  );
}

/// Starts the app fresh, as a launch would, with [prefs] as the device's
/// saved preferences.
Future<void> _launch(
  WidgetTester tester,
  SharedPreferences prefs, {
  Widget home = const _Page(),
}) async {
  await tester.pumpWidget(const SizedBox());
  await tester.pumpWidget(
    ProviderScope(
      overrides: [
        localeProvider.overrideWith((ref) => LocaleController(prefs)),
      ],
      child: _App(home),
    ),
  );
  await tester.pumpAndSettle();
}

Future<void> _choose(WidgetTester tester, String key) async {
  await tester.tap(find.text('open'));
  await tester.pumpAndSettle();
  await tester.tap(find.byKey(Key(key)));
  await tester.pumpAndSettle();
}

Future<SharedPreferences> _prefs([Map<String, Object> values = const {}]) {
  SharedPreferences.setMockInitialValues(values);
  return SharedPreferences.getInstance();
}

void main() {
  tearDown(() {
    TestWidgetsFlutterBinding.instance.platformDispatcher
        .clearLocalesTestValue();
  });

  void phoneIn(WidgetTester tester, Locale locale) =>
      tester.platformDispatcher.localesTestValue = [locale];

  testWidgets('first launch on an Arabic phone opens in Arabic, RTL', (
    tester,
  ) async {
    phoneIn(tester, const Locale('ar', 'LB'));
    await _launch(tester, await _prefs());

    expect(find.text('اللغة'), findsOneWidget);
    expect(find.text('dir: rtl'), findsOneWidget);
  });

  testWidgets('a phone in another language opens in English', (tester) async {
    phoneIn(tester, const Locale('fr', 'FR'));
    await _launch(tester, await _prefs());

    expect(find.text('Language'), findsOneWidget);
    expect(find.text('dir: ltr'), findsOneWidget);
  });

  testWidgets('choosing العربية switches at once and survives a restart', (
    tester,
  ) async {
    phoneIn(tester, const Locale('en', 'US'));
    final prefs = await _prefs();
    await _launch(tester, prefs);

    await _choose(tester, 'language-ar');

    expect(find.byKey(const Key('language-ar')), findsNothing); // closed
    expect(find.text('اللغة'), findsOneWidget);
    expect(find.text('dir: rtl'), findsOneWidget);

    await _launch(tester, prefs);
    expect(find.text('dir: rtl'), findsOneWidget);
  });

  testWidgets('English chosen on an Arabic phone stays English', (
    tester,
  ) async {
    phoneIn(tester, const Locale('ar'));
    await _launch(tester, await _prefs({LocaleController.prefsKey: 'en'}));

    expect(find.text('dir: ltr'), findsOneWidget);
  });

  testWidgets('Phone language goes back to following the phone', (
    tester,
  ) async {
    phoneIn(tester, const Locale('ar'));
    final prefs = await _prefs({LocaleController.prefsKey: 'en'});
    await _launch(tester, prefs);

    await _choose(tester, 'language-phone');

    expect(find.text('dir: rtl'), findsOneWidget);
    expect(prefs.containsKey(LocaleController.prefsKey), isFalse);
  });

  testWidgets('the sheet marks the current choice', (tester) async {
    phoneIn(tester, const Locale('en'));
    await _launch(tester, await _prefs({LocaleController.prefsKey: 'ar'}));

    await tester.tap(find.text('open'));
    await tester.pumpAndSettle();

    final group = tester.widget<RadioGroup<String>>(
      find.byType(RadioGroup<String>),
    );
    expect(group.groupValue, 'ar');
    for (final key in ['language-phone', 'language-en', 'language-ar']) {
      expect(
        tester.getSize(find.byKey(Key(key))).height,
        greaterThanOrEqualTo(48),
      );
    }
  });

  testWidgets('Welcome has a language button that switches the app', (
    tester,
  ) async {
    phoneIn(tester, const Locale('en'));
    await _launch(tester, await _prefs(), home: const WelcomeScreen());

    final button = find.byKey(const Key('welcome-language'));
    expect(
      find.descendant(of: button, matching: find.text('English')),
      findsOneWidget,
    );

    await tester.tap(button);
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const Key('language-ar')));
    await tester.pumpAndSettle();

    expect(
      find.descendant(of: button, matching: find.text('العربية')),
      findsOneWidget,
    );
    expect(Directionality.of(tester.element(button)), TextDirection.rtl);
  });
}
