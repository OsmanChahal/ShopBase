// Display formatters shared by screens and widgets.
//
// These replaced per-screen copies. Changing output here changes what users
// see on several screens, so update the tests in test/utils/ deliberately.
//
// Words (months, AM/PM, payment types) come from the user's language; digits
// stay 0-9 in every language.

import '../l10n/app_localizations.dart';

/// Full LBP amount with comma thousands separators, no decimals
/// (e.g. `1500000` → `"1,500,000"`, `-123456` → `"-123,456"`).
///
/// Rounds like [double.toStringAsFixed]. Values that round to zero are shown
/// as `"0"`, never `"-0"`.
String formatLbpFull(double amount) {
  final rounded = amount.toStringAsFixed(0);
  if (rounded == '-0') return '0';
  if (rounded.startsWith('-')) return '-${_groupThousands(rounded.substring(1))}';
  return _groupThousands(rounded);
}

/// Inserts a comma every three digits from the right in a digits-only string.
String _groupThousands(String digits) {
  final str = digits;
  final buffer = StringBuffer();
  int count = 0;
  for (int i = str.length - 1; i >= 0; i--) {
    if (count > 0 && count % 3 == 0) buffer.write(',');
    buffer.write(str[i]);
    count++;
  }
  return buffer.toString().split('').reversed.join();
}

/// LBP amount rounded with [double.round] and comma thousands separators.
///
/// Used by the POS product grid. Unlike [formatLbpFull] it handles negatives
/// correctly, but it throws on NaN/infinity and rounds .5 away from zero.
String formatLbpRounded(double amount) => amount.round().toString().replaceAllMapped(
      RegExp(r'\B(?=(\d{3})+(?!\d))'),
      (_) => ',',
    );

/// USD amount with two decimals and a leading minus for negatives
/// (e.g. `-12.5` → `"-$12.50"`).
String formatSignedUsd(double amount) =>
    '${amount < 0 ? '-' : ''}\$${amount.abs().toStringAsFixed(2)}';

/// 12-hour clock time, e.g. `"9:05 AM"`, `"12:30 PM"`, `"12:00 AM"`
/// (`"9:05 ص"` in Arabic).
String formatTime12h(AppLocalizations l, DateTime dt) {
  final hour = dt.hour > 12 ? dt.hour - 12 : (dt.hour == 0 ? 12 : dt.hour);
  final amPm = dt.hour >= 12 ? l.timePm : l.timeAm;
  final min = dt.minute.toString().padLeft(2, '0');
  return '$hour:$min $amPm';
}

/// Short month name for a 1-based [month] (1 → `"Jan"`, `"يناير"` in
/// Arabic).
String monthAbbr(AppLocalizations l, int month) => [
      l.month1, l.month2, l.month3, l.month4, l.month5, l.month6,
      l.month7, l.month8, l.month9, l.month10, l.month11, l.month12,
    ][month - 1];

/// Date as `"5 Mar 2026"` (`"5 مارس 2026"` in Arabic), as shown on receipts.
String formatDateDayMonYear(AppLocalizations l, DateTime dt) =>
    '${dt.day} ${monthAbbr(l, dt.month)} ${dt.year}';

/// Display label for a sale's payment type. Unexpected values are shown as
/// themselves (capitalised) rather than being passed off as another type.
String paymentTypeLabel(AppLocalizations l, String paymentType) =>
    switch (paymentType) {
      'cash' => l.paymentCash,
      'card' => l.paymentCard,
      'credit' => l.paymentCredit,
      'split' => l.paymentSplit,
      '' => l.paymentUnknown,
      _ => paymentType[0].toUpperCase() + paymentType.substring(1),
    };
