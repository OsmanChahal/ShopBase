part of '../cart_panel.dart';

/// "$13.50", or "$6" when [whole] and the amount has no cents.
String _usdLabel(double usd, {bool whole = false}) =>
    whole && usd == usd.roundToDouble()
    ? '\$${usd.toStringAsFixed(0)}'
    : '\$${usd.toStringAsFixed(2)}';

/// Notes handed over, e.g. "$10.00 + LBP 400,000".
String _receivedLabel(AppLocalizations l, CashResult cash) =>
    receivedLabel(l, cash.receivedUsd, cash.receivedLbp);

/// Change given, e.g. "LBP 580,000", "$6.50" or "$6 + LBP 44,000".
String _changeLabel(AppLocalizations l, CashResult cash) =>
    changeLabel(l, cash.changeUsd, cash.changeLbp);

/// "Still due $3.50 · LBP 313,250".
String _stillDueLabel(AppLocalizations l, CartPayment p) => l.checkoutStillDue(
  _usdLabel(p.cash.shortUsd(p.rate)),
  lbpText(l, p.cash.shortLbp),
);

/// [code] ("USD" or "LBP") as a word in the user's language.
String currencyWord(AppLocalizations l, String code) =>
    code == 'LBP' ? l.currencyLbp : l.currencyUsd;

/// One line about the cash part: exact, change, no change or still due.
/// Returns the text and whether it is an error.
(String, bool) _cashLine(
  AppLocalizations l,
  CartPayment p,
  CashTender? tender,
  String displayCurrency,
) {
  if (tender == null) {
    return (l.checkoutExact(currencyWord(l, displayCurrency)), false);
  }
  if (p.cash.isShort) return (_stillDueLabel(l, p), true);
  final change = _changeLabel(l, p.cash);
  if (change.isNotEmpty) return (l.checkoutChange(change), false);
  if (p.cash.keptLbp > 0) {
    return (l.checkoutNoChangeKept(lbpText(l, p.cash.keptLbp)), false);
  }
  return (l.checkoutNoChange, false);
}

/// Row under the payment selector summing up how the sale is paid; tapping it
/// opens the payment sheet. Shown for cash and split sales.
class _PaymentSummary extends ConsumerWidget {
  final VoidCallback onTap;

  const _PaymentSummary({required this.onTap});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final theme = Theme.of(context);
    final p = ref.watch(cartPaymentProvider);
    final tender = ref.watch(cashTenderProvider);
    final display = ref.watch(currencyDisplayProvider);
    final card = ref.watch(cardAmountProvider);
    final l = AppLocalizations.of(context);

    final String title;
    final String subtitle;
    final bool isError;
    if (p.paymentType == 'split' && p.splitError != null) {
      title = l.checkoutSplitTitle;
      subtitle = splitCardErrorText(l, p.splitError!);
      isError = true;
    } else {
      final (line, error) = _cashLine(l, p, tender, display);
      isError = error;
      if (p.paymentType == 'split') {
        title = l.checkoutSplitSummary(
          _usdLabel(card ?? 0),
          _usdLabel(p.cashDueUsd),
        );
        subtitle = tender == null
            ? line
            : '${l.checkoutReceivedLine(_receivedLabel(l, p.cash))} · $line';
      } else {
        title = tender == null
            ? l.checkoutCashReceived
            : l.checkoutReceivedLine(_receivedLabel(l, p.cash));
        subtitle = line;
      }
    }

    final errorColor = theme.colorScheme.error;
    return Semantics(
      button: true,
      label: '$title. $subtitle. ${l.checkoutEditPayment}',
      excludeSemantics: true,
      child: Material(
        color: Colors.transparent,
        child: InkWell(
          key: const Key('payment-summary'),
          onTap: onTap,
          borderRadius: BorderRadius.circular(12),
          child: Container(
            constraints: const BoxConstraints(minHeight: 48),
            padding: const EdgeInsetsDirectional.fromSTEB(12, 6, 8, 6),
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(12),
              border: Border.all(
                color: isError ? errorColor : theme.colorScheme.outlineVariant,
              ),
            ),
            child: Row(
              children: [
                Icon(
                  isError ? Icons.error_outline : Icons.payments_outlined,
                  size: 22,
                  color: isError ? errorColor : theme.colorScheme.primary,
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        title,
                        style: theme.textTheme.titleSmall?.copyWith(
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                      const SizedBox(height: 2),
                      Text(
                        subtitle,
                        style: theme.textTheme.bodySmall?.copyWith(
                          color: isError
                              ? errorColor
                              : theme.colorScheme.onSurface.withValues(
                                  alpha: 0.65,
                                ),
                          fontWeight: isError ? FontWeight.w600 : null,
                        ),
                      ),
                    ],
                  ),
                ),
                // chevron_right mirrors itself in right-to-left layouts.
                Icon(
                  Icons.chevron_right,
                  color: theme.colorScheme.onSurface.withValues(alpha: 0.5),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
