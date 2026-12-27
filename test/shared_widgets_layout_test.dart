import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:crm_pos/models/customer.dart';
import 'package:crm_pos/sync/sync_provider.dart';
import 'package:crm_pos/widgets/customer_list_tile.dart';
import 'package:crm_pos/widgets/location_form_widgets.dart';
import 'package:crm_pos/widgets/metric_card.dart';
import 'package:crm_pos/widgets/offline_scope_boundary.dart';
import 'package:crm_pos/widgets/responsive_row.dart';
import 'package:crm_pos/widgets/stat_badge.dart';

import 'helpers/layout_harness.dart';
import 'helpers/l10n.dart';

Future<void> _pumpInScaffold(
  WidgetTester tester,
  Widget child, {
  double? width,
}) async {
  await tester.pumpWidget(
    MaterialApp(
      localizationsDelegates: l10nDelegates,
      supportedLocales: l10nLocales,
      home: Scaffold(
        body: ListView(
          padding: const EdgeInsets.all(16),
          children: [
            Align(
              alignment: AlignmentDirectional.centerStart,
              child: SizedBox(width: width, child: child),
            ),
          ],
        ),
      ),
    ),
  );
}

int _lineCount(WidgetTester tester, Finder text) {
  final paragraph = tester.renderObject<RenderParagraph>(text);
  return paragraph
      .getBoxesForSelection(
        TextSelection(
          baseOffset: 0,
          extentOffset: paragraph.text.toPlainText().length,
        ),
      )
      .map((b) => b.top)
      .toSet()
      .length;
}

void main() {
  group('MetricCard', () {
    const longCard = MetricCard(
      title: 'All-Time Orders',
      icon: Icons.shopping_bag_outlined,
      onTap: _noop,
      child: Text('12 total'),
    );

    testWidgets('a long title in a half-width card wraps, no overflow', (
      tester,
    ) async {
      // Half of a 320 px phone: (320 - 32 - 12) / 2.
      await expectNoOverflow(
        tester,
        () => _pumpInScaffold(tester, longCard, width: 138),
        sizes: const [Size(320, 568)],
      );
    });

    testWidgets('a normal title on a full-width card is one line', (
      tester,
    ) async {
      setLayout(tester, size: const Size(800, 1280));
      await _pumpInScaffold(
        tester,
        const MetricCard(title: 'Inventory', child: Text('x')),
      );
      expect(_lineCount(tester, find.text('INVENTORY')), 1);
    });

    testWidgets('the chevron stays at the end of the header', (tester) async {
      setLayout(tester, size: const Size(800, 1280));
      await _pumpInScaffold(tester, longCard, width: 400);
      final chevron = tester.getRect(find.byIcon(Icons.chevron_right_rounded));
      final card = tester.getRect(find.byType(MetricCard));
      // 20 px card padding + 1 px border.
      expect(card.right - chevron.right, closeTo(21, 0.5));
    });

    testWidgets('never overflows full width (matrix)', (tester) async {
      await expectNoOverflow(
        tester,
        () => _pumpInScaffold(
          tester,
          const MetricCard(
            title: 'Best Seller (This Month)',
            icon: Icons.star_rounded,
            onTap: _noop,
            child: Text('x'),
          ),
        ),
      );
    });
  });

  testWidgets('StatBadge in a narrow box does not overflow', (tester) async {
    await expectNoOverflow(
      tester,
      () => _pumpInScaffold(
        tester,
        StatBadge.purple(label: '1234 orders', icon: Icons.receipt_long),
        width: 60,
      ),
      sizes: const [Size(320, 568)],
    );
  });

  testWidgets('CustomerListTile with a long name and a badge (matrix)', (
    tester,
  ) async {
    final customer = Customer(
      id: 'c1',
      businessId: 'b1',
      name: 'Mohammad Abdulrahman Al-Khatib the Second',
      phone: '+961 70 123 456',
      createdAt: DateTime(2026),
    );
    await expectNoOverflow(
      tester,
      () => tester.pumpWidget(
        MaterialApp(
          localizationsDelegates: l10nDelegates,
          supportedLocales: l10nLocales,
          home: Scaffold(
            body: ListView(
              children: [
                CustomerListTile(
                  customer: customer,
                  trailingBadge: StatBadge.purple(
                    label: '12 orders',
                    icon: Icons.receipt_long,
                  ),
                  onTap: () {},
                ),
              ],
            ),
          ),
        ),
      ),
    );
  });

  group('OfflineScopeBoundary', () {
    Future<void> pumpOffline(WidgetTester tester) => tester.pumpWidget(
      ProviderScope(
        overrides: [isOnlineProvider.overrideWith((ref) => false)],
        child: const MaterialApp(
          localizationsDelegates: l10nDelegates,
          supportedLocales: l10nLocales,
          home: Scaffold(body: OfflineScopeBoundary(child: Text('online'))),
        ),
      ),
    );

    testWidgets('offline message never overflows (matrix)', (tester) async {
      await expectNoOverflow(tester, () => pumpOffline(tester));
    });

    testWidgets('offline message stays centred when there is room', (
      tester,
    ) async {
      setLayout(tester, size: const Size(412, 915));
      await pumpOffline(tester);
      final message = tester.getCenter(
        find.text('This needs an internet connection to load'),
      );
      final body = tester.getRect(find.byType(OfflineScopeBoundary));
      expect(message.dy, closeTo(body.center.dy, 80));
    });

    testWidgets('shows the child when online', (tester) async {
      await tester.pumpWidget(
        const ProviderScope(
          child: MaterialApp(
            localizationsDelegates: l10nDelegates,
            supportedLocales: l10nLocales,
            home: Scaffold(body: OfflineScopeBoundary(child: Text('online'))),
          ),
        ),
      );
      expect(find.text('online'), findsOneWidget);
    });
  });

  group('LocPrimaryButton', () {
    Widget button() => LocPrimaryButton(
      label: 'Add New Warehouse / Branch',
      icon: Icons.add_business_rounded,
      onTap: () {},
    );

    testWidgets('never overflows (matrix)', (tester) async {
      await expectNoOverflow(tester, () => _pumpInScaffold(tester, button()));
    });

    testWidgets('keeps at least 50 px height and grows with large text', (
      tester,
    ) async {
      setLayout(tester, size: const Size(320, 568));
      await _pumpInScaffold(tester, button());
      final normal = tester.getSize(find.byType(LocPrimaryButton)).height;
      expect(normal, greaterThanOrEqualTo(50));

      tester.platformDispatcher.textScaleFactorTestValue = 2;
      await _pumpInScaffold(tester, button());
      final large = tester.getSize(find.byType(LocPrimaryButton)).height;
      expect(large, greaterThan(normal));
    });
  });

  testWidgets('locAppBar long titles never overflow (matrix)', (tester) async {
    await expectNoOverflow(
      tester,
      () => tester.pumpWidget(
        MaterialApp(
          localizationsDelegates: l10nDelegates,
          supportedLocales: l10nLocales,
          home: Builder(
            builder: (context) => Scaffold(
              appBar: locAppBar(
                context,
                title: 'Add Warehouse / Branch Location Name',
                subtitle: 'NEW LOCATION FOR YOUR BUSINESS',
                subtitleColor: Colors.purple,
              ),
            ),
          ),
        ),
      ),
    );
  });

  group('ResponsiveRow', () {
    Widget row() => const ResponsiveRow(
      minChildWidth: 150,
      children: [Text('first'), Text('second')],
    );

    testWidgets('side by side when there is room', (tester) async {
      setLayout(tester, size: const Size(800, 1280));
      await _pumpInScaffold(tester, row());
      expect(
        tester.getTopLeft(find.text('first')).dy,
        tester.getTopLeft(find.text('second')).dy,
      );
    });

    testWidgets('stacked on a small phone', (tester) async {
      setLayout(tester, size: const Size(320, 568));
      await _pumpInScaffold(tester, row());
      expect(
        tester.getTopLeft(find.text('second')).dy,
        greaterThan(tester.getBottomLeft(find.text('first')).dy),
      );
    });

    testWidgets('stacked with large text on a phone that fits at 1x', (
      tester,
    ) async {
      setLayout(tester, size: const Size(412, 915), textScale: 2);
      await _pumpInScaffold(tester, row());
      expect(
        tester.getTopLeft(find.text('second')).dy,
        greaterThan(tester.getBottomLeft(find.text('first')).dy),
      );
    });

    testWidgets('side by side at 412 px with normal text', (tester) async {
      setLayout(tester, size: const Size(412, 915));
      await _pumpInScaffold(tester, row());
      expect(
        tester.getTopLeft(find.text('first')).dy,
        tester.getTopLeft(find.text('second')).dy,
      );
    });
  });
}

void _noop() {}
