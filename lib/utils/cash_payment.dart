// Money maths for paying a sale: cash due, cash received in USD and LBP,
// change, and the card part of a split sale.
//
// Amounts are compared in whole LBP so USD cents and the exchange rate never
// add up floating-point drift. Change is always rounded DOWN: the shop never
// hands back more than it owes.

import '../l10n/app_localizations.dart';

/// Currency the change is given in. [mixed] = whole dollars in USD, the rest
/// in LBP.
enum ChangeMode { usd, lbp, mixed }

/// Notes the customer handed over, per currency.
class CashTender {
  final double usd;
  final double lbp;

  const CashTender({this.usd = 0, this.lbp = 0});
}

/// What the cash part of a sale comes to.
class CashResult {
  /// What the cash part costs, in USD and in whole LBP.
  final double cashDueUsd;
  final double cashDueLbp;

  /// Notes received, stored as `cash_received_usd` / `cash_received_lbp`.
  final double receivedUsd;
  final double receivedLbp;

  /// Change given back, stored as `change_usd` / `change_lbp`.
  final double changeUsd;
  final double changeLbp;

  /// LBP still owed by the customer; > 0 blocks checkout.
  final double shortLbp;

  /// LBP left over by rounding the change down (the shop keeps it).
  final double keptLbp;

  const CashResult({
    required this.cashDueUsd,
    required this.cashDueLbp,
    required this.receivedUsd,
    required this.receivedLbp,
    this.changeUsd = 0,
    this.changeLbp = 0,
    this.shortLbp = 0,
    this.keptLbp = 0,
  });

  bool get isShort => shortLbp > 0;

  /// [shortLbp] in USD, rounded UP to the cent, for "Still due $x".
  double shortUsd(double rate) =>
      shortLbp <= 0 ? 0 : (shortLbp / rate * 100 - _eps).ceilToDouble() / 100;

  @override
  String toString() =>
      'CashResult(due: $cashDueUsd/$cashDueLbp, received: $receivedUsd/'
      '$receivedLbp, change: $changeUsd/$changeLbp, short: $shortLbp, '
      'kept: $keptLbp)';
}

/// Cash part of a sale: the whole total for 'cash', nothing for 'card', and
/// the total minus [cardUsd] for 'split' (to the cent).
double cashDueUsd({
  required double totalUsd,
  required String paymentType,
  double cardUsd = 0,
}) {
  switch (paymentType) {
    case 'card':
      return 0;
    case 'split':
      return _cents(totalUsd - cardUsd);
    default:
      return _cents(totalUsd);
  }
}

/// What is wrong with the card part of a split sale.
enum SplitCardError {
  /// No card amount, or not even $0.01.
  missing,

  /// The card pays the whole total, leaving no cash part.
  notLessThanTotal,
}

/// What is wrong with the card part of a split sale, or null when it's
/// valid. The card must pay at least $0.01 and leave at least $0.01 in cash.
/// Put it into words with [splitCardErrorText].
SplitCardError? splitCardError(double? cardUsd, double totalUsd) {
  if (cardUsd == null || _cents(cardUsd) <= 0) return SplitCardError.missing;
  if (_cents(cardUsd) >= _cents(totalUsd)) {
    return SplitCardError.notLessThanTotal;
  }
  return null;
}

/// [error] in the user's language.
String splitCardErrorText(AppLocalizations l, SplitCardError error) =>
    switch (error) {
      SplitCardError.missing => l.checkoutCardAmountMissing,
      SplitCardError.notLessThanTotal => l.checkoutCardAmountTooHigh,
    };

/// Rounds an LBP amount down to a multiple of [step] (1 = the whole pound).
double roundDownToStep(double lbp, int step) {
  if (lbp <= 0) return 0;
  final s = step < 1 ? 1 : step;
  return ((lbp + _eps) / s).floorToDouble() * s;
}

/// Works out the cash part of a sale.
///
/// [tender] null means "Exact": the customer paid exactly the cash due, in
/// LBP when [exactInLbp] (the cart shows LBP), otherwise in USD.
/// [lbpStep] is the business's LBP change rounding.
CashResult computeCash({
  required double cashDueUsd,
  required double rate,
  required int lbpStep,
  CashTender? tender,
  bool exactInLbp = false,
  ChangeMode mode = ChangeMode.lbp,
}) {
  final dueUsd = _cents(cashDueUsd);
  final dueLbp = (dueUsd * rate).roundToDouble();

  if (dueUsd <= 0) {
    return const CashResult(
      cashDueUsd: 0,
      cashDueLbp: 0,
      receivedUsd: 0,
      receivedLbp: 0,
    );
  }

  if (tender == null) {
    return CashResult(
      cashDueUsd: dueUsd,
      cashDueLbp: dueLbp,
      receivedUsd: exactInLbp ? 0 : dueUsd,
      receivedLbp: exactInLbp ? dueLbp : 0,
    );
  }

  final receivedUsd = _cents(tender.usd);
  final receivedLbp = tender.lbp.roundToDouble();
  final givenLbp = (receivedUsd * rate).roundToDouble() + receivedLbp;
  final over = givenLbp - dueLbp;

  if (over < 0) {
    return CashResult(
      cashDueUsd: dueUsd,
      cashDueLbp: dueLbp,
      receivedUsd: receivedUsd,
      receivedLbp: receivedLbp,
      shortLbp: -over,
    );
  }

  double changeUsd = 0;
  double changeLbp = 0;
  switch (mode) {
    case ChangeMode.usd:
      changeUsd = (over / rate * 100 + _eps).floorToDouble() / 100;
    case ChangeMode.lbp:
      changeLbp = roundDownToStep(over, lbpStep);
    case ChangeMode.mixed:
      changeUsd = (over / rate + _eps).floorToDouble();
      changeLbp = roundDownToStep(
        over - (changeUsd * rate).roundToDouble(),
        lbpStep,
      );
  }
  final kept = over - (changeUsd * rate).roundToDouble() - changeLbp;

  return CashResult(
    cashDueUsd: dueUsd,
    cashDueLbp: dueLbp,
    receivedUsd: receivedUsd,
    receivedLbp: receivedLbp,
    changeUsd: changeUsd,
    changeLbp: changeLbp,
    keptLbp: kept < 0 ? 0 : kept,
  );
}

/// Absorbs float error like 649.9999999 when flooring or ceiling.
const _eps = 1e-6;

double _cents(double usd) => (usd * 100).roundToDouble() / 100;
