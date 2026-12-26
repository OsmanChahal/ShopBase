part of '../cart_panel.dart';

/// "$13.50", or "$6" when [whole] and the amount has no cents.
String _usdLabel(double usd, {bool whole = false}) =>
    whole && usd == usd.roundToDouble()
    ? '\$${usd.toStringAsFixed(0)}'
    : '\$${usd.toStringAsFixed(2)}';

/// Notes handed over, e.g. "$10.00 + LBP 400,000".
String _receivedLabel(CashResult cash) => [
  if (cash.receivedUsd > 0 || cash.receivedLbp == 0)
    _usdLabel(cash.receivedUsd),
  if (cash.receivedLbp > 0) 'LBP ${formatLbpFull(cash.receivedLbp)}',
].join(' + ');

/// Change given, e.g. "LBP 580,000", "$6.50" or "$6 + LBP 44,000".
String _changeLabel(CashResult cash, ChangeMode mode) => [
  if (cash.changeUsd > 0)
    _usdLabel(cash.changeUsd, whole: mode == ChangeMode.mixed),
  if (cash.changeLbp > 0) 'LBP ${formatLbpFull(cash.changeLbp)}',
].join(' + ');

/// "Still due $3.50 · LBP 313,250".
String _stillDueLabel(CartPayment p) =>
    'Still due ${_usdLabel(p.cash.shortUsd(p.rate))} · '
    'LBP ${formatLbpFull(p.cash.shortLbp)}';

/// One line about the cash part: exact, change, no change or still due.
/// Returns the text and whether it is an error.
(String, bool) _cashLine(
  CartPayment p,
  CashTender? tender,
  ChangeMode mode,
  String displayCurrency,
) {
  if (tender == null) return ('Exact amount ($displayCurrency)', false);
  if (p.cash.isShort) return (_stillDueLabel(p), true);
  final change = _changeLabel(p.cash, mode);
  if (change.isNotEmpty) return ('Change $change', false);
  if (p.cash.keptLbp > 0) {
    return ('No change (LBP ${formatLbpFull(p.cash.keptLbp)} kept)', false);
  }
  return ('No change', false);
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
    final mode = ref.watch(changeModeProvider);
    final display = ref.watch(currencyDisplayProvider);
    final card = ref.watch(cardAmountProvider);

    final String title;
    final String subtitle;
    final bool isError;
    if (p.paymentType == 'split' && p.splitError != null) {
      title = 'Split payment';
      subtitle = p.splitError!;
      isError = true;
    } else {
      final (line, error) = _cashLine(p, tender, mode, display);
      isError = error;
      if (p.paymentType == 'split') {
        title =
            'Card ${_usdLabel(card ?? 0)} · Cash ${_usdLabel(p.cashDueUsd)}';
        subtitle = tender == null
            ? line
            : 'Received ${_receivedLabel(p.cash)} · $line';
      } else {
        title = tender == null
            ? 'Cash received'
            : 'Received ${_receivedLabel(p.cash)}';
        subtitle = line;
      }
    }

    final errorColor = theme.colorScheme.error;
    return Semantics(
      button: true,
      label: '$title. $subtitle. Edit payment',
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
