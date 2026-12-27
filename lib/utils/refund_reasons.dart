// Refund reasons offered as chips.
//
// A chosen reason is saved in English, so the data stays the same whatever
// language the cashier uses, and shown in the reader's language.

import '../l10n/app_localizations.dart';

/// The reason that asks the cashier to type their own.
const refundReasonOther = 'Other';

/// Reasons offered as chips, as they are saved. [refundReasonOther] asks for
/// text.
const refundReasons = [
  'Changed mind',
  'Damaged / faulty',
  'Wrong item',
  'Expired',
  refundReasonOther,
];

/// A saved reason in the user's language. A reason typed under "Other" is
/// returned as typed.
String refundReasonLabel(AppLocalizations l, String stored) => switch (stored) {
  'Changed mind' => l.refundReasonChangedMind,
  'Damaged / faulty' => l.refundReasonDamaged,
  'Wrong item' => l.refundReasonWrongItem,
  'Expired' => l.refundReasonExpired,
  refundReasonOther => l.refundReasonOther,
  _ => stored,
};
