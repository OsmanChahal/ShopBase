import 'package:crm_pos/l10n/app_localizations.dart';
import 'package:flutter/material.dart';

/// The app's translations, for a test MaterialApp:
/// `MaterialApp(localizationsDelegates: l10nDelegates, supportedLocales: l10nLocales, …)`.
const l10nDelegates = AppLocalizations.localizationsDelegates;
const l10nLocales = AppLocalizations.supportedLocales;

/// A MaterialApp with the app's translations showing [home] in [locale]
/// (English unless given). Arabic lays it out right-to-left.
Widget localizedApp(Widget home, {Locale locale = const Locale('en')}) =>
    MaterialApp(
      locale: locale,
      localizationsDelegates: l10nDelegates,
      supportedLocales: l10nLocales,
      home: home,
    );
