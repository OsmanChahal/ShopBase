import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:crm_pos/database/app_database.dart';
import 'package:crm_pos/database/local_product_repository.dart';
import 'package:crm_pos/models/business.dart';
import 'package:crm_pos/models/business_member.dart';
import 'package:crm_pos/models/staff_invitation.dart';
import 'package:crm_pos/providers/auth_provider.dart';
import 'package:crm_pos/providers/inventory_access_provider.dart';
import 'package:crm_pos/providers/inventory_provider.dart';
import 'package:crm_pos/providers/product_provider.dart';
import 'package:crm_pos/providers/staff_provider.dart';
import 'package:crm_pos/screens/add_location_screen.dart';
import 'package:crm_pos/screens/edit_location_screen.dart';
import 'package:crm_pos/screens/manage_locations_screen.dart';
import 'package:crm_pos/screens/manage_staff_screen.dart';
import 'package:crm_pos/services/staff_service.dart';
import 'package:crm_pos/sync/sync_provider.dart';
import 'package:crm_pos/widgets/inventory_switcher_sheet.dart';
import 'package:crm_pos/widgets/location_form_widgets.dart';
import 'package:crm_pos/widgets/transfer_stock_sheet.dart';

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

final _locations = [
  _inventory('inv0', 'Main Warehouse Downtown Beirut'),
  _inventory('inv1', 'Branch Number One Hamra Street'),
  _inventory('inv2', 'Mall Kiosk'),
];

final _summaries = [
  InventorySummary(_locations[0], 120, 123456, 0),
  InventorySummary(_locations[1], 45, 9876, 12),
  InventorySummary(_locations[2], 3, 0, 0),
];

/// One big product in each location, so the transfer sheet shows a line.
class _FakeProductRepository implements LocalProductRepository {
  @override
  Future<List<ProductWithStock>> getProductsForInventory(
    String businessId,
    String inventoryId,
  ) async => [
    ProductWithStock(
      const LocalProduct(
        id: 'p1',
        businessId: 'b1',
        name: 'Extra Large Premium Organic Olive Oil Bottle 5 Litres',
        costPriceUsd: 10,
        sellPriceUsd: 20,
        quantity: 12345,
        lowStockThreshold: 5,
      ),
      LocalStockRow(
        productId: 'p1',
        inventoryId: inventoryId,
        quantity: inventoryId == 'inv0' ? 12345 : 98765,
        sellPriceUsd: 20,
        costPriceUsd: 10,
        lowStockThreshold: 5,
      ),
    ),
  ];

  @override
  dynamic noSuchMethod(Invocation invocation) => super.noSuchMethod(invocation);
}

/// Records invitation answers instead of calling Supabase.
class _FakeStaffService implements StaffService {
  final accepted = <String>[];

  @override
  Future<void> respondToInvitation({
    required String invitationId,
    required String status,
  }) async {
    if (status == 'accepted') accepted.add(invitationId);
  }

  @override
  dynamic noSuchMethod(Invocation invocation) =>
      throw UnimplementedError(invocation.memberName.toString());
}

/// Location data stubbed, so nothing reaches the local database or Supabase.
List<Override> get _locationOverrides => [
  currentBusinessProvider.overrideWithValue(_business),
  isAdminProvider.overrideWithValue(true),
  hasPermissionProvider.overrideWith((ref, key) => true),
  isOnlineProvider.overrideWith((ref) => true),
  accessibleInventoriesProvider.overrideWith((ref) async => _locations),
  editableInventoriesProvider.overrideWith((ref) async => _locations),
  archivedInventoriesProvider.overrideWith((ref) async => const []),
  currentInventoryIdProvider.overrideWith((ref) async => 'inv0'),
  currentInventoryProvider.overrideWith((ref) async => _locations[0]),
  primaryInventoryIdProvider.overrideWith((ref) async => 'inv0'),
  inventorySummariesProvider.overrideWith((ref) async => _summaries),
  inventoryAccessRowsProvider.overrideWith(
    (ref) => Stream.value(const <LocalInventoryAccessRow>[]),
  ),
  assignableStaffProvider.overrideWith((ref) async => []),
  localProductRepositoryProvider.overrideWithValue(_FakeProductRepository()),
];

/// Lets a sheet or route animate in. (A spinner may keep animating, so
/// don't wait for everything to settle.)
Future<void> _settle(WidgetTester tester) async {
  for (var i = 0; i < 6; i++) {
    await tester.pump(const Duration(milliseconds: 100));
  }
}

/// Pumps [screen], or a host page whose button runs [open] and taps it.
/// Starts from a clean tree so a sheet from the previous case can't linger.
Future<void> _pumpLocations(
  WidgetTester tester, {
  Widget? screen,
  void Function(BuildContext context)? open,
}) async {
  await tester.pumpWidget(const SizedBox());
  await tester.pumpWidget(
    ProviderScope(
      overrides: _locationOverrides,
      child: MaterialApp(
        localizationsDelegates: l10nDelegates,
        supportedLocales: l10nLocales,
        home:
            screen ??
            Scaffold(
              body: Builder(
                builder: (context) => Center(
                  child: TextButton(
                    onPressed: () => open!(context),
                    child: const Text('open'),
                  ),
                ),
              ),
            ),
      ),
    ),
  );
  await tester.pump();
  await tester.pump();
  if (open != null) {
    await tester.tap(find.text('open'));
    await _settle(tester);
  }
}

final _members = [
  BusinessMember(
    id: 'm1',
    businessId: 'b1',
    userId: 'u1',
    role: 'staff',
    permissions: const {'pos': true, 'view_inventory': true},
    status: 'active',
    displayName: 'Samira Haddad Al Khoury Long Name',
  ),
  BusinessMember(
    id: 'm2',
    businessId: 'b1',
    userId: 'u2',
    role: 'staff',
    permissions: const {},
    status: 'inactive',
    displayName: 'Omar',
  ),
];

StaffInvitation _invitation(String id, String status) => StaffInvitation(
  id: id,
  businessId: 'b1',
  email: 'very.long.employee.email.address.$id@example-company.com',
  permissions: const {},
  status: status,
  staffFullName: 'Invited Person $id With Long Name',
  invitedAt: DateTime(2026),
);

final _invitations = [
  _invitation('i1', 'awaiting_approval'),
  _invitation('i2', 'invited'),
  _invitation('i3', 'declined'),
];

Future<_FakeStaffService> _pumpStaff(
  WidgetTester tester, {
  Future<List<BusinessMember>> Function()? members,
  Future<List<StaffInvitation>> Function()? invitations,
  bool invitationsTab = false,
}) async {
  final service = _FakeStaffService();
  await tester.pumpWidget(const SizedBox());
  await tester.pumpWidget(
    ProviderScope(
      overrides: [
        currentBusinessProvider.overrideWithValue(_business),
        isAdminProvider.overrideWithValue(true),
        isOnlineProvider.overrideWith((ref) => true),
        staffServiceProvider.overrideWithValue(service),
        staffMembersProvider.overrideWith(
          (ref) => (members ?? () async => _members)(),
        ),
        staffInvitationsProvider.overrideWith(
          (ref) => (invitations ?? () async => _invitations)(),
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
  if (invitationsTab) {
    await tester.tap(find.text(l10nOf(tester).staffTabInvitations));
    await _settle(tester);
  }
  return service;
}

/// Scrolls the screen's list until [finder] is built and on screen (lists
/// build lazily, so off-screen rows don't exist until scrolled to).
Future<void> _scrollTo(WidgetTester tester, Finder finder) async {
  await tester.scrollUntilVisible(
    finder,
    200,
    scrollable: find.byType(Scrollable).first,
  );
  await tester.pump();
}

void main() {
  group('Locations never overflow (sizes × keyboard × text 200%)', () {
    testWidgets('location switcher', (tester) async {
      await expectNoOverflow(
        tester,
        () => _pumpLocations(tester, open: showInventorySwitcher),
      );
    });

    testWidgets('transfer sheet with a product line', (tester) async {
      await expectNoOverflow(
        tester,
        () => _pumpLocations(
          tester,
          open: (context) => showTransferStockSheet(
            context,
            fromInventoryId: 'inv0',
            toInventoryId: 'inv1',
            productIds: const ['p1'],
          ),
        ),
      );
    });

    testWidgets('transfer sheet, nothing picked yet', (tester) async {
      await expectNoOverflow(
        tester,
        () => _pumpLocations(tester, open: showTransferStockSheet),
      );
    });

    testWidgets('edit location with stock', (tester) async {
      await expectNoOverflow(
        tester,
        () => _pumpLocations(
          tester,
          screen: const EditLocationScreen(inventoryId: 'inv1'),
        ),
      );
    });

    testWidgets('edit location, scrolled to the archive buttons', (
      tester,
    ) async {
      await expectNoOverflow(tester, () async {
        await _pumpLocations(
          tester,
          screen: const EditLocationScreen(inventoryId: 'inv1'),
        );
        await _scrollTo(
          tester,
          find.text(l10nOf(tester).locationEditArchiveButton),
        );
      });
    });

    testWidgets('add location', (tester) async {
      await expectNoOverflow(
        tester,
        () => _pumpLocations(tester, screen: const AddLocationScreen()),
      );
    });

    testWidgets('manage locations', (tester) async {
      await expectNoOverflow(
        tester,
        () => _pumpLocations(tester, screen: const ManageLocationsScreen()),
      );
    });
  });

  testWidgets('Manage Locations: the Add button keeps its size and the list '
      'shows', (tester) async {
    setLayout(tester, size: const Size(360, 640));
    await _pumpLocations(tester, screen: const ManageLocationsScreen());

    // The button used to stretch over the whole screen and hide the list.
    expect(tester.getSize(find.byType(LocPrimaryButton)).height, lessThan(120));
    expect(tester.getSize(find.byType(ListView)).height, greaterThan(300));
    expect(find.text('Main Warehouse Downtown Beirut'), findsOneWidget);
  });

  group('Manage Staff never overflows', () {
    testWidgets('members', (tester) async {
      await expectNoOverflow(tester, () => _pumpStaff(tester));
    });

    testWidgets('invitations', (tester) async {
      await expectNoOverflow(
        tester,
        () => _pumpStaff(tester, invitationsTab: true),
      );
    });

    testWidgets('no members', (tester) async {
      await expectNoOverflow(
        tester,
        () => _pumpStaff(tester, members: () async => const []),
      );
    });

    testWidgets('no invitations', (tester) async {
      await expectNoOverflow(
        tester,
        () => _pumpStaff(
          tester,
          invitations: () async => const [],
          invitationsTab: true,
        ),
      );
    });

    testWidgets('error loading members', (tester) async {
      await expectNoOverflow(
        tester,
        () => _pumpStaff(
          tester,
          members: () => Future.error('Network is unreachable'),
        ),
      );
    });
  });

  testWidgets('Switcher: Transfer button sits full width under the title', (
    tester,
  ) async {
    setLayout(tester, size: const Size(412, 915));
    String? result = 'not closed';
    await _pumpLocations(
      tester,
      open: (context) async => result = await showInventorySwitcher(context),
    );

    final title = tester.getRect(find.text('Select Location'));
    final button = find.text('Transfer Stock Between Locations');
    final buttonBox = tester.getRect(
      find.ancestor(of: button, matching: find.byType(InkWell)).first,
    );
    expect(buttonBox.top, greaterThan(title.bottom));
    expect(buttonBox.width, greaterThan(412 - 2 * 24 - 1));

    await tester.tap(button);
    await _settle(tester);
    expect(result, 'transfer');
  });

  group('Invitation cards', () {
    testWidgets('awaiting approval: labelled actions under the badge', (
      tester,
    ) async {
      setLayout(tester, size: const Size(412, 915));
      final service = await _pumpStaff(
        tester,
        invitations: () async => [_invitation('i1', 'awaiting_approval')],
        invitationsTab: true,
      );

      final badge = tester.getRect(find.text('AWAITING APPROVAL'));
      for (final label in ['Decline', 'Accept', 'Cancel']) {
        expect(tester.getRect(find.text(label)).top, greaterThan(badge.bottom));
      }

      await tester.tap(find.text('Accept'));
      await tester.pump();
      expect(service.accepted, ['i1']);
    });

    testWidgets('invited: only Cancel', (tester) async {
      setLayout(tester, size: const Size(412, 915));
      await _pumpStaff(
        tester,
        invitations: () async => [_invitation('i2', 'invited')],
        invitationsTab: true,
      );
      expect(find.text('Cancel'), findsOneWidget);
      expect(find.text('Accept'), findsNothing);
      expect(find.text('Decline'), findsNothing);
    });

    testWidgets('declined: no actions', (tester) async {
      setLayout(tester, size: const Size(412, 915));
      await _pumpStaff(
        tester,
        invitations: () async => [_invitation('i3', 'declined')],
        invitationsTab: true,
      );
      expect(find.text('Cancel'), findsNothing);
      expect(find.text('Accept'), findsNothing);
      expect(find.text('Decline'), findsNothing);
    });
  });

  testWidgets('Edit Location on a 320 px phone: Archive wraps under Transfer', (
    tester,
  ) async {
    setLayout(tester, size: const Size(320, 568));
    await _pumpLocations(
      tester,
      screen: const EditLocationScreen(inventoryId: 'inv1'),
    );
    final transfer = find.text('Transfer Stock First');
    await _scrollTo(tester, find.text('Archive Location'));
    expect(
      tester.getRect(find.text('Archive Location')).top,
      greaterThan(tester.getRect(transfer).bottom),
    );
  });
}
