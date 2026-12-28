import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:crm_pos/constants/permissions.dart';
import 'package:crm_pos/models/business.dart';
import 'package:crm_pos/models/customer.dart';
import 'package:crm_pos/providers/auth_provider.dart';
import 'package:crm_pos/providers/customer_provider.dart';
import 'package:crm_pos/providers/dashboard_provider.dart';
import 'package:crm_pos/providers/product_provider.dart';
import 'package:crm_pos/providers/session_provider.dart';
import 'package:crm_pos/screens/home_screen.dart';
import 'package:crm_pos/sync/sync_provider.dart';
import 'package:crm_pos/widgets/brand_loader.dart';
import 'package:crm_pos/widgets/startup_loader.dart';
import 'helpers/l10n.dart';

final _business = Business(
  id: 'b1',
  ownerId: 'o1',
  name: 'Acme',
  currencyRate: 89500,
  createdAt: DateTime(2026),
);

/// A load that never finishes, so the tabs stay in their loading state and
/// never reach Supabase or the local database.
Future<T> _neverLoads<T>() => Completer<T>().future;

/// First download that is already done.
class _NoPullSession implements SessionActions {
  @override
  Future<bool> pullInitialDataIfNeeded(String businessId) async => false;

  @override
  dynamic noSuchMethod(Invocation invocation) =>
      throw UnimplementedError(invocation.memberName.toString());
}

/// Sync that never starts.
class _IdleOrchestrator extends SyncOrchestrator {
  _IdleOrchestrator(super.ref);

  @override
  Future<void> initialize() async {}
}

Finder get _barrier => find.byKey(const Key('side-menu-barrier'));

/// Home with only the permissions in [allowed]: Dashboard and Customers by
/// default, as a staff member (so the menu shows just Sign out).
Future<void> _pumpHome(
  WidgetTester tester, {
  Set<String> allowed = const {
    Permissions.viewDashboard,
    Permissions.manageCustomers,
  },
}) async {
  await tester.pumpWidget(
    ProviderScope(
      overrides: [
        currentBusinessProvider.overrideWithValue(_business),
        isAdminProvider.overrideWithValue(false),
        hasPermissionProvider.overrideWith((ref, key) => allowed.contains(key)),
        sessionActionsProvider.overrideWith((ref) => _NoPullSession()),
        syncOrchestratorProvider.overrideWith((ref) => _IdleOrchestrator(ref)),
        isOnlineProvider.overrideWith((ref) => true),
        isSyncingProvider.overrideWith((ref) => false),
        todaySnapshotProvider.overrideWith((ref) => _neverLoads()),
        productListProvider.overrideWith((ref) => _neverLoads()),
        bestSellerProvider.overrideWith((ref) => _neverLoads()),
        rangeSnapshotProvider.overrideWith((ref) => _neverLoads()),
        customerListProvider.overrideWith(
          (ref) => _neverLoads<List<Customer>>(),
        ),
      ],
      child: const MaterialApp(
        localizationsDelegates: l10nDelegates,
        supportedLocales: l10nLocales,
        home: HomeScreen(),
      ),
    ),
  );
  // The initial pull runs after the first frame; the startup loader then
  // stays up for its minimum time before Home shows the tabs.
  await tester.pump();
  await tester.pump(brandLoaderMinimumShow);
  await tester.pump();
  await tester.pump();
}

/// Spinners never settle, so let animations run for a fixed time.
Future<void> _settle(WidgetTester tester) async {
  for (var i = 0; i < 8; i++) {
    await tester.pump(const Duration(milliseconds: 100));
  }
}

/// A slow drag from the start edge, two thirds of the way across.
Future<void> _edgeDrag(WidgetTester tester) async {
  await tester.timedDragFrom(
    const Offset(5, 300),
    const Offset(250, 0),
    const Duration(milliseconds: 1200),
  );
  await _settle(tester);
}

void main() {
  tearDown(StartupLoader.resetClock);

  testWidgets('there is no floating Settings button any more', (tester) async {
    await _pumpHome(tester);

    expect(find.text('Dashboard'), findsWidgets);
    expect(find.byType(FloatingActionButton), findsNothing);
    expect(find.byTooltip('Settings'), findsNothing);
  });

  testWidgets('on the Dashboard, a swipe from the edge opens the menu', (
    tester,
  ) async {
    await _pumpHome(tester);

    await _edgeDrag(tester);

    expect(_barrier, findsOneWidget);
    expect(find.text('Sign out'), findsOneWidget);
  });

  testWidgets('on the Dashboard, ☰ opens the menu', (tester) async {
    await _pumpHome(tester);

    await tester.tap(find.byTooltip('Open menu'));
    await _settle(tester);

    expect(_barrier, findsOneWidget);
  });

  testWidgets('on Customers, a swipe does nothing but ☰ opens the menu', (
    tester,
  ) async {
    await _pumpHome(tester);
    await tester.tap(find.byIcon(Icons.people_outline));
    await _settle(tester);

    await _edgeDrag(tester);
    expect(_barrier, findsNothing);

    await tester.tap(find.byTooltip('Open menu'));
    await _settle(tester);
    expect(_barrier, findsOneWidget);
  });

  testWidgets('with no permissions, ☰ opens the menu with Sign out', (
    tester,
  ) async {
    await _pumpHome(tester, allowed: const {});

    expect(find.text('No Permissions'), findsOneWidget);
    expect(find.byType(FloatingActionButton), findsNothing);

    await tester.tap(find.byTooltip('Open menu'));
    await _settle(tester);
    expect(_barrier, findsOneWidget);
    expect(find.text('Sign out'), findsOneWidget);
  });
}
