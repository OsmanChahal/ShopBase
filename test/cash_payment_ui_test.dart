import 'package:crm_pos/models/business.dart';
import 'package:crm_pos/models/cart_item.dart';
import 'package:crm_pos/models/sale.dart';
import 'package:crm_pos/providers/auth_provider.dart';
import 'package:crm_pos/providers/cart_provider.dart';
import 'package:crm_pos/providers/customer_provider.dart';
import 'package:crm_pos/providers/sale_provider.dart';
import 'package:crm_pos/screens/cart_panel.dart';
import 'package:crm_pos/sync/sync_provider.dart';
import 'package:crm_pos/utils/cash_payment.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';

import 'helpers/layout_harness.dart';
import 'helpers/l10n.dart';

Business _business({int rounding = 1}) => Business(
  id: 'b1',
  ownerId: 'o1',
  name: 'Acme',
  currencyRate: 89500,
  createdAt: DateTime(2026),
  lbpChangeRounding: rounding,
);

/// One shirt at $13.50.
class _OneShirtCart extends CartNotifier {
  _OneShirtCart() {
    state = const [
      CartItem(
        productId: 'p1',
        productName: 'Shirt',
        unitPriceUsd: 13.5,
        costPriceUsd: 5,
        quantity: 1,
        availableStock: 10,
      ),
    ];
  }
}

/// Records the checkout call, then fails so the cart stays on screen.
class _RecordingSaleActions extends SaleActions {
  _RecordingSaleActions(super.ref);

  final calls = <({String paymentType, CheckoutPayment? payment})>[];

  @override
  Future<Sale> checkout({
    required List<CartItem> cartItems,
    required double exchangeRate,
    required String paymentType,
    required String businessId,
    String? customerId,
    CheckoutPayment? payment,
  }) async {
    calls.add((paymentType: paymentType, payment: payment));
    throw Exception('test stop');
  }
}

late _RecordingSaleActions _saleActions;

Future<void> _pumpCart(WidgetTester tester, {int rounding = 1}) async {
  setLayout(tester, size: const Size(412, 915));
  await tester.pumpWidget(
    ProviderScope(
      overrides: [
        currentBusinessProvider.overrideWithValue(
          _business(rounding: rounding),
        ),
        cartProvider.overrideWith((ref) => _OneShirtCart()),
        isOnlineProvider.overrideWith((ref) => true),
        customerListProvider.overrideWith((ref) async => []),
        saleActionsProvider.overrideWith((ref) {
          return _saleActions = _RecordingSaleActions(ref);
        }),
      ],
      child: const MaterialApp(
        localizationsDelegates: l10nDelegates,
        supportedLocales: l10nLocales,
        home: CartPanel(),
      ),
    ),
  );
  await tester.pump();
}

Future<void> _settle(WidgetTester tester) async {
  for (var i = 0; i < 6; i++) {
    await tester.pump(const Duration(milliseconds: 100));
  }
}

Future<void> _tap(WidgetTester tester, Finder f) async {
  await tester.ensureVisible(f);
  await tester.pump();
  await tester.tap(f);
  await _settle(tester);
}

Future<void> _openSheet(WidgetTester tester) =>
    _tap(tester, find.byKey(const Key('payment-summary')));

Future<void> _type(WidgetTester tester, String key, String text) async {
  await tester.enterText(find.byKey(Key(key)), text);
  await tester.pump();
}

Future<void> _closeSheet(WidgetTester tester) =>
    _tap(tester, find.widgetWithText(FilledButton, 'Done'));

/// A segment of the "Give change in" selector.
Finder _changeSegment(String label) => find.descendant(
  of: find.byType(SegmentedButton<ChangeMode>),
  matching: find.text(label),
);

ButtonStyleButton _checkoutButton(WidgetTester tester) => tester.widget(
  find.ancestor(
    of: find.text('Checkout'),
    matching: find.byWidgetPredicate((w) => w is ButtonStyleButton),
  ),
);

ProviderContainer _container(WidgetTester tester) =>
    ProviderScope.containerOf(tester.element(find.byType(CartPanel)));

void main() {
  testWidgets('Cash, Card and Split; Exact follows the display currency', (
    tester,
  ) async {
    await _pumpCart(tester);

    expect(find.text('Cash'), findsOneWidget);
    expect(find.text('Card'), findsOneWidget);
    expect(find.text('Split'), findsOneWidget);
    expect(find.text('Cash received'), findsOneWidget);
    expect(find.text('Exact amount (USD)'), findsOneWidget);

    await _tap(tester, find.text('LBP'));
    expect(find.text('Exact amount (LBP)'), findsOneWidget);
  });

  testWidgets('Card hides the payment summary', (tester) async {
    await _pumpCart(tester);

    await _tap(tester, find.text('Card'));

    expect(find.byKey(const Key('payment-summary')), findsNothing);
    expect(_checkoutButton(tester).onPressed, isNotNull);
  });

  testWidgets('\$20 for \$13.50 shows the change in LBP', (tester) async {
    await _pumpCart(tester);
    await _openSheet(tester);

    expect(find.text('Cash due: \$13.50 · LBP 1,208,250'), findsOneWidget);
    await _type(tester, 'payment-usd', '20');

    expect(find.text('Change: LBP 581,750'), findsOneWidget); // sheet
    expect(find.text('Change LBP 581,750'), findsOneWidget); // cart row
    expect(find.text('Received \$20.00'), findsOneWidget);
  });

  testWidgets('rounding 5,000 rounds the change down and says what is kept', (
    tester,
  ) async {
    await _pumpCart(tester, rounding: 5000);
    await _openSheet(tester);
    await _type(tester, 'payment-usd', '20');

    expect(find.text('Change: LBP 580,000'), findsOneWidget);
    expect(find.text('LBP 1,750 kept from rounding'), findsOneWidget);
  });

  testWidgets('change in USD or Mixed', (tester) async {
    await _pumpCart(tester, rounding: 1000);
    await _openSheet(tester);
    await _type(tester, 'payment-usd', '20');

    await _tap(tester, _changeSegment('USD'));
    expect(find.text('Change: \$6.50'), findsOneWidget);

    await _tap(tester, _changeSegment('Mixed'));
    expect(find.text('Change: \$6 + LBP 44,000'), findsOneWidget);
  });

  testWidgets('paying in LBP: thousands separators as you type', (
    tester,
  ) async {
    await _pumpCart(tester);
    await _openSheet(tester);
    await _type(tester, 'payment-lbp', '1300000');

    expect(find.text('1,300,000'), findsOneWidget);
    expect(find.text('Change: LBP 91,750'), findsOneWidget);
  });

  testWidgets('short payment shows Still due and disables Checkout', (
    tester,
  ) async {
    await _pumpCart(tester);
    await _openSheet(tester);
    await _type(tester, 'payment-usd', '10');

    expect(find.text('Still due \$3.50 · LBP 313,250'), findsNWidgets(2));
    await _closeSheet(tester);
    expect(_checkoutButton(tester).onPressed, isNull);
  });

  testWidgets('Clear goes back to Exact', (tester) async {
    await _pumpCart(tester);
    await _openSheet(tester);
    await _type(tester, 'payment-usd', '10');

    await _tap(tester, find.widgetWithText(TextButton, 'Clear').last);

    expect(find.text('Exact amount (USD)'), findsNWidgets(2));
    expect(_container(tester).read(cashTenderProvider), isNull);
  });

  testWidgets('Split opens the sheet and needs a card amount', (tester) async {
    await _pumpCart(tester);

    await _tap(tester, find.text('Split'));

    expect(find.text('Split payment'), findsNWidgets(2)); // sheet + row
    expect(find.text('Enter the card amount'), findsOneWidget); // row
    expect(_checkoutButton(tester).onPressed, isNull);

    await _type(tester, 'payment-card-amount', '10');
    expect(find.text('Cash due: \$3.50 · LBP 313,250'), findsOneWidget);

    await _closeSheet(tester);
    expect(find.text('Card \$10.00 · Cash \$3.50'), findsOneWidget);
    expect(_checkoutButton(tester).onPressed, isNotNull);
  });

  testWidgets('Checkout sends the payment choices', (tester) async {
    await _pumpCart(tester, rounding: 5000);
    await _tap(tester, find.text('Split'));
    await _type(tester, 'payment-card-amount', '10');
    await _type(tester, 'payment-usd', '5');
    await _tap(tester, _changeSegment('USD'));
    await _closeSheet(tester);

    await _tap(tester, find.text('Checkout'));

    expect(_saleActions.calls, hasLength(1));
    final call = _saleActions.calls.single;
    expect(call.paymentType, 'split');
    expect(call.payment!.cardUsd, 10);
    expect(call.payment!.tender!.usd, 5);
    expect(call.payment!.tender!.lbp, 0);
    expect(call.payment!.changeMode, ChangeMode.usd);
    expect(call.payment!.lbpStep, 5000);
    expect(call.payment!.exactInLbp, isFalse);
    expect(find.text('test stop'), findsOneWidget); // error snackbar
  });

  testWidgets('clearing the cart resets the amounts', (tester) async {
    await _pumpCart(tester);
    await _tap(tester, find.text('Split'));
    await _type(tester, 'payment-card-amount', '10');
    await _type(tester, 'payment-usd', '5');
    await _closeSheet(tester);

    final container = _container(tester);
    expect(container.read(cashTenderProvider), isNotNull);
    await _tap(tester, find.widgetWithText(TextButton, 'Clear'));

    expect(container.read(cashTenderProvider), isNull);
    expect(container.read(cardAmountProvider), isNull);
  });
}
