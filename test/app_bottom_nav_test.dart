import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:crm_pos/widgets/app_bottom_nav.dart';

const _tabs = [
  NavTab(
    screen: SizedBox(),
    icon: Icons.dashboard_outlined,
    activeIcon: Icons.dashboard,
    label: 'Dashboard',
  ),
  NavTab(
    screen: SizedBox(),
    icon: Icons.point_of_sale_outlined,
    activeIcon: Icons.point_of_sale,
    label: 'POS',
  ),
  NavTab(
    screen: SizedBox(),
    icon: Icons.inventory_2_outlined,
    activeIcon: Icons.inventory_2,
    label: 'Inventory',
  ),
  NavTab(
    screen: SizedBox(),
    icon: Icons.people_outline,
    activeIcon: Icons.people,
    label: 'Customers',
  ),
];

void main() {
  // Narrow phone with a 3-button system nav bar (largest bottom inset).
  Future<double?> pumpNav(
    WidgetTester tester, {
    required ValueChanged<int> onTap,
  }) async {
    double? inset;
    tester.view.physicalSize = const Size(320, 640);
    tester.view.devicePixelRatio = 1;
    tester.view.padding = const FakeViewPadding(bottom: 48);
    tester.view.viewPadding = const FakeViewPadding(bottom: 48);
    addTearDown(tester.view.reset);

    await tester.pumpWidget(
      MaterialApp(
        home: Scaffold(
          extendBody: true,
          body: Builder(
            builder: (context) {
              inset = navBarBottomInset(context);
              return const SizedBox.expand();
            },
          ),
          bottomNavigationBar: AppBottomNav(
            tabs: _tabs,
            currentIndex: 0,
            onTap: onTap,
          ),
        ),
      ),
    );
    await tester.pumpAndSettle();
    return inset;
  }

  testWidgets('fits 4 tabs on a narrow phone with system nav buttons', (
    tester,
  ) async {
    final taps = <int>[];
    final inset = await pumpNav(tester, onTap: taps.add);

    expect(tester.takeException(), isNull); // no RenderFlex overflow
    // Body content is padded by the bar's full height, system area included.
    expect(inset, AppBottomNav.barHeight + 48);

    await tester.tap(find.bySemanticsLabel('Customers'));
    expect(taps, [3]);
  });
}
