import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../database/app_database.dart';
import '../l10n/app_localizations.dart';
import '../models/product.dart';
import '../providers/auth_provider.dart';
import '../providers/inventory_provider.dart';
import '../providers/product_provider.dart';
import '../theme/app_colors.dart';
import '../theme/inventory_design.dart';
import '../widgets/app_bottom_nav.dart';
import '../widgets/connectivity_banner.dart';
import '../widgets/inventory_switcher_sheet.dart';
import '../widgets/inventory_ui_helpers.dart';
import '../widgets/transfer_stock_sheet.dart';
import 'product_form_screen.dart';
import 'stock_adjust_dialog.dart';
import 'add_location_screen.dart';
import 'manage_locations_screen.dart';
import '../utils/error_text.dart';
import '../constants/permissions.dart';
import '../widgets/side_menu/side_menu_button.dart';

part 'product_list/product_list_widgets.dart';

class ProductListScreen extends ConsumerStatefulWidget {
  const ProductListScreen({super.key});

  @override
  ConsumerState<ProductListScreen> createState() => _ProductListScreenState();
}

class _ProductListScreenState extends ConsumerState<ProductListScreen> {
  AppLocalizations get _l => AppLocalizations.of(context);

  late final TextEditingController _searchController;
  final Set<String> _selected = {}; // multi-select (long press)
  bool get _selecting => _selected.isNotEmpty;

  @override
  void initState() {
    super.initState();
    _searchController = TextEditingController(
      text: ref.read(productSearchQueryProvider),
    );
    // Clear a flag left over from an earlier instance of this screen.
    _publishSelectionMode();
  }

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  void _toggle(String id) {
    setState(() {
      if (!_selected.add(id)) _selected.remove(id);
    });
    _publishSelectionMode();
  }

  void _clearSelection() {
    setState(_selected.clear);
    _publishSelectionMode();
  }

  /// Tells HomeScreen whether multi-select is on, so it can hide the bottom
  /// navigation bar. Deferred because selection can be cleared from a
  /// provider listener while the widget tree is building.
  void _publishSelectionMode() {
    Future.microtask(() {
      if (!mounted) return;
      final flag = ref.read(inventorySelectionActiveProvider.notifier);
      if (flag.state != _selecting) flag.state = _selecting;
    });
  }

  void _navigateToAddProduct() {
    Navigator.of(
      context,
    ).push(MaterialPageRoute(builder: (_) => const ProductFormScreen()));
  }

  void _navigateToEditProduct(Product product) {
    Navigator.of(context).push(
      MaterialPageRoute(builder: (_) => ProductFormScreen(product: product)),
    );
  }

  void _showStockAdjustDialog(Product product) {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (_) => StockAdjustDialog(product: product),
    );
  }

  Future<void> _openTransfer(List<String> productIds) async {
    final ok = await showTransferStockSheet(
      context,
      fromInventoryId: ref.read(currentInventoryIdProvider).valueOrNull,
      productIds: productIds,
    );
    if (ok == true && mounted) _clearSelection();
  }

  Future<void> _openSwitcher() async {
    final result = await showInventorySwitcher(context);
    if (!mounted) return;
    if (result == 'transfer') {
      await _openTransfer(const []);
    } else if (result == 'manage') {
      await Navigator.of(
        context,
      ).push(MaterialPageRoute(builder: (_) => const ManageLocationsScreen()));
    } else if (result == 'add') {
      await Navigator.of(
        context,
      ).push(MaterialPageRoute(builder: (_) => const AddLocationScreen()));
    }
  }

  @override
  Widget build(BuildContext context) {
    // Leaving a location clears any selection (it belonged to that location)
    ref.listen<AsyncValue<String?>>(currentInventoryIdProvider, (prev, next) {
      if (prev?.valueOrNull != next.valueOrNull && _selected.isNotEmpty) {
        _clearSelection();
      }
    });

    final filtered = ref.watch(filteredProductListProvider);
    final all = ref.watch(productListProvider);
    final inventories =
        ref.watch(accessibleInventoriesProvider).valueOrNull ?? [];
    final current = ref.watch(currentInventoryProvider).valueOrNull;
    final isAdmin = ref.watch(isAdminProvider);
    final canEdit = ref.watch(hasPermissionProvider(Permissions.editInventory));
    final totalCount = all.valueOrNull?.length ?? 0;
    final lowCount = all.valueOrNull?.where((p) => p.isLowStock).length ?? 0;
    final query = ref.watch(productSearchQueryProvider);
    // Room for the floating bottom navigation bar drawn over this screen.
    final navInset = navBarBottomInset(context);

    return Scaffold(
      backgroundColor: InvDesign.bg,
      appBar: AppBar(
        leading: sideMenuButton(context),
        title: Text(_l.inventoryTitle),
        actions: [
          _activeBadge(inventories.length),
          // Lines the badge up with the 20px content edge.
          const SizedBox(width: 20),
        ],
      ),
      body: SafeArea(
        bottom: false,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const ConnectivityBanner(),
            // One scroll view for everything below the banner: the location
            // row, pills and summary scroll away, the search stays pinned, and
            // the empty / error / loading states fill whatever space is left
            // (scrolling when it isn't enough, e.g. with the keyboard open).
            Expanded(
              child: RefreshIndicator(
                onRefresh: () async {
                  ref.invalidate(productListProvider);
                  await ref.read(productListProvider.future);
                },
                child: CustomScrollView(
                  physics: const AlwaysScrollableScrollPhysics(),
                  keyboardDismissBehavior:
                      ScrollViewKeyboardDismissBehavior.onDrag,
                  slivers: [
                    SliverToBoxAdapter(child: _warehouseRow(current?.name)),
                    SliverToBoxAdapter(
                      child: _pillRow(inventories, current?.id, isAdmin),
                    ),
                    SliverToBoxAdapter(
                      child: Padding(
                        padding: const EdgeInsets.fromLTRB(20, 8, 20, 0),
                        child: Row(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Expanded(
                              child: _summaryCard(
                                icon: Icons.inventory_2_outlined,
                                iconBg: const Color(0xFFFAF5FF),
                                iconColor: const Color(0xFF7E22CE),
                                label: _l.inventoryTotalItems,
                                value: '$totalCount',
                                valueColor: InvDesign.slate900,
                              ),
                            ),
                            const SizedBox(width: 12),
                            Expanded(
                              child: _summaryCard(
                                icon: Icons.warning_amber_rounded,
                                iconBg: const Color(0xFFFFFBEB),
                                iconColor: const Color(0xFFF59E0B),
                                label: _l.inventoryLowStock,
                                value: '$lowCount',
                                valueColor: lowCount > 0
                                    ? InvDesign.amber600
                                    : InvDesign.slate900,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                    PinnedHeaderSliver(
                      child: ColoredBox(
                        color: InvDesign.bg,
                        child: Padding(
                          padding: const EdgeInsets.fromLTRB(20, 16, 20, 12),
                          child: _searchField(current?.name, query),
                        ),
                      ),
                    ),
                    ...filtered.when(
                      loading: () => const [
                        SliverFillRemaining(
                          hasScrollBody: false,
                          child: Center(child: CircularProgressIndicator()),
                        ),
                      ],
                      error: (e, _) => [
                        _messageSliver([
                          const Icon(
                            Icons.error_outline_rounded,
                            size: 56,
                            color: AppColors.statusError,
                          ),
                          const SizedBox(height: 12),
                          Text(
                            _l.inventoryLoadFailed,
                            style: const TextStyle(
                              fontSize: 16,
                              fontWeight: FontWeight.w700,
                            ),
                          ),
                          const SizedBox(height: 6),
                          Text(
                            errorText(e),
                            textAlign: TextAlign.center,
                            style: const TextStyle(
                              fontSize: 13,
                              color: AppColors.textSecondary,
                            ),
                          ),
                          const SizedBox(height: 16),
                          ElevatedButton.icon(
                            onPressed: () =>
                                ref.invalidate(productListProvider),
                            icon: const Icon(Icons.refresh_rounded),
                            label: Text(_l.commonRetry),
                          ),
                        ]),
                      ],
                      data: (products) {
                        if (products.isEmpty) {
                          return [
                            _messageSliver([
                              Icon(
                                query.isNotEmpty
                                    ? Icons.search_off_rounded
                                    : Icons.inventory_2_outlined,
                                size: 64,
                                color: AppColors.primaryPurple.withValues(
                                  alpha: 0.3,
                                ),
                              ),
                              const SizedBox(height: 12),
                              Text(
                                query.isNotEmpty
                                    ? _l.inventoryNoMatch(query)
                                    : _l.inventoryNoProductsIn(
                                        current?.name ?? _l.posThisLocation,
                                      ),
                                textAlign: TextAlign.center,
                                style: const TextStyle(
                                  fontSize: 16,
                                  fontWeight: FontWeight.w700,
                                ),
                              ),
                              if (query.isEmpty) ...[
                                const SizedBox(height: 6),
                                Text(
                                  canEdit
                                      ? _l.inventoryEmptyHintEditor
                                      : _l.inventoryEmptyHintViewer,
                                  textAlign: TextAlign.center,
                                  style: const TextStyle(
                                    fontSize: 13,
                                    color: AppColors.textSecondary,
                                  ),
                                ),
                              ],
                            ]),
                          ];
                        }
                        return [
                          SliverPadding(
                            padding: EdgeInsets.fromLTRB(
                              20,
                              0,
                              20,
                              110 + navInset,
                            ),
                            sliver: SliverList.builder(
                              itemCount: products.length,
                              itemBuilder: (context, i) {
                                final p = products[i];
                                final id = p.id!;
                                return Padding(
                                  padding: const EdgeInsets.only(bottom: 12),
                                  child: _ProductRow(
                                    product: p,
                                    selecting: _selecting,
                                    selected: _selected.contains(id),
                                    canEdit: canEdit,
                                    onTap: () {
                                      if (_selecting) {
                                        _toggle(id);
                                      } else if (canEdit) {
                                        _navigateToEditProduct(p);
                                      }
                                    },
                                    onLongPress: canEdit
                                        ? () => _toggle(id)
                                        : null,
                                    onAction: () {
                                      // Same condition as the row's "Restock"
                                      // label.
                                      if (p.isLowStock || p.isOutOfStock) {
                                        _showStockAdjustDialog(p);
                                      } else {
                                        _openTransfer([id]);
                                      }
                                    },
                                  ),
                                );
                              },
                            ),
                          ),
                        ];
                      },
                    ),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
      bottomNavigationBar: _selecting ? _selectionBar() : null,
      floatingActionButtonLocation: FloatingActionButtonLocation.endFloat,
      floatingActionButton: (canEdit && !_selecting)
          // lifted so it clears the Settings button owned by HomeScreen
          ? Padding(
              padding: EdgeInsets.only(bottom: 64 + navInset),
              child: _GradientFab(onTap: _navigateToAddProduct),
            )
          : null,
    );
  }

  // ── app bar badge ────────────────────────────────────────────────────────
  Widget _activeBadge(int activeCount) {
    return Center(
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
        decoration: BoxDecoration(
          color: const Color(0xCCF3E8FF),
          borderRadius: BorderRadius.circular(999),
          border: Border.all(color: const Color(0x80E9D5FF)),
        ),
        child: Text(
          _l.inventoryActiveCount(activeCount),
          style: const TextStyle(
            fontSize: 11,
            fontWeight: FontWeight.w600,
            color: Color(0xFF7E22CE),
          ),
        ),
      ),
    );
  }

  // ── warehouse row (below the app bar) ───────────────────────────────────────
  Widget _warehouseRow(String? locationName) {
    return Padding(
      padding: const EdgeInsetsDirectional.fromSTEB(20, 0, 20, 8),
      child: InkWell(
        onTap: _openSwitcher,
        borderRadius: BorderRadius.circular(999),
        child: Container(
          padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
          decoration: BoxDecoration(
            color: const Color(0xCCFFFFFF),
            borderRadius: BorderRadius.circular(999),
            border: Border.all(color: InvDesign.slate200),
          ),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              Container(
                width: 8,
                height: 8,
                decoration: const BoxDecoration(
                  color: Color(0xFF10B981),
                  shape: BoxShape.circle,
                ),
              ),
              const SizedBox(width: 6),
              Flexible(
                child: Text.rich(
                  TextSpan(
                    style: const TextStyle(
                      fontSize: 12,
                      fontWeight: FontWeight.w600,
                      color: InvDesign.slate700,
                    ),
                    children: [
                      TextSpan(text: _l.inventoryWarehouseLabel),
                      TextSpan(
                        text: locationName ?? '—',
                        style: const TextStyle(
                          fontWeight: FontWeight.w700,
                          color: InvDesign.plum,
                        ),
                      ),
                    ],
                  ),
                  overflow: TextOverflow.ellipsis,
                ),
              ),
              const SizedBox(width: 4),
              const Icon(
                Icons.keyboard_arrow_down_rounded,
                size: 16,
                color: InvDesign.slate400,
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _pillRow(
    List<LocalInventory> inventories,
    String? currentId,
    bool isAdmin,
  ) {
    // Height follows the pills' text, so large system text isn't clipped.
    return SingleChildScrollView(
      scrollDirection: Axis.horizontal,
      padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 2),
      child: Row(
        children: [
          // TODO(backend/UI): "All Locations" = combined view across inventories.
          // Comes with the stats/filter phase. Disabled for now.
          _Pill(label: _l.inventoryAllLocations, enabled: false),
          for (final inv in inventories)
            _Pill(
              label: inv.name,
              selected: inv.id == currentId,
              onTap: () => switchInventoryWithConfirm(context, ref, inv),
            ),
          if (isAdmin)
            _Pill(
              label: _l.inventoryAddPill,
              accent: true,
              onTap: () => Navigator.of(context).push(
                MaterialPageRoute(builder: (_) => const AddLocationScreen()),
              ),
            ),
        ],
      ),
    );
  }

  /// A centred message (empty or error state) that fills the space left
  /// under the search field, and scrolls when that space is too short.
  Widget _messageSliver(List<Widget> children) {
    return SliverFillRemaining(
      hasScrollBody: false,
      child: Center(
        child: Padding(
          padding: const EdgeInsets.all(32),
          child: Column(mainAxisSize: MainAxisSize.min, children: children),
        ),
      ),
    );
  }

  static const _summaryLabelStyle = TextStyle(
    fontSize: 12,
    fontWeight: FontWeight.w500,
    color: InvDesign.slate400,
  );

  Widget _summaryCard({
    required IconData icon,
    required Color iconBg,
    required Color iconColor,
    required String label,
    required String value,
    required Color valueColor,
  }) {
    final iconTile = Container(
      width: 44,
      height: 44,
      decoration: BoxDecoration(
        color: iconBg,
        borderRadius: BorderRadius.circular(12),
      ),
      child: Icon(icon, size: 24, color: iconColor),
    );
    Widget texts(CrossAxisAlignment align) => Column(
      crossAxisAlignment: align,
      children: [
        Text(label, style: _summaryLabelStyle),
        // A big count shrinks to fit instead of breaking mid-number.
        FittedBox(
          fit: BoxFit.scaleDown,
          alignment: AlignmentDirectional.centerStart,
          child: Text(
            value,
            maxLines: 1,
            style: TextStyle(
              fontSize: 24,
              fontWeight: FontWeight.w700,
              color: valueColor,
            ),
          ),
        ),
      ],
    );

    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: InvDesign.slate100),
        boxShadow: InvDesign.cardShadow,
      ),
      child: LayoutBuilder(
        builder: (context, constraints) {
          // Icon beside the text when every word of the label fits next to
          // it; otherwise (small phones, large text) the icon goes on top so
          // no word is broken in the middle.
          const iconSpace = 44 + 14;
          final besideFits =
              _longestWordWidth(context, label) <=
              constraints.maxWidth - iconSpace;
          if (besideFits) {
            return Row(
              children: [
                iconTile,
                const SizedBox(width: 14),
                Expanded(child: texts(CrossAxisAlignment.start)),
              ],
            );
          }
          return Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              iconTile,
              const SizedBox(height: 10),
              texts(CrossAxisAlignment.start),
            ],
          );
        },
      ),
    );
  }

  /// Width of the widest word of [label] in the summary label style, at the
  /// current system text size.
  double _longestWordWidth(BuildContext context, String label) {
    final painter = TextPainter(
      textDirection: Directionality.of(context),
      textScaler: MediaQuery.textScalerOf(context),
    );
    final style = DefaultTextStyle.of(context).style.merge(_summaryLabelStyle);
    var widest = 0.0;
    for (final word in label.split(' ')) {
      painter
        ..text = TextSpan(text: word, style: style)
        ..layout();
      if (painter.width > widest) widest = painter.width;
    }
    painter.dispose();
    return widest;
  }

  Widget _searchField(String? locationName, String query) {
    return TextField(
      controller: _searchController,
      onChanged: (v) => ref.read(productSearchQueryProvider.notifier).state = v,
      style: const TextStyle(fontSize: 14, color: InvDesign.slate900),
      decoration: InputDecoration(
        hintText: _l.inventorySearchHint(locationName ?? _l.posThisLocation),
        hintStyle: const TextStyle(fontSize: 14, color: InvDesign.slate400),
        filled: true,
        fillColor: Colors.white,
        contentPadding: const EdgeInsets.symmetric(vertical: 14),
        prefixIcon: const Icon(
          Icons.search_rounded,
          size: 18,
          color: InvDesign.slate400,
        ),
        suffixIcon: query.isNotEmpty
            ? IconButton(
                icon: const Icon(
                  Icons.close_rounded,
                  size: 18,
                  color: InvDesign.slate400,
                ),
                onPressed: () {
                  _searchController.clear();
                  ref.read(productSearchQueryProvider.notifier).state = '';
                },
              )
            // TODO(UI): filter (category, low stock only). Disabled for now.
            : const Opacity(
                opacity: 0.45,
                child: Icon(
                  Icons.filter_alt_outlined,
                  size: 18,
                  color: InvDesign.slate400,
                ),
              ),
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(16),
          borderSide: const BorderSide(color: InvDesign.slate200),
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(16),
          borderSide: const BorderSide(color: InvDesign.slate200),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(16),
          borderSide: const BorderSide(color: Color(0xFFC084FC), width: 2),
        ),
      ),
    );
  }

  Widget _selectionBar() {
    return Container(
      padding: const EdgeInsets.fromLTRB(20, 10, 20, 10),
      decoration: const BoxDecoration(
        color: Colors.white,
        border: Border(top: BorderSide(color: InvDesign.slate200)),
      ),
      child: SafeArea(
        top: false,
        child: Row(
          children: [
            IconButton(
              icon: const Icon(Icons.close_rounded),
              tooltip: _l.inventoryCancelSelection,
              onPressed: _clearSelection,
            ),
            Expanded(
              child: Text(
                _l.inventorySelected(_selected.length),
                style: const TextStyle(
                  fontSize: 15,
                  fontWeight: FontWeight.w700,
                  color: InvDesign.slate900,
                ),
              ),
            ),
            ElevatedButton.icon(
              onPressed: () => _openTransfer(_selected.toList()),
              icon: const Icon(Icons.swap_horiz_rounded, size: 18),
              label: Text(_l.inventoryTransfer),
            ),
          ],
        ),
      ),
    );
  }
}
