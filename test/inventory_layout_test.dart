import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:crm_pos/database/app_database.dart';
import 'package:crm_pos/models/product.dart';
import 'package:crm_pos/providers/auth_provider.dart';
import 'package:crm_pos/providers/inventory_provider.dart';
import 'package:crm_pos/providers/product_provider.dart';
import 'package:crm_pos/screens/product_list_screen.dart';

import 'helpers/layout_harness.dart';
import 'helpers/l10n.dart';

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
  _inventory('inv2', 'Airport Kiosk'),
];

/// 30 products: some out of stock, some low, long names and big numbers.
final _products = [
  for (var i = 0; i < 30; i++)
    Product(
      id: 'p$i',
      businessId: 'b1',
      name: i.isEven
          ? 'Extra Large Premium Organic Product Number $i'
          : 'Item $i',
      category: 'Beverages and Snacks',
      costPriceUsd: 1,
      sellPriceUsd: i * 1234.5,
      quantity: i % 3 == 0 ? 0 : (i % 3 == 1 ? 2 : 12345),
    ),
];

/// Inventory with its data stubbed, so nothing reaches the local database or
/// Supabase. [filtered] is what the list shows; [query] is the search text.
Future<void> _pumpInventory(
  WidgetTester tester, {
  required AsyncValue<List<Product>> filtered,
  String query = '',
  bool canEdit = true,
}) async {
  await tester.pumpWidget(
    ProviderScope(
      overrides: [
        filteredProductListProvider.overrideWithValue(filtered),
        productListProvider.overrideWith((ref) async => _products),
        productSearchQueryProvider.overrideWith((ref) => query),
        accessibleInventoriesProvider.overrideWith((ref) async => _inventories),
        currentInventoryIdProvider.overrideWith((ref) async => 'inv0'),
        currentInventoryProvider.overrideWith((ref) async => _inventories[0]),
        isAdminProvider.overrideWithValue(true),
        hasPermissionProvider.overrideWith((ref, key) => canEdit),
      ],
      child: const MaterialApp(
        localizationsDelegates: l10nDelegates,
        supportedLocales: l10nLocales,
        home: ProductListScreen(),
      ),
    ),
  );
  // Let the stubbed loads finish.
  await tester.pump();
  await tester.pump();
}

void main() {
  group('Inventory never overflows (sizes × keyboard × text 200%)', () {
    testWidgets('empty location', (tester) async {
      await expectNoOverflow(
        tester,
        () => _pumpInventory(tester, filtered: const AsyncData([])),
      );
    });

    testWidgets('search that matches nothing', (tester) async {
      await expectNoOverflow(
        tester,
        () => _pumpInventory(
          tester,
          filtered: const AsyncData([]),
          query: 'a very long search that matches nothing at all',
        ),
      );
    });

    testWidgets('error loading products', (tester) async {
      await expectNoOverflow(
        tester,
        () => _pumpInventory(
          tester,
          filtered: AsyncError(
            Exception('Could not reach the local database, please try again'),
            StackTrace.empty,
          ),
        ),
      );
    });

    testWidgets('loading', (tester) async {
      await expectNoOverflow(
        tester,
        () => _pumpInventory(tester, filtered: const AsyncLoading()),
      );
    });

    testWidgets('a list of products', (tester) async {
      await expectNoOverflow(
        tester,
        () => _pumpInventory(tester, filtered: AsyncData(_products)),
      );
    });

    testWidgets('a list of products, read-only staff', (tester) async {
      await expectNoOverflow(
        tester,
        () => _pumpInventory(
          tester,
          filtered: AsyncData(_products),
          canEdit: false,
        ),
      );
    });
  });

  testWidgets('search stays pinned while the header scrolls away', (
    tester,
  ) async {
    setLayout(tester, size: const Size(360, 640));
    await _pumpInventory(tester, filtered: AsyncData(_products));

    final search = find.byType(TextField);
    final pill = find.text('Branch 1');
    final searchTopBefore = tester.getTopLeft(search).dy;
    expect(pill, findsOneWidget);

    await tester.drag(find.byType(CustomScrollView), const Offset(0, -600));
    await tester.pumpAndSettle();

    // The search field is still on screen, right under the app bar...
    expect(search, findsOneWidget);
    expect(tester.getTopLeft(search).dy, lessThan(searchTopBefore));
    expect(tester.getTopLeft(search).dy, greaterThanOrEqualTo(0));
    // ...while the location pills have scrolled out of view.
    expect(pill.hitTestable(), findsNothing);
  });

  testWidgets('empty state stays centred when there is room', (tester) async {
    setLayout(tester, size: const Size(412, 915));
    await _pumpInventory(tester, filtered: const AsyncData([]));

    final message = find.text('No products in Main Warehouse Downtown');
    expect(message, findsOneWidget);
    final searchBottom = tester.getBottomLeft(find.byType(TextField)).dy;
    // Clearly below the search field, not stuck right under it.
    expect(tester.getTopLeft(message).dy, greaterThan(searchBottom + 100));
  });
}
