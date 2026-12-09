part of '../receipt_screen.dart';

/// Receipt for one refund of [sale]. With [justRecorded] it is shown right
/// after the refund is confirmed, like "Sale Complete" after checkout.
class RefundReceiptScreen extends ConsumerStatefulWidget {
  final Sale sale;
  final String refundId;
  final bool justRecorded;

  const RefundReceiptScreen({
    super.key,
    required this.sale,
    required this.refundId,
    this.justRecorded = false,
  });

  @override
  ConsumerState<RefundReceiptScreen> createState() =>
      _RefundReceiptScreenState();
}

class _RefundReceiptScreenState extends ConsumerState<RefundReceiptScreen> {
  bool _isOpening = false;

  Future<void> _share(SaleRefund refund, String phone) async {
    final digits = digitsOnly(phone);
    if (digits.isEmpty) return;
    setState(() => _isOpening = true);
    try {
      final message = buildRefundMessage(
        refund: refund,
        soldAt: widget.sale.createdAt,
        businessName: ref.read(currentBusinessProvider)?.name ?? 'Our Store',
      );
      final launched = await launchWhatsApp(
        buildWhatsAppUri(digits, text: message),
      );
      if (!launched && mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text(whatsAppLaunchFailedMessage)),
        );
      }
    } catch (_) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text(whatsAppLaunchFailedMessage)),
        );
      }
    } finally {
      if (mounted) setState(() => _isOpening = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final async = ref.watch(saleRefundStateProvider(widget.sale.id));
    return Scaffold(
      appBar: AppBar(
        title: Text(widget.justRecorded ? 'Refund Recorded' : 'Refund Receipt'),
        automaticallyImplyLeading: !widget.justRecorded,
        leading: widget.justRecorded
            ? IconButton(
                icon: const Icon(Icons.close),
                tooltip: 'Close',
                onPressed: () => Navigator.of(context).pop(),
              )
            : null,
      ),
      body: async.when(
        loading: () =>
            const Center(child: CircularProgressIndicator.adaptive()),
        error: (e, _) => _centered(errorText(e)),
        data: (state) {
          final refund = state?.refunds
              .where((r) => r.id == widget.refundId)
              .firstOrNull;
          if (refund == null) {
            return _centered('This refund is not on this phone.');
          }
          return _content(refund);
        },
      ),
    );
  }

  Widget _centered(String text) => Center(
    child: Padding(
      padding: const EdgeInsets.all(24),
      child: Text(text, textAlign: TextAlign.center),
    ),
  );

  Widget _content(SaleRefund refund) {
    final theme = Theme.of(context);
    final business = ref.watch(currentBusinessProvider);
    final phone = ref
        .watch(saleCustomerPhoneProvider(widget.sale.customerId))
        .valueOrNull;
    final at = refund.createdAt.toLocal();
    final soldAt = widget.sale.createdAt.toLocal();
    final muted = theme.textTheme.bodySmall?.copyWith(
      color: theme.colorScheme.onSurface.withValues(alpha: 0.5),
    );
    final cash = CashSplit(usd: refund.cashUsd, lbp: refund.cashLbp);

    return SingleChildScrollView(
      padding: const EdgeInsets.all(20),
      child: Column(
        children: [
          if (widget.justRecorded) ...[
            Icon(
              Icons.assignment_return_rounded,
              size: 56,
              color: theme.colorScheme.primary,
            ),
            const SizedBox(height: 12),
            Text(
              'Refund recorded',
              textAlign: TextAlign.center,
              style: theme.textTheme.headlineSmall?.copyWith(
                fontWeight: FontWeight.w700,
                color: theme.colorScheme.primary,
              ),
            ),
            const SizedBox(height: 24),
          ],
          Container(
            width: double.infinity,
            padding: const EdgeInsets.all(20),
            decoration: BoxDecoration(
              color: theme.colorScheme.surface,
              borderRadius: BorderRadius.circular(16),
              border: Border.all(
                color: theme.colorScheme.outlineVariant.withValues(alpha: 0.3),
              ),
            ),
            child: Column(
              children: [
                Text(
                  business?.name ?? 'Business',
                  textAlign: TextAlign.center,
                  style: theme.textTheme.titleLarge?.copyWith(
                    fontWeight: FontWeight.w700,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  'REFUND RECEIPT',
                  style: theme.textTheme.labelMedium?.copyWith(
                    color: theme.colorScheme.onSurface.withValues(alpha: 0.4),
                    letterSpacing: 2,
                  ),
                ),
                const SizedBox(height: 8),
                Text(
                  '${formatDateDayMonYear(at)} at ${formatTime12h(at)}',
                  textAlign: TextAlign.center,
                  style: muted,
                ),
                Text(
                  'For sale of ${formatDateDayMonYear(soldAt)}',
                  textAlign: TextAlign.center,
                  style: muted,
                ),
                const SizedBox(height: 16),
                _DashedDivider(color: theme.colorScheme.outlineVariant),
                const SizedBox(height: 12),
                Row(
                  children: [
                    Expanded(
                      child: Text(
                        'Item',
                        style: theme.textTheme.labelSmall?.copyWith(
                          fontWeight: FontWeight.w600,
                          color: theme.colorScheme.onSurface.withValues(
                            alpha: 0.5,
                          ),
                        ),
                      ),
                    ),
                    _numberCell(
                      'Qty',
                      36,
                      theme,
                      header: true,
                      align: TextAlign.center,
                    ),
                    _numberCell('Price', 60, theme, header: true),
                    _numberCell('Total', 70, theme, header: true),
                  ],
                ),
                const SizedBox(height: 8),
                for (final item in refund.items ?? const <SaleRefundItem>[])
                  Padding(
                    padding: const EdgeInsets.symmetric(vertical: 4),
                    child: Row(
                      children: [
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                item.productNameSnapshot,
                                style: theme.textTheme.bodySmall,
                                maxLines: 2,
                                overflow: TextOverflow.ellipsis,
                              ),
                              if (!item.restocked)
                                Text('Not restocked', style: muted),
                            ],
                          ),
                        ),
                        _numberCell(
                          '${item.quantity}',
                          36,
                          theme,
                          align: TextAlign.center,
                        ),
                        _numberCell(
                          '\$${item.unitPriceUsd.toStringAsFixed(2)}',
                          60,
                          theme,
                        ),
                        _numberCell(
                          '\$${item.subtotalUsd.toStringAsFixed(2)}',
                          70,
                          theme,
                          bold: true,
                        ),
                      ],
                    ),
                  ),
                const SizedBox(height: 12),
                _DashedDivider(color: theme.colorScheme.outlineVariant),
                const SizedBox(height: 12),
                _TotalLine(
                  label: 'Refund (USD)',
                  labelStyle: theme.textTheme.titleMedium?.copyWith(
                    fontWeight: FontWeight.w700,
                  ),
                  value: '\$${refund.totalUsd.toStringAsFixed(2)}',
                  valueStyle: theme.textTheme.titleLarge?.copyWith(
                    fontWeight: FontWeight.w800,
                    color: theme.colorScheme.primary,
                  ),
                ),
                const SizedBox(height: 4),
                _TotalLine(
                  label: 'Refund (LBP)',
                  labelStyle: theme.textTheme.titleSmall?.copyWith(
                    color: theme.colorScheme.onSurface.withValues(alpha: 0.6),
                  ),
                  value:
                      'LBP ${formatLbpFull(refund.totalUsd * refund.exchangeRateUsed)}',
                  valueStyle: theme.textTheme.titleMedium?.copyWith(
                    fontWeight: FontWeight.w600,
                    color: theme.colorScheme.onSurface.withValues(alpha: 0.7),
                  ),
                ),
                const SizedBox(height: 16),
                _DashedDivider(color: theme.colorScheme.outlineVariant),
                const SizedBox(height: 12),
                Align(
                  alignment: AlignmentDirectional.centerStart,
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        refundMoneyLabel(
                          refund.refundMethod,
                          refund.totalUsd,
                          cash,
                        ),
                        style: theme.textTheme.bodyMedium?.copyWith(
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                      if (refund.reason != null) ...[
                        const SizedBox(height: 4),
                        Text(
                          'Reason: ${refund.reason}',
                          style: theme.textTheme.bodyMedium,
                        ),
                      ],
                      if (refund.returnPeriodOverridden) ...[
                        const SizedBox(height: 4),
                        Text(
                          'Return period overridden',
                          style: theme.textTheme.bodyMedium?.copyWith(
                            color: theme.colorScheme.error,
                          ),
                        ),
                      ],
                      const SizedBox(height: 4),
                      Text(
                        'Rate: ${refund.exchangeRateUsed.toStringAsFixed(0)} LBP/USD',
                        style: muted,
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 16),
          if (phone != null) ...[
            SizedBox(
              width: double.infinity,
              child: ElevatedButton.icon(
                onPressed: _isOpening ? null : () => _share(refund, phone),
                style: ElevatedButton.styleFrom(
                  minimumSize: const Size.fromHeight(52),
                  backgroundColor: const Color(0xFF25D366),
                  foregroundColor: Colors.white,
                  disabledBackgroundColor: const Color(
                    0xFF25D366,
                  ).withValues(alpha: 0.6),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(14),
                  ),
                ),
                icon: _isOpening
                    ? const SizedBox(
                        width: 18,
                        height: 18,
                        child: CircularProgressIndicator(
                          strokeWidth: 2,
                          color: Colors.white,
                        ),
                      )
                    : SvgPicture.asset(
                        'asset/whatsapp-color-svgrepo-com.svg',
                        width: 20,
                        height: 20,
                        colorFilter: const ColorFilter.mode(
                          Colors.white,
                          BlendMode.srcIn,
                        ),
                      ),
                label: Text(
                  _isOpening ? 'Opening WhatsApp…' : 'Share via WhatsApp',
                  style: const TextStyle(
                    fontSize: 15,
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ),
            ),
            const SizedBox(height: 8),
          ],
          if (widget.justRecorded)
            SizedBox(
              width: double.infinity,
              child: FilledButton(
                style: FilledButton.styleFrom(
                  minimumSize: const Size.fromHeight(52),
                ),
                onPressed: () => Navigator.of(context).pop(),
                child: const Text('Done'),
              ),
            ),
        ],
      ),
    );
  }
}
