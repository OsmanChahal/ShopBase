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

import 'helpers/l10n.dart';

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
      child: MaterialApp(
        localizationsDelegates: l10nDelegates,
        supportedLocales: l10nLocales,
        home: screen,
      ),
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
      sales: [
        _sale('s1', 'cash'),
        _sale('s2', 'card'),
        _sale('s3', 'credit'),
        _sale('s4', 'split'),
      ],
    );
    await tester.pump();

    expect(find.text('Cash'), findsOneWidget);
    expect(find.text('Card'), findsOneWidget);
    expect(find.text('Credit'), findsOneWidget);
    expect(find.text('Split'), findsOneWidget);
    expect(find.byIcon(Icons.payments_outlined), findsOneWidget);
    expect(find.byIcon(Icons.credit_card), findsOneWidget);
    expect(find.byIcon(Icons.person_outline), findsOneWidget);
    expect(find.byIcon(Icons.call_split), findsOneWidget);

    // Split has its own blue chip.
    final splitText = tester.widget<Text>(find.text('Split'));
    expect(splitText.style?.color, const Color(0xFF1D4ED8));
  });

  for (final (type, label, icon) in [
    ('cash', 'Cash', Icons.payments_outlined),
    ('card', 'Card', Icons.credit_card),
    ('credit', 'Credit', Icons.person_outline),
    ('split', 'Split', Icons.call_split),
  ]) {
    testWidgets('receipt shows $label for a $type sale', (tester) async {
      await _pump(tester, ReceiptScreen(sale: _sale('s1', type)));
      await tester.pump();

      expect(find.text(label), findsOneWidget);
      expect(find.byIcon(icon), findsOneWidget);
    });
  }

  testWidgets('receipt of a split sale shows the parts, received and change', (
    tester,
  ) async {
    final sale = Sale(
      id: 's1',
      businessId: 'b1',
      totalUsd: 13.5,
      totalLbp: 1208250,
      exchangeRateUsed: 89500,
      paymentType: 'split',
      createdAt: DateTime(2026, 12, 8, 10, 42),
      items: const [],
      cardUsd: 10,
      cashReceivedUsd: 5,
      cashReceivedLbp: 0,
      changeUsd: 1.5,
      changeLbp: 0,
    );
    await _pump(tester, ReceiptScreen(sale: sale));
    await tester.pump();

    for (final text in [
      'Card',
      '\$10.00',
      'Cash',
      '\$3.50',
      'Received',
      '\$5.00',
      'Change',
      '\$1.50',
    ]) {
      expect(find.text(text), findsOneWidget, reason: text);
    }
  });

  testWidgets('receipt of an exact cash sale adds no lines', (tester) async {
    final sale = Sale(
      id: 's1',
      businessId: 'b1',
      totalUsd: 10,
      totalLbp: 895000,
      exchangeRateUsed: 89500,
      paymentType: 'cash',
      createdAt: DateTime(2026, 12, 8, 10, 42),
      items: const [],
      cardUsd: 0,
      cashReceivedUsd: 10,
      cashReceivedLbp: 0,
      changeUsd: 0,
      changeLbp: 0,
    );
    await _pump(tester, ReceiptScreen(sale: sale));
    await tester.pump();

    expect(find.text('Received'), findsNothing);
    expect(find.text('Change'), findsNothing);
  });
}
