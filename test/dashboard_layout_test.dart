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
}) async {
  await tester.pumpWidget(
    ProviderScope(
      overrides: [
        currentBusinessProvider.overrideWithValue(_business),
        hasPermissionProvider.overrideWith((ref, key) => true),
        isOnlineProvider.overrideWith((ref) => online),
        todaySnapshotProvider.overrideWith(
          (ref) async => const TodaySnapshot(totalUsd: 123456.78, count: 1234),
        ),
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
      child: const MaterialApp(home: DashboardScreen()),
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

  testWidgets('shows the whole net-profit amount on a small phone', (
    tester,
  ) async {
    setLayout(tester, size: const Size(320, 568));
    await _pumpDashboard(tester);
    // 12345.67 - 98765.43 - 54321.09
    expect(find.text('-\$140740.85'), findsOneWidget);
  });
}
