import 'package:crm_pos/database/app_database.dart';
import 'package:crm_pos/l10n/app_localizations.dart';
import 'package:crm_pos/models/business.dart';
import 'package:crm_pos/models/business_member.dart';
import 'package:crm_pos/providers/auth_provider.dart';
import 'package:crm_pos/providers/inventory_access_provider.dart';
import 'package:crm_pos/providers/inventory_provider.dart';
import 'package:crm_pos/screens/add_location_screen.dart';
import 'package:crm_pos/screens/edit_location_screen.dart';
import 'package:crm_pos/screens/manage_locations_screen.dart';
import 'package:crm_pos/sync/sync_provider.dart';
import 'package:crm_pos/utils/location_rules.dart';
import 'package:crm_pos/widgets/inventory_access_widgets.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';

import '../helpers/l10n.dart';

LocalInventory _inventory(String id, String name) => LocalInventory(
  id: id,
  businessId: 'b1',
  name: name,
  isArchived: false,
  createdAt: DateTime(2026),
);

final _main = _inventory('inv0', 'Main');
final _branch = _inventory('inv1', 'Branch');
final _old = _inventory('inv9', 'Old');

/// A staff member with no global permissions, so any grant shows a hint.
final _sami = BusinessMember(
  id: 'm1',
  businessId: 'b1',
  userId: 'u1',
  role: 'staff',
  permissions: const {},
  status: 'active',
  displayName: 'Sami',
);

/// Names typed by the shop, the staff name, and placeholders that stay.
const _data = ['Main', 'Branch', 'Old', 'Sami', 'XXX', 'WH'];

List<Override> _overrides({
  bool isAdmin = true,
  List<BusinessMember>? staff,
  bool staffFails = false,
  List<LocalInventory> archived = const [],
}) => [
  currentBusinessProvider.overrideWithValue(
    Business(
      id: 'b1',
      ownerId: 'o1',
      name: 'Acme',
      currencyRate: 89500,
      createdAt: DateTime(2026),
    ),
  ),
  isAdminProvider.overrideWithValue(isAdmin),
  hasPermissionProvider.overrideWith((ref, key) => true),
  isOnlineProvider.overrideWith((ref) => true),
  accessibleInventoriesProvider.overrideWith((ref) async => [_main, _branch]),
  archivedInventoriesProvider.overrideWith((ref) async => archived),
  currentInventoryIdProvider.overrideWith((ref) async => 'inv0'),
  currentInventoryProvider.overrideWith((ref) async => _main),
  primaryInventoryIdProvider.overrideWith((ref) async => 'inv0'),
  inventorySummariesProvider.overrideWith(
    (ref) async => [
      InventorySummary(_main, 3, 52, 2),
      InventorySummary(_branch, 0, 0, 0),
    ],
  ),
  inventoryAccessRowsProvider.overrideWith(
    (ref) => Stream.value(const <LocalInventoryAccessRow>[]),
  ),
  assignableStaffProvider.overrideWith((ref) async {
    if (staffFails) throw Exception('offline');
    return staff ?? [_sami];
  }),
];

Future<void> _pump(
  WidgetTester tester,
  Widget home, {
  String language = 'ar',
  List<Override>? overrides,
}) async {
  // Tall enough for every section of the long forms to be built.
  tester.view.physicalSize = const Size(412, 4000);
  tester.view.devicePixelRatio = 1;
  addTearDown(tester.view.reset);
  await tester.pumpWidget(const SizedBox());
  await tester.pumpWidget(
    ProviderScope(
      overrides: overrides ?? _overrides(),
      child: localizedApp(home, locale: Locale(language)),
    ),
  );
  // Let the stubbed loads finish.
  for (var i = 0; i < 3; i++) {
    await tester.pump();
  }
}

AppLocalizations get _ar => lookupAppLocalizations(const Locale('ar'));
AppLocalizations get _en => lookupAppLocalizations(const Locale('en'));

void main() {
  group('add location in Arabic', () {
    testWidgets('the whole form', (tester) async {
      await _pump(tester, const AddLocationScreen());

      expect(find.text('إضافة مستودع / فرع'), findsOneWidget);
      expect(find.text('معلومات عامة'), findsOneWidget);
      expect(find.text('مركز رئيسي'), findsOneWidget);
      expect(find.text('10 وحدات'), findsOneWidget);
      expect(find.text('صلاحيات الموظفين'), findsOneWidget);
      expect(
        find.text('بعد الحفظ، يمكنك فوراً نقل منتجات من Main.'),
        findsOneWidget,
      );
      expect(find.text('حفظ وإضافة الفرع'), findsOneWidget);
      expectNoEnglishText(tester, allowed: _data);
    });

    testWidgets('a duplicate name is refused in Arabic', (tester) async {
      await _pump(tester, const AddLocationScreen());
      await tester.enterText(find.byType(TextField).first, 'branch');
      await tester.pump();
      expect(find.text('يوجد فرع بهذا الاسم مسبقاً'), findsOneWidget);
      expectNoEnglishText(tester, allowed: [..._data, 'branch']);
    });

    testWidgets('a grant without the global permission shows a hint', (
      tester,
    ) async {
      await _pump(tester, const AddLocationScreen());
      await tester.tap(find.text('بيع'));
      await tester.pump();
      expect(
        find.text('البيع يحتاج أيضاً صلاحية "استخدام نقطة البيع"'),
        findsOneWidget,
      );
      expectNoEnglishText(tester, allowed: _data);
    });

    testWidgets('staff list offline, and no staff', (tester) async {
      await _pump(
        tester,
        const AddLocationScreen(),
        overrides: _overrides(staffFails: true),
      );
      expect(
        find.text('اتصل بالإنترنت لتحميل قائمة الموظفين.'),
        findsOneWidget,
      );
      expect(find.text('إعادة المحاولة'), findsOneWidget);
      expectNoEnglishText(tester, allowed: _data);

      await _pump(
        tester,
        const AddLocationScreen(),
        overrides: _overrides(staff: const []),
      );
      expect(find.textContaining('لا موظفين نشطين بعد'), findsOneWidget);
      expectNoEnglishText(tester, allowed: _data);
    });

    testWidgets('not an admin', (tester) async {
      await _pump(
        tester,
        const AddLocationScreen(),
        overrides: _overrides(isAdmin: false),
      );
      expect(
        find.text('فقط المالك أو المسؤول يمكنه إضافة فروع.'),
        findsOneWidget,
      );
      expectNoEnglishText(tester, allowed: _data);
    });
  });

  group('edit location in Arabic', () {
    testWidgets('the primary location, with stock', (tester) async {
      await _pump(tester, const EditLocationScreen(inventoryId: 'inv0'));

      expect(find.text('تعديل الفرع'), findsOneWidget);
      expect(find.text('رئيسي'), findsOneWidget);
      expect(find.text('3 منتجات • 52 وحدة إجمالاً'), findsOneWidget);
      expect(find.text('يحتاج انتباهاً'), findsOneWidget);
      expect(find.text('تنبيهان'), findsOneWidget);
      // The reason archiving is blocked replaces the hint.
      expect(find.text('لا يمكن أرشفة الفرع الرئيسي.'), findsOneWidget);
      expect(find.text('نقل البضاعة من Main'), findsOneWidget);
      expectNoEnglishText(tester, allowed: _data);
    });

    testWidgets('an empty location, and its archive dialog', (tester) async {
      await _pump(tester, const EditLocationScreen(inventoryId: 'inv1'));

      expect(find.text('لا مخزون بعد'), findsOneWidget);
      expect(find.textContaining('الأرشفة تُخفي هذا الفرع'), findsOneWidget);
      expectNoEnglishText(tester, allowed: _data);

      await tester.tap(find.text('أرشفة الفرع'));
      await tester.pumpAndSettle();
      expect(find.text('أرشفة "Branch"؟'), findsOneWidget);
      expect(find.text('أرشفة'), findsOneWidget);
      expect(find.text('إلغاء'), findsOneWidget);
      expectNoEnglishText(tester, allowed: _data);
    });

    testWidgets('an empty name is refused in Arabic', (tester) async {
      await _pump(tester, const EditLocationScreen(inventoryId: 'inv1'));
      await tester.enterText(find.byType(TextField).first, '');
      await tester.pump();
      expect(find.text('الاسم مطلوب'), findsOneWidget);
    });
  });

  testWidgets('manage locations in Arabic, with an archived one', (
    tester,
  ) async {
    await _pump(
      tester,
      const ManageLocationsScreen(),
      overrides: _overrides(archived: [_old]),
    );

    expect(find.text('إدارة الفروع'), findsOneWidget);
    // skipOffstage: the Add button currently covers the list on this screen
    // (a layout bug already on main, reported separately). This test only
    // checks the language.
    Finder hidden(String text) => find.text(text, skipOffstage: false);
    expect(hidden('3 منتجات • 52 وحدة'), findsOneWidget);
    expect(hidden('مؤرشفة'), findsOneWidget);
    expect(hidden('استعادة'), findsOneWidget);
    expect(find.text('إضافة مستودع / فرع جديد'), findsOneWidget);
    expectNoEnglishText(tester, allowed: _data);
  });

  testWidgets('staff side: no locations yet', (tester) async {
    await _pump(
      tester,
      Scaffold(body: StaffLocationAccessSection(member: _sami)),
      overrides: [
        ..._overrides(),
        accessibleInventoriesProvider.overrideWith((ref) async => []),
      ],
    );
    expect(find.text('لا فروع بعد.'), findsOneWidget);
  });

  group('plurals', () {
    for (final (n, alerts, failed, allocated) in [
      (1, 'تنبيه واحد', 'إعداد واحد', 'وحدة واحدة'),
      (2, 'تنبيهان', 'إعدادين', 'وحدتان'),
      (3, '3 تنبيهات', '3 إعدادات', '3 وحدات'),
      (11, '11 تنبيهًا', '11 إعدادًا', '11 وحدة'),
    ]) {
      test('$n', () {
        expect(_ar.locationEditAlerts(n), alerts);
        expect(_ar.locationAddAccessFailed(n), contains(failed));
        expect(_ar.locationArchiveAllocated(n), contains(allocated));
        expect(_en.locationEditAlerts(n), n == 1 ? '1 Alert' : '$n Alerts');
      });
    }
  });

  test('English messages stay word for word', () {
    expect(
      _en.locationAddAccessFailed(2),
      'Location created, but 2 staff access setting(s) could not be saved. '
      'Set them from Manage Locations.',
    );
    // Without translations the rules still answer in English.
    expect(
      archiveBlockReason(
        isPrimary: false,
        activeLocationCount: 3,
        allocatedUnits: 12,
        l: _en,
      ),
      archiveBlockReason(
        isPrimary: false,
        activeLocationCount: 3,
        allocatedUnits: 12,
      ),
    );
    expect(
      validateLocationName('main', ['Main'], l: _en),
      validateLocationName('main', ['Main']),
    );
  });

  testWidgets('English screen unchanged', (tester) async {
    await _pump(tester, const ManageLocationsScreen(), language: 'en');
    expect(find.text('Manage Locations'), findsOneWidget);
    expect(find.text('WAREHOUSES & BRANCHES'), findsOneWidget);
    expect(find.text('Add New Warehouse / Branch'), findsOneWidget);
  });
}
