import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../database/local_refund_repository.dart';
import '../../l10n/app_localizations.dart';
import '../../providers/refund_provider.dart';
import '../../utils/error_text.dart';
import '../../utils/refund_money.dart';
import '../../utils/refund_reasons.dart';

/// One returned item as shown on the review sheet.
typedef RefundDraftLine = ({
  String name,
  int quantity,
  double subtotalUsd,
  bool restock,
});

/// Everything the refund screen collected, ready to record.
class RefundDraft {
  final String saleId;
  final List<RefundLineInput> lines;
  final List<RefundDraftLine> display;
  final double totalUsd;
  final String method;
  final CashSplit cash;
  final String? reason;
  final bool overridden;

  const RefundDraft({
    required this.saleId,
    required this.lines,
    required this.display,
    required this.totalUsd,
    required this.method,
    required this.cash,
    required this.reason,
    required this.overridden,
  });
}

/// Shows the review sheet. Returns the new refund's id once recorded, or
/// null if the user went back.
Future<String?> showRefundReviewSheet(BuildContext context, RefundDraft draft) {
  return showModalBottomSheet<String>(
    context: context,
    isScrollControlled: true,
    useSafeArea: true,
    showDragHandle: true,
    builder: (_) => RefundReviewSheet(draft: draft),
  );
}

class RefundReviewSheet extends ConsumerStatefulWidget {
  final RefundDraft draft;

  const RefundReviewSheet({super.key, required this.draft});

  @override
  ConsumerState<RefundReviewSheet> createState() => _RefundReviewSheetState();
}

class _RefundReviewSheetState extends ConsumerState<RefundReviewSheet> {
  bool _saving = false;
  String? _error;

  Future<void> _confirm() async {
    final d = widget.draft;
    setState(() {
      _saving = true;
      _error = null;
    });
    try {
      final id = await ref
          .read(refundActionsProvider)
          .createRefund(
            saleId: d.saleId,
            lines: d.lines,
            refundMethod: d.method,
            cashUsd: d.cash.usd,
            cashLbp: d.cash.lbp,
            reason: d.reason,
            returnPeriodOverridden: d.overridden,
          );
      if (mounted) Navigator.of(context).pop(id);
    } catch (e) {
      if (!mounted) return;
      setState(() {
        _saving = false;
        _error = e is RefundException ? e.message : errorText(e);
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final d = widget.draft;
    final t = AppLocalizations.of(context);
    final muted = theme.textTheme.bodySmall?.copyWith(
      color: theme.colorScheme.onSurfaceVariant,
    );

    return Padding(
      padding: EdgeInsetsDirectional.only(
        bottom: MediaQuery.viewInsetsOf(context).bottom,
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Flexible(
            child: SingleChildScrollView(
              padding: const EdgeInsetsDirectional.fromSTEB(20, 0, 20, 8),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  // Scrolls with the lines, so a short screen (keyboard
                  // up, large text) still fits the Confirm button.
                  Padding(
                    padding: const EdgeInsetsDirectional.only(bottom: 8),
                    child: Text(
                      t.refundReview,
                      style: theme.textTheme.titleLarge?.copyWith(
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                  ),
                  for (final l in d.display)
                    Padding(
                      padding: const EdgeInsets.symmetric(vertical: 6),
                      child: Row(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Expanded(
                            flex: 3,
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  '${l.quantity} × ${l.name}',
                                  style: theme.textTheme.bodyMedium,
                                ),
                                Text(
                                  l.restock
                                      ? t.refundBackToStock
                                      : t.refundNotRestocked,
                                  style: muted,
                                ),
                              ],
                            ),
                          ),
                          const SizedBox(width: 8),
                          // Shrinks instead of overflowing with large text.
                          Flexible(
                            flex: 2,
                            child: FittedBox(
                              fit: BoxFit.scaleDown,
                              alignment: AlignmentDirectional.topEnd,
                              child: Text(
                                '\$${l.subtotalUsd.toStringAsFixed(2)}',
                                style: theme.textTheme.bodyMedium,
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                  const Divider(height: 24),
                  _SummaryRow(
                    label: t.refundTotal,
                    value: '\$${d.totalUsd.toStringAsFixed(2)}',
                    bold: true,
                  ),
                  const SizedBox(height: 8),
                  _SummaryRow(
                    label: t.refundMoneyBack,
                    value: refundMoneyLabel(t, d.method, d.totalUsd, d.cash),
                  ),
                  if (d.reason != null) ...[
                    const SizedBox(height: 8),
                    _SummaryRow(
                      label: t.refundReason,
                      value: refundReasonLabel(t, d.reason!),
                    ),
                  ],
                  if (d.overridden) ...[
                    const SizedBox(height: 8),
                    Text(
                      t.refundPeriodOverridden,
                      style: theme.textTheme.bodyMedium?.copyWith(
                        color: theme.colorScheme.error,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ],
                  if (_error != null) ...[
                    const SizedBox(height: 12),
                    Text(
                      _error!,
                      style: theme.textTheme.bodyMedium?.copyWith(
                        color: theme.colorScheme.error,
                      ),
                    ),
                  ],
                ],
              ),
            ),
          ),
          SafeArea(
            top: false,
            child: Padding(
              padding: const EdgeInsetsDirectional.fromSTEB(20, 8, 20, 16),
              child: FilledButton(
                style: FilledButton.styleFrom(
                  minimumSize: const Size.fromHeight(52),
                ),
                onPressed: _saving ? null : _confirm,
                child: _saving
                    ? const SizedBox(
                        width: 20,
                        height: 20,
                        child: CircularProgressIndicator.adaptive(
                          strokeWidth: 2,
                        ),
                      )
                    : Text(t.refundConfirm),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

/// "Label ........ value": the value wraps under the label when narrow.
class _SummaryRow extends StatelessWidget {
  final String label;
  final String value;
  final bool bold;

  const _SummaryRow({
    required this.label,
    required this.value,
    this.bold = false,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final style = bold
        ? theme.textTheme.titleMedium?.copyWith(fontWeight: FontWeight.w700)
        : theme.textTheme.bodyMedium;
    return Wrap(
      alignment: WrapAlignment.spaceBetween,
      spacing: 12,
      children: [
        Text(label, style: style),
        Text(value, style: style),
      ],
    );
  }
}
