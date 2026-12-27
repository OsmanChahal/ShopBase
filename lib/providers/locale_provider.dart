import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../l10n/app_localizations.dart';

/// The language the user picked in the app; null follows the phone.
///
/// A device setting, not part of the session: it survives sign-out.
class LocaleController extends StateNotifier<Locale?> {
  /// Without [prefs] (tests) the choice lives in memory only.
  LocaleController([this._prefs]) : super(_read(_prefs));

  final SharedPreferences? _prefs;

  static const prefsKey = 'app_locale';

  static Locale? _read(SharedPreferences? prefs) {
    final code = prefs?.getString(prefsKey);
    final supported = AppLocalizations.supportedLocales.any(
      (l) => l.languageCode == code,
    );
    return supported ? Locale(code!) : null;
  }

  /// Switches the app to [locale] at once and remembers it; null goes back
  /// to the phone's language. A failed save still switches this session.
  Future<void> setLocale(Locale? locale) async {
    state = locale;
    final prefs = _prefs;
    if (prefs == null) return;
    try {
      if (locale == null) {
        await prefs.remove(prefsKey);
      } else {
        await prefs.setString(prefsKey, locale.languageCode);
      }
    } catch (_) {
      // Keep the choice for this session; it is asked again next launch.
    }
  }
}

/// main() overrides this with the device's preferences, loaded before the
/// first frame so the app never flashes in the wrong language.
final localeProvider = StateNotifierProvider<LocaleController, Locale?>(
  (ref) => LocaleController(),
);

/// The app's language for a phone set to [device]: Arabic or English when
/// the phone uses one of them, otherwise English.
Locale resolveAppLocale(Locale? device, Iterable<Locale> supported) =>
    supported.firstWhere(
      (l) => l.languageCode == device?.languageCode,
      orElse: () => const Locale('en'),
    );
