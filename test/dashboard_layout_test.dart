import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:crm_pos/models/business.dart';
import 'package:crm_pos/models/product.dart';
import 'package:crm_pos/providers/auth_provider.dart';
import 'package:crm_pos/providers/dashboard_provider.dart';
import 'package:crm_pos/providers/product_provider.dart';
import 'package:crm_pos/screens/dashboard_screen.dart';
import 'package:crm_pos/services/dashboard_service.dart';
import 'package:crm_pos/sync/sync_provider.dart';

import 'helpers/layout_harness.dart';
import 'helpers/l10n.dart';

final _business = Business(
  id: 'b1',
  ownerId: 'o1',
  name: 'Acme',
  currencyRate: 89500,
  createdAt: DateTime(2026),
);

/// Dashboard with every data source stubbed. Defaults are large numbers and
/// a loss, the widest values the cards have to fit.
Future<void> _pumpDashboard(
  WidgetTester tester, {
  bool online = true,
  BestSellerSnapshot? bestSeller = const BestSellerSnapshot(
    productName: 'Extra Large Premium Organic Product With A Long Name',
    totalQuantity: 12345,
  ),
  TodaySnapshot today = const TodaySnapshot(totalUsd: 123456.78, count: 1234),
  RangeSnapshot? range,
}) async {
  await tester.pumpWidget(
    ProviderScope(
      overrides: [
        currentBusinessProvider.overrideWithValue(_business),
        hasPermissionProvider.overrideWith((ref, key) => true),
        isOnlineProvider.overrideWith((ref) => online),
        todaySnapshotProvider.overrideWith((ref) async => today),
        if (range != null) ...[
          selectedDateRangeProvider.overrideWith(
            (ref) => DateTimeRange(
              start: DateTime(2026, 12, 1),
              end: DateTime(2026, 12, 9),
            ),
          ),
          rangeSnapshotProvider.overrideWith((ref) async => range),
        ],
        monthRevenueProvider.overrideWith((ref) async => 12345.67),
        recurringExpensesProvider.overrideWith((ref) async => 98765.43),
        oneOffExpensesProvider.overrideWith((ref) async => 54321.09),
        bestSellerProvider.overrideWith((ref) async => bestSeller),
        productListProvider.overrideWith((ref) async => <Product>[]),
        inventorySnapshotProvider.overrideWithValue((
          totalValue: 1234567.89,
          lowStockCount: 12345,
        )),
      ],
      child: const MaterialApp(
        localizationsDelegates: l10nDelegates,
        supportedLocales: l10nLocales,
        home: DashboardScreen(),
      ),
    ),
  );
  await tester.pump();
  await tester.pump();
}

void main() {
  testWidgets('big numbers and a loss never overflow (matrix)', (tester) async {
    await expectNoOverflow(tester, () => _pumpDashboard(tester));
  });

  testWidgets('no best seller yet never overflows (matrix)', (tester) async {
    await expectNoOverflow(
      tester,
      () => _pumpDashboard(tester, bestSeller: null),
    );
  });

  testWidgets('offline never overflows (matrix)', (tester) async {
    await expectNoOverflow(tester, () => _pumpDashboard(tester, online: false));
  });

  testWidgets('refunds line and Refunds row never overflow (matrix)', (
    tester,
  ) async {
    const today = TodaySnapshot(
      totalUsd: 123456.78,
      count: 1234,
      refundedUsd: 98765.43,
      refundCount: 321,
    );
    const range = RangeSnapshot(
      revenueUsd: 123456.78,
      salesCount: 1234,
      expensesUsd: 54321.09,
      sales: [],
      refundedUsd: 98765.43,
      refundCount: 321,
    );
    await expectNoOverflow(
      tester,
      () => _pumpDashboard(tester, today: today, range: range),
    );

    // Net figures, with the refunds shown separately (tall screen so the
    // whole list is built).
    setLayout(tester, size: const Size(800, 3000));
    await _pumpDashboard(tester, today: today, range: range);
    expect(find.text('\$24691.35'), findsWidgets); // today and range revenue
    expect(
      find.text('1234 sales completed today · 321 refunds −\$98765.43'),
      findsOneWidget,
    );
    expect(find.text('−\$98765.43 (321)'), findsOneWidget);
    expect(find.text('-\$29629.74'), findsOneWidget); // net capital
  });

  testWidgets('in Arabic, negative amounts keep the minus in front', (
    tester,
  ) async {
    tester.platformDispatcher.localesTestValue = [const Locale('ar')];
    addTearDown(tester.platformDispatcher.clearLocalesTestValue);
    setLayout(tester, size: const Size(800, 3000));
    await _pumpDashboard(tester);

    // 12345.67 - 98765.43 - 54321.09
    expectDrawnLeftToRight(tester, find.text('-\$140740.85'));
  });

  testWidgets('no refunds: no refunds line or row', (tester) async {
    const range = RangeSnapshot(
      revenueUsd: 100,
      salesCount: 2,
      expensesUsd: 0,
      sales: [],
    );
    setLayout(tester, size: const Size(800, 3000));
    await _pumpDashboard(tester, range: range);
    expect(find.text('DATE RANGE INSIGHTS'), findsOneWidget);
    expect(find.text('1234 sales completed today'), findsOneWidget);
    expect(find.text('Refunds'), findsNothing);
  });

  testWidgets('shows the whole net-profit amount on a small phone', (
    tester,
  ) async {
    setLayout(tester, size: const Size(320, 568));
    await _pumpDashboard(tester);
    // 12345.67 - 98765.43 - 54321.09
    expect(find.text('-\$140740.85'), findsOneWidget);
  });
}
