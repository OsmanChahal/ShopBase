import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:crm_pos/database/app_database.dart';
import 'package:crm_pos/providers/auth_provider.dart';
import 'package:crm_pos/providers/inventory_access_provider.dart';
import 'package:crm_pos/providers/inventory_provider.dart';
import 'package:crm_pos/screens/add_location_screen.dart';
import 'package:crm_pos/screens/edit_location_screen.dart';
import 'package:crm_pos/widgets/location_form_widgets.dart';

import 'helpers/l10n.dart';

final _main = LocalInventory(
  id: 'inv0',
  businessId: 'b1',
  name: 'Main',
  isArchived: false,
  createdAt: DateTime(2026),
);

/// Location screens with their data stubbed (one location, "Main"), so
/// nothing reaches the local database or Supabase.
final _overrides = [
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
];

Future<void> _pump(WidgetTester tester, Widget screen) async {
  await tester.pumpWidget(
    ProviderScope(
      overrides: _overrides,
      child: MaterialApp(
        localizationsDelegates: l10nDelegates,
        supportedLocales: l10nLocales,
        home: screen,
      ),
    ),
  );
  await tester.pump();
  await tester.pump();
}

Finder _inAppBar(Finder finder) =>
    find.descendant(of: find.byType(AppBar), matching: finder);

void main() {
  testWidgets('locAppBar keeps its look and has no action but the spacing', (
    tester,
  ) async {
    await tester.pumpWidget(
      MaterialApp(
        home: Builder(
          builder: (context) => Scaffold(
            appBar: locAppBar(
              context,
              title: 'Edit Location',
              subtitle: 'WAREHOUSE SETTINGS',
              subtitleColor: LocDesign.muted,
            ),
          ),
        ),
      ),
    );

    final bar = tester.widget<AppBar>(find.byType(AppBar));
    expect(bar.backgroundColor, Colors.white);
    expect(bar.centerTitle, isTrue);
    expect(_inAppBar(find.text('Edit Location')), findsOneWidget);
    expect(_inAppBar(find.text('WAREHOUSE SETTINGS')), findsOneWidget);
    expect(bar.actions, hasLength(1));
    expect(bar.actions!.single, isA<SizedBox>());
  });

  testWidgets('Add Location: same title, no help icon', (tester) async {
    await _pump(tester, const AddLocationScreen());

    expect(_inAppBar(find.text('Add Warehouse / Branch')), findsOneWidget);
    expect(_inAppBar(find.text('LOCATION SETUP')), findsOneWidget);
    expect(_inAppBar(find.byIcon(Icons.help_outline_rounded)), findsNothing);
    expect(_inAppBar(find.byType(ComingSoon)), findsNothing);
  });

  testWidgets('Edit Location: same title, no More icon', (tester) async {
    await _pump(tester, const EditLocationScreen(inventoryId: 'inv0'));

    expect(_inAppBar(find.text('Edit Location')), findsOneWidget);
    expect(_inAppBar(find.text('WAREHOUSE SETTINGS')), findsOneWidget);
    expect(_inAppBar(find.byIcon(Icons.more_horiz_rounded)), findsNothing);
    expect(_inAppBar(find.byType(ComingSoon)), findsNothing);
  });
}
