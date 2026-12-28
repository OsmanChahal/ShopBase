import 'package:crm_pos/l10n/app_localizations.dart';
import 'package:crm_pos/providers/locale_provider.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

Future<SharedPreferences> _prefs([Map<String, Object> values = const {}]) {
  SharedPreferences.setMockInitialValues(values);
  return SharedPreferences.getInstance();
}

void main() {
  group('LocaleController', () {
    test('nothing saved follows the phone', () async {
      expect(LocaleController(await _prefs()).state, isNull);
    });

    test('choosing Arabic switches at once and saves it', () async {
      final prefs = await _prefs();
      final controller = LocaleController(prefs);

      await controller.setLocale(const Locale('ar'));

      expect(controller.state, const Locale('ar'));
      expect(prefs.getString(LocaleController.prefsKey), 'ar');
    });

    test('the saved choice is read back on the next launch', () async {
      final prefs = await _prefs({LocaleController.prefsKey: 'ar'});
      expect(LocaleController(prefs).state, const Locale('ar'));
    });

    test('Phone language clears the saved choice', () async {
      final prefs = await _prefs({LocaleController.prefsKey: 'ar'});
      final controller = LocaleController(prefs);

      await controller.setLocale(null);

      expect(controller.state, isNull);
      expect(prefs.containsKey(LocaleController.prefsKey), isFalse);
    });

    test('an unsupported saved value follows the phone', () async {
      final prefs = await _prefs({LocaleController.prefsKey: 'fr'});
      expect(LocaleController(prefs).state, isNull);
    });

    test('without preferences the choice lives in memory', () async {
      final controller = LocaleController();
      await controller.setLocale(const Locale('en'));
      expect(controller.state, const Locale('en'));
    });
  });

  group('resolveAppLocale', () {
    const supported = AppLocalizations.supportedLocales;

    test('an Arabic phone gets Arabic', () {
      expect(
        resolveAppLocale(const Locale('ar', 'LB'), supported),
        const Locale('ar'),
      );
    });

    test('an English phone gets English', () {
      expect(
        resolveAppLocale(const Locale('en', 'US'), supported),
        const Locale('en'),
      );
    });

    test('any other language, or none, gets English', () {
      expect(
        resolveAppLocale(const Locale('fr'), supported),
        const Locale('en'),
      );
      expect(resolveAppLocale(null, supported), const Locale('en'));
    });
  });
}
