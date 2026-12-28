import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:crm_pos/database/app_database.dart';
import 'package:crm_pos/models/business.dart';
import 'package:crm_pos/models/cart_item.dart';
import 'package:crm_pos/models/product.dart';
import 'package:crm_pos/providers/auth_provider.dart';
import 'package:crm_pos/providers/cart_provider.dart';
import 'package:crm_pos/providers/inventory_provider.dart';
import 'package:crm_pos/providers/product_provider.dart';
import 'package:crm_pos/screens/pos_screen.dart';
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

LocalInventory _inventory(String id, String name) => LocalInventory(
  id: id,
  businessId: 'b1',
  name: name,
  isArchived: false,
  createdAt: DateTime(2026),
);

final _inventories = [
  _inventory('inv0', 'Main Warehouse Downtown'),
  _inventory('inv1', 'Branch 1'),
];

/// 30 products: some out of stock, some low, long names, big prices and
/// several categories.
final _products = [
  for (var i = 0; i < 30; i++)
    Product(
      id: 'p$i',
      businessId: 'b1',
      name: i.isEven
          ? 'Extra Large Premium Organic Product Number $i'
          : 'Item $i',
      category: ['Beverages and Snacks', 'Dairy', 'Household Cleaning'][i % 3],
      costPriceUsd: 1,
      sellPriceUsd: 1234.5 + i,
      quantity: i % 3 == 0 ? 0 : (i % 3 == 1 ? 2 : 12345),
    ),
];

/// Starts with two products in the cart, so cards show the +/- stepper and
/// the cart bar is visible.
class _SeededCart extends CartNotifier {
  _SeededCart() {
    state = [
      for (final p in [_products[1], _products[2]])
        CartItem(
          productId: p.id!,
          productName: p.name,
          unitPriceUsd: p.sellPriceUsd,
          costPriceUsd: p.costPriceUsd,
          quantity: p == _products[1] ? 7 : 12,
          availableStock: p.quantity,
        ),
    ];
  }
}

/// POS with its data stubbed, so nothing reaches the local database or
/// Supabase.
Future<void> _pumpPos(
  WidgetTester tester, {
  Future<List<Product>> Function()? products,
  String query = '',
  bool withCart = true,
  List<LocalInventory>? posInventories,
}) async {
  await tester.pumpWidget(
    ProviderScope(
      overrides: [
        currentBusinessProvider.overrideWithValue(_business),
        productListProvider.overrideWith(
          (ref) => (products ?? () async => _products)(),
        ),
        productSearchQueryProvider.overrideWith((ref) => query),
        posInventoriesProvider.overrideWith(
          (ref) async => posInventories ?? _inventories,
        ),
        currentInventoryIdProvider.overrideWith((ref) async => 'inv0'),
        currentInventoryProvider.overrideWith((ref) async => _inventories[0]),
        isSyncingProvider.overrideWith((ref) => false),
        isOnlineProvider.overrideWith((ref) => true),
        if (withCart) cartProvider.overrideWith((ref) => _SeededCart()),
      ],
      child: const MaterialApp(
        localizationsDelegates: l10nDelegates,
        supportedLocales: l10nLocales,
        home: PosScreen(),
      ),
    ),
  );
  // Let the stubbed loads finish. (A spinner may keep animating, so don't
  // wait for everything to settle.)
  await tester.pump();
  await tester.pump();
}

double _top(WidgetTester tester, Finder f) => tester.getTopLeft(f).dy;

void main() {
  group('POS never overflows (sizes × keyboard × text 200%)', () {
    testWidgets('products with items in the cart', (tester) async {
      await expectNoOverflow(tester, () => _pumpPos(tester));
    });

    testWidgets('products, empty cart', (tester) async {
      await expectNoOverflow(tester, () => _pumpPos(tester, withCart: false));
    });

    testWidgets('empty location', (tester) async {
      await expectNoOverflow(
        tester,
        () => _pumpPos(tester, products: () async => const []),
      );
    });

    testWidgets('search that matches nothing', (tester) async {
      await expectNoOverflow(
        tester,
        () => _pumpPos(
          tester,
          query: 'a very long search that matches nothing at all',
        ),
      );
    });

    testWidgets('error loading products', (tester) async {
      await expectNoOverflow(
        tester,
        () => _pumpPos(
          tester,
          products: () async => throw Exception(
            'Could not reach the local database, please try again',
          ),
        ),
      );
    });

    testWidgets('loading', (tester) async {
      await expectNoOverflow(
        tester,
        () => _pumpPos(
          tester,
          // Never completes, so the screen stays loading.
          products: () => Completer<List<Product>>().future,
        ),
      );
    });

    testWidgets("can't sell from this location banner", (tester) async {
      await expectNoOverflow(
        tester,
        () => _pumpPos(tester, posInventories: [_inventories[1]]),
      );
    });
  });

  testWidgets('search stays pinned while the header scrolls away', (
    tester,
  ) async {
    setLayout(tester, size: const Size(412, 915));
    await _pumpPos(tester);

    final search = find.byType(TextField);
    final location = find.text('Main Warehouse Downtown');
    final chip = find.text('All Items');
    final searchTopBefore = _top(tester, search);

    await tester.drag(find.byType(CustomScrollView), const Offset(0, -600));
    await tester.pumpAndSettle();

    expect(_top(tester, search), lessThan(searchTopBefore));
    expect(_top(tester, search), greaterThanOrEqualTo(0));
    expect(search.hitTestable(), findsOneWidget);
    expect(location.hitTestable(), findsNothing);
    expect(chip.hitTestable(), findsNothing);
  });

  testWidgets('cart bar shows without the keyboard, hides while typing', (
    tester,
  ) async {
    setLayout(tester, size: const Size(412, 915));
    await _pumpPos(tester);
    expect(find.text('Checkout'), findsOneWidget);

    setLayout(tester, size: const Size(412, 915), keyboard: 300);
    await _pumpPos(tester);
    expect(find.text('Checkout'), findsNothing);
  });

  group('product card price row', () {
    // Product 1 is in the cart (7 of it), so its card shows the stepper.
    Finder price() => find.text('\$1235.50');
    Finder count() => find.text('7');

    testWidgets('price and stepper side by side on a wide phone', (
      tester,
    ) async {
      // The test font is much wider than Inter, so "wide" needs more room
      // here than on a real phone.
      setLayout(tester, size: const Size(800, 1280));
      await _pumpPos(tester);
      expect(
        tester.getCenter(count()).dy,
        closeTo(tester.getCenter(price()).dy, 20),
      );
    });

    testWidgets('stepper goes under the price on a small phone', (
      tester,
    ) async {
      setLayout(tester, size: const Size(320, 568));
      await _pumpPos(tester);
      expect(_top(tester, count()), greaterThan(_top(tester, price())));
    });

    testWidgets('stepper goes under the price with large text', (tester) async {
      setLayout(tester, size: const Size(412, 915), textScale: 2);
      await _pumpPos(tester);
      expect(_top(tester, count()), greaterThan(_top(tester, price())));
    });
  });

  testWidgets('"Sell from" sheet with many locations never overflows', (
    tester,
  ) async {
    final many = [
      for (var i = 0; i < 20; i++)
        _inventory('inv$i', 'Branch number $i with a long location name'),
    ];
    for (final scale in [1.0, 2.0]) {
      setLayout(tester, size: const Size(320, 568), textScale: scale);
      await _pumpPos(tester, posInventories: many, withCart: false);
      await tester.tap(find.text('Main Warehouse Downtown'));
      await tester.pumpAndSettle();
      expect(find.text('Sell from'), findsOneWidget);
      expect(tester.takeException(), isNull, reason: 'text ${scale}x');
      // Start the next text size from a fresh screen, sheet closed.
      await tester.pumpWidget(const SizedBox());
    }
  });

  for (final locale in const [Locale('en'), Locale('ar')]) {
    testWidgets('the cart bar spans the width (${locale.languageCode})', (
      tester,
    ) async {
      tester.platformDispatcher.localesTestValue = [locale];
      addTearDown(tester.platformDispatcher.clearLocalesTestValue);
      setLayout(tester, size: const Size(412, 915));
      await _pumpPos(tester);

      final bar = tester.getRect(
        find
            .ancestor(
              of: find.text(l10nOf(tester).posCartBar(19)),
              matching: find.byType(InkWell),
            )
            .first,
      );
      expect(bar.left, closeTo(16, 0.5));
      expect(bar.right, closeTo(412 - 16, 0.5));
    });
  }
}
