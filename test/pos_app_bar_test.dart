import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:crm_pos/database/app_database.dart';
import 'package:crm_pos/models/product.dart';
import 'package:crm_pos/providers/auth_provider.dart';
import 'package:crm_pos/providers/inventory_provider.dart';
import 'package:crm_pos/providers/product_provider.dart';
import 'package:crm_pos/screens/pos_screen.dart';
import 'package:crm_pos/sync/sync_provider.dart';
import 'package:crm_pos/widgets/side_menu/side_menu_shell.dart';
import 'helpers/l10n.dart';

/// POS with its data stubbed: no products, no locations, no business, so
/// nothing reaches the local database or Supabase.
List<Override> _overrides({bool syncing = false}) => [
  currentBusinessProvider.overrideWithValue(null),
  productListProvider.overrideWith((ref) async => <Product>[]),
  posInventoriesProvider.overrideWith((ref) async => <LocalInventory>[]),
  currentInventoryIdProvider.overrideWith((ref) async => null),
  currentInventoryProvider.overrideWith((ref) async => null),
  isSyncingProvider.overrideWith((ref) => syncing),
];

Future<void> _pumpPos(
  WidgetTester tester, {
  bool syncing = false,
  bool inMenu = false,
}) async {
  await tester.pumpWidget(
    ProviderScope(
      overrides: _overrides(syncing: syncing),
      child: MaterialApp(
        localizationsDelegates: l10nDelegates,
        supportedLocales: l10nLocales,
        home: inMenu
            ? const SideMenuShell(menu: SizedBox(), child: PosScreen())
            : const PosScreen(),
      ),
    ),
  );
  // Let the stubbed loads finish. (A spinner may keep animating, so don't
  // wait for everything to settle.)
  await tester.pump();
  await tester.pump();
}

Finder _inAppBar(Finder finder) =>
    find.descendant(of: find.byType(AppBar), matching: finder);

IconButton _buttonWithTooltip(WidgetTester tester, String tooltip) =>
    tester.widget<IconButton>(
      find.ancestor(
        of: find.byTooltip(tooltip),
        matching: find.byType(IconButton),
      ),
    );

void main() {
  testWidgets('uses the standard app bar titled "Point of Sale"', (
    tester,
  ) async {
    await _pumpPos(tester);

    expect(find.byType(AppBar), findsOneWidget);
    expect(_inAppBar(find.text('Point of Sale')), findsOneWidget);
    expect(find.text('CASHIER MODE'), findsNothing);
  });

  testWidgets('Sales history is an enabled app bar action', (tester) async {
    await _pumpPos(tester);

    expect(_inAppBar(find.byTooltip('Sales history')), findsOneWidget);
    expect(_buttonWithTooltip(tester, 'Sales history').onPressed, isNotNull);
  });

  testWidgets('Sync now is an enabled app bar action when idle', (
    tester,
  ) async {
    await _pumpPos(tester);

    expect(_inAppBar(find.byTooltip('Sync now')), findsOneWidget);
    expect(_buttonWithTooltip(tester, 'Sync now').onPressed, isNotNull);
    expect(_inAppBar(find.byType(CircularProgressIndicator)), findsNothing);
  });

  testWidgets('while syncing: spinner in the app bar and sync disabled', (
    tester,
  ) async {
    await _pumpPos(tester, syncing: true);

    expect(_inAppBar(find.byType(CircularProgressIndicator)), findsOneWidget);
    expect(_inAppBar(find.byTooltip('Syncing…')), findsOneWidget);
    expect(_buttonWithTooltip(tester, 'Syncing…').onPressed, isNull);
  });

  testWidgets('location pill sits below the app bar', (tester) async {
    await _pumpPos(tester);

    // No location set yet, so the pill shows "—".
    expect(find.text('—'), findsOneWidget);
    expect(_inAppBar(find.text('—')), findsNothing);
    expect(
      tester.getTopLeft(find.text('—')).dy,
      greaterThan(tester.getBottomLeft(find.byType(AppBar)).dy),
    );
  });

  testWidgets('opened from another screen, it shows a back button', (
    tester,
  ) async {
    await tester.pumpWidget(
      ProviderScope(
        overrides: _overrides(),
        child: MaterialApp(
          localizationsDelegates: l10nDelegates,
          supportedLocales: l10nLocales,
          home: Builder(
            builder: (context) => Scaffold(
              body: TextButton(
                onPressed: () => Navigator.of(
                  context,
                ).push(MaterialPageRoute(builder: (_) => const PosScreen())),
                child: const Text('open POS'),
              ),
            ),
          ),
        ),
      ),
    );
    await tester.tap(find.text('open POS'));
    await tester.pumpAndSettle();

    expect(_inAppBar(find.byType(BackButton)), findsOneWidget);
  });

  group('menu button', () {
    testWidgets('inside the side menu, ☰ opens the menu', (tester) async {
      await _pumpPos(tester, inMenu: true);

      expect(_inAppBar(find.byTooltip('Open menu')), findsOneWidget);
      await tester.tap(find.byTooltip('Open menu'));
      // Spinners never settle: start the animation, then let it finish.
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 500));
      expect(find.byKey(const Key('side-menu-barrier')), findsOneWidget);
    });

    testWidgets('on its own, POS has no menu button', (tester) async {
      await _pumpPos(tester);

      expect(find.byTooltip('Open menu'), findsNothing);
    });
  });
}
