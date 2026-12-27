import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../models/sale.dart';
import '../l10n/app_localizations.dart';
import '../providers/refund_provider.dart';
import '../providers/sale_provider.dart';
import 'receipt_screen.dart';
import '../utils/formatters.dart';
import '../utils/money_text.dart';
import '../utils/error_text.dart';
import '../widgets/payment_type_chip.dart';

class SalesHistoryScreen extends ConsumerWidget {
  const SalesHistoryScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final theme = Theme.of(context);
    final l = AppLocalizations.of(context);
    final salesAsync = ref.watch(salesListProvider);
    // Missing while loading or on error: rows then show the sale amount.
    final refunds = ref.watch(refundSummariesProvider).valueOrNull ?? const {};

    return Scaffold(
      appBar: AppBar(
        title: Text(l.salesHistoryTitle),
        actions: [
          IconButton(
            icon: const Icon(Icons.refresh),
            tooltip: l.commonRefresh,
            onPressed: () => ref.invalidate(salesListProvider),
          ),
        ],
      ),
      body: salesAsync.when(
        loading: () => const Center(child: CircularProgressIndicator()),
        error: (error, _) => _message(
            Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Icon(Icons.error_outline,
                    size: 56, color: theme.colorScheme.error),
                const SizedBox(height: 16),
                Text(
                  l.salesHistoryLoadFailed,
                  style: theme.textTheme.titleMedium?.copyWith(
                    fontWeight: FontWeight.w600,
                  ),
                ),
                const SizedBox(height: 8),
                Text(
                  errorText(error),
                  style: theme.textTheme.bodyMedium?.copyWith(
                    color:
                        theme.colorScheme.onSurface.withValues(alpha: 0.6),
                  ),
                  textAlign: TextAlign.center,
                ),
                const SizedBox(height: 24),
                ElevatedButton.icon(
                  onPressed: () => ref.invalidate(salesListProvider),
                  icon: const Icon(Icons.refresh),
                  label: Text(l.commonRetry),
                ),
              ],
            ),
        ),
        data: (sales) {
          if (sales.isEmpty) {
            return _message(
              Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Icon(
                    Icons.receipt_long_outlined,
                    size: 72,
                    color:
                        theme.colorScheme.primary.withValues(alpha: 0.3),
                  ),
                  const SizedBox(height: 16),
                  Text(
                    l.salesHistoryEmpty,
                    textAlign: TextAlign.center,
                    style: theme.textTheme.headlineSmall?.copyWith(
                      fontWeight: FontWeight.w600,
                      color: theme.colorScheme.onSurface
                          .withValues(alpha: 0.7),
                    ),
                  ),
                  const SizedBox(height: 8),
                  Text(
                    l.salesHistoryEmptyHint,
                    textAlign: TextAlign.center,
                    style: theme.textTheme.bodyMedium?.copyWith(
                      color: theme.colorScheme.onSurface
                          .withValues(alpha: 0.5),
                    ),
                  ),
                ],
              ),
            );
          }

          return RefreshIndicator(
            onRefresh: () async {
              ref.invalidate(salesListProvider);
              await ref.read(salesListProvider.future);
            },
            child: ListView.builder(
              padding: const EdgeInsets.only(top: 8, bottom: 80),
              itemCount: sales.length,
              itemBuilder: (context, index) {
                final sale = sales[index];
                return _SaleHistoryTile(
                  sale: sale,
                  refund: refunds[sale.id],
                  onTap: () => _viewSaleReceipt(context, ref, sale),
                );
              },
            ),
          );
        },
      ),
    );
  }

  /// A centred message (empty or error state) that scrolls when there isn't
  /// room (small phones, large text, long error messages).
  Widget _message(Widget child) {
    return LayoutBuilder(
      builder: (context, constraints) => SingleChildScrollView(
        padding: const EdgeInsets.all(32),
        child: ConstrainedBox(
          constraints: BoxConstraints(
            minHeight: (constraints.maxHeight - 64).clamp(0.0, double.infinity),
          ),
          child: child,
        ),
      ),
    );
  }

  Future<void> _viewSaleReceipt(
      BuildContext context, WidgetRef ref, Sale sale) async {
    // Show loading indicator
    showDialog(
      context: context,
      barrierDismissible: false,
      builder: (_) => const Center(child: CircularProgressIndicator()),
    );

    try {
      // Fetch sale items from local database
      final items =
          await ref.read(saleActionsProvider).getLocalSaleItems(sale.id);

      final saleWithItems = sale.copyWith(items: items);

      if (context.mounted) {
        Navigator.of(context).pop(); // Close loading
        Navigator.of(context).push(
          MaterialPageRoute(
            builder: (_) => ReceiptScreen(
              sale: saleWithItems,
              isFromCheckout: false,
            ),
          ),
        );
      }
    } catch (e) {
      if (context.mounted) {
        Navigator.of(context).pop(); // Close loading
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(errorText(e)),
            backgroundColor: Theme.of(context).colorScheme.error,
          ),
        );
      }
    }
  }
}

/// A tile showing a single sale in the history list.
class _SaleHistoryTile extends StatelessWidget {
  final Sale sale;

  /// Refunds of this sale, or null when it has none.
  final SaleRefundSummary? refund;
  final VoidCallback onTap;

  const _SaleHistoryTile({
    required this.sale,
    required this.refund,
    required this.onTap,
  });

  /// "was $15.50" and a Refunded / Part refunded badge.
  Widget _refundLine(
    ThemeData theme,
    AppLocalizations l,
    SaleRefundSummary refund,
  ) {
    final full = refund.full;
    final background = full
        ? theme.colorScheme.errorContainer
        : theme.colorScheme.tertiaryContainer;
    final foreground = full
        ? theme.colorScheme.onErrorContainer
        : theme.colorScheme.onTertiaryContainer;
    return Padding(
      padding: const EdgeInsets.only(top: 4),
      child: Wrap(
        spacing: 8,
        runSpacing: 4,
        crossAxisAlignment: WrapCrossAlignment.center,
        children: [
          Text(
            l.salesHistoryWas('\$${sale.totalUsd.toStringAsFixed(2)}'),
            style: theme.textTheme.bodySmall?.copyWith(
              decoration: TextDecoration.lineThrough,
              color: theme.colorScheme.onSurface.withValues(alpha: 0.5),
            ),
          ),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
            decoration: BoxDecoration(
              color: background,
              borderRadius: BorderRadius.circular(6),
            ),
            child: Text(
              full ? l.salesHistoryRefunded : l.salesHistoryPartRefunded,
              style: theme.textTheme.labelSmall?.copyWith(
                color: foreground,
                fontWeight: FontWeight.w600,
              ),
            ),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final localTime = sale.createdAt.toLocal();
    final refunded = refund?.refundedUsd ?? 0;
    final netUsd = sale.totalUsd - refunded;
    final netLbp = sale.totalLbp - refunded * sale.exchangeRateUsed;
    final l = AppLocalizations.of(context);

    return Card(
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(12),
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
          child: Row(
            children: [
              // Date/time column
              // At least 48x48; grows with large text up to 64 wide, then
              // the text shrinks (long month names such as "ديسمبر").
              Container(
                constraints: const BoxConstraints(
                    minWidth: 48, maxWidth: 64, minHeight: 48),
                padding: const EdgeInsets.all(4),
                decoration: BoxDecoration(
                  color: theme.colorScheme.primary.withValues(alpha: 0.08),
                  borderRadius: BorderRadius.circular(10),
                ),
                child: FittedBox(
                  fit: BoxFit.scaleDown,
                  child: Column(
                  mainAxisSize: MainAxisSize.min,
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Text(
                      '${localTime.day}',
                      style: theme.textTheme.titleSmall?.copyWith(
                        fontWeight: FontWeight.w700,
                        color: theme.colorScheme.primary,
                        height: 1,
                      ),
                    ),
                    Text(
                      monthAbbr(l, localTime.month),
                      style: theme.textTheme.labelSmall?.copyWith(
                        color: theme.colorScheme.primary,
                        fontSize: 10,
                      ),
                    ),
                  ],
                ),
                ),
              ),
              const SizedBox(width: 14),

              // Details
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    LayoutBuilder(
                      builder: (context, constraints) => Row(
                      children: [
                        // Natural width, capped and shrunk to fit so a big
                        // amount with large text can't push the row past
                        // the card.
                        ConstrainedBox(
                          constraints: BoxConstraints(
                              maxWidth: constraints.maxWidth * 0.6),
                          child: FittedBox(
                            fit: BoxFit.scaleDown,
                            child: Text(
                              '\$${netUsd.toStringAsFixed(2)}',
                              style: theme.textTheme.titleMedium?.copyWith(
                                fontWeight: FontWeight.w700,
                              ),
                            ),
                          ),
                        ),
                        const SizedBox(width: 8),
                        // Full LBP amounts can be long (e.g. 110,493,120);
                        // Flexible lets them wrap instead of overflowing.
                        Flexible(
                          child: Text(
                            lbpText(l, netLbp),
                            style: theme.textTheme.bodySmall?.copyWith(
                              color: theme.colorScheme.onSurface
                                  .withValues(alpha: 0.5),
                            ),
                          ),
                        ),
                      ],
                    ),
                    ),
                    if (refund != null) _refundLine(theme, l, refund!),
                    const SizedBox(height: 4),
                    Text(
                      formatTime12h(l, localTime),
                      style: theme.textTheme.bodySmall?.copyWith(
                        color: theme.colorScheme.onSurface
                            .withValues(alpha: 0.4),
                      ),
                    ),
                  ],
                ),
              ),

              // Payment type chip
              PaymentTypeChip(paymentType: sale.paymentType),

              const SizedBox(width: 8),
              Icon(
                Icons.chevron_right,
                color:
                    theme.colorScheme.onSurface.withValues(alpha: 0.3),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
