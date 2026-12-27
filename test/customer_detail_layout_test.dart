import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:crm_pos/models/business.dart';
import 'package:crm_pos/models/customer.dart';
import 'package:crm_pos/models/sale.dart';
import 'package:crm_pos/models/tag.dart';
import 'package:crm_pos/providers/auth_provider.dart';
import 'package:crm_pos/providers/customer_detail_provider.dart';
import 'package:crm_pos/providers/tag_provider.dart';
import 'package:crm_pos/screens/customer_detail_screen.dart';
import 'package:crm_pos/services/customer_service.dart';
import 'package:crm_pos/widgets/metric_card.dart';

import 'helpers/layout_harness.dart';
import 'helpers/l10n.dart';

final _business = Business(
  id: 'b1',
  ownerId: 'o1',
  name: 'Acme',
  currencyRate: 89500,
  createdAt: DateTime(2026),
);

final _customer = Customer(
  id: 'c1',
  businessId: 'b1',
  name: 'Mohammad Abdulrahman Al-Khatib the Second',
  phone: '+961 70 123 456 789',
  createdAt: DateTime(2026),
);

final _sales = [
  for (var i = 0; i < 5; i++)
    Sale(
      id: 's$i',
      businessId: 'b1',
      customerId: 'c1',
      totalUsd: 12345.67 * (i + 1),
      totalLbp: 12345.67 * (i + 1) * 89500,
      exchangeRateUsed: 89500,
      paymentType: 'cash',
      createdAt: DateTime(2026, 12, 1 + i, 14, 30),
    ),
];

Future<void> _pumpDetail(
  WidgetTester tester, {
  List<Sale>? sales,
  FavoriteProduct? favorite = const FavoriteProduct(
    productName: 'Extra Large Premium Organic Product With A Long Name',
    totalQuantity: 12345,
  ),
  bool error = false,
}) async {
  await tester.pumpWidget(
    ProviderScope(
      overrides: [
        currentBusinessProvider.overrideWithValue(_business),
        customerDetailProvider.overrideWith(
          (ref, id) async => error
              ? throw Exception(
                  'Could not load this customer, please try again later',
                )
              : _customer,
        ),
        customerMonthlySalesProvider.overrideWith((ref, id) async => 1234),
        customerTotalSalesProvider.overrideWith((ref, id) async => 123456),
        customerFavoriteProductProvider.overrideWith(
          (ref, id) async => favorite,
        ),
        customerSalesFilteredProvider.overrideWith(
          (ref, key) async => sales ?? _sales,
        ),
        customerTagsProvider.overrideWith(
          (ref, id) async => [
            Tag(
              id: 't1',
              businessId: 'b1',
              label: 'Wholesale',
              createdAt: DateTime(2026),
            ),
          ],
        ),
      ],
      child: const MaterialApp(
        localizationsDelegates: l10nDelegates,
        supportedLocales: l10nLocales,
        home: CustomerDetailScreen(customerId: 'c1'),
      ),
    ),
  );
  await tester.pump();
  await tester.pump();
}

double _cardTop(WidgetTester tester, String title) => tester
    .getTopLeft(
      find.ancestor(of: find.text(title), matching: find.byType(MetricCard)),
    )
    .dy;

void main() {
  testWidgets('with orders never overflows (matrix)', (tester) async {
    await expectNoOverflow(tester, () => _pumpDetail(tester));
  });

  testWidgets('no orders yet never overflows (matrix)', (tester) async {
    await expectNoOverflow(
      tester,
      () => _pumpDetail(tester, sales: const [], favorite: null),
    );
  });

  testWidgets('error state never overflows (matrix)', (tester) async {
    await expectNoOverflow(tester, () => _pumpDetail(tester, error: true));
  });

  testWidgets('stat cards side by side on a wide screen', (tester) async {
    setLayout(tester, size: const Size(800, 1280));
    await _pumpDetail(tester);
    expect(_cardTop(tester, 'THIS MONTH'), _cardTop(tester, 'ALL-TIME ORDERS'));
  });

  testWidgets('stat cards stacked on a small phone', (tester) async {
    setLayout(tester, size: const Size(320, 568));
    await _pumpDetail(tester);
    expect(
      _cardTop(tester, 'ALL-TIME ORDERS'),
      greaterThan(_cardTop(tester, 'THIS MONTH')),
    );
  });
}
