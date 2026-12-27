part of '../cart_panel.dart';

/// Connect with Customer section for POS sales — extended with inline tag management.
class _CustomerPickerSection extends ConsumerWidget {
  final ThemeData theme;

  const _CustomerPickerSection({required this.theme});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final selectedName = ref.watch(selectedCustomerNameProvider);
    final selectedId = ref.watch(selectedCustomerIdProvider);

    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: theme.colorScheme.primary.withValues(alpha: 0.04),
        borderRadius: BorderRadius.circular(10),
        border: Border.all(
          color: selectedId != null
              ? theme.colorScheme.primary.withValues(alpha: 0.4)
              : theme.colorScheme.outlineVariant.withValues(alpha: 0.5),
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Icon(Icons.person_outline,
                  size: 16,
                  color: theme.colorScheme.onSurface.withValues(alpha: 0.6)),
              const SizedBox(width: 6),
              Expanded(
                child: Text(
                  AppLocalizations.of(context).customerPickerConnect,
                  style: theme.textTheme.labelSmall?.copyWith(
                    color: theme.colorScheme.onSurface.withValues(alpha: 0.7),
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 8),
          if (selectedId != null && selectedName != null) ...[
            Row(
              children: [
                Expanded(
                  child: Chip(
                    label: Text(
                      selectedName,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                    ),
                    avatar: CircleAvatar(
                      radius: 12,
                      backgroundColor:
                          theme.colorScheme.primary.withValues(alpha: 0.1),
                      child: Text(
                        selectedName.isNotEmpty
                            ? selectedName[0].toUpperCase()
                            : '?',
                        style: TextStyle(
                          fontSize: 10,
                          fontWeight: FontWeight.w700,
                          color: theme.colorScheme.primary,
                        ),
                      ),
                    ),
                    deleteIcon: const Icon(Icons.close, size: 16),
                    onDeleted: () {
                      ref.read(selectedCustomerIdProvider.notifier).state =
                          null;
                      ref.read(selectedCustomerNameProvider.notifier).state =
                          null;
                    },
                  ),
                ),
                TextButton(
                  onPressed: () => _showCustomerPicker(context, ref),
                  child: Text(
                      AppLocalizations.of(context).customerPickerChange),
                ),
              ],
            ),
            // ── Inline tag management for the selected customer (online-only) ──
            if (ref.watch(isOnlineProvider))
              _InlineCustomerTags(
                customerId: selectedId,
                theme: theme,
              ),
          ] else
            SizedBox(
              width: double.infinity,
              child: OutlinedButton.icon(
                onPressed: () => _showCustomerPicker(context, ref),
                icon: const Icon(Icons.person_search, size: 18),
                label: Text(
                    AppLocalizations.of(context).customerPickerConnectButton),
                style: OutlinedButton.styleFrom(
                  foregroundColor: theme.colorScheme.primary,
                ),
              ),
            ),
        ],
      ),
    );
  }

  void _showCustomerPicker(BuildContext context, WidgetRef ref) {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (ctx) {
        return _CustomerSearchSheet(
          onSelect: (customer) {
            ref.read(selectedCustomerIdProvider.notifier).state = customer.id;
            ref.read(selectedCustomerNameProvider.notifier).state =
                customer.name;
            Navigator.of(ctx).pop();
          },
        );
      },
    );
  }
}

/// Bottom sheet for searching and selecting a customer, with an inline "Add New Customer" button.
class _CustomerSearchSheet extends ConsumerStatefulWidget {
  final void Function(Customer) onSelect;

  const _CustomerSearchSheet({
    required this.onSelect,
  });

  @override
  ConsumerState<_CustomerSearchSheet> createState() =>
      _CustomerSearchSheetState();
}

class _CustomerSearchSheetState
    extends ConsumerState<_CustomerSearchSheet> {
  String _query = '';

  /// Lightweight inline customer creation for POS — writes to local DB + enqueues.
  void _showInlineCustomerDialog(BuildContext context) {
    showDialog(
      context: context,
      builder: (_) => _InlineCustomerDialog(
        onCreated: (customer) {
          if (mounted) widget.onSelect(customer);
        },
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final l = AppLocalizations.of(context);
    final customersAsync = ref.watch(customerListProvider);
    final sheetColor = theme.bottomSheetTheme.modalBackgroundColor ??
        theme.bottomSheetTheme.backgroundColor ??
        theme.colorScheme.surfaceContainerLow;

    // Sit above the keyboard, so the search field and results stay visible.
    return Padding(
      padding: EdgeInsets.only(bottom: MediaQuery.viewInsetsOf(context).bottom),
      child: DraggableScrollableSheet(
        initialChildSize: 0.65,
        maxChildSize: 0.9,
        minChildSize: 0.3,
        expand: false,
        builder: (_, scrollController) {
          return CustomScrollView(
            controller: scrollController,
            keyboardDismissBehavior: ScrollViewKeyboardDismissBehavior.onDrag,
            slivers: [
              SliverPadding(
                padding: const EdgeInsets.fromLTRB(16, 16, 16, 0),
                sliver: SliverToBoxAdapter(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Center(
                        child: Container(
                          width: 40,
                          height: 4,
                          decoration: BoxDecoration(
                            color: theme.colorScheme.onSurface
                                .withValues(alpha: 0.2),
                            borderRadius: BorderRadius.circular(2),
                          ),
                        ),
                      ),
                      const SizedBox(height: 12),
                      // "Add New" moves under the title when it doesn't fit.
                      SizedBox(
                        width: double.infinity,
                        child: Wrap(
                          alignment: WrapAlignment.spaceBetween,
                          crossAxisAlignment: WrapCrossAlignment.center,
                          children: [
                            Text(
                              l.customerPickerTitle,
                              style: theme.textTheme.titleLarge?.copyWith(
                                fontWeight: FontWeight.w700,
                              ),
                            ),
                            TextButton.icon(
                              onPressed: () =>
                                  _showInlineCustomerDialog(context),
                              icon:
                                  const Icon(Icons.person_add_alt_1, size: 18),
                              label: Text(l.customerPickerAddNew),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),
              ),
              // The search stays at the top while the results scroll.
              PinnedHeaderSliver(
                child: ColoredBox(
                  color: sheetColor,
                  child: Padding(
                    padding: const EdgeInsets.fromLTRB(16, 8, 16, 8),
                    child: TextField(
                      autofocus: true,
                      onChanged: (val) => setState(() => _query = val),
                      decoration: InputDecoration(
                        hintText: l.customerPickerSearchHint,
                        prefixIcon: const Icon(Icons.search),
                      ),
                    ),
                  ),
                ),
              ),
              ...customersAsync.when(
                loading: () => [
                  const SliverFillRemaining(
                    hasScrollBody: false,
                    child: Center(child: CircularProgressIndicator()),
                  ),
                ],
                error: (err, _) => [
                  _messageSliver([
                    Text(
                      l.customerPickerLoadFailed('$err'),
                      textAlign: TextAlign.center,
                    ),
                  ]),
                ],
                data: (customers) {
                  final filtered = customers
                      .where((c) => customerMatchesQuery(c, _query))
                      .toList();

                  if (filtered.isEmpty) {
                    return [
                      _messageSliver([
                        Text(
                          l.customerPickerNoneFound,
                          textAlign: TextAlign.center,
                          style: theme.textTheme.bodyMedium?.copyWith(
                            color: theme.colorScheme.onSurface
                                .withValues(alpha: 0.5),
                          ),
                        ),
                        const SizedBox(height: 12),
                        ElevatedButton.icon(
                          onPressed: () => _showInlineCustomerDialog(context),
                          icon: const Icon(Icons.person_add, size: 18),
                          label: Text(l.customerPickerCreate),
                        ),
                      ]),
                    ];
                  }

                  return [
                    SliverPadding(
                      padding: const EdgeInsets.symmetric(horizontal: 16),
                      sliver: SliverList.builder(
                        itemCount: filtered.length,
                        itemBuilder: (_, i) {
                          final c = filtered[i];
                          return ListTile(
                            leading: CircleAvatar(
                              radius: 18,
                              backgroundColor: theme.colorScheme.primary
                                  .withValues(alpha: 0.1),
                              child: Text(
                                c.name.isNotEmpty
                                    ? c.name[0].toUpperCase()
                                    : '?',
                                style: TextStyle(
                                  fontWeight: FontWeight.w700,
                                  color: theme.colorScheme.primary,
                                ),
                              ),
                            ),
                            title: Text(
                              c.name,
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                            ),
                            subtitle: c.phone != null && c.phone!.isNotEmpty
                                ? Text(
                                    c.phone!,
                                    maxLines: 1,
                                    overflow: TextOverflow.ellipsis,
                                  )
                                : null,
                            onTap: () => widget.onSelect(c),
                          );
                        },
                      ),
                    ),
                  ];
                },
              ),
            ],
          );
        },
      ),
    );
  }

  /// A centred message that fills the space under the search and scrolls
  /// when there isn't enough of it.
  Widget _messageSliver(List<Widget> children) {
    return SliverFillRemaining(
      hasScrollBody: false,
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Center(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: children,
          ),
        ),
      ),
    );
  }
}

/// "Add Customer" dialog used from the POS customer search. Owns its text
/// controllers, and saves the phone in the same international format as
/// [CustomerFormScreen] (via [IntlPhoneField], defaulting to Lebanon).
class _InlineCustomerDialog extends ConsumerStatefulWidget {
  final void Function(Customer) onCreated;

  const _InlineCustomerDialog({required this.onCreated});

  @override
  ConsumerState<_InlineCustomerDialog> createState() =>
      _InlineCustomerDialogState();
}

class _InlineCustomerDialogState extends ConsumerState<_InlineCustomerDialog> {
  final _nameController = TextEditingController();
  final _phoneController = TextEditingController();

  /// Full international number (e.g. "+96170123456"), or null when no
  /// digits have been entered.
  String? _completePhoneNumber;

  @override
  void dispose() {
    _nameController.dispose();
    _phoneController.dispose();
    super.dispose();
  }

  Future<void> _add() async {
    final name = _nameController.text.trim();
    if (name.isEmpty) return;

    final business = ref.read(currentBusinessProvider);
    if (business == null) return;

    try {
      final customer = await ref.read(customerActionsProvider).addCustomer(
            businessId: business.id,
            name: name,
            phone: _completePhoneNumber,
          );
      if (!mounted) return;
      Navigator.of(context).pop();
      widget.onCreated(customer);
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text(errorText(e))),
        );
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    // On small phones, narrower side margins leave the phone field's
    // country button room at large text sizes.
    final narrow = MediaQuery.sizeOf(context).width < 360;
    return AlertDialog(
      scrollable: true,
      insetPadding: narrow
          ? const EdgeInsets.symmetric(horizontal: 16, vertical: 24)
          : null,
      title: Text(l.customerPickerAddTitle),
      content: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          TextField(
            controller: _nameController,
            decoration: InputDecoration(
              labelText: l.customerPickerName,
              prefixIcon: const Icon(Icons.person_outline),
            ),
            autofocus: true,
            textCapitalization: TextCapitalization.words,
          ),
          const SizedBox(height: 12),
          Directionality(
            // Phone numbers read left-to-right, country code first,
            // also in Arabic.
            textDirection: TextDirection.ltr,
            child: IntlPhoneField(
              controller: _phoneController,
              initialCountryCode: 'LB',
              decoration: InputDecoration(
                labelText: l.customerPickerPhone,
              ),
              invalidNumberMessage: l.customerPickerInvalidPhone,
              onChanged: (phone) {
                _completePhoneNumber =
                    phone.number.trim().isEmpty ? null : phone.completeNumber;
              },
            ),
          ),
        ],
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.of(context).pop(),
          child: Text(l.commonCancel),
        ),
        FilledButton(
          onPressed: _add,
          child: Text(l.commonAdd),
        ),
      ],
    );
  }
}
