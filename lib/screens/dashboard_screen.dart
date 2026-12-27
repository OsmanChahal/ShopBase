import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../l10n/app_localizations.dart';
import '../providers/auth_provider.dart';
import '../providers/dashboard_provider.dart';
import '../providers/product_provider.dart';
import '../theme/app_colors.dart';
import '../widgets/app_bottom_nav.dart';
import '../widgets/metric_card.dart';
import '../widgets/offline_scope_boundary.dart';
import '../widgets/pill_button.dart';
import '../widgets/stat_badge.dart';
import 'expense_list_screen.dart';
import 'pos_screen.dart';
import '../utils/formatters.dart';
import '../utils/money_text.dart';
import '../constants/permissions.dart';
import '../widgets/side_menu/side_menu_button.dart';
import '../widgets/ltr_text.dart';

class DashboardScreen extends ConsumerWidget {
  const DashboardScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l = AppLocalizations.of(context);
    final business = ref.watch(currentBusinessProvider);
    final rate = business?.currencyRate ?? 0;

    final canManageExpenses = ref.watch(hasPermissionProvider(Permissions.manageExpenses));
    final canUsePos = ref.watch(hasPermissionProvider(Permissions.usePos));

    return Scaffold(
      appBar: AppBar(
        leading: sideMenuButton(context),
        title: Text(l.homeTabDashboard),
        actions: [
          IconButton(
            icon: const Icon(Icons.refresh_rounded),
            tooltip: l.commonRefresh,
            onPressed: () {
              ref.invalidate(todaySnapshotProvider);
              ref.invalidate(monthRevenueProvider);
              ref.invalidate(recurringExpensesProvider);
              ref.invalidate(oneOffExpensesProvider);
              ref.invalidate(bestSellerProvider);
              ref.invalidate(productListProvider);
            },
          ),
        ],
      ),
      body: OfflineScopeBoundary(
        child: RefreshIndicator(
          onRefresh: () async {
            ref.invalidate(todaySnapshotProvider);
            ref.invalidate(monthRevenueProvider);
            ref.invalidate(recurringExpensesProvider);
            ref.invalidate(oneOffExpensesProvider);
            ref.invalidate(bestSellerProvider);
            ref.invalidate(productListProvider);
            await ref.read(todaySnapshotProvider.future);
          },
          child: ListView(
            padding: EdgeInsets.fromLTRB(
              16,
              16,
              16,
              80 + navBarBottomInset(context),
            ),
            children: [
              // 1. Today's Revenue Hero Card (Gradient Variant)
              _TodayCard(rate: rate),
              const SizedBox(height: 16),

              // 2. Financial Insights (Flat Variant)
              if (canManageExpenses) ...[
                _FinancialCard(rate: rate),
                const SizedBox(height: 16),
              ],

              // 3. Quick Actions Row (PillButtons)
              if (canUsePos || canManageExpenses) ...[
                // Side by side when both labels fit, stacked when they don't.
                PillButtonRow(
                  buttons: [
                    if (canUsePos)
                      PillButton(
                        label: l.dashboardAddSale,
                        icon: Icons.add_shopping_cart_rounded,
                        onPressed: () {
                          Navigator.of(context).push(
                            MaterialPageRoute(builder: (_) => const PosScreen()),
                          );
                        },
                      ),
                    if (canManageExpenses)
                      PillButton(
                        label: l.dashboardManageExpenses,
                        icon: Icons.receipt_long_rounded,
                        onPressed: () {
                          Navigator.of(context).push(
                            MaterialPageRoute(
                                builder: (_) => const ExpenseListScreen()),
                          );
                        },
                      ),
                  ],
                ),
                const SizedBox(height: 16),
              ],

              // 4. Date Range Filter & Insights
              _DateRangeCard(rate: rate),
              const SizedBox(height: 16),

              // 5. Inventory Overview
              const _InventoryCard(),
              const SizedBox(height: 16),

              // 6. Best Seller Card
              const _BestSellerCard(),
            ],
          ),
        ),
      ),
    );
  }
}

/// Today's Revenue Hero MetricCard (Gradient Variant).
class _TodayCard extends ConsumerWidget {
  final double rate;
  const _TodayCard({required this.rate});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final theme = Theme.of(context);
    final todayAsync = ref.watch(todaySnapshotProvider);
    final l = AppLocalizations.of(context);

    return MetricCard(
      title: l.dashboardToday,
      icon: Icons.today_rounded,
      isGradient: true,
      child: todayAsync.when(
        loading: () => const Center(
          child: Padding(
            padding: EdgeInsets.all(16),
            child: CircularProgressIndicator(color: Colors.white),
          ),
        ),
        error: (error, _) => Text(
          l.dashboardTodayFailed,
          style: theme.textTheme.bodyMedium?.copyWith(color: Colors.white),
        ),
        data: (snapshot) => Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              '\$${snapshot.netUsd.toStringAsFixed(2)}',
              style: theme.textTheme.headlineLarge?.copyWith(
                color: Colors.white,
                fontWeight: FontWeight.w800,
                fontSize: 32,
              ),
            ),
            if (rate > 0)
              Padding(
                padding: const EdgeInsets.only(top: 2),
                child: Text(
                  lbpText(l, snapshot.netUsd * rate),
                  style: theme.textTheme.titleSmall?.copyWith(
                    color: Colors.white.withValues(alpha: 0.8),
                  ),
                ),
              ),
            const SizedBox(height: 12),
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 5),
              decoration: BoxDecoration(
                color: Colors.white.withValues(alpha: 0.2),
                borderRadius: BorderRadius.circular(999),
              ),
              child: Text(
                [
                  l.dashboardSalesToday(snapshot.count),
                  if (snapshot.refundCount > 0)
                    l.dashboardRefundsToday(
                      snapshot.refundCount,
                      ltrInline(
                        context,
                        '−\$${snapshot.refundedUsd.toStringAsFixed(2)}',
                      ),
                    ),
                ].join(' · '),
                style: const TextStyle(
                  color: Colors.white,
                  fontWeight: FontWeight.w600,
                  fontSize: 12,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

/// Financial Insights MetricCard (Flat Variant with Chevron to Manage Expenses).
class _FinancialCard extends ConsumerWidget {
  final double rate;
  const _FinancialCard({required this.rate});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final theme = Theme.of(context);
    final monthRevAsync = ref.watch(monthRevenueProvider);
    final recurringAsync = ref.watch(recurringExpensesProvider);
    final oneOffAsync = ref.watch(oneOffExpensesProvider);
    final canManageExpenses = ref.watch(hasPermissionProvider(Permissions.manageExpenses));
    final l = AppLocalizations.of(context);

    final isLoading =
        monthRevAsync.isLoading ||
        recurringAsync.isLoading ||
        oneOffAsync.isLoading;

    final monthRev = monthRevAsync.valueOrNull ?? 0;
    final recurring = recurringAsync.valueOrNull ?? 0;
    final oneOff = oneOffAsync.valueOrNull ?? 0;
    final netProfit = monthRev - recurring - oneOff;

    return MetricCard(
      title: l.dashboardFinancial,
      icon: Icons.insights_rounded,
      onTap: canManageExpenses
          ? () {
              Navigator.of(context).push(
                MaterialPageRoute(builder: (_) => const ExpenseListScreen()),
              );
            }
          : null,
      child: isLoading
          ? const Center(
              child: Padding(
                padding: EdgeInsets.all(16),
                child: CircularProgressIndicator(),
              ),
            )
          : Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  crossAxisAlignment: CrossAxisAlignment.end,
                  children: [
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            l.dashboardNetProfit,
                            style: theme.textTheme.bodySmall?.copyWith(
                              color: AppColors.textSecondary,
                              fontWeight: FontWeight.w500,
                            ),
                          ),
                          const SizedBox(height: 2),
                          // Shrinks to fit rather than breaking mid-number.
                          FittedBox(
                            fit: BoxFit.scaleDown,
                            alignment: AlignmentDirectional.centerStart,
                            child: LtrText(
                              formatSignedUsd(netProfit),
                              maxLines: 1,
                              style: TextStyle(
                                fontSize: 24,
                                fontWeight: FontWeight.w800,
                                color: netProfit >= 0
                                    ? AppColors.emeraldGreen
                                    : AppColors.statusError,
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(width: 8),
                    StatBadge(
                      label: netProfit >= 0
                          ? l.dashboardProfit
                          : l.dashboardLoss,
                      backgroundColor: netProfit >= 0
                          ? AppColors.emeraldGreenBg
                          : AppColors.statusErrorBg,
                      textColor: netProfit >= 0
                          ? AppColors.emeraldGreen
                          : AppColors.statusError,
                    ),
                  ],
                ),
                const Divider(height: 20),
                _StatLine(
                  label: l.dashboardMonthRevenue,
                  value: '\$${monthRev.toStringAsFixed(2)}',
                  valueColor: AppColors.emeraldGreen,
                ),
                const SizedBox(height: 6),
                _StatLine(
                  label: l.dashboardRecurringExpenses,
                  value: '-\$${recurring.toStringAsFixed(2)}',
                  valueColor: AppColors.statusError,
                ),
                const SizedBox(height: 6),
                _StatLine(
                  label: l.dashboardOneOffExpenses,
                  value: '-\$${oneOff.toStringAsFixed(2)}',
                  valueColor: AppColors.statusError,
                ),
              ],
            ),
    );
  }
}

class _StatLine extends StatelessWidget {
  final String label;
  final String value;
  final Color valueColor;

  const _StatLine({
    required this.label,
    required this.value,
    required this.valueColor,
  });

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Expanded(
          child: Text(
            label,
            style: const TextStyle(fontSize: 13, color: AppColors.textSecondary),
          ),
        ),
        const SizedBox(width: 8),
        // Shrinks to fit rather than breaking mid-number.
        Flexible(
          child: FittedBox(
            fit: BoxFit.scaleDown,
            alignment: AlignmentDirectional.centerEnd,
            // Signed amounts ("-$12.50") keep their sign in front in Arabic.
            child: LtrText(
              value,
              maxLines: 1,
              style: TextStyle(
                fontSize: 13,
                fontWeight: FontWeight.w700,
                color: valueColor,
              ),
            ),
          ),
        ),
      ],
    );
  }
}

/// Inventory overview card.
class _InventoryCard extends ConsumerWidget {
  const _InventoryCard();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final snapshot = ref.watch(inventorySnapshotProvider);
    final productsAsync = ref.watch(productListProvider);
    final l = AppLocalizations.of(context);

    return MetricCard(
      title: l.dashboardInventory,
      icon: Icons.inventory_2_outlined,
      child: productsAsync.when(
        loading: () => const Center(
          child: Padding(
            padding: EdgeInsets.all(12),
            child: CircularProgressIndicator(),
          ),
        ),
        error: (error, _) => Text(
          l.dashboardInventoryFailed,
          style: const TextStyle(color: AppColors.statusError),
        ),
        data: (_) => Row(
          children: [
            Expanded(
              child: Container(
                padding: const EdgeInsets.all(12),
                decoration: BoxDecoration(
                  color: AppColors.screenBackground,
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      l.dashboardStockValue,
                      style: const TextStyle(fontSize: 11, color: AppColors.textSecondary),
                    ),
                    const SizedBox(height: 4),
                    FittedBox(
                      fit: BoxFit.scaleDown,
                      alignment: AlignmentDirectional.centerStart,
                      child: Text(
                        '\$${snapshot.totalValue.toStringAsFixed(2)}',
                        maxLines: 1,
                        style: const TextStyle(
                          fontSize: 16,
                          fontWeight: FontWeight.w700,
                          color: AppColors.textPrimary,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Container(
                padding: const EdgeInsets.all(12),
                decoration: BoxDecoration(
                  color: snapshot.lowStockCount > 0
                      ? AppColors.warningOrangeBg
                      : AppColors.emeraldGreenBg,
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      l.dashboardLowStock,
                      style: TextStyle(
                        fontSize: 11,
                        color: snapshot.lowStockCount > 0
                            ? AppColors.warningOrange
                            : AppColors.emeraldGreen,
                      ),
                    ),
                    const SizedBox(height: 4),
                    FittedBox(
                      fit: BoxFit.scaleDown,
                      alignment: AlignmentDirectional.centerStart,
                      child: Text(
                        '${snapshot.lowStockCount}',
                        maxLines: 1,
                        style: TextStyle(
                          fontSize: 16,
                          fontWeight: FontWeight.w700,
                          color: snapshot.lowStockCount > 0
                              ? AppColors.warningOrange
                              : AppColors.emeraldGreen,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

/// Best seller product (this month) card.
class _BestSellerCard extends ConsumerWidget {
  const _BestSellerCard();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final bestSellerAsync = ref.watch(bestSellerProvider);
    final l = AppLocalizations.of(context);

    return MetricCard(
      title: l.dashboardBestSeller,
      icon: Icons.star_rounded,
      child: bestSellerAsync.when(
        loading: () => const Center(
          child: Padding(
            padding: EdgeInsets.all(12),
            child: CircularProgressIndicator(),
          ),
        ),
        error: (error, _) => Text(l.dashboardBestSellerFailed),
        data: (snapshot) {
          if (snapshot == null) {
            return Row(
              children: [
                const Icon(Icons.shopping_bag_outlined, size: 24, color: AppColors.textSecondary),
                const SizedBox(width: 12),
                Expanded(
                  child: Text(
                    l.dashboardBestSellerEmpty,
                    style: const TextStyle(color: AppColors.textSecondary, fontSize: 13),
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
                      snapshot.productName,
                      style: const TextStyle(
                        fontWeight: FontWeight.w700,
                        fontSize: 15,
                        color: AppColors.textPrimary,
                      ),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                    ),
                    const SizedBox(height: 2),
                    Text(
                      l.dashboardUnitsSold(snapshot.totalQuantity),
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
    );
  }
}

/// Date range filter card.
class _DateRangeCard extends ConsumerWidget {
  final double rate;
  const _DateRangeCard({required this.rate});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final theme = Theme.of(context);
    final selectedRange = ref.watch(selectedDateRangeProvider);
    final snapshotAsync = ref.watch(rangeSnapshotProvider);
    final l = AppLocalizations.of(context);

    return MetricCard(
      title: l.dashboardDateRange,
      icon: Icons.date_range_rounded,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Expanded(
                child: OutlinedButton.icon(
                  onPressed: () async {
                    final picked = await showDateRangePicker(
                      context: context,
                      initialDateRange: selectedRange ??
                          DateTimeRange(
                            start: DateTime.now().subtract(const Duration(days: 7)),
                            end: DateTime.now(),
                          ),
                      firstDate: DateTime(2024),
                      lastDate: DateTime.now(),
                    );
                    if (picked != null) {
                      ref.read(selectedDateRangeProvider.notifier).state = picked;
                    }
                  },
                  icon: const Icon(Icons.calendar_month_rounded, size: 16),
                  label: Text(
                    selectedRange == null
                        ? l.dashboardSelectRange
                        : '${_formatDate(selectedRange.start)} - ${_formatDate(selectedRange.end)}',
                    style: const TextStyle(fontSize: 12),
                  ),
                ),
              ),
              if (selectedRange != null) ...[
                const SizedBox(width: 8),
                IconButton(
                  icon: const Icon(Icons.clear_rounded, size: 18),
                  tooltip: l.dashboardClearRange,
                  onPressed: () {
                    ref.read(selectedDateRangeProvider.notifier).state = null;
                  },
                ),
              ],
            ],
          ),
          if (selectedRange != null) ...[
            const SizedBox(height: 14),
            snapshotAsync.when(
              loading: () => const Center(
                child: Padding(
                  padding: EdgeInsets.all(12),
                  child: CircularProgressIndicator(),
                ),
              ),
              error: (err, _) => Text(
                l.dashboardRangeFailed,
                style: TextStyle(color: theme.colorScheme.error),
              ),
              data: (snapshot) {
                if (snapshot == null) return const SizedBox.shrink();

                return Column(
                  children: [
                    _StatLine(
                      label: l.dashboardSalesCount,
                      value: '${snapshot.salesCount}',
                      valueColor: AppColors.textPrimary,
                    ),
                    if (snapshot.refundCount > 0) ...[
                      const SizedBox(height: 4),
                      _StatLine(
                        label: l.dashboardRefunds,
                        value:
                            '−\$${snapshot.refundedUsd.toStringAsFixed(2)} (${snapshot.refundCount})',
                        valueColor: AppColors.statusError,
                      ),
                    ],
                    const SizedBox(height: 4),
                    // After refunds.
                    _StatLine(
                      label: l.dashboardRevenue,
                      value: '\$${snapshot.netRevenueUsd.toStringAsFixed(2)}',
                      valueColor: AppColors.emeraldGreen,
                    ),
                    const SizedBox(height: 4),
                    _StatLine(
                      label: l.dashboardExpenses,
                      value: '-\$${snapshot.expensesUsd.toStringAsFixed(2)}',
                      valueColor: AppColors.statusError,
                    ),
                    const Divider(height: 12),
                    _StatLine(
                      label: l.dashboardNetCapital,
                      value:
                          formatSignedUsd(snapshot.capitalUsd),
                      valueColor: snapshot.capitalUsd >= 0
                          ? AppColors.emeraldGreen
                          : AppColors.statusError,
                    ),
                  ],
                );
              },
            ),
          ],
        ],
      ),
    );
  }

  String _formatDate(DateTime dt) {
    return '${dt.day}/${dt.month}/${dt.year}';
  }
}
