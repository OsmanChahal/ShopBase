import 'package:crm_pos/l10n/app_localizations.dart';
import 'package:crm_pos/models/refund.dart';
import 'package:crm_pos/utils/refund_money.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';

const rate = 89500.0;

void main() {
  group('cashSplit', () {
    test('USD: everything back in dollars', () {
      expect(
        cashSplit(totalUsd: 15.5, rate: rate, currency: CashCurrency.usd),
        const CashSplit(usd: 15.5, lbp: 0),
      );
    });

    test('LBP: the exact amount at the sale rate, no note rounding', () {
      expect(
        cashSplit(totalUsd: 1.5, rate: rate, currency: CashCurrency.lbp),
        const CashSplit(usd: 0, lbp: 134250),
      );
    });

    test('LBP is rounded to the whole pound only', () {
      // 0.01 x 89,555 = 895.55 -> 896
      expect(
        cashSplit(totalUsd: 0.01, rate: 89555, currency: CashCurrency.lbp).lbp,
        896,
      );
    });

    test('mixed: the USD part, the rest in LBP', () {
      expect(
        cashSplit(
          totalUsd: 15.5,
          rate: rate,
          currency: CashCurrency.mixed,
          mixedUsd: 10,
        ),
        const CashSplit(usd: 10, lbp: 492250),
      );
    });

    test('mixed: cents do not leave floating-point dust in LBP', () {
      // 0.3 - 0.1 is 0.19999999999999998 in doubles
      expect(
        cashSplit(
          totalUsd: 0.3,
          rate: 100000,
          currency: CashCurrency.mixed,
          mixedUsd: 0.1,
        ).lbp,
        20000,
      );
    });

    test('mixed: a USD part above the total is capped at the total', () {
      expect(
        cashSplit(
          totalUsd: 5,
          rate: rate,
          currency: CashCurrency.mixed,
          mixedUsd: 8,
        ),
        const CashSplit(usd: 5, lbp: 0),
      );
    });

    test('mixed: no USD part means all in LBP', () {
      expect(
        cashSplit(totalUsd: 2, rate: rate, currency: CashCurrency.mixed),
        const CashSplit(usd: 0, lbp: 179000),
      );
    });

    test('a zero refund gives nothing back', () {
      for (final c in CashCurrency.values) {
        expect(
          cashSplit(totalUsd: 0, rate: rate, currency: c),
          const CashSplit(usd: 0, lbp: 0),
        );
      }
    });
  });

  group('mixedUsdError', () {
    test('valid amounts', () {
      expect(mixedUsdError(0, 10), isNull);
      expect(mixedUsdError(4.25, 10), isNull);
      expect(mixedUsdError(10, 10), isNull);
    });

    test('empty or negative', () {
      expect(mixedUsdError(null, 10), MixedUsdError.missing);
      expect(mixedUsdError(-1, 10), MixedUsdError.missing);
    });

    test('more than the refund', () {
      expect(mixedUsdError(10.01, 10), MixedUsdError.moreThanTotal);
    });

    test('each error has words in both languages', () {
      final en = lookupAppLocalizations(const Locale('en'));
      final ar = lookupAppLocalizations(const Locale('ar'));
      expect(mixedUsdErrorText(en, MixedUsdError.missing), 'Enter an amount');
      expect(
        mixedUsdErrorText(en, MixedUsdError.moreThanTotal),
        'More than the refund total',
      );
      expect(mixedUsdErrorText(ar, MixedUsdError.missing), 'أدخل مبلغاً');
      expect(
        mixedUsdErrorText(ar, MixedUsdError.moreThanTotal),
        'أكثر من مجموع الاسترداد',
      );
    });
  });

  group('refundMoneyLabel', () {
    final en = lookupAppLocalizations(const Locale('en'));
    final ar = lookupAppLocalizations(const Locale('ar'));
    const mixed = CashSplit(usd: 10, lbp: 492250);

    test('English', () {
      expect(
        refundMoneyLabel(en, RefundMethod.cash, 15.5, mixed),
        'Cash: \$10.00 + LBP 492,250',
      );
      expect(
        refundMoneyLabel(en, RefundMethod.whish, 15.5, mixed),
        'Whish: \$15.50',
      );
    });

    test('Arabic', () {
      expect(
        refundMoneyLabel(ar, RefundMethod.cash, 15.5, mixed),
        'نقداً: \$10.00 + 492,250 ل.ل.',
      );
      expect(
        refundMoneyLabel(ar, RefundMethod.whish, 15.5, mixed),
        'Whish: \$15.50',
      );
    });
  });

  group('refundLinesTotal', () {
    test('sums quantity times unit price', () {
      expect(
        refundLinesTotal([
          (unitPriceUsd: 4.5, quantity: 2),
          (unitPriceUsd: 2.0, quantity: 1),
        ]),
        11.0,
      );
    });

    test('rounds each line to the cent, without floating dust', () {
      expect(refundLinesTotal([(unitPriceUsd: 0.1, quantity: 3)]), 0.3);
      expect(refundLinesTotal([(unitPriceUsd: 1.005, quantity: 1)]), 1.0);
    });

    test('no lines is zero', () {
      expect(refundLinesTotal(const []), 0);
    });
  });
}
