// Money amounts worded in the user's language.

import '../l10n/app_localizations.dart';
import 'formatters.dart';

/// An LBP amount in the user's language: "LBP 89,500" in English,
/// "89,500 ل.ل." in Arabic. A negative amount is kept left-to-right
/// (Unicode isolate marks), so its minus stays in front in Arabic too.
String lbpText(AppLocalizations l, double amount) {
  final digits = formatLbpFull(amount);
  return l.lbpAmount(digits.startsWith('-') ? '\u2066$digits\u2069' : digits);
}

/// [amount] kept left-to-right inside a plain-text Arabic sentence, such as a
/// WhatsApp message, where no widget can do it (Unicode isolate marks).
/// Unchanged in left-to-right languages.
String isolateAmount(AppLocalizations l, String amount) =>
    l.localeName == 'ar' ? '\u2066$amount\u2069' : amount;
