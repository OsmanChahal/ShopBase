import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:crm_pos/database/app_database.dart';
import 'package:crm_pos/models/product.dart';
import 'package:crm_pos/providers/auth_provider.dart';
import 'package:crm_pos/providers/inventory_provider.dart';
import 'package:crm_pos/providers/product_provider.dart';
import 'package:crm_pos/screens/product_list_screen.dart';
import 'package:crm_pos/widgets/side_menu/side_menu_shell.dart';
import 'helpers/l10n.dart';

LocalInventory _inventory(String id, String name) => LocalInventory(
  id: id,
  businessId: 'b1',
  name: name,
  isArchived: false,
  createdAt: DateTime(2026),
);

/// Inventory with its data stubbed: no products, [locationCount] locations
/// (the first, "Main", is current), no admin rights, so nothing reaches the
/// local database or Supabase.
Future<void> _pumpInventory(
  WidgetTester tester, {
  int locationCount = 2,
  bool inMenu = false,
}) async {
  final inventories = [
    _inventory('inv0', 'Main'),
    for (var i = 1; i < locationCount; i++) _inventory('inv$i', 'Branch $i'),
  ];
  await tester.pumpWidget(
    ProviderScope(
      overrides: [
        filteredProductListProvider.overrideWithValue(
          const AsyncData(<Product>[]),
        ),
        productListProvider.overrideWith((ref) async => <Product>[]),
        accessibleInventoriesProvider.overrideWith((ref) async => inventories),
        currentInventoryIdProvider.overrideWith((ref) async => 'inv0'),
        currentInventoryProvider.overrideWith((ref) async => inventories[0]),
        isAdminProvider.overrideWithValue(false),
        hasPermissionProvider.overrideWith((ref, key) => false),
      ],
      child: MaterialApp(
        localizationsDelegates: l10nDelegates,
        supportedLocales: l10nLocales,
        home: inMenu
            ? const SideMenuShell(menu: SizedBox(), child: ProductListScreen())
            : const ProductListScreen(),
      ),
    ),
  );
  // Let the stubbed loads finish.
  await tester.pump();
  await tester.pump();
}

Finder _inAppBar(Finder finder) =>
    find.descendant(of: find.byType(AppBar), matching: finder);

void main() {
  testWidgets('uses the standard app bar titled "Inventory"', (tester) async {
    await _pumpInventory(tester);

    expect(find.byType(AppBar), findsOneWidget);
    expect(_inAppBar(find.text('Inventory')), findsOneWidget);
  });

  testWidgets('"N Active" badge is an app bar action', (tester) async {
    await _pumpInventory(tester);

    expect(_inAppBar(find.text('2 Active')), findsOneWidget);
  });

  testWidgets('has no barcode button', (tester) async {
    await _pumpInventory(tester);

    expect(find.byIcon(Icons.qr_code_scanner_rounded), findsNothing);
    expect(find.byTooltip('Barcode scan — coming soon'), findsNothing);
  });

  testWidgets('warehouse pill sits below the app bar', (tester) async {
    await _pumpInventory(tester);

    final pill = find.text('Warehouse: Main', findRichText: true);
    expect(pill, findsOneWidget);
    expect(_inAppBar(pill), findsNothing);
    expect(
      tester.getTopLeft(pill).dy,
      greaterThan(tester.getBottomLeft(find.byType(AppBar)).dy),
    );
  });

  testWidgets('narrow phone with 12 locations: title and badge fit', (
    tester,
  ) async {
    tester.view.physicalSize = const Size(360, 640);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);

    await _pumpInventory(tester, locationCount: 12);

    expect(tester.takeException(), isNull);
    expect(_inAppBar(find.text('Inventory')), findsOneWidget);
    expect(_inAppBar(find.text('12 Active')), findsOneWidget);
  });

  group('menu button', () {
    testWidgets('inside the side menu, ☰ opens the menu', (tester) async {
      await _pumpInventory(tester, inMenu: true);

      expect(_inAppBar(find.byTooltip('Open menu')), findsOneWidget);
      await tester.tap(find.byTooltip('Open menu'));
      // Spinners never settle: start the animation, then let it finish.
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 500));
      expect(find.byKey(const Key('side-menu-barrier')), findsOneWidget);
    });

    testWidgets('on its own, Inventory has no menu button', (tester) async {
      await _pumpInventory(tester);

      expect(find.byTooltip('Open menu'), findsNothing);
    });
  });
}
