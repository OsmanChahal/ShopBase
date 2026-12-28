part of '../customer_detail_screen.dart';

// ── Body ─────────────────────────────────────────────────────────────────────

class _CustomerDetailBody extends ConsumerWidget {
  final Customer customer;
  final String customerId;
  final double currencyRate;
  final HistoryPeriod historyPeriod;
  final DateTimeRange? customRange;
  final CustomerSalesFilterKey filterKey;
  final void Function(HistoryPeriod) onPeriodChanged;
  final VoidCallback onCustomerEdited;
  final VoidCallback onCustomerDeleted;

  const _CustomerDetailBody({
    required this.customer,
    required this.customerId,
    required this.currencyRate,
    required this.historyPeriod,
    required this.customRange,
    required this.filterKey,
    required this.onPeriodChanged,
    required this.onCustomerEdited,
    required this.onCustomerDeleted,
  });

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final theme = Theme.of(context);
    final l = AppLocalizations.of(context);
    final monthlyCountAsync =
        ref.watch(customerMonthlySalesProvider(customerId));
    final totalCountAsync = ref.watch(customerTotalSalesProvider(customerId));
    final favoriteProductAsync =
        ref.watch(customerFavoriteProductProvider(customerId));
    final salesAsync = ref.watch(customerSalesFilteredProvider(filterKey));
    final initial =
        customer.name.isNotEmpty ? customer.name[0].toUpperCase() : '?';

    final hasPhone =
        customer.phone != null && customer.phone!.isNotEmpty;

    return SingleChildScrollView(
      padding: const EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // 1. Profile Header Card
          Container(
            width: double.infinity,
            padding: const EdgeInsets.all(20),
            decoration: BoxDecoration(
              color: AppColors.cardSurface,
              borderRadius: BorderRadius.circular(24),
              border: Border.all(color: AppColors.borderLight),
              boxShadow: [
                BoxShadow(
                  color: Colors.black.withValues(alpha: 0.03),
                  blurRadius: 12,
                  offset: const Offset(0, 4),
                ),
              ],
            ),
            child: Column(
              children: [
                CircleAvatar(
                  radius: 36,
                  backgroundColor:
                      AppColors.primaryPurple.withValues(alpha: 0.1),
                  child: Text(
                    initial,
                    style: const TextStyle(
                      fontSize: 28,
                      fontWeight: FontWeight.w700,
                      color: AppColors.primaryPurple,
                    ),
                  ),
                ),
                const SizedBox(height: 12),
                Text(
                  customer.name,
                  style: theme.textTheme.titleLarge?.copyWith(
                    fontWeight: FontWeight.w700,
                    color: AppColors.textPrimary,
                  ),
                  textAlign: TextAlign.center,
                ),
                if (hasPhone) ...[
                  const SizedBox(height: 4),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      const Icon(Icons.phone_outlined,
                          size: 15, color: AppColors.textSecondary),
                      const SizedBox(width: 4),
                      Flexible(
                        child: LtrText(
                          customer.phone!,
                          style: const TextStyle(
                            fontSize: 14,
                            color: AppColors.textSecondary,
                            fontWeight: FontWeight.w500,
                          ),
                        ),
                      ),
                    ],
                  ),
                ],
                const SizedBox(height: 16),

                // Action buttons row
                Row(
                  children: [
                    Expanded(
                      child: OutlinedButton.icon(
                        onPressed: () async {
                          final result = await Navigator.of(context)
                              .push<CustomerFormResult>(
                            MaterialPageRoute(
                              builder: (_) =>
                                  CustomerFormScreen(customer: customer),
                            ),
                          );
                          if (result == CustomerFormResult.saved) {
                            onCustomerEdited();
                          } else if (result == CustomerFormResult.deleted) {
                            onCustomerDeleted();
                          }
                        },
                        icon: const Icon(Icons.edit_outlined, size: 18),
                        label: Text(l.customerDetailEditProfile),
                      ),
                    ),
                    if (hasPhone) ...[
                      const SizedBox(width: 10),
                      Expanded(
                        child: _WhatsAppButton(phone: customer.phone!),
                      ),
                    ],
                  ],
                ),
              ],
            ),
          ),

          const SizedBox(height: 12),

          // ── Customer Tags ────────────────────────────────────────
          _CustomerTagsSection(customerId: customerId),

          const SizedBox(height: 16),

          // 2. Orders Stats Row: side by side when both cards have room,
          // stacked on small phones and with large text.
          ResponsiveRow(
            minChildWidth: 150,
            children: [
              MetricCard(
                title: l.periodThisMonth,
                icon: Icons.calendar_today_rounded,
                child: monthlyCountAsync.when(
                  data: (count) => Text(
                    l.crmOrders(count),
                    style: const TextStyle(
                      fontSize: 18,
                      fontWeight: FontWeight.w800,
                      color: AppColors.primaryPurple,
                    ),
                  ),
                  loading: () => const SizedBox(
                    height: 20,
                    width: 20,
                    child: CircularProgressIndicator(strokeWidth: 2),
                  ),
                  error: (_, _) => const Text('0'),
                ),
              ),
              MetricCard(
                title: l.customerDetailAllTimeOrders,
                icon: Icons.shopping_bag_outlined,
                child: totalCountAsync.when(
                  data: (count) => Text(
                    l.customerDetailTotal(count),
                    style: const TextStyle(
                      fontSize: 18,
                      fontWeight: FontWeight.w800,
                      color: AppColors.emeraldGreen,
                    ),
                  ),
                  loading: () => const SizedBox(
                    height: 20,
                    width: 20,
                    child: CircularProgressIndicator(strokeWidth: 2),
                  ),
                  error: (_, _) => const Text('0'),
                ),
              ),
            ],
          ),

          const SizedBox(height: 16),

          // 3. Favorite Product Card
          MetricCard(
            title: l.customerDetailFavorite,
            icon: Icons.star_rounded,
            child: favoriteProductAsync.when(
              loading: () => const Center(
                child: Padding(
                  padding: EdgeInsets.all(12),
                  child: CircularProgressIndicator(),
                ),
              ),
              error: (_, _) =>
                  Text(l.customerDetailFavoriteFailed),
              data: (favorite) {
                if (favorite == null) {
                  return Row(
                    children: [
                      const Icon(Icons.star_outline_rounded,
                          color: AppColors.inactiveGray),
                      const SizedBox(width: 10),
                      Expanded(
                        child: Text(
                          l.customerDetailNoOrdersYet,
                          style: const TextStyle(color: AppColors.textSecondary),
                        ),
                      ),
                    ],
                  );
                }

                return Row(
                  children: [
                    Container(
                      padding: const EdgeInsets.all(10),
                      decoration: BoxDecoration(
                        color: AppColors.warningOrangeBg,
                        borderRadius: BorderRadius.circular(12),
                      ),
                      child: const Icon(
                        Icons.workspace_premium_rounded,
                        color: AppColors.warningOrange,
                        size: 24,
                      ),
                    ),
                    const SizedBox(width: 14),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            favorite.productName,
                            style: const TextStyle(
                              fontWeight: FontWeight.w700,
                              fontSize: 15,
                              color: AppColors.textPrimary,
                            ),
                          ),
                          const SizedBox(height: 2),
                          Text(
                            l.customerDetailUnitsBought(favorite.totalQuantity),
                            style: const TextStyle(
                              fontSize: 12,
                              color: AppColors.textSecondary,
                              fontWeight: FontWeight.w500,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                );
              },
            ),
          ),

          const SizedBox(height: 20),

          // 4. Order History header + period filter
          Padding(
            padding: const EdgeInsetsDirectional.only(start: 4, bottom: 8),
            child: Text(
              l.customerDetailHistory,
              style: const TextStyle(
                fontSize: 12,
                fontWeight: FontWeight.w700,
                color: AppColors.textSecondary,
                letterSpacing: 0.8,
              ),
            ),
          ),

          // Period filter chips
          _HistoryPeriodFilter(
            selected: historyPeriod,
            customRange: customRange,
            onChanged: onPeriodChanged,
          ),
          const SizedBox(height: 12),

          // History list
          salesAsync.when(
            loading: () => const Center(
              child: Padding(
                padding: EdgeInsets.all(32),
                child: CircularProgressIndicator(),
              ),
            ),
            error: (err, _) => Center(
              child: Text(l.customerDetailHistoryFailed('$err')),
            ),
            data: (sales) {
              if (sales.isEmpty) {
                final isFiltered = historyPeriod != HistoryPeriod.allTime;
                return Container(
                  padding: const EdgeInsets.all(24),
                  decoration: BoxDecoration(
                    color: AppColors.cardSurface,
                    borderRadius: BorderRadius.circular(16),
                    border: Border.all(color: AppColors.borderLight),
                  ),
                  child: Center(
                    child: Column(
                      children: [
                        const Icon(Icons.receipt_long_outlined,
                            size: 40, color: AppColors.inactiveGray),
                        const SizedBox(height: 8),
                        Text(
                          isFiltered
                              ? l.crmNoOrders
                              : l.customerDetailNoPastOrders,
                          style: const TextStyle(
                              color: AppColors.textSecondary),
                        ),
                      ],
                    ),
                  ),
                );
              }

              return ListView.builder(
                shrinkWrap: true,
                physics: const NeverScrollableScrollPhysics(),
                itemCount: sales.length,
                itemBuilder: (context, index) {
                  final sale = sales[index];
                  final local = sale.createdAt.toLocal();

                  return Container(
                    margin: const EdgeInsets.only(bottom: 8),
                    decoration: BoxDecoration(
                      color: AppColors.cardSurface,
                      borderRadius: BorderRadius.circular(16),
                      border: Border.all(color: AppColors.borderLight),
                    ),
                    // Own (transparent) Material so the tap ripple shows
                    // above the card's white background.
                    child: Material(
                      type: MaterialType.transparency,
                      child: ListTile(
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(16),
                        ),
                        contentPadding: const EdgeInsets.symmetric(
                            horizontal: 16, vertical: 4),
                        leading: Container(
                          width: 42,
                          height: 42,
                          decoration: BoxDecoration(
                            color: AppColors.primaryPurple
                                .withValues(alpha: 0.08),
                            borderRadius: BorderRadius.circular(10),
                          ),
                          padding: const EdgeInsets.all(4),
                          // Shrinks with large text instead of overflowing
                          // the fixed 42 px box.
                          child: FittedBox(
                            fit: BoxFit.scaleDown,
                            child: Column(
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                Text(
                                  '${local.day}',
                                  style: const TextStyle(
                                    fontWeight: FontWeight.w700,
                                    fontSize: 13,
                                    color: AppColors.primaryPurple,
                                    height: 1,
                                  ),
                                ),
                                Text(
                                  monthAbbr(
                                    AppLocalizations.of(context),
                                    local.month,
                                  ),
                                  style: const TextStyle(
                                    color: AppColors.primaryPurple,
                                    fontSize: 9,
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ),
                        title: Text(
                          '\$${sale.totalUsd.toStringAsFixed(2)}',
                          style: const TextStyle(
                            fontWeight: FontWeight.w700,
                            fontSize: 15,
                            color: AppColors.textPrimary,
                          ),
                        ),
                        subtitle: Text(
                          '${formatTime12h(AppLocalizations.of(context), local)} · '
                          '${paymentTypeLabel(AppLocalizations.of(context), sale.paymentType)}',
                          style: const TextStyle(
                              fontSize: 12,
                              color: AppColors.textSecondary),
                        ),
                        trailing: Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            if (currencyRate > 0)
                              // Capped and shrunk to fit, so the amount and
                              // time keep their room.
                              ConstrainedBox(
                                constraints: const BoxConstraints(maxWidth: 110),
                                child: FittedBox(
                                  fit: BoxFit.scaleDown,
                                  alignment: AlignmentDirectional.centerEnd,
                                  child: Text(
                                    lbpText(l, sale.totalLbp),
                                    maxLines: 1,
                                    style: const TextStyle(
                                      fontSize: 12,
                                      color: AppColors.textSecondary,
                                    ),
                                  ),
                                ),
                              ),
                            const SizedBox(width: 4),
                            const Icon(Icons.chevron_right_rounded,
                                size: 20, color: AppColors.textSecondary),
                          ],
                        ),
                        onTap: () async {
                          showDialog(
                            context: context,
                            barrierDismissible: false,
                            builder: (_) => const Center(
                              child: CircularProgressIndicator(),
                            ),
                          );
                          try {
                            final items = await ref
                                .read(saleServiceProvider)
                                .getSaleItems(sale.id);
                            final saleWithItems =
                                sale.copyWith(items: items);
                            if (context.mounted) {
                              Navigator.of(context).pop();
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
                              Navigator.of(context).pop();
                              ScaffoldMessenger.of(context).showSnackBar(
                                SnackBar(
                                  content: Text(
                                    errorText(e),
                                  ),
                                ),
                              );
                            }
                          }
                        },
                      ),
                    ),
                  );
                },
              );
            },
          ),
        ],
      ),
    );
  }
}
