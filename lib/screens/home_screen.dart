import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../l10n/app_localizations.dart';
import '../providers/auth_provider.dart';
import '../providers/product_provider.dart';
import '../providers/session_provider.dart';
import '../sync/sync_provider.dart';
import 'customer_list_screen.dart';
import 'dashboard_screen.dart';
import 'pos_screen.dart';
import 'product_list_screen.dart';
import '../utils/error_text.dart';
import '../constants/permissions.dart';
import '../widgets/app_bottom_nav.dart';
import '../widgets/side_menu/side_menu_button.dart';
import '../widgets/side_menu/side_menu_panel.dart';
import '../widgets/side_menu/side_menu_shell.dart';
import '../widgets/startup_loader.dart';

class HomeScreen extends ConsumerStatefulWidget {
  const HomeScreen({super.key});

  @override
  ConsumerState<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends ConsumerState<HomeScreen> {
  int _currentIndex = 0; // Start on Dashboard tab
  bool _isPulling = true;
  String? _pullError;

  @override
  void initState() {
    super.initState();
    // Trigger initial pull on first load
    WidgetsBinding.instance.addPostFrameCallback((_) => _runInitialPull());
  }

  Future<void> _runInitialPull() async {
    final business = ref.read(currentBusinessProvider);
    if (business == null) {
      setState(() => _isPulling = false);
      return;
    }

    try {
      await ref
          .read(sessionActionsProvider)
          .pullInitialDataIfNeeded(business.id);

      // Keep the startup loader up until the logo has been fully written.
      await StartupLoader.waitForMinimum();

      if (mounted) {
        setState(() {
          _isPulling = false;
          _pullError = null;
        });
      }

      // Start the sync orchestrator (connectivity listening + startup sync)
      await ref.read(syncOrchestratorProvider).initialize();
    } catch (e) {
      if (mounted) {
        setState(() {
          _isPulling = false;
          _pullError = errorText(e);
        });
      }
    }
  }

  void _onTabTapped(int index) {
    setState(() => _currentIndex = index);
  }

  @override
  Widget build(BuildContext context) {
    final canViewDashboard = ref.watch(
      hasPermissionProvider(Permissions.viewDashboard),
    );
    final canUsePos = ref.watch(hasPermissionProvider(Permissions.usePos));
    final canViewInventory = ref.watch(
      hasPermissionProvider(Permissions.viewInventory),
    );
    final canManageCustomers = ref.watch(
      hasPermissionProvider(Permissions.manageCustomers),
    );

    final l = AppLocalizations.of(context);
    final tabs = <NavTab>[
      if (canViewDashboard)
        NavTab(
          screen: const DashboardScreen(),
          icon: Icons.dashboard_outlined,
          activeIcon: Icons.dashboard,
          label: l.homeTabDashboard,
        ),
      if (canUsePos)
        NavTab(
          screen: const PosScreen(),
          icon: Icons.point_of_sale_outlined,
          activeIcon: Icons.point_of_sale,
          label: l.homeTabPos,
        ),
      if (canViewInventory)
        NavTab(
          screen: const ProductListScreen(),
          icon: Icons.inventory_2_outlined,
          activeIcon: Icons.inventory_2,
          label: l.homeTabInventory,
        ),
      if (canManageCustomers)
        NavTab(
          screen: const CustomerListScreen(),
          icon: Icons.people_outline,
          activeIcon: Icons.people,
          label: l.homeTabCustomers,
        ),
    ];

    int activeIndex = _currentIndex;
    if (activeIndex >= tabs.length) {
      activeIndex = 0;
    }

    // Inventory multi-select shows its own action bar at the bottom; hide the
    // nav bar meanwhile. Checked against the active tab so a stale flag can
    // never hide the bar on another screen.
    final inventorySelecting =
        ref.watch(inventorySelectionActiveProvider) &&
        tabs.isNotEmpty &&
        tabs[activeIndex].screen is ProductListScreen;
    final showNavBar = tabs.length > 1 && !inventorySelecting;

    // Startup loader (continues the one shown while signing in) during the
    // initial pull
    if (_isPulling) return const StartupLoader();

    // Show error with retry if pull failed
    if (_pullError != null) {
      return Scaffold(
        // Centred when there is room; scrolls when there isn't.
        body: LayoutBuilder(
          builder: (context, constraints) => SingleChildScrollView(
            padding: const EdgeInsets.all(32),
            child: ConstrainedBox(
              constraints: BoxConstraints(
                minHeight: (constraints.maxHeight - 64).clamp(
                  0.0,
                  double.infinity,
                ),
              ),
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Icon(
                    Icons.cloud_off,
                    size: 64,
                    color: Theme.of(context).colorScheme.error,
                  ),
                  const SizedBox(height: 16),
                  Text(
                    l.homeSetupFailed,
                    style: const TextStyle(
                      fontSize: 18,
                      fontWeight: FontWeight.w700,
                    ),
                    textAlign: TextAlign.center,
                  ),
                  const SizedBox(height: 8),
                  Text(
                    _pullError!,
                    style: TextStyle(
                      fontSize: 14,
                      color: Theme.of(
                        context,
                      ).colorScheme.onSurface.withValues(alpha: 0.6),
                    ),
                    textAlign: TextAlign.center,
                  ),
                  const SizedBox(height: 24),
                  ElevatedButton.icon(
                    onPressed: () {
                      setState(() {
                        _isPulling = true;
                        _pullError = null;
                      });
                      _runInitialPull();
                    },
                    icon: const Icon(Icons.refresh),
                    label: Text(l.commonRetry),
                  ),
                ],
              ),
            ),
          ),
        ),
      );
    }

    if (tabs.isEmpty) {
      return SideMenuShell(
        menu: const SideMenuPanel(),
        child: Scaffold(
          appBar: AppBar(
            // Built below the shell, so the button can find it.
            leading: Builder(builder: (context) => sideMenuButton(context)!),
            title: Text(l.homeNoPermissionsTitle),
          ),
          body: Center(
            child: Padding(
              padding: const EdgeInsets.all(32),
              child: Text(l.homeNoPermissionsBody, textAlign: TextAlign.center),
            ),
          ),
        ),
      );
    }

    return SideMenuShell(
      menu: const SideMenuPanel(),
      // Swipe-to-open only on the Dashboard; every tab has its menu button.
      edgeSwipeEnabled: tabs[activeIndex].screen is DashboardScreen,
      child: Scaffold(
        // Content scrolls behind the floating, blurred nav bar; tab screens
        // pad their bottom with navBarBottomInset() so nothing stays hidden.
        extendBody: true,
        body: IndexedStack(
          index: activeIndex,
          children: [for (final tab in tabs) tab.screen],
        ),
        bottomNavigationBar: showNavBar
            ? AppBottomNav(
                tabs: tabs,
                currentIndex: activeIndex,
                onTap: _onTabTapped,
              )
            : null,
      ),
    );
  }
}
