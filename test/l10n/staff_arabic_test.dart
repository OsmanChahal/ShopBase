import 'package:crm_pos/constants/permissions.dart';
import 'package:crm_pos/l10n/app_localizations.dart';
import 'package:crm_pos/models/business.dart';
import 'package:crm_pos/models/business_member.dart';
import 'package:crm_pos/models/staff_invitation.dart';
import 'package:crm_pos/providers/auth_provider.dart';
import 'package:crm_pos/providers/inventory_access_provider.dart';
import 'package:crm_pos/providers/inventory_provider.dart';
import 'package:crm_pos/providers/staff_provider.dart';
import 'package:crm_pos/screens/manage_staff_screen.dart';
import 'package:crm_pos/services/staff_service.dart';
import 'package:crm_pos/sync/sync_provider.dart';
import 'package:crm_pos/utils/staff_labels.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';

import '../helpers/l10n.dart';
import '../helpers/layout_harness.dart';

const _ar = Locale('ar');
AppLocalizations get _arL => lookupAppLocalizations(_ar);
AppLocalizations get _enL => lookupAppLocalizations(const Locale('en'));

final _business = Business(
  id: 'b1',
  ownerId: 'o1',
  name: 'Acme',
  currencyRate: 89500,
  createdAt: DateTime(2026),
);

final _members = [
  BusinessMember(
    id: 'm1',
    businessId: 'b1',
    userId: 'u1',
    role: 'staff',
    permissions: const {
      Permissions.usePos: true,
      Permissions.viewInventory: true,
      Permissions.editInventory: true,
    },
    status: 'active',
    displayName: 'Sam',
  ),
];

final _invitations = [
  StaffInvitation(
    id: 'i1',
    businessId: 'b1',
    email: 'rami@example.com',
    permissions: const {},
    status: 'awaiting_approval',
    staffFullName: 'Rami',
    invitedAt: DateTime(2026),
  ),
];

/// Answers the add-staff email check without Supabase; everything else
/// (the realtime subscription) fails quietly, as the screen allows.
class _FakeStaffService implements StaffService {
  @override
  Future<bool> checkDuplicateInvitation(
    String businessId,
    String email,
  ) async => email == 'taken@example.com';

  @override
  dynamic noSuchMethod(Invocation invocation) =>
      throw UnimplementedError(invocation.memberName.toString());
}

Future<void> _pumpStaff(
  WidgetTester tester, {
  List<BusinessMember>? members,
  List<StaffInvitation>? invitations,
}) async {
  setLayout(tester, size: const Size(412, 1200));
  await tester.pumpWidget(
    ProviderScope(
      overrides: [
        currentBusinessProvider.overrideWithValue(_business),
        isAdminProvider.overrideWithValue(true),
        isOnlineProvider.overrideWith((ref) => true),
        staffServiceProvider.overrideWithValue(_FakeStaffService()),
        staffMembersProvider.overrideWith((ref) async => members ?? _members),
        staffInvitationsProvider.overrideWith(
          (ref) async => invitations ?? _invitations,
        ),
        accessibleInventoriesProvider.overrideWith((ref) async => []),
        inventoryAccessRowsProvider.overrideWith((ref) => Stream.value([])),
      ],
      child: localizedApp(const ManageStaffScreen(), locale: _ar),
    ),
  );
  await tester.pump();
  await tester.pump();
}

Future<void> _settle(WidgetTester tester) async {
  for (var i = 0; i < 10; i++) {
    await tester.pump(const Duration(milliseconds: 100));
  }
}

Future<void> _openInvitations(WidgetTester tester) async {
  await tester.tap(find.text('الدعوات'));
  await _settle(tester);
}

Future<void> _openAddStaff(WidgetTester tester) async {
  await tester.tap(find.byType(FloatingActionButton));
  await _settle(tester);
}

void main() {
  group('Manage Staff in Arabic', () {
    testWidgets('member row: permission count and status', (tester) async {
      await _pumpStaff(tester);

      expect(find.text('إدارة الموظفين'), findsOneWidget);
      expect(find.text('الموظفون'), findsOneWidget);
      expect(find.text('3 صلاحيات • نشط'), findsOneWidget);
      expect(find.text('نشط'), findsOneWidget); // the badge
      expect(find.text('إضافة موظف'), findsOneWidget);
      expectNoEnglishText(tester, allowed: const ['Sam']);
    });

    testWidgets('empty tabs', (tester) async {
      await _pumpStaff(tester, members: const [], invitations: const []);
      expect(find.text('لا يوجد موظفون نشطون'), findsOneWidget);

      await _openInvitations(tester);
      expect(find.text('لا توجد دعوات موظفين'), findsOneWidget);
      expectNoEnglishText(tester);
    });

    testWidgets('an invitation awaiting approval, and the Decline dialog', (
      tester,
    ) async {
      await _pumpStaff(tester);
      await _openInvitations(tester);

      expect(find.text('بانتظار الموافقة'), findsOneWidget);
      expect(find.text('قبول'), findsOneWidget);
      expect(find.text('رفض'), findsOneWidget);
      expect(find.text('إلغاء'), findsOneWidget);
      expectNoEnglishText(tester, allowed: const ['rami@example.com', 'Rami']);

      await tester.tap(find.text('رفض'));
      await _settle(tester);
      expect(find.text('رفض الطلب؟'), findsOneWidget);
      expect(
        find.text('هل أنت متأكد أنك تريد رفض هذا الموظف؟'),
        findsOneWidget,
      );
    });

    testWidgets('the Cancel invitation dialog', (tester) async {
      await _pumpStaff(tester);
      await _openInvitations(tester);

      await tester.tap(find.text('إلغاء'));
      await _settle(tester);
      expect(find.text('إلغاء الدعوة؟'), findsOneWidget);
      expect(find.text('إبقاء'), findsOneWidget);
      expect(find.text('إلغاء الدعوة'), findsOneWidget);
    });
  });

  group('Add Staff flow in Arabic', () {
    testWidgets('email step and its errors', (tester) async {
      await _pumpStaff(tester);
      await _openAddStaff(tester);

      expect(find.text('من تريد أن تدعو؟'), findsOneWidget);
      expect(find.text('البريد الإلكتروني'), findsOneWidget);
      expect(find.text('employee@example.com'), findsOneWidget); // the hint

      await tester.tap(find.text('التالي'));
      await _settle(tester);
      expect(find.text('يرجى إدخال البريد الإلكتروني'), findsOneWidget);

      await tester.enterText(find.byType(TextField), 'not-an-email');
      await tester.tap(find.text('التالي'));
      await _settle(tester);
      expect(find.text('يرجى إدخال بريد إلكتروني صحيح'), findsOneWidget);

      await tester.enterText(find.byType(TextField), 'taken@example.com');
      await tester.tap(find.text('التالي'));
      await _settle(tester);
      expect(
        find.text('لهذا البريد دعوة معلّقة أو مقبولة مسبقاً.'),
        findsOneWidget,
      );
    });

    testWidgets('permissions and review steps', (tester) async {
      await _pumpStaff(tester);
      await _openAddStaff(tester);

      await tester.enterText(find.byType(TextField), 'new@example.com');
      await tester.tap(find.text('التالي'));
      await _settle(tester);

      expect(find.text('تحديد الصلاحيات'), findsOneWidget);
      expect(find.text('استخدام نقطة البيع (البيع والدفع)'), findsOneWidget);
      expect(find.text('عرض لوحة التحكم'), findsOneWidget);

      await tester.tap(find.text('استخدام نقطة البيع (البيع والدفع)'));
      await tester.tap(find.text('عرض المخزون'));
      await tester.pump();
      await tester.tap(find.text('التالي'));
      await _settle(tester);

      expect(find.text('مراجعة الدعوة'), findsOneWidget);
      expect(find.text('تم منح صلاحيتين'), findsOneWidget);
      expect(find.text('رجوع'), findsOneWidget);
      expect(find.text('إنهاء'), findsOneWidget);
    });
  });

  testWidgets('Edit sheet in Arabic: permissions and the Deactivate dialog', (
    tester,
  ) async {
    await _pumpStaff(tester);
    await tester.tap(find.text('Sam'));
    await _settle(tester);

    expect(find.text('تعديل الصلاحيات'), findsOneWidget);
    for (final key in Permissions.shortLabels.keys) {
      expect(find.text(permissionLabel(_arL, key)), findsOneWidget);
    }
    expect(find.text('الوصول إلى الفروع'), findsOneWidget);
    expect(find.text('حفظ الصلاحيات'), findsOneWidget);

    await tester.tap(find.text('إيقاف'));
    await _settle(tester);
    expect(find.text('إيقاف الموظف؟'), findsOneWidget);
    expect(
      find.text('هل أنت متأكد أنك تريد إيقاف هذا الموظف؟'),
      findsOneWidget,
    );
  });

  test('every permission has an Arabic name, matching the 6b hints', () {
    for (final key in Permissions.shortLabels.keys) {
      for (final detailed in [false, true]) {
        final label = permissionLabel(_arL, key, detailed: detailed);
        expect(label, isNot(key), reason: '$key has no Arabic name');
        expect(
          RegExp('[A-Za-z]{2,}').hasMatch(label.replaceAll('واتساب', '')),
          isFalse,
          reason: label,
        );
      }
    }
    // The location-access hints quote these names.
    for (final key in [
      Permissions.usePos,
      Permissions.viewInventory,
      Permissions.editInventory,
      Permissions.viewDashboard,
    ]) {
      final name = permissionLabel(_arL, key);
      expect(
        [
          _arL.inventoryAccessNeedsPos,
          _arL.inventoryAccessNeedsEdit,
          _arL.inventoryAccessNeedsView,
        ].any((hint) => hint.contains('"$name"')),
        isTrue,
        reason: name,
      );
    }
  });

  test('English permission and status names are unchanged', () {
    for (final key in Permissions.shortLabels.keys) {
      expect(permissionLabel(_enL, key), Permissions.shortLabels[key]);
      expect(
        permissionLabel(_enL, key, detailed: true),
        Permissions.detailedLabels[key],
      );
    }
    expect(
      staffStatusLabel(_enL, 'awaiting_approval').toUpperCase(),
      'AWAITING APPROVAL',
    );
    expect(staffStatusLabel(_enL, 'something_new'), 'something_new');
    expect(_enL.staffMemberSummary(1, 'active'), '1 permissions • active');
    expect(_enL.staffAddGranted(2), '2 permissions granted');
    expect(_enL.staffAddEmailHint, 'e.g. employee@example.com');
    expect(
      _enL.staffEditNowStatus('inactive'),
      'Staff member is now inactive.',
    );
    expect(
      _enL.staffEditDeactivateBody,
      'Are you sure you want to Deactivate this staff member?',
    );
  });

  test('Arabic plurals at 1, 2, 3 and 11', () {
    expect(
      [
        for (final n in [1, 2, 3, 11]) _arL.staffMemberSummary(n, 'نشط'),
      ],
      [
        'صلاحية واحدة • نشط',
        'صلاحيتان • نشط',
        '3 صلاحيات • نشط',
        '11 صلاحية • نشط',
      ],
    );
    expect(
      [
        for (final n in [1, 2, 3, 11]) _arL.staffAddGranted(n),
      ],
      [
        'تم منح صلاحية واحدة',
        'تم منح صلاحيتين',
        'تم منح 3 صلاحيات',
        'تم منح 11 صلاحية',
      ],
    );
  });
}
