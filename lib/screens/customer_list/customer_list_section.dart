part of '../customer_list_screen.dart';

// ═══════════════════════════════════════════════════════════════════
// CUSTOMER LIST SECTION
// ═══════════════════════════════════════════════════════════════════

class _CustomerListSection extends ConsumerWidget {
  final TextEditingController searchController;
  final VoidCallback onAdd;
  final void Function(Customer) onTapCustomer;

  const _CustomerListSection({
    required this.searchController,
    required this.onAdd,
    required this.onTapCustomer,
  });

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final filteredCustomersAsync = ref.watch(filteredCustomerListProvider);
    final totalCustomersAsync = ref.watch(customerListProvider);

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const ConnectivityBanner(),

        // One scroll view for everything below the banner: the search stays
        // pinned, the count scrolls away, and the empty / error / loading
        // states fill whatever space is left (scrolling when it isn't
        // enough, e.g. with the keyboard open).
        Expanded(
          child: RefreshIndicator(
            onRefresh: () async {
              ref.invalidate(customerListProvider);
              await ref.read(customerListProvider.future);
            },
            child: CustomScrollView(
              physics: const AlwaysScrollableScrollPhysics(),
              keyboardDismissBehavior:
                  ScrollViewKeyboardDismissBehavior.onDrag,
              slivers: [
                // Search bar
                PinnedHeaderSliver(
                  child: ColoredBox(
                    color: AppColors.screenBackground,
                    child: Padding(
                      padding: const EdgeInsets.fromLTRB(16, 12, 16, 8),
                      child: AppSearchBar(
                        controller: searchController,
                        hintText: 'Search by name or phone...',
                        onChanged: (val) {
                          ref.read(customerSearchQueryProvider.notifier).state =
                              val;
                        },
                        onClear: () {
                          ref.read(customerSearchQueryProvider.notifier).state =
                              '';
                        },
                      ),
                    ),
                  ),
                ),

                // Total customer count subtitle
                SliverToBoxAdapter(
                  child: totalCustomersAsync.when(
                    data: (allCustomers) => Padding(
                      padding:
                          const EdgeInsets.symmetric(horizontal: 20, vertical: 4),
                      child: Text(
                        '${allCustomers.length} total customer${allCustomers.length == 1 ? '' : 's'}',
                        style: const TextStyle(
                          fontSize: 12,
                          fontWeight: FontWeight.w600,
                          color: AppColors.textSecondary,
                        ),
                      ),
                    ),
                    loading: () => const SizedBox.shrink(),
                    error: (_, _) => const SizedBox.shrink(),
                  ),
                ),

                // Customer list
                ...filteredCustomersAsync.when(
                  loading: () => const [
                    SliverFillRemaining(
                      hasScrollBody: false,
                      child: Center(child: CircularProgressIndicator()),
                    ),
                  ],
                  error: (error, _) => [
                    _messageSliver([
                      const Icon(Icons.error_outline_rounded,
                          size: 56, color: AppColors.statusError),
                      const SizedBox(height: 16),
                      const Text(
                        'Failed to load customers',
                        textAlign: TextAlign.center,
                        style: TextStyle(
                            fontSize: 16,
                            fontWeight: FontWeight.w700,
                            color: AppColors.textPrimary),
                      ),
                      const SizedBox(height: 8),
                      Text(
                        errorText(error),
                        style: const TextStyle(
                            fontSize: 13, color: AppColors.textSecondary),
                        textAlign: TextAlign.center,
                      ),
                      const SizedBox(height: 24),
                      ElevatedButton.icon(
                        onPressed: () => ref.invalidate(customerListProvider),
                        icon: const Icon(Icons.refresh_rounded),
                        label: const Text('Retry'),
                      ),
                    ]),
                  ],
                  data: (customers) {
                    if (customers.isEmpty) {
                      final query = ref.watch(customerSearchQueryProvider);
                      if (query.isNotEmpty) {
                        return [
                          _messageSliver([
                            const Icon(Icons.search_off_rounded,
                                size: 56, color: AppColors.inactiveGray),
                            const SizedBox(height: 12),
                            Text(
                              'No customers match "$query"',
                              textAlign: TextAlign.center,
                              style: const TextStyle(
                                  fontSize: 14,
                                  color: AppColors.textSecondary),
                            ),
                          ]),
                        ];
                      }

                      return [
                        _messageSliver([
                          Icon(
                            Icons.people_outline_rounded,
                            size: 72,
                            color:
                                AppColors.primaryPurple.withValues(alpha: 0.3),
                          ),
                          const SizedBox(height: 16),
                          const Text(
                            'No customers yet',
                            textAlign: TextAlign.center,
                            style: TextStyle(
                              fontSize: 18,
                              fontWeight: FontWeight.w700,
                              color: AppColors.textPrimary,
                            ),
                          ),
                          const SizedBox(height: 8),
                          const Text(
                            'Tap + to add your first customer',
                            textAlign: TextAlign.center,
                            style: TextStyle(
                              fontSize: 14,
                              color: AppColors.textSecondary,
                            ),
                          ),
                        ]),
                      ];
                    }

                    return [
                      SliverPadding(
                        padding: EdgeInsets.only(
                          bottom: 90 + navBarBottomInset(context),
                        ),
                        sliver: SliverList.builder(
                          itemCount: customers.length,
                          itemBuilder: (context, index) {
                            final customer = customers[index];
                            return _CustomerRowItem(
                              customer: customer,
                              onTap: () => onTapCustomer(customer),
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
}

class _CustomerRowItem extends ConsumerWidget {
  final Customer customer;
  final VoidCallback onTap;

  const _CustomerRowItem({required this.customer, required this.onTap});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final orderCountAsync =
        ref.watch(_customerMonthlyOrderCountProvider(customer.id));

    final badge = orderCountAsync.when(
      data: (count) => StatBadge.purple(
        label: '$count order${count == 1 ? '' : 's'}',
        icon: Icons.shopping_bag_outlined,
      ),
      loading: () => StatBadge.purple(label: '...'),
      error: (_, _) => null,
    );

    return CustomerListTile(
      customer: customer,
      trailingBadge: badge,
      onTap: onTap,
    );
  }
}
