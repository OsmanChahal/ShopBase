import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:crm_pos/database/app_database.dart';
import 'package:crm_pos/models/business.dart';
import 'package:crm_pos/models/business_member.dart';
import 'package:crm_pos/models/product.dart';
import 'package:crm_pos/models/staff_invitation.dart';
import 'package:crm_pos/models/tag.dart';
import 'package:crm_pos/providers/auth_provider.dart';
import 'package:crm_pos/providers/inventory_access_provider.dart';
import 'package:crm_pos/providers/inventory_actions_provider.dart';
import 'package:crm_pos/providers/inventory_provider.dart';
import 'package:crm_pos/providers/staff_provider.dart';
import 'package:crm_pos/providers/tag_provider.dart';
import 'package:crm_pos/screens/add_location_screen.dart';
import 'package:crm_pos/screens/edit_location_screen.dart';
import 'package:crm_pos/screens/manage_staff_screen.dart';
import 'package:crm_pos/screens/settings/manage_tags_screen.dart';
import 'package:crm_pos/screens/settings/setting_sheets.dart';
import 'package:crm_pos/screens/stock_adjust_dialog.dart';
import 'package:crm_pos/sync/sync_provider.dart';
import 'package:crm_pos/widgets/tag_picker_sheet.dart';

import 'helpers/layout_harness.dart';
import 'helpers/l10n.dart';

final _business = Business(
  id: 'b1',
  ownerId: 'o1',
  name: 'Acme Trading Company International',
  currencyRate: 89500,
  createdAt: DateTime(2026),
);

final _tags = [
  for (var i = 0; i < 30; i++)
    Tag(
      id: 't$i',
      businessId: 'b1',
      label: i.isEven ? 'Wholesale customer $i' : 'VIP $i',
      createdAt: DateTime(2026),
    ),
];

const _product = Product(
  id: 'p1',
  businessId: 'b1',
  name: 'Extra Large Premium Organic Olive Oil Bottle 5 Litres',
  costPriceUsd: 10,
  sellPriceUsd: 20,
  quantity: 12345,
);

/// Lets a pump finish animating a sheet or route in. (A spinner may keep
/// animating, so don't wait for everything to settle.)
Future<void> _settle(WidgetTester tester) async {
  for (var i = 0; i < 6; i++) {
    await tester.pump(const Duration(milliseconds: 100));
  }
}

/// Pumps a host page whose button opens [open], as the app does, then taps
/// it. Starts from a clean tree so a sheet from the previous case can't
/// linger.
Future<void> _pumpSheet(
  WidgetTester tester, {
  required void Function(BuildContext context) open,
  bool isAdmin = true,
  Future<List<Tag>> Function()? tags,
}) async {
  await tester.pumpWidget(const SizedBox());
  await tester.pumpWidget(
    ProviderScope(
      overrides: [
        currentBusinessProvider.overrideWithValue(_business),
        isAdminProvider.overrideWithValue(isAdmin),
        isOnlineProvider.overrideWith((ref) => true),
        tagListProvider.overrideWith((ref) => (tags ?? () async => _tags)()),
      ],
      child: MaterialApp(
        localizationsDelegates: l10nDelegates,
        supportedLocales: l10nLocales,
        home: Scaffold(
          body: Builder(
            builder: (context) => Center(
              child: TextButton(
                onPressed: () => open(context),
                child: const Text('open'),
              ),
            ),
          ),
        ),
      ),
    ),
  );
  await tester.tap(find.text('open'));
  await _settle(tester);
}

// Same calls as the side menu, product_list_screen.dart and
// customer_detail (tag picker).
void _openManageTags(BuildContext context) => Navigator.of(
  context,
).push(MaterialPageRoute<void>(builder: (_) => const ManageTagsScreen()));

void _openStockAdjust(BuildContext context) => showModalBottomSheet(
  context: context,
  isScrollControlled: true,
  shape: const RoundedRectangleBorder(
    borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
  ),
  builder: (_) => const StockAdjustDialog(product: _product),
);

void Function(BuildContext) _openTagPicker({List<Tag> current = const []}) =>
    (context) => showTagPicker(context, customerId: 'c1', currentTags: current);

Future<void> _pumpAddStaff(WidgetTester tester) async {
  await tester.pumpWidget(const SizedBox());
  await tester.pumpWidget(
    ProviderScope(
      overrides: [
        currentBusinessProvider.overrideWithValue(_business),
        isAdminProvider.overrideWithValue(true),
        isOnlineProvider.overrideWith((ref) => true),
        staffInvitationsProvider.overrideWith(
          (ref) async => const <StaffInvitation>[],
        ),
        // One member, so Manage Staff (still laid out under the flow) shows
        // its list rather than its empty state; that screen's own layout is
        // covered separately.
        staffMembersProvider.overrideWith(
          (ref) async => [
            BusinessMember(
              id: 'm1',
              businessId: 'b1',
              userId: 'u1',
              role: 'staff',
              permissions: const {},
              status: 'active',
              displayName: 'Sam',
            ),
          ],
        ),
      ],
      child: const MaterialApp(
        localizationsDelegates: l10nDelegates,
        supportedLocales: l10nLocales,
        home: ManageStaffScreen(),
      ),
    ),
  );
  await tester.pump();
  await tester.pump();
  await tester.tap(find.byType(FloatingActionButton));
  await _settle(tester);
  expect(find.text(l10nOf(tester).staffAddWho), findsOneWidget);
}

final _main = LocalInventory(
  id: 'inv0',
  businessId: 'b1',
  name: 'Main',
  isArchived: false,
  createdAt: DateTime(2026),
);

/// Records saves instead of writing to the local database.
class _FakeInventoryActions implements InventoryActions {
  final created = <String>[];
  final renamed = <String>[];

  @override
  Future<String> create(String name) async {
    created.add(name);
    // Stop the save here: the screen shows the error, nothing else runs.
    throw Exception('stopped by test');
  }

  @override
  Future<void> rename(String inventoryId, String name) async {
    renamed.add(name);
    throw Exception('stopped by test');
  }

  @override
  dynamic noSuchMethod(Invocation invocation) => super.noSuchMethod(invocation);
}

Future<_FakeInventoryActions> _pumpLocation(
  WidgetTester tester,
  Widget screen,
) async {
  final actions = _FakeInventoryActions();
  await tester.pumpWidget(
    ProviderScope(
      overrides: [
        isAdminProvider.overrideWithValue(true),
        accessibleInventoriesProvider.overrideWith((ref) async => [_main]),
        currentInventoryProvider.overrideWith((ref) async => _main),
        primaryInventoryIdProvider.overrideWith((ref) async => 'inv0'),
        inventorySummariesProvider.overrideWith(
          (ref) async => [InventorySummary(_main, 3, 12, 0)],
        ),
        inventoryAccessRowsProvider.overrideWith(
          (ref) => Stream.value(const <LocalInventoryAccessRow>[]),
        ),
        assignableStaffProvider.overrideWith((ref) async => []),
        inventoryActionsProvider.overrideWithValue(actions),
      ],
      child: MaterialApp(
        localizationsDelegates: l10nDelegates,
        supportedLocales: l10nLocales,
        home: screen,
      ),
    ),
  );
  await tester.pump();
  await tester.pump();
  return actions;
}

void main() {
  group('Sheets never overflow (sizes × keyboard × text 200%)', () {
    // The staff view of the menu is checked in side_menu_panel_test.dart.
    testWidgets('exchange rate', (tester) async {
      await expectNoOverflow(
        tester,
        () => _pumpSheet(tester, open: showExchangeRateSheet),
      );
    });

    testWidgets('manage tags, no tags', (tester) async {
      await expectNoOverflow(
        tester,
        () => _pumpSheet(
          tester,
          open: _openManageTags,
          tags: () async => const [],
        ),
      );
    });

    testWidgets('adjust stock', (tester) async {
      await expectNoOverflow(
        tester,
        () => _pumpSheet(tester, open: _openStockAdjust),
      );
    });

    testWidgets('tag picker, 30 tags', (tester) async {
      await expectNoOverflow(
        tester,
        () => _pumpSheet(tester, open: _openTagPicker()),
      );
    });

    testWidgets('tag picker, no tags', (tester) async {
      await expectNoOverflow(
        tester,
        () => _pumpSheet(
          tester,
          open: _openTagPicker(),
          tags: () async => const [],
        ),
      );
    });

    testWidgets('tag picker, all attached', (tester) async {
      await expectNoOverflow(
        tester,
        () => _pumpSheet(tester, open: _openTagPicker(current: _tags)),
      );
    });

    testWidgets('tag picker, loading', (tester) async {
      await expectNoOverflow(
        tester,
        () => _pumpSheet(
          tester,
          open: _openTagPicker(),
          tags: () => Completer<List<Tag>>().future,
        ),
      );
    });

    testWidgets('tag picker, error', (tester) async {
      await expectNoOverflow(
        tester,
        () => _pumpSheet(
          tester,
          open: _openTagPicker(),
          tags: () => Future.error('Network is unreachable'),
        ),
      );
    });

    testWidgets('add staff, email step (all steps laid out)', (tester) async {
      await expectNoOverflow(tester, () => _pumpAddStaff(tester));
    });
  });

  testWidgets('Exchange rate: the focused field sits above the keyboard', (
    tester,
  ) async {
    setLayout(tester, size: const Size(412, 915), keyboard: 300);
    await _pumpSheet(tester, open: showExchangeRateSheet);

    final rate = find.widgetWithText(TextField, 'e.g. 89500');
    await tester.ensureVisible(rate);
    await tester.showKeyboard(rate);
    await _settle(tester);
    expect(tester.getRect(rate).bottom, lessThanOrEqualTo(915 - 300));
  });

  testWidgets('Adjust stock: in Arabic the buttons still read -10 … +10', (
    tester,
  ) async {
    tester.platformDispatcher.localesTestValue = [const Locale('ar')];
    addTearDown(tester.platformDispatcher.clearLocalesTestValue);
    setLayout(tester, size: const Size(412, 915));
    await _pumpSheet(tester, open: _openStockAdjust);

    // The sheet itself is right-to-left…
    expect(
      Directionality.of(tester.element(find.text('-10'))),
      TextDirection.rtl,
    );
    // …but the signed labels are not.
    for (final label in ['-10', '-5', '+5', '+10']) {
      expectDrawnLeftToRight(tester, find.text(label));
    }
  });

  group('Adjust stock quick row', () {
    // The test font is wider than Inter, so "big" means a tablet here; on a
    // real 411 px phone the row fits too.
    testWidgets('one row when it fits', (tester) async {
      setLayout(tester, size: const Size(800, 1280));
      await _pumpSheet(tester, open: _openStockAdjust);

      final minus = tester.getCenter(find.text('-10')).dy;
      final plus = tester.getCenter(find.text('+10')).dy;
      final field = tester.getCenter(find.byType(TextField)).dy;
      expect(minus, closeTo(plus, 1));
      expect(field, closeTo(minus, 12));
    });

    testWidgets('three rows on a 360 px phone, buttons still work', (
      tester,
    ) async {
      setLayout(tester, size: const Size(360, 640));
      await _pumpSheet(tester, open: _openStockAdjust);

      final field = tester.getRect(find.byType(TextField));
      expect(tester.getRect(find.text('-10')).bottom, lessThan(field.top));
      expect(tester.getRect(find.text('+10')).top, greaterThan(field.bottom));
      expect(
        tester
            .getSize(
              find.ancestor(
                of: find.text('-10'),
                matching: find.byType(InkWell),
              ),
            )
            .height,
        greaterThanOrEqualTo(48),
      );

      await tester.tap(find.text('+5'));
      await tester.pump();
      expect(find.text('${_product.quantity + 5}'), findsOneWidget);
    });
  });

  testWidgets('Tag picker: the create field sits above the keyboard', (
    tester,
  ) async {
    setLayout(tester, size: const Size(360, 640), keyboard: 300);
    await _pumpSheet(tester, open: _openTagPicker());

    final field = find.widgetWithText(TextField, 'e.g. VIP, Wholesale…');
    await tester.ensureVisible(field);
    await tester.showKeyboard(field);
    await _settle(tester);
    expect(tester.getRect(field).bottom, lessThanOrEqualTo(640 - 300));
  });

  group('Location name: keyboard Done saves', () {
    testWidgets('Add Location', (tester) async {
      final actions = await _pumpLocation(tester, const AddLocationScreen());
      final field = find.byType(TextField).first;
      expect(
        tester.widget<TextField>(field).textInputAction,
        TextInputAction.done,
      );

      // Empty name: Done only closes the keyboard.
      await tester.showKeyboard(field);
      await tester.testTextInput.receiveAction(TextInputAction.done);
      await tester.pump();
      expect(actions.created, isEmpty);

      await tester.enterText(field, 'Branch 2');
      await tester.pump();
      await tester.testTextInput.receiveAction(TextInputAction.done);
      await tester.pump();
      expect(actions.created, ['Branch 2']);
    });

    testWidgets('Edit Location', (tester) async {
      final actions = await _pumpLocation(
        tester,
        const EditLocationScreen(inventoryId: 'inv0'),
      );
      final field = find.byType(TextField).first;
      expect(
        tester.widget<TextField>(field).textInputAction,
        TextInputAction.done,
      );

      // Unchanged name: nothing to save.
      await tester.showKeyboard(field);
      await tester.testTextInput.receiveAction(TextInputAction.done);
      await tester.pump();
      expect(actions.renamed, isEmpty);

      await tester.enterText(field, 'Main Store');
      await tester.pump();
      await tester.testTextInput.receiveAction(TextInputAction.done);
      await tester.pump();
      expect(actions.renamed, ['Main Store']);
    });
  });
}
