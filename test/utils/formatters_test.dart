import 'package:crm_pos/l10n/app_localizations.dart';
import 'package:crm_pos/utils/formatters.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';

final _en = lookupAppLocalizations(const Locale('en'));
final _ar = lookupAppLocalizations(const Locale('ar'));

// Verbatim copies of the screen-local helpers that formatters.dart replaced.
// The parity tests prove the shared versions behave identically.

String legacyLbpFull(double amount) {
  final str = amount.toStringAsFixed(0);
  final buffer = StringBuffer();
  int count = 0;
  for (int i = str.length - 1; i >= 0; i--) {
    if (count > 0 && count % 3 == 0) {
      buffer.write(',');
    }
    buffer.write(str[i]);
    count++;
  }
  return buffer.toString().split('').reversed.join();
}

String legacyPosLbp(double v) => v.round().toString().replaceAllMapped(
      RegExp(r'\B(?=(\d{3})+(?!\d))'),
      (_) => ',',
    );

String legacyTime(DateTime dt) {
  final h = dt.hour > 12 ? dt.hour - 12 : (dt.hour == 0 ? 12 : dt.hour);
  final ap = dt.hour >= 12 ? 'PM' : 'AM';
  return '$h:${dt.minute.toString().padLeft(2, '0')} $ap';
}

const amounts = <double>[
  0, 0.4, 0.5, 1, 1.5, 2.5, 12, 999, 999.5, 1000, 1499, 1500, 12345, 123456,
  999499, 999500, 999999, 1000000, 1049999, 1050000, 89500, 8950000,
  123456789.5, -0.4, -1, -12, -999, -1000, -12345, -123456, -1234567,
];

void main() {
  group('formatLbpFull', () {
    test('matches the legacy screen implementation for non-negative amounts',
        () {
      for (final a in amounts.where((a) => a >= 0)) {
        expect(formatLbpFull(a), legacyLbpFull(a), reason: 'amount $a');
      }
    });

    test('formats typical values', () {
      expect(formatLbpFull(0), '0');
      expect(formatLbpFull(999), '999');
      expect(formatLbpFull(1000), '1,000');
      expect(formatLbpFull(8950000), '8,950,000');
    });

    test('formats negatives without a stray separator (bug fix)', () {
      expect(legacyLbpFull(-123456), '-,123,456'); // the old bug
      expect(formatLbpFull(-123456), '-123,456');
      expect(formatLbpFull(-1234567), '-1,234,567');
      expect(formatLbpFull(-12345), '-12,345');
      expect(formatLbpFull(-999), '-999');
    });

    test('shows large amounts in full at the real exchange rate', () {
      const rate = 89500.0;
      expect(formatLbpFull(1 * rate), '89,500');
      expect(formatLbpFull(100 * rate), '8,950,000');
      expect(formatLbpFull(1234.56 * rate), '110,493,120');
      expect(formatLbpFull(25000 * rate), '2,237,500,000');
      expect(formatLbpFull(150000 * rate), '13,425,000,000');
    });

    test('never shows negative zero', () {
      expect(formatLbpFull(-0.4), '0');
      expect(formatLbpFull(-1), '-1');
    });
  });

  group('formatLbpRounded', () {
    test('matches the legacy POS implementation for all sample amounts', () {
      for (final a in amounts) {
        expect(formatLbpRounded(a), legacyPosLbp(a), reason: 'amount $a');
      }
    });

    test('rounds half away from zero and handles negatives', () {
      expect(formatLbpRounded(2.5), '3');
      expect(formatLbpRounded(-123456), '-123,456');
    });
  });

  group('formatSignedUsd', () {
    test('formats positive, zero and negative values', () {
      expect(formatSignedUsd(12.5), '\$12.50');
      expect(formatSignedUsd(0), '\$0.00');
      expect(formatSignedUsd(-12.5), '-\$12.50');
    });

    test('matches the dashboard inline expression', () {
      for (final x in amounts) {
        final legacy = '${x < 0 ? '-' : ''}\$${x.abs().toStringAsFixed(2)}';
        expect(formatSignedUsd(x), legacy, reason: 'amount $x');
      }
    });
  });

  group('formatTime12h', () {
    test('matches the legacy implementation for every hour and some minutes',
        () {
      for (var h = 0; h < 24; h++) {
        for (final m in [0, 5, 30, 59]) {
          final dt = DateTime(2026, 1, 1, h, m);
          expect(formatTime12h(_en, dt), legacyTime(dt), reason: '$h:$m');
        }
      }
    });

    test('handles midnight and noon', () {
      expect(formatTime12h(_en, DateTime(2026, 1, 1, 0, 0)), '12:00 AM');
      expect(formatTime12h(_en, DateTime(2026, 1, 1, 12, 30)), '12:30 PM');
      expect(formatTime12h(_en, DateTime(2026, 1, 1, 9, 5)), '9:05 AM');
    });
  });

  test('monthAbbr maps 1..12', () {
    expect(
      [for (var m = 1; m <= 12; m++) monthAbbr(_en, m)],
      ['Jan', 'Feb', 'Mar', 'Apr', 'May', 'Jun',
       'Jul', 'Aug', 'Sep', 'Oct', 'Nov', 'Dec'],
    );
  });

  test('paymentTypeLabel', () {
    expect(paymentTypeLabel(_en, 'cash'), 'Cash');
    expect(paymentTypeLabel(_en, 'card'), 'Card');
    // Credit sales used to be shown as "Card".
    expect(paymentTypeLabel(_en, 'credit'), 'Credit');
    // Unexpected values show as themselves rather than pretending to be Card.
    expect(paymentTypeLabel(_en, 'whish'), 'Whish');
    expect(paymentTypeLabel(_en, ''), 'Unknown');
  });

  group('in Arabic', () {
    test('month names', () {
      expect(
        [for (var m = 1; m <= 12; m++) monthAbbr(_ar, m)],
        [
          'يناير', 'فبراير', 'مارس', 'أبريل', 'مايو', 'يونيو',
          'يوليو', 'أغسطس', 'سبتمبر', 'أكتوبر', 'نوفمبر', 'ديسمبر',
        ],
      );
    });

    test('time with ص / م and Western digits', () {
      expect(formatTime12h(_ar, DateTime(2026, 1, 1, 0, 0)), '12:00 ص');
      expect(formatTime12h(_ar, DateTime(2026, 1, 1, 12, 30)), '12:30 م');
      expect(formatTime12h(_ar, DateTime(2026, 1, 1, 14, 7)), '2:07 م');
    });

    test('receipt date', () {
      expect(formatDateDayMonYear(_ar, DateTime(2026, 3, 5)), '5 مارس 2026');
      expect(formatDateDayMonYear(_en, DateTime(2026, 3, 5)), '5 Mar 2026');
    });

    test('payment types; unexpected values stay as they are', () {
      expect(paymentTypeLabel(_ar, 'cash'), 'نقداً');
      expect(paymentTypeLabel(_ar, 'card'), 'بطاقة');
      expect(paymentTypeLabel(_ar, 'credit'), 'دين');
      expect(paymentTypeLabel(_ar, 'split'), 'مقسّم');
      expect(paymentTypeLabel(_ar, ''), 'غير معروف');
      expect(paymentTypeLabel(_ar, 'whish'), 'Whish');
    });
  });
}
