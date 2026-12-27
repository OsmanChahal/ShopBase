import 'package:crm_pos/l10n/app_localizations.dart';
import 'package:crm_pos/utils/cash_payment.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';

const rate = 89500.0;

void main() {
  group('cashDueUsd', () {
    test('cash: the whole total', () {
      expect(cashDueUsd(totalUsd: 13.5, paymentType: 'cash'), 13.5);
    });

    test('card: nothing in cash', () {
      expect(cashDueUsd(totalUsd: 13.5, paymentType: 'card'), 0);
    });

    test('split: total minus the card part, to the cent', () {
      expect(
        cashDueUsd(totalUsd: 13.5, paymentType: 'split', cardUsd: 10),
        3.5,
      );
      expect(
        cashDueUsd(totalUsd: 0.3, paymentType: 'split', cardUsd: 0.1),
        0.2,
      );
    });
  });

  group('splitCardError', () {
    test('missing, zero or negative card amount', () {
      expect(splitCardError(null, 10), SplitCardError.missing);
      expect(splitCardError(0, 10), SplitCardError.missing);
      expect(splitCardError(-1, 10), SplitCardError.missing);
    });

    test('card amount equal to or above the total', () {
      expect(splitCardError(10, 10), SplitCardError.notLessThanTotal);
      expect(splitCardError(12, 10), SplitCardError.notLessThanTotal);
    });

    test('valid card amounts', () {
      expect(splitCardError(0.01, 10), isNull);
      expect(splitCardError(9.99, 10), isNull);
    });

    test('each error has words in both languages', () {
      final en = lookupAppLocalizations(const Locale('en'));
      final ar = lookupAppLocalizations(const Locale('ar'));
      expect(
        splitCardErrorText(en, SplitCardError.missing),
        'Enter the card amount',
      );
      expect(
        splitCardErrorText(en, SplitCardError.notLessThanTotal),
        'Must be less than the total',
      );
      expect(
        splitCardErrorText(ar, SplitCardError.missing),
        'أدخل مبلغ البطاقة',
      );
      expect(
        splitCardErrorText(ar, SplitCardError.notLessThanTotal),
        'يجب أن يكون أقل من المجموع',
      );
    });
  });

  group('roundDownToStep', () {
    test('step 1 keeps the whole pound', () {
      expect(roundDownToStep(1750.6, 1), 1750);
    });

    test('rounds down to 1,000 / 5,000 / 10,000', () {
      expect(roundDownToStep(44750, 1000), 44000);
      expect(roundDownToStep(581750, 5000), 580000);
      expect(roundDownToStep(581750, 10000), 580000);
    });

    test('exact multiples stay as they are', () {
      expect(roundDownToStep(45000, 5000), 45000);
      expect(roundDownToStep(10000, 10000), 10000);
    });

    test('zero or negative gives zero', () {
      expect(roundDownToStep(0, 5000), 0);
      expect(roundDownToStep(-500, 1000), 0);
    });
  });

  group('computeCash: Exact', () {
    test('Exact in USD records the cash due in dollars', () {
      final r = computeCash(cashDueUsd: 13.5, rate: rate, lbpStep: 1);
      expect(r.receivedUsd, 13.5);
      expect(r.receivedLbp, 0);
      expect(r.changeUsd, 0);
      expect(r.changeLbp, 0);
      expect(r.isShort, isFalse);
    });

    test('Exact in LBP records the cash due in pounds', () {
      final r = computeCash(
        cashDueUsd: 13.5,
        rate: rate,
        lbpStep: 5000,
        exactInLbp: true,
      );
      expect(r.cashDueLbp, 1208250);
      expect(r.receivedUsd, 0);
      expect(r.receivedLbp, 1208250);
      expect(r.changeLbp, 0);
    });
  });

  group('computeCash: change (total \$13.50, customer gives \$20)', () {
    CashResult pay(ChangeMode mode, int step) => computeCash(
      cashDueUsd: 13.5,
      rate: rate,
      lbpStep: step,
      tender: const CashTender(usd: 20),
      mode: mode,
    );

    test('LBP with 5,000 rounding', () {
      final r = pay(ChangeMode.lbp, 5000);
      expect(r.receivedUsd, 20);
      expect(r.receivedLbp, 0);
      expect(r.changeUsd, 0);
      expect(r.changeLbp, 580000);
      expect(r.keptLbp, 1750);
    });

    test('LBP with no rounding', () {
      final r = pay(ChangeMode.lbp, 1);
      expect(r.changeLbp, 581750);
      expect(r.keptLbp, 0);
    });

    test('USD keeps cents', () {
      final r = pay(ChangeMode.usd, 5000);
      expect(r.changeUsd, 6.5);
      expect(r.changeLbp, 0);
      expect(r.keptLbp, 0);
    });

    test('Mixed: whole dollars, the rest in LBP', () {
      final r = pay(ChangeMode.mixed, 1000);
      expect(r.changeUsd, 6);
      expect(r.changeLbp, 44000);
      expect(r.keptLbp, 750);
    });
  });

  test('paying in both currencies at once', () {
    // $10 + LBP 400,000 = 1,295,000 LBP for a 1,208,250 due -> 86,750 over.
    final r = computeCash(
      cashDueUsd: 13.5,
      rate: rate,
      lbpStep: 1000,
      tender: const CashTender(usd: 10, lbp: 400000),
    );
    expect(r.receivedUsd, 10);
    expect(r.receivedLbp, 400000);
    expect(r.changeLbp, 86000);
    expect(r.keptLbp, 750);
  });

  group('computeCash: short', () {
    test('short in USD', () {
      final r = computeCash(
        cashDueUsd: 13.5,
        rate: rate,
        lbpStep: 1,
        tender: const CashTender(usd: 10),
      );
      expect(r.isShort, isTrue);
      expect(r.shortLbp, 313250);
      expect(r.shortUsd(rate), 3.5);
      expect(r.changeUsd, 0);
      expect(r.changeLbp, 0);
    });

    test('short in LBP, still due rounded up to the cent', () {
      final r = computeCash(
        cashDueUsd: 13.5,
        rate: rate,
        lbpStep: 5000,
        tender: const CashTender(lbp: 1205000),
      );
      expect(r.shortLbp, 3250);
      expect(r.shortUsd(rate), 0.04); // 0.0363 -> 0.04
    });
  });

  test('overpaying by less than one step: no change, all kept', () {
    final r = computeCash(
      cashDueUsd: 13.5,
      rate: rate,
      lbpStep: 5000,
      tender: const CashTender(lbp: 1210000),
    );
    expect(r.isShort, isFalse);
    expect(r.changeLbp, 0);
    expect(r.keptLbp, 1750);
  });

  test('a card sale (nothing due in cash) gives all zeros', () {
    final r = computeCash(
      cashDueUsd: 0,
      rate: rate,
      lbpStep: 5000,
      tender: const CashTender(usd: 20),
    );
    expect(r.receivedUsd, 0);
    expect(r.receivedLbp, 0);
    expect(r.changeUsd, 0);
    expect(r.changeLbp, 0);
    expect(r.isShort, isFalse);
  });

  test('a fractional rate still gives whole pounds', () {
    final r = computeCash(
      cashDueUsd: 1.01,
      rate: 89555.5,
      lbpStep: 1,
      tender: const CashTender(usd: 2),
    );
    // due = round(1.01 x 89,555.5) = 90,451; given = 179,111; over 88,660.
    expect(r.cashDueLbp, 90451);
    expect(r.changeLbp, 88660);
    expect(r.changeLbp, r.changeLbp.roundToDouble());
  });
}
