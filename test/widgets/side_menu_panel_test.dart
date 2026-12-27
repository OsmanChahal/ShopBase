import 'package:crm_pos/models/business.dart';
import 'package:crm_pos/providers/auth_provider.dart';
import 'package:crm_pos/providers/staff_provider.dart';
import 'package:crm_pos/providers/tag_provider.dart';
import 'package:crm_pos/screens/manage_staff_screen.dart';
import 'package:crm_pos/screens/settings/business_profile_form.dart';
import 'package:crm_pos/screens/settings/business_profile_screen.dart';
import 'package:crm_pos/screens/settings/exchange_rate_form.dart';
import 'package:crm_pos/screens/settings/lbp_rounding_picker.dart';
import 'package:crm_pos/screens/settings/manage_tags_screen.dart';
import 'package:crm_pos/screens/settings/setting_sheets.dart';
import 'package:crm_pos/services/staff_service.dart';
import 'package:crm_pos/sync/sync_provider.dart';
import 'package:crm_pos/widgets/side_menu/side_menu_panel.dart';
import 'package:crm_pos/widgets/side_menu/side_menu_shell.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';

import '../helpers/layout_harness.dart';
import '../helpers/l10n.dart';

Business _business({
  String name = 'Al Saif Shop',
  String? type = 'Retail',
  int rounding = 5000,
}) => Business.fromJson({
  'id': 'b1',
  'owner_id': 'o1',
  'name': name,
  'business_type': type,
  'currency_rate': 89500,
  'created_at': '2026-01-01T00:00:00Z',
  'lbp_change_rounding': rounding,
});

/// Live updates are not needed here; every call fails and the staff screen
/// already ignores a failed subscription.
class _NoStaffService implements StaffService {
  @override
  dynamic noSuchMethod(Invocation invocation) =>
      throw UnimplementedError(invocation.memberName.toString());
}

List<Override> _overrides(Business business, {required bool isAdmin}) => [
  currentBusinessProvider.overrideWithValue(business),
  isAdminProvider.overrideWithValue(isAdmin),
  isOnlineProvider.overrideWith((ref) => true),
  tagListProvider.overrideWith((ref) async => []),
  staffServiceProvider.overrideWithValue(_NoStaffService()),
  staffMembersProvider.overrideWith((ref) async => []),
  staffInvitationsProvider.overrideWith((ref) async => []),
];

/// Pumps the panel inside a shell, opened.
Future<void> _pumpOpen(
  WidgetTester tester, {
  bool isAdmin = true,
  Business? business,
  // Null follows the phone language, as the layout harness sets it.
  Locale? locale,
}) async {
  await tester.pumpWidget(const SizedBox());
  await tester.pumpWidget(
    ProviderScope(
      overrides: _overrides(business ?? _business(), isAdmin: isAdmin),
      child: MaterialApp(
        locale: locale,
        localizationsDelegates: l10nDelegates,
        supportedLocales: l10nLocales,
        home: SideMenuShell(
          menu: const SideMenuPanel(),
          child: Builder(
            builder: (context) => Scaffold(
              body: Center(
                child: ElevatedButton(
                  onPressed: () => SideMenuScope.of(context).open(),
                  child: const Text('Open'),
                ),
              ),
            ),
          ),
        ),
      ),
    ),
  );
  await tester.tap(find.text('Open'));
  await tester.pumpAndSettle();
}

bool _menuOpen(WidgetTester tester) => SideMenuScope.of(
  tester.element(find.text('Open', skipOffstage: false)),
).isOpen;

Future<void> _tapItem(WidgetTester tester, String key) async {
  final item = find.byKey(Key(key));
  if (key != 'menu-sign-out') {
    // The list scrolls on short screens.
    await tester.scrollUntilVisible(
      item,
      100,
      scrollable: find.descendant(
        of: find.byType(SideMenuPanel),
        matching: find.byType(Scrollable),
      ),
    );
    await tester.ensureVisible(item);
    await tester.pumpAndSettle();
  }
  await tester.tap(item);
  await tester.pumpAndSettle();
}

void main() {
  testWidgets('initials come from the first two words', (tester) async {
    expect(SideMenuPanel.initials('Al Saif Shop'), 'AS');
    expect(SideMenuPanel.initials('  shopbase '), 'S');
    expect(SideMenuPanel.initials(''), '');
  });

  testWidgets('admin sees the business, every setting and Sign out', (
    tester,
  ) async {
    setLayout(tester, size: const Size(412, 915));
    await _pumpOpen(tester);

    expect(find.text('AS'), findsOneWidget);
    expect(find.text('Al Saif Shop'), findsOneWidget);
    expect(find.text('Retail'), findsOneWidget);
    expect(find.text('Free Trial'), findsOneWidget);
    for (final label in [
      'BUSINESS',
      'Business profile',
      'Exchange rate',
      '89,500',
      'Change rounding',
      '5,000',
      'TEAM',
      'Manage staff',
      'Manage tags',
      'PLAN',
      'Subscription',
      'APP',
      'Language',
      'English',
      'Sign out',
    ]) {
      expect(find.text(label), findsOneWidget, reason: label);
    }
  });

  testWidgets('rounding shows None when it is off', (tester) async {
    await _pumpOpen(tester, business: _business(rounding: 1));
    expect(find.text('None'), findsOneWidget);
  });

  testWidgets('staff see only the business and Sign out', (tester) async {
    await _pumpOpen(tester, isAdmin: false);

    expect(find.text('Al Saif Shop'), findsOneWidget);
    expect(find.text('Sign out'), findsOneWidget);
    expect(find.text('Free Trial'), findsNothing);
    expect(find.text('Business profile'), findsNothing);
    expect(find.text('Exchange rate'), findsNothing);
    expect(find.text('Manage staff'), findsNothing);
    expect(find.text('Change rounding'), findsNothing);
    expect(find.text('Manage tags'), findsNothing);
    // The language is a device setting, so staff can change it too.
    expect(find.text('Language'), findsOneWidget);
    expect(find.text('English'), findsOneWidget);
  });

  testWidgets('Language opens the language sheet with the menu closed', (
    tester,
  ) async {
    await _pumpOpen(tester, isAdmin: false);

    await _tapItem(tester, 'menu-language');

    expect(_menuOpen(tester), isFalse);
    expect(find.byKey(const Key('language-ar')), findsOneWidget);
    expect(find.text('Phone language'), findsOneWidget);
  });

  group('in Arabic', () {
    testWidgets('labels are Arabic and digits stay Western', (tester) async {
      setLayout(tester, size: const Size(412, 915));
      await _pumpOpen(tester, locale: const Locale('ar'));

      for (final label in [
        'المتجر',
        'ملف المتجر',
        'سعر الصرف',
        'تقريب الباقي',
        'الفريق',
        'إدارة الموظفين',
        'إدارة الوسوم',
        'الاشتراك',
        'اللغة',
        'العربية',
        'تسجيل الخروج',
        'تجربة مجانية',
      ]) {
        expect(find.text(label), findsOneWidget, reason: label);
      }
      expect(find.text('89,500'), findsOneWidget);
      expect(find.text('Exchange rate'), findsNothing);
    });

    testWidgets('the menu sits on the right', (tester) async {
      setLayout(tester, size: const Size(412, 915));
      await _pumpOpen(tester, locale: const Locale('ar'));

      final menu = tester.getRect(find.byType(SideMenuPanel));
      expect(menu.right, closeTo(412, 1));
      expect(menu.left, greaterThan(100));
    });

    testWidgets('no rounding reads بدون', (tester) async {
      await _pumpOpen(
        tester,
        business: _business(rounding: 1),
        locale: const Locale('ar'),
      );

      expect(find.text('بدون'), findsOneWidget);
    });
  });

  group('each item opens its page or sheet and closes the menu', () {
    for (final (key, expected) in [
      ('menu-profile', find.byType(BusinessProfileScreen)),
      ('menu-tags', find.byType(ManageTagsScreen)),
      ('menu-staff', find.byType(ManageStaffScreen)),
      ('menu-rate', find.byType(ExchangeRateForm)),
      ('menu-rounding', find.byType(LbpRoundingPicker)),
    ]) {
      testWidgets(key, (tester) async {
        await _pumpOpen(tester);
        await _tapItem(tester, key);

        expect(expected, findsOneWidget);
        expect(_menuOpen(tester), isFalse);
      });
    }
  });

  testWidgets('business profile page holds the profile form', (tester) async {
    await _pumpOpen(tester);
    await _tapItem(tester, 'menu-profile');

    expect(find.text('Business profile'), findsOneWidget);
    expect(find.byType(BusinessProfileForm), findsOneWidget);
  });

  testWidgets('Subscription shows the coming-soon message', (tester) async {
    await _pumpOpen(tester);
    await _tapItem(tester, 'menu-plan');

    expect(
      find.text('Subscription plans comparison is coming soon!'),
      findsOneWidget,
    );
    expect(_menuOpen(tester), isFalse);
  });

  testWidgets('Sign out asks first, with the menu still open', (tester) async {
    await _pumpOpen(tester);
    await _tapItem(tester, 'menu-sign-out');

    expect(find.text('Are you sure you want to sign out?'), findsOneWidget);
    expect(_menuOpen(tester), isTrue);
  });

  group('No overflow on any size, keyboard or text scale', () {
    testWidgets('open menu, admin, long business name', (tester) async {
      await expectNoOverflow(
        tester,
        () => _pumpOpen(
          tester,
          business: _business(
            name: 'The Extra Long Business Name Trading Company',
            type: 'Electronics and Mobile Accessories',
          ),
        ),
      );
    });

    testWidgets('open menu, staff', (tester) async {
      await expectNoOverflow(tester, () => _pumpOpen(tester, isAdmin: false));
    });

    Future<void> pumpPage(WidgetTester tester, Widget page) async {
      await tester.pumpWidget(const SizedBox());
      await tester.pumpWidget(
        ProviderScope(
          overrides: _overrides(_business(), isAdmin: true),
          child: MaterialApp(
            localizationsDelegates: l10nDelegates,
            supportedLocales: l10nLocales,
            home: page,
          ),
        ),
      );
      await tester.pump();
    }

    testWidgets('business profile page', (tester) async {
      await expectNoOverflow(
        tester,
        () => pumpPage(tester, const BusinessProfileScreen()),
      );
    });

    testWidgets('manage tags page', (tester) async {
      await expectNoOverflow(
        tester,
        () => pumpPage(tester, const ManageTagsScreen()),
      );
    });

    for (final (name, open) in [
      ('exchange rate sheet', showExchangeRateSheet),
      ('change rounding sheet', showLbpRoundingSheet),
    ]) {
      testWidgets(name, (tester) async {
        await expectNoOverflow(tester, () async {
          await pumpPage(
            tester,
            Builder(
              builder: (context) => Scaffold(
                body: Center(
                  child: TextButton(
                    onPressed: () => open(context),
                    child: const Text('Show'),
                  ),
                ),
              ),
            ),
          );
          await tester.tap(find.text('Show'));
          await tester.pumpAndSettle();
        });
      });
    }
  });

  group('business type in the header', () {
    testWidgets('a listed type is shown in Arabic', (tester) async {
      await _pumpOpen(
        tester,
        business: _business(type: 'Cafe'),
        locale: const Locale('ar'),
      );
      expect(find.text('مقهى'), findsOneWidget);
      expect(find.text('Cafe'), findsNothing);
    });

    testWidgets('and in English as stored', (tester) async {
      await _pumpOpen(
        tester,
        business: _business(type: 'Cafe'),
        locale: const Locale('en'),
      );
      expect(find.text('Cafe'), findsOneWidget);
    });

    testWidgets("an owner's own type is shown as typed", (tester) async {
      await _pumpOpen(
        tester,
        business: _business(type: 'Pet Salon'),
        locale: const Locale('ar'),
      );
      expect(find.text('Pet Salon'), findsOneWidget);
    });
  });
}
