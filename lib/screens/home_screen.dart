import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../providers/auth_provider.dart';
import '../providers/product_provider.dart';
import '../providers/session_provider.dart';
import '../sync/sync_provider.dart';
import 'customer_list_screen.dart';
import 'dashboard_screen.dart';
import 'pos_screen.dart';
import 'product_list_screen.dart';
import 'settings_sheet.dart';
import '../utils/error_text.dart';
import '../constants/permissions.dart';
import '../widgets/app_bottom_nav.dart';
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

  void _openSettings() {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (_) => const SettingsSheet(),
    );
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

    final tabs = <NavTab>[
      if (canViewDashboard)
        const NavTab(
          screen: DashboardScreen(),
          icon: Icons.dashboard_outlined,
          activeIcon: Icons.dashboard,
          label: 'Dashboard',
        ),
      if (canUsePos)
        const NavTab(
          screen: PosScreen(),
          icon: Icons.point_of_sale_outlined,
          activeIcon: Icons.point_of_sale,
          label: 'POS',
        ),
      if (canViewInventory)
        const NavTab(
          screen: ProductListScreen(),
          icon: Icons.inventory_2_outlined,
          activeIcon: Icons.inventory_2,
          label: 'Inventory',
        ),
      if (canManageCustomers)
        const NavTab(
          screen: CustomerListScreen(),
          icon: Icons.people_outline,
          activeIcon: Icons.people,
          label: 'Customers',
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
                  const Text(
                    'Failed to set up local database',
                    style: TextStyle(fontSize: 18, fontWeight: FontWeight.w700),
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
                    label: const Text('Retry'),
                  ),
                ],
              ),
            ),
          ),
        ),
      );
    }

    if (tabs.isEmpty) {
      return Scaffold(
        appBar: AppBar(title: const Text('No Permissions')),
        body: const Center(
          child: Padding(
            padding: EdgeInsets.all(32),
            child: Text(
              'Your staff account has no active permissions assigned. Please ask your administrator to grant you access.',
              textAlign: TextAlign.center,
            ),
          ),
        ),
        floatingActionButton: FloatingActionButton.small(
          onPressed: _openSettings,
          tooltip: 'Settings',
          heroTag: 'settings',
          child: const Icon(Icons.settings, size: 20),
        ),
      );
    }

    return Scaffold(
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
      floatingActionButton: FloatingActionButton.small(
        onPressed: _openSettings,
        tooltip: 'Settings',
        heroTag: 'settings',
        child: const Icon(Icons.settings, size: 20),
      ),
    );
  }
}
