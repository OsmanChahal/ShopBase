import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:crm_pos/models/business.dart';
import 'package:crm_pos/models/cart_item.dart';
import 'package:crm_pos/models/customer.dart';
import 'package:crm_pos/models/tag.dart';
import 'package:crm_pos/providers/auth_provider.dart';
import 'package:crm_pos/providers/cart_provider.dart';
import 'package:crm_pos/providers/customer_provider.dart';
import 'package:crm_pos/providers/tag_provider.dart';
import 'package:crm_pos/screens/cart_panel.dart';
import 'package:crm_pos/sync/sync_provider.dart';
import 'package:crm_pos/utils/cash_payment.dart';

import 'helpers/layout_harness.dart';
import 'helpers/l10n.dart';

final _business = Business(
  id: 'b1',
  ownerId: 'o1',
  name: 'Acme',
  currencyRate: 89500,
  createdAt: DateTime(2026),
);

/// Cart lines: long names, big prices, a discounted line and a line sold
/// below cost.
List<CartItem> _items(int count) => [
  for (var i = 0; i < count; i++)
    CartItem(
      productId: 'p$i',
      productName: 'Extra Large Premium Organic Product Number $i',
      unitPriceUsd: 12345.5 + i,
      costPriceUsd: i == 2 ? 20000 : 10,
      quantity: 99 + i,
      availableStock: 1000,
      overridePrice: i == 1 ? 11999.99 : (i == 2 ? 15000 : null),
    ),
];

class _SeededCart extends CartNotifier {
  _SeededCart(List<CartItem> items) {
    state = items;
  }
}

final _customers = [
  for (var i = 0; i < 30; i++)
    Customer(
      id: 'c$i',
      businessId: 'b1',
      name: 'Customer With A Very Long Full Name $i',
      phone: '+9617012345$i',
      createdAt: DateTime(2026),
    ),
];

final _tags = [
  for (final label in ['VIP customer', 'Wholesale buyer', 'Late payer'])
    Tag(id: label, businessId: 'b1', label: label, createdAt: DateTime(2026)),
];

/// The Cart screen with its data stubbed, so nothing reaches the local
/// database or Supabase.
Future<void> _pumpCart(
  WidgetTester tester, {
  int items = 3,
  bool withCustomer = false,
  Future<List<Customer>> Function()? customers,
  String paymentType = 'cash',
  CashTender? tender,
  double? cardUsd,
}) async {
  // Start from a clean tree so an open dialog or sheet from the previous
  // case doesn't linger.
  await tester.pumpWidget(const SizedBox());
  await tester.pumpWidget(
    ProviderScope(
      overrides: [
        currentBusinessProvider.overrideWithValue(_business),
        cartProvider.overrideWith((ref) => _SeededCart(_items(items))),
        isOnlineProvider.overrideWith((ref) => true),
        customerListProvider.overrideWith(
          (ref) => (customers ?? () async => _customers)(),
        ),
        customerTagsProvider.overrideWith((ref, id) async => _tags),
        paymentTypeProvider.overrideWith((ref) => paymentType),
        if (tender != null) cashTenderProvider.overrideWith((ref) => tender),
        if (cardUsd != null) cardAmountProvider.overrideWith((ref) => cardUsd),
        if (withCustomer) ...[
          selectedCustomerIdProvider.overrideWith((ref) => 'c1'),
          selectedCustomerNameProvider.overrideWith(
            (ref) => _customers[1].name,
          ),
        ],
      ],
      child: const MaterialApp(
        localizationsDelegates: l10nDelegates,
        supportedLocales: l10nLocales,
        home: CartPanel(),
      ),
    ),
  );
  await tester.pump();
  await tester.pump();
}

Future<void> _tapVisible(WidgetTester tester, Finder f) async {
  await tester.ensureVisible(f);
  await tester.pump();
  await tester.tap(f);
  // Let the dialog / sheet animate in. (A spinner may keep animating, so
  // don't wait for everything to settle.)
  for (var i = 0; i < 6; i++) {
    await tester.pump(const Duration(milliseconds: 100));
  }
}

Future<void> _openCustomerSheet(
  WidgetTester tester, {
  Future<List<Customer>> Function()? customers,
}) async {
  await _pumpCart(tester, customers: customers);
  await _tapVisible(
    tester,
    find.text(l10nOf(tester).customerPickerConnectButton),
  );
}

void main() {
  group('Cart never overflows (sizes × keyboard × text 200%)', () {
    testWidgets('empty cart', (tester) async {
      await expectNoOverflow(tester, () => _pumpCart(tester, items: 0));
    });

    testWidgets('items, no customer', (tester) async {
      await expectNoOverflow(tester, () => _pumpCart(tester));
    });

    testWidgets('items and a customer with tags', (tester) async {
      await expectNoOverflow(
        tester,
        () => _pumpCart(tester, withCustomer: true),
      );
    });

    testWidgets('20 items', (tester) async {
      await expectNoOverflow(tester, () => _pumpCart(tester, items: 20));
    });

    testWidgets('cash received with change in both currencies', (tester) async {
      await expectNoOverflow(
        tester,
        () => _pumpCart(
          tester,
          tender: const CashTender(usd: 9999999, lbp: 999999999),
        ),
      );
    });

    testWidgets('cash short (Still due)', (tester) async {
      await expectNoOverflow(
        tester,
        () => _pumpCart(tester, tender: const CashTender(usd: 1)),
      );
    });

    testWidgets('split without a card amount', (tester) async {
      await expectNoOverflow(
        tester,
        () => _pumpCart(tester, paymentType: 'split'),
      );
    });

    testWidgets('card (no payment summary)', (tester) async {
      await expectNoOverflow(
        tester,
        () => _pumpCart(tester, paymentType: 'card'),
      );
    });
  });

  group('Cart dialogs and sheet never overflow', () {
    testWidgets('price override dialog', (tester) async {
      await expectNoOverflow(tester, () async {
        await _pumpCart(tester);
        await _tapVisible(tester, find.byIcon(Icons.edit).first);
        expect(find.text(l10nOf(tester).cartApply), findsOneWidget);
      });
    });

    testWidgets('add customer dialog', (tester) async {
      await expectNoOverflow(tester, () async {
        await _openCustomerSheet(tester);
        await _tapVisible(
          tester,
          find.text(l10nOf(tester).customerPickerAddNew),
        );
        expect(
          find.text(l10nOf(tester).customerPickerAddTitle),
          findsOneWidget,
        );
      });
    });

    testWidgets('customer search sheet with results', (tester) async {
      await expectNoOverflow(tester, () async {
        await _openCustomerSheet(tester);
        expect(find.text(l10nOf(tester).customerPickerTitle), findsOneWidget);
      });
    });

    testWidgets('customer search sheet, no match', (tester) async {
      await expectNoOverflow(tester, () async {
        await _openCustomerSheet(tester);
        await tester.enterText(
          find.byType(TextField).last,
          'nobody is called like this',
        );
        await tester.pump();
        expect(
          find.text(l10nOf(tester).customerPickerNoneFound),
          findsOneWidget,
        );
      });
    });

    testWidgets('customer search sheet, no customers', (tester) async {
      await expectNoOverflow(
        tester,
        () => _openCustomerSheet(tester, customers: () async => const []),
      );
    });

    testWidgets('customer search sheet, loading', (tester) async {
      await expectNoOverflow(
        tester,
        () => _openCustomerSheet(
          tester,
          customers: () => Completer<List<Customer>>().future,
        ),
      );
    });

    testWidgets('cash payment sheet with change', (tester) async {
      await expectNoOverflow(tester, () async {
        await _pumpCart(
          tester,
          tender: const CashTender(usd: 9999999, lbp: 999999999),
        );
        await _tapVisible(tester, find.byKey(const Key('payment-summary')));
        expect(find.text(l10nOf(tester).checkoutCashTitle), findsOneWidget);
      });
    });

    testWidgets('cash payment sheet, still due', (tester) async {
      await expectNoOverflow(tester, () async {
        await _pumpCart(tester, tender: const CashTender(usd: 1));
        await _tapVisible(tester, find.byKey(const Key('payment-summary')));
        expect(find.byKey(const Key('payment-result')), findsOneWidget);
      });
    });

    testWidgets('split payment sheet with a card amount error', (tester) async {
      await expectNoOverflow(tester, () async {
        await _pumpCart(tester, paymentType: 'split', cardUsd: 99999999);
        await _tapVisible(tester, find.byKey(const Key('payment-summary')));
        expect(
          find.text(l10nOf(tester).checkoutCardAmountTooHigh),
          findsWidgets,
        );
      });
    });

    testWidgets('customer search sheet, error', (tester) async {
      await expectNoOverflow(
        tester,
        () => _openCustomerSheet(
          tester,
          customers: () => Future.error('Network is unreachable'),
        ),
      );
    });
  });

  testWidgets('Checkout stays on screen on a small phone at 2x text', (
    tester,
  ) async {
    setLayout(tester, size: const Size(320, 568), textScale: 2.0);
    await _pumpCart(tester, withCustomer: true);

    final button = find.widgetWithText(ElevatedButton, 'Checkout');
    expect(button, findsOneWidget);
    final rect = tester.getRect(button);
    expect(rect.top, greaterThanOrEqualTo(0));
    expect(rect.bottom, lessThanOrEqualTo(568));

    // The panel takes at most 60% of the body; the items keep the rest.
    final body = tester.getRect(find.byType(LayoutBuilder).first);
    final panelTop = tester.getTopLeft(find.text('USD').first).dy;
    expect(panelTop, greaterThan(body.top + body.height * 0.4 - 16));
  });

  testWidgets('On a big phone at normal text nothing scrolls in the panel '
      'and rows stay inline', (tester) async {
    setLayout(tester, size: const Size(412, 915));
    await _pumpCart(tester);

    final panelScroll = find.ancestor(
      of: find.text('Total (USD)'),
      matching: find.byType(Scrollable),
    );
    final position = tester.state<ScrollableState>(panelScroll.first).position;
    expect(position.maxScrollExtent, 0);

    // The stepper count sits on the same line as the product name.
    final name = tester.getRect(find.text(_items(1)[0].productName));
    final count = tester.getRect(find.text('99'));
    expect(count.center.dy, closeTo(name.center.dy, name.height * 2));
    expect(count.top, lessThan(name.bottom + 20));
  });

  testWidgets('Rows stack the stepper under the name on a 320 px phone', (
    tester,
  ) async {
    setLayout(tester, size: const Size(320, 568));
    await _pumpCart(tester, items: 1);

    final name = tester.getRect(find.text(_items(1)[0].productName));
    final count = tester.getRect(find.text('99'));
    expect(count.top, greaterThanOrEqualTo(name.bottom));
  });

  testWidgets('Customer sheet sits above the keyboard', (tester) async {
    setLayout(tester, size: const Size(412, 915), keyboard: 300);
    await _openCustomerSheet(tester);

    final field = tester.getRect(find.byType(TextField).last);
    expect(field.bottom, lessThanOrEqualTo(915 - 300));
    expect(find.text(_customers[0].name), findsOneWidget);
  });

  group('swipe to remove a row', () {
    Future<Offset> dragRow(WidgetTester tester, double dx) async {
      setLayout(tester, size: const Size(412, 915));
      await _pumpCart(tester, items: 1);
      final gesture = await tester.startGesture(
        tester.getCenter(find.text(_items(1)[0].productName)),
      );
      // In small steps, as a finger moves.
      for (var i = 0; i < 12; i++) {
        await gesture.moveBy(Offset(dx / 12, 0));
        await tester.pump();
      }
      final bin = find.byIcon(Icons.delete);
      final where = bin.evaluate().isEmpty
          ? Offset.zero
          : tester.getCenter(bin);
      // Back to the start before letting go, so the row isn't removed.
      for (var i = 0; i < 12; i++) {
        await gesture.moveBy(Offset(-dx / 12, 0));
        await tester.pump();
      }
      await gesture.up();
      await tester.pump(const Duration(seconds: 1));
      return where;
    }

    testWidgets('in English it swipes right to left, bin on the right', (
      tester,
    ) async {
      final bin = await dragRow(tester, -120);
      expect(bin.dx, greaterThan(412 / 2));
    });

    testWidgets('in Arabic it swipes left to right, bin on the left', (
      tester,
    ) async {
      tester.platformDispatcher.localesTestValue = [const Locale('ar')];
      addTearDown(tester.platformDispatcher.clearLocalesTestValue);
      final bin = await dragRow(tester, 120);
      expect(bin, isNot(Offset.zero));
      expect(bin.dx, lessThan(412 / 2));
    });
  });
}
