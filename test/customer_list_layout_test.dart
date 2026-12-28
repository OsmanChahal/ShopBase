import 'dart:async';

import 'package:fl_chart/fl_chart.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:crm_pos/models/business.dart';
import 'package:crm_pos/models/customer.dart';
import 'package:crm_pos/providers/auth_provider.dart';
import 'package:crm_pos/providers/crm_overview_provider.dart';
import 'package:crm_pos/providers/customer_provider.dart';
import 'package:crm_pos/screens/customer_list_screen.dart';
import 'package:crm_pos/services/crm_analytics_service.dart';
import 'package:crm_pos/services/customer_service.dart';
import 'package:crm_pos/sync/sync_provider.dart';
import 'package:crm_pos/widgets/app_search_bar.dart';
import 'package:crm_pos/widgets/side_menu/side_menu_shell.dart';

import 'helpers/layout_harness.dart';
import 'helpers/l10n.dart';

final _business = Business(
  id: 'b1',
  ownerId: 'o1',
  name: 'Acme',
  currencyRate: 89500,
  createdAt: DateTime(2026),
);

final _customers = [
  for (var i = 0; i < 30; i++)
    Customer(
      id: 'c$i',
      businessId: 'b1',
      name: i.isEven
          ? 'Mohammad Abdulrahman Al-Khatib Number $i'
          : 'Customer $i',
      phone: '+961 70 123 4$i',
      createdAt: DateTime(2026),
    ),
];

/// Answers the per-row "orders this month" badge without Supabase.
class _FakeCustomerService implements CustomerService {
  @override
  Future<int> getCustomerSalesThisMonth(String customerId) async => 1234;

  @override
  dynamic noSuchMethod(Invocation invocation) => super.noSuchMethod(invocation);
}

final _days = [
  for (var i = 1; i <= 30; i++)
    DateValue(date: DateTime(2026, 11, i), value: 123456.78 * i),
];

/// Customers tab with its data stubbed, so nothing reaches the local database
/// or Supabase. Opens on the Customers list unless [overview] is set.
Future<void> _pumpCustomers(
  WidgetTester tester, {
  Future<List<Customer>> Function()? customers,
  String query = '',
  List<DateValue>? revenueDays,
  bool overview = false,
  bool overviewError = false,
  bool online = true,
  bool inMenu = false,
}) async {
  Future<T> crm<T>(T value) async =>
      overviewError ? throw Exception('Could not load overview') : value;

  await tester.pumpWidget(
    ProviderScope(
      overrides: [
        currentBusinessProvider.overrideWithValue(_business),
        hasPermissionProvider.overrideWith((ref, key) => true),
        isOnlineProvider.overrideWith((ref) => online),
        isSyncingProvider.overrideWith((ref) => false),
        customerServiceProvider.overrideWithValue(_FakeCustomerService()),
        customerListProvider.overrideWith(
          (ref) => (customers ?? () async => _customers)(),
        ),
        customerSearchQueryProvider.overrideWith((ref) => query),
        crmRevenueOverTimeProvider.overrideWith(
          (ref) => crm(revenueDays ?? _days),
        ),
        crmOrdersOverTimeProvider.overrideWith((ref) => crm(_days)),
        crmNewCustomersOverTimeProvider.overrideWith((ref) => crm(_days)),
        crmAverageOrderValueProvider.overrideWith((ref) => crm(123456.78)),
        crmTopSellingProductsProvider.overrideWith(
          (ref) => crm([
            for (var i = 0; i < 5; i++)
              ProductQuantity(
                name: 'Extra Large Premium Product $i',
                quantity: 12345 - i,
              ),
          ]),
        ),
      ],
      child: MaterialApp(
        localizationsDelegates: l10nDelegates,
        supportedLocales: l10nLocales,
        home: inMenu
            ? const SideMenuShell(menu: SizedBox(), child: CustomerListScreen())
            : const CustomerListScreen(),
      ),
    ),
  );
  await tester.pump();
  // The screen opens on Overview, and keeps the section across re-pumps.
  final listShown = find.byType(AppSearchBar).evaluate().isNotEmpty;
  if (listShown == overview) {
    // Tap the switcher tab (not the app bar title, also "Customers").
    await tester.tap(
      find.descendant(
        of: find.byType(AnimatedContainer),
        matching: find.text(overview ? 'Overview' : 'Customers'),
      ),
    );
  }
  await tester.pump();
  expect(find.byType(AppSearchBar), overview ? findsNothing : findsOneWidget);
  await tester.pump();
}

Finder _inAppBar(Finder finder) =>
    find.descendant(of: find.byType(AppBar), matching: finder);

void main() {
  group('Customers list never overflows (sizes × keyboard × text 200%)', () {
    testWidgets('30 customers', (tester) async {
      await expectNoOverflow(tester, () => _pumpCustomers(tester));
    });

    testWidgets('no customers yet', (tester) async {
      await expectNoOverflow(
        tester,
        () => _pumpCustomers(tester, customers: () async => const []),
      );
    });

    testWidgets('search that matches nothing', (tester) async {
      await expectNoOverflow(
        tester,
        () => _pumpCustomers(
          tester,
          query: 'a very long search that matches nothing at all',
        ),
      );
    });

    testWidgets('error loading customers', (tester) async {
      await expectNoOverflow(
        tester,
        () => _pumpCustomers(
          tester,
          customers: () async => throw Exception(
            'Could not reach the local database, please try again',
          ),
        ),
      );
    });

    testWidgets('loading', (tester) async {
      await expectNoOverflow(
        tester,
        () => _pumpCustomers(
          tester,
          // Never completes, so the list stays loading.
          customers: () => Completer<List<Customer>>().future,
        ),
      );
    });
  });

  group('Overview never overflows (sizes × keyboard × text 200%)', () {
    testWidgets('charts with big numbers', (tester) async {
      await expectNoOverflow(
        tester,
        () => _pumpCustomers(tester, overview: true),
      );
    });

    testWidgets('net revenue with refund days below zero', (tester) async {
      final days = [
        for (var i = 1; i <= 10; i++)
          DateValue(
            date: DateTime(2026, 11, i),
            value: i.isEven ? -9876.54 * i : 12345.67 * i,
          ),
      ];
      await expectNoOverflow(
        tester,
        () => _pumpCustomers(tester, overview: true, revenueDays: days),
      );
    });

    testWidgets('only refunds in the period', (tester) async {
      await expectNoOverflow(
        tester,
        () => _pumpCustomers(
          tester,
          overview: true,
          revenueDays: [DateValue(date: DateTime(2026, 11, 3), value: -9)],
        ),
      );
    });

    testWidgets('error loading overview', (tester) async {
      await expectNoOverflow(
        tester,
        () => _pumpCustomers(tester, overview: true, overviewError: true),
      );
    });

    testWidgets('offline', (tester) async {
      await expectNoOverflow(
        tester,
        () => _pumpCustomers(tester, overview: true, online: false),
      );
    });
  });

  testWidgets('charts grow with large text so axis labels keep room', (
    tester,
  ) async {
    double chartHeight() => tester
        .getSize(
          find
              .ancestor(
                of: find.byType(LineChart).first,
                matching: find.byType(SizedBox),
              )
              .first,
        )
        .height;

    setLayout(tester, size: const Size(412, 915));
    await _pumpCustomers(tester, overview: true);
    final normal = chartHeight();
    expect(normal, 200);

    setLayout(tester, size: const Size(412, 915), textScale: 2);
    await _pumpCustomers(tester, overview: true);
    expect(chartHeight(), 228); // + the bottom labels' growth (28 → 56)
  });

  testWidgets('search stays pinned and the switcher stays fixed on scroll', (
    tester,
  ) async {
    setLayout(tester, size: const Size(412, 915));
    await _pumpCustomers(tester);

    final search = find.byType(TextField);
    final switcher = find.text('Overview');
    final count = find.text('30 total customers');
    final searchTopBefore = tester.getTopLeft(search).dy;
    final switcherTopBefore = tester.getTopLeft(switcher).dy;
    expect(count, findsOneWidget);

    await tester.drag(find.byType(CustomScrollView), const Offset(0, -600));
    await tester.pumpAndSettle();

    expect(tester.getTopLeft(search).dy, searchTopBefore);
    expect(search.hitTestable(), findsOneWidget);
    expect(tester.getTopLeft(switcher).dy, switcherTopBefore);
    expect(count.hitTestable(), findsNothing);
  });

  group('menu button', () {
    testWidgets('inside the side menu, ☰ opens the menu', (tester) async {
      await _pumpCustomers(tester, inMenu: true);

      expect(_inAppBar(find.byTooltip('Open menu')), findsOneWidget);
      await tester.tap(find.byTooltip('Open menu'));
      // Spinners never settle: start the animation, then let it finish.
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 500));
      expect(find.byKey(const Key('side-menu-barrier')), findsOneWidget);
    });

    testWidgets('on its own, Customers has no menu button', (tester) async {
      await _pumpCustomers(tester);

      expect(find.byTooltip('Open menu'), findsNothing);
    });
  });
}
