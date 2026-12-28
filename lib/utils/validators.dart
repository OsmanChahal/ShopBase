// Form validators shared by more than one screen.
//
// Only validators that were identical across screens live here. Screens with
// stricter or different rules (e.g. register's email check, the staff invite
// regex) keep their own on purpose, so their behavior doesn't change.
//
// Each takes the app's translations, so its message is in the user's
// language. The rules are the same in every language.

import '../l10n/app_localizations.dart';

/// Required email with a minimal `@` check. Used by login and staff register.
String? validateEmailBasic(AppLocalizations l, String? value) {
  if (value == null || value.trim().isEmpty) return l.validationEmailRequired;
  if (!value.contains('@')) return l.validationEmailInvalid;
  return null;
}

/// New password: required, at least 6 characters.
String? validateNewPassword(AppLocalizations l, String? value) {
  if (value == null || value.isEmpty) return l.validationPasswordRequired;
  if (value.length < 6) return l.validationPasswordTooShort;
  return null;
}

/// Confirmation field: required and equal to [password].
String? validatePasswordConfirmation(
  AppLocalizations l,
  String? value,
  String password,
) {
  if (value == null || value.isEmpty) return l.validationConfirmPassword;
  if (value != password) return l.validationPasswordsMismatch;
  return null;
}
