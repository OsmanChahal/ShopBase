import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:crm_pos/models/business.dart';
import 'package:crm_pos/models/customer.dart';
import 'package:crm_pos/models/product.dart';
import 'package:crm_pos/providers/auth_provider.dart';
import 'package:crm_pos/providers/customer_detail_provider.dart';
import 'package:crm_pos/providers/dashboard_provider.dart';
import 'package:crm_pos/providers/product_provider.dart';
import 'package:crm_pos/screens/customer_detail_screen.dart';
import 'package:crm_pos/screens/dashboard_screen.dart';
import 'package:crm_pos/screens/product_form_screen.dart';
import 'package:crm_pos/screens/welcome_screen.dart';
import 'package:crm_pos/widgets/side_menu/side_menu_shell.dart';
import 'helpers/l10n.dart';

/// A load that never finishes, so screens stay in their loading state and
/// never reach Supabase or the local database.
Future<T> _neverLoads<T>() => Completer<T>().future;

Finder _inAppBar(String text) =>
    find.descendant(of: find.byType(AppBar), matching: find.text(text));

Future<void> _pump(
  WidgetTester tester,
  Widget screen, {
  List<Override> overrides = const [],
}) async {
  await tester.pumpWidget(
    ProviderScope(
      overrides: overrides,
      child: MaterialApp(
        localizationsDelegates: l10nDelegates,
        supportedLocales: l10nLocales,
        home: screen,
      ),
    ),
  );
  // Loading spinners never settle, so pump a frame instead of settling.
  await tester.pump();
}

void main() {
  testWidgets('Dashboard is titled "Dashboard", not the business name', (
    tester,
  ) async {
    final business = Business(
      id: 'b1',
      ownerId: 'o1',
      name: 'Acme Trading Company LLC',
      currencyRate: 89500,
      createdAt: DateTime(2026),
    );

    await _pump(
      tester,
      const DashboardScreen(),
      overrides: [
        currentBusinessProvider.overrideWithValue(business),
        hasPermissionProvider.overrideWith((ref, key) => false),
        todaySnapshotProvider.overrideWith((ref) => _neverLoads()),
        productListProvider.overrideWith((ref) => _neverLoads()),
        bestSellerProvider.overrideWith((ref) => _neverLoads()),
        rangeSnapshotProvider.overrideWith((ref) => _neverLoads()),
      ],
    );

    expect(_inAppBar('Dashboard'), findsOneWidget);
    expect(_inAppBar('Acme Trading Company LLC'), findsNothing);
  });

  group('Dashboard menu button', () {
    final business = Business(
      id: 'b1',
      ownerId: 'o1',
      name: 'Acme',
      currencyRate: 89500,
      createdAt: DateTime(2026),
    );
    final overrides = [
      currentBusinessProvider.overrideWithValue(business),
      hasPermissionProvider.overrideWith((ref, key) => false),
      todaySnapshotProvider.overrideWith((ref) => _neverLoads()),
      productListProvider.overrideWith((ref) => _neverLoads()),
      bestSellerProvider.overrideWith((ref) => _neverLoads()),
      rangeSnapshotProvider.overrideWith((ref) => _neverLoads()),
    ];

    testWidgets('inside the side menu, ☰ opens the menu', (tester) async {
      await _pump(
        tester,
        const SideMenuShell(menu: SizedBox(), child: DashboardScreen()),
        overrides: overrides,
      );

      expect(
        find.descendant(
          of: find.byType(AppBar),
          matching: find.byTooltip('Open menu'),
        ),
        findsOneWidget,
      );
      await tester.tap(find.byTooltip('Open menu'));
      // Spinners never settle: start the animation, then let it finish.
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 500));
      expect(find.byKey(const Key('side-menu-barrier')), findsOneWidget);
    });

    testWidgets('on its own, Dashboard has no menu button', (tester) async {
      await _pump(tester, const DashboardScreen(), overrides: overrides);

      expect(find.byTooltip('Open menu'), findsNothing);
    });
  });

  testWidgets('customer details are titled "Customer"', (tester) async {
    await _pump(
      tester,
      const CustomerDetailScreen(customerId: 'c1'),
      overrides: [
        currentBusinessProvider.overrideWithValue(null),
        customerDetailProvider.overrideWith(
          (ref, id) => _neverLoads<Customer>(),
        ),
      ],
    );

    expect(_inAppBar('Customer'), findsOneWidget);
    expect(_inAppBar('Customer Profile'), findsNothing);
  });

  group('product form', () {
    final overrides = [
      productCategoryProvider.overrideWith((ref) async => <String>[]),
    ];

    testWidgets('adding is titled "Add Product"', (tester) async {
      await _pump(tester, const ProductFormScreen(), overrides: overrides);

      expect(_inAppBar('Add Product'), findsOneWidget);
    });

    testWidgets('editing is titled "Product" and keeps its 3 actions', (
      tester,
    ) async {
      const product = Product(
        id: 'p1',
        inventoryId: 'i1',
        businessId: 'b1',
        name: 'Espresso beans',
        costPriceUsd: 4,
        sellPriceUsd: 7,
        quantity: 12,
      );

      await _pump(
        tester,
        const ProductFormScreen(product: product),
        overrides: overrides,
      );

      expect(_inAppBar('Product'), findsOneWidget);
      expect(_inAppBar('Edit Product'), findsNothing);
      expect(find.byTooltip('Adjust stock'), findsOneWidget);
      expect(find.byTooltip('Move to another location'), findsOneWidget);
      expect(find.byTooltip('Delete product'), findsOneWidget);
      expect(tester.takeException(), isNull);
    });
  });

  testWidgets('welcome "Join as Staff" button opens "Join as Staff"', (
    tester,
  ) async {
    await _pump(tester, const WelcomeScreen());

    expect(find.text('Register as Staff'), findsNothing);
    await tester.tap(find.widgetWithText(TextButton, 'Join as Staff'));
    await tester.pumpAndSettle();

    expect(_inAppBar('Join as Staff'), findsOneWidget);
  });
}
