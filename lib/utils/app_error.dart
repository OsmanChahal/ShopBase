import 'package:flutter/widgets.dart';

import '../app.dart';
import '../l10n/app_localizations.dart';

/// An error whose user-facing text follows the app's language.
///
/// Throw it where a screen will show the error through `errorText(e)`:
/// `throw AppError((l) => l.errorInventoryNotFound);`
class AppError implements Exception {
  const AppError(this.text);

  /// The text in the language of [AppLocalizations] it is given.
  final String Function(AppLocalizations l) text;

  /// English, for logs, the sync queue and code that reads `toString()`.
  @override
  String toString() => text(englishLocalizations);
}

/// The English translations, for text that does not follow the app language.
AppLocalizations get englishLocalizations =>
    lookupAppLocalizations(const Locale('en'));

/// The translations the app is showing now: those under the root
/// ScaffoldMessenger, so they follow the language switch. English when no app
/// is running (e.g. in plain unit tests).
AppLocalizations currentAppLocalizations() {
  final context = rootScaffoldMessengerKey.currentContext;
  final l = context == null
      ? null
      : Localizations.of<AppLocalizations>(context, AppLocalizations);
  return l ?? englishLocalizations;
}

/// A sign-in or sign-up refusal from Supabase Auth, in [l]'s language. A
/// message it does not know is returned unchanged.
String authMessageText(AppLocalizations l, String message) {
  final text = message.trim();
  if (text.startsWith('Password should be at least 6 characters')) {
    return l.errorAuthWeakPassword;
  }
  return switch (text) {
    'Invalid login credentials' => l.errorAuthInvalidCredentials,
    'Email not confirmed' => l.errorAuthEmailNotConfirmed,
    'User already registered' => l.errorAuthUserExists,
    'Email rate limit exceeded' => l.errorAuthRateLimit,
    _ => message,
  };
}

/// A refusal message raised by one of the server's own database functions,
/// in [l]'s language. A message it does not know is returned unchanged.
String serverMessageText(AppLocalizations l, String message) {
  final stock = RegExp(
    r'^Insufficient stock: have (\S+), need (\S+)$',
  ).firstMatch(message);
  if (stock != null) {
    return l.errorServerInsufficientStock(stock[1]!, stock[2]!);
  }
  const reasonPrefix = 'Unknown stock reason: ';
  if (message.startsWith(reasonPrefix)) {
    return l.errorServerUnknownStockReason(
      message.substring(reasonPrefix.length),
    );
  }
  return switch (message) {
    'Not allowed to refund this sale' => l.errorServerRefundNotAllowed,
    'Product and inventory do not belong to the same business' =>
      l.errorServerProductInventoryMismatch,
    'Refund does not belong to the sale' => l.errorServerRefundSaleMismatch,
    'Refund is more than was sold' => l.errorServerRefundTooMuch,
    'Refunded item is not part of this sale' =>
      l.errorServerRefundItemNotInSale,
    'Sale item not found for refund' => l.errorServerRefundSaleItemNotFound,
    'Sale not found for refund' => l.errorServerRefundSaleNotFound,
    _ => message,
  };
}
