import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:crm_pos/models/business.dart';
import 'package:crm_pos/models/sale.dart';
import 'package:crm_pos/providers/auth_provider.dart';
import 'package:crm_pos/providers/refund_provider.dart';
import 'package:crm_pos/providers/sale_provider.dart';
import 'package:crm_pos/screens/receipt_screen.dart';
import 'package:crm_pos/screens/sales_history_screen.dart';

final _business = Business(
  id: 'b1',
  ownerId: 'o1',
  name: 'Acme',
  currencyRate: 89500,
  createdAt: DateTime(2026),
);

Sale _sale(String id, String paymentType) => Sale(
  id: id,
  businessId: 'b1',
  totalUsd: 10,
  totalLbp: 895000,
  exchangeRateUsed: 89500,
  paymentType: paymentType,
  createdAt: DateTime(2026, 12, 8, 10, 42),
  items: const [],
);

Future<void> _pump(WidgetTester tester, Widget screen, {List<Sale>? sales}) {
  return tester.pumpWidget(
    ProviderScope(
      overrides: [
        currentBusinessProvider.overrideWithValue(_business),
        // The receipt checks the refund permission; not under test here.
        hasPermissionProvider.overrideWith((ref, key) => false),
        saleRefundStateProvider.overrideWith((ref, id) async => null),
        refundSummariesProvider.overrideWith((ref) async => {}),
        if (sales != null) salesListProvider.overrideWith((ref) async => sales),
      ],
      child: MaterialApp(home: screen),
    ),
  );
}

void main() {
  testWidgets('sales history labels each payment type correctly', (
    tester,
  ) async {
    await _pump(
      tester,
      const SalesHistoryScreen(),
      sales: [_sale('s1', 'cash'), _sale('s2', 'card'), _sale('s3', 'credit')],
    );
    await tester.pump();

    expect(find.text('Cash'), findsOneWidget);
    expect(find.text('Card'), findsOneWidget);
    expect(find.text('Credit'), findsOneWidget);
    expect(find.byIcon(Icons.payments_outlined), findsOneWidget);
    expect(find.byIcon(Icons.credit_card), findsOneWidget);
    expect(find.byIcon(Icons.person_outline), findsOneWidget);
  });

  for (final (type, label, icon) in [
    ('cash', 'Cash', Icons.payments_outlined),
    ('card', 'Card', Icons.credit_card),
    ('credit', 'Credit', Icons.person_outline),
  ]) {
    testWidgets('receipt shows $label for a $type sale', (tester) async {
      await _pump(tester, ReceiptScreen(sale: _sale('s1', type)));
      await tester.pump();

      expect(find.text(label), findsOneWidget);
      expect(find.byIcon(icon), findsOneWidget);
    });
  }
}
