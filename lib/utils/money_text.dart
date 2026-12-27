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
