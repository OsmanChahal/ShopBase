import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../providers/auth_provider.dart';
import '../l10n/app_localizations.dart';
import '../providers/inventory_actions_provider.dart';
import '../providers/inventory_provider.dart';
import '../widgets/location_form_widgets.dart';
import '../widgets/transfer_stock_sheet.dart';
import '../widgets/inventory_access_widgets.dart';
import '../utils/error_text.dart';
import '../utils/location_rules.dart';

class EditLocationScreen extends ConsumerStatefulWidget {
  final String inventoryId;
  const EditLocationScreen({super.key, required this.inventoryId});
  @override
  ConsumerState<EditLocationScreen> createState() => _EditLocationScreenState();
}

class _EditLocationScreenState extends ConsumerState<EditLocationScreen> {
  AppLocalizations get _l => AppLocalizations.of(context);

  final _name = TextEditingController();
  final _nameFocus = FocusNode();
  bool _nameInit = false;
  bool _isSaving = false;
  String? _serverError;

  @override
  void dispose() {
    _name.dispose();
    _nameFocus.dispose();
    super.dispose();
  }

  void _quickRename() {
    _nameFocus.requestFocus();
    _name.selection = TextSelection(
      baseOffset: 0,
      extentOffset: _name.text.length,
    );
  }

  Future<void> _save(InventorySummary s) async {
    final messenger = ScaffoldMessenger.of(context);
    final nav = Navigator.of(context);
    setState(() {
      _isSaving = true;
      _serverError = null;
    });
    try {
      await ref
          .read(inventoryActionsProvider)
          .rename(s.inventory.id, _name.text.trim());
      messenger.showSnackBar(SnackBar(content: Text(_l.locationEditRenamed)));
      nav.pop();
    } catch (e) {
      if (!mounted) return;
      setState(() {
        _isSaving = false;
        _serverError = errorText(e);
      });
    }
  }

  Future<void> _archive(InventorySummary s) async {
    final ok = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: Text(_l.locationEditArchiveTitle(s.inventory.name)),
        content: Text(_l.locationEditArchiveBody),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(ctx).pop(false),
            child: Text(_l.commonCancel),
          ),
          TextButton(
            onPressed: () => Navigator.of(ctx).pop(true),
            style: TextButton.styleFrom(foregroundColor: LocDesign.danger),
            child: Text(_l.locationEditArchive),
          ),
        ],
      ),
    );
    if (ok != true || !mounted) return;

    final messenger = ScaffoldMessenger.of(context);
    final nav = Navigator.of(context);
    setState(() => _isSaving = true);
    try {
      await ref
          .read(inventoryActionsProvider)
          .archiveAndClearCartIfCurrent(s.inventory.id);
      messenger.showSnackBar(
        SnackBar(content: Text(_l.locationEditArchived(s.inventory.name))),
      );
      nav.pop();
    } catch (e) {
      if (!mounted) return;
      setState(() => _isSaving = false);
      messenger.showSnackBar(
        SnackBar(content: Text(errorText(e))),
      );
    }
  }

  Future<void> _transferOut() =>
      showTransferStockSheet(context, fromInventoryId: widget.inventoryId);

  @override
  Widget build(BuildContext context) {
    final isAdmin = ref.watch(isAdminProvider);
    final summariesAsync = ref.watch(inventorySummariesProvider);
    final primaryId = ref.watch(primaryInventoryIdProvider).valueOrNull;
    final list = summariesAsync.valueOrNull ?? [];
    final s = list
        .where((x) => x.inventory.id == widget.inventoryId)
        .firstOrNull;

    if (s == null) {
      return Scaffold(
        backgroundColor: LocDesign.surface,
        appBar: locAppBar(
          context,
          title: _l.locationEditTitle,
          subtitle: _l.locationEditSubtitle,
          subtitleColor: LocDesign.muted,
        ),
        body: Center(
          child: summariesAsync.isLoading
              ? const CircularProgressIndicator()
              : Text(_l.locationEditGone),
        ),
      );
    }

    if (!_nameInit) {
      _name.text = s.inventory.name;
      _nameInit = true;
    }

    final isPrimary = s.inventory.id == primaryId;
    final typed = _name.text.trim();
    final nameError = validateLocationName(
      typed,
      list
          .where((x) => x.inventory.id != s.inventory.id)
          .map((x) => x.inventory.name),
      emptyMessage: _l.locationNameRequired,
      l: _l,
    );
    final dirty = typed != s.inventory.name;
    final canSave = isAdmin && dirty && nameError == null && !_isSaving;

    // Archive rules (server enforces the same; primary is a UI-only rule)
    final archiveBlock = archiveBlockReason(
      isPrimary: isPrimary,
      activeLocationCount: list.length,
      allocatedUnits: s.units,
      l: _l,
    );
    final canArchive = isAdmin && archiveBlock == null && !_isSaving;

    final low = s.lowStock;
    final healthColor = low > 0
        ? const Color(0xFFD97706)
        : const Color(0xFF10B981);

    return Scaffold(
      backgroundColor: LocDesign.surface,
      appBar: locAppBar(
        context,
        title: _l.locationEditTitle,
        subtitle: _l.locationEditSubtitle,
        subtitleColor: LocDesign.muted,
      ),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(20, 16, 20, 24),
        children: [
          // ── Summary card (LIVE) ──────────────────────────────────────────
          Container(
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(16),
              border: Border.all(color: LocDesign.purple, width: 2),
            ),
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Container(
                  width: 48,
                  height: 48,
                  decoration: BoxDecoration(
                    color: LocDesign.purple,
                    borderRadius: BorderRadius.circular(16),
                  ),
                  child: const Icon(
                    Icons.apartment_rounded,
                    color: Colors.white,
                    size: 24,
                  ),
                ),
                const SizedBox(width: 14),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        children: [
                          Flexible(
                            child: Text(
                              s.inventory.name,
                              overflow: TextOverflow.ellipsis,
                              style: const TextStyle(
                                fontSize: 16,
                                fontWeight: FontWeight.w700,
                              ),
                            ),
                          ),
                          if (isPrimary) ...[
                            const SizedBox(width: 8),
                            LocBadge(
                              _l.locationSwitchPrimary,
                              bg: LocDesign.purple,
                              fg: Colors.white,
                            ),
                          ],
                        ],
                      ),
                      const SizedBox(height: 4),
                      Text(
                        '${_l.locationSwitchProducts(s.products)}'
                        ' • ${_l.locationEditTotalUnits(s.units)}',
                        style: const TextStyle(
                          fontSize: 12,
                          fontWeight: FontWeight.w500,
                          color: LocDesign.muted,
                        ),
                      ),
                      const SizedBox(height: 8),
                      Wrap(
                        crossAxisAlignment: WrapCrossAlignment.center,
                        spacing: 8,
                        children: [
                          Row(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              Container(
                                width: 8,
                                height: 8,
                                decoration: BoxDecoration(
                                  color: healthColor,
                                  shape: BoxShape.circle,
                                ),
                              ),
                              const SizedBox(width: 6),
                              Flexible(
                                child: Text(
                                  s.products == 0
                                      ? _l.locationSwitchNoStock
                                      : (low > 0
                                            ? _l.locationEditNeedsAttention
                                            : _l.locationSwitchHealthy),
                                  style: TextStyle(
                                    fontSize: 12,
                                    fontWeight: FontWeight.w600,
                                    color: healthColor,
                                  ),
                                ),
                              ),
                            ],
                          ),
                          if (low > 0)
                            LocBadge(
                              _l.locationEditAlerts(low),
                              bg: const Color(0xFFFFFBEB),
                              fg: const Color(0xFFD97706),
                            ),
                        ],
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 20),

          // ── Location profile ─────────────────────────────────────────────
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Expanded(child: _Eyebrow(_l.locationEditProfile)),
              if (isAdmin)
                // Shrinks and wraps when the label meets large text.
                Flexible(
                  child: InkWell(
                    onTap: _quickRename,
                    child: Text(
                      _l.locationEditQuickRename,
                      textAlign: TextAlign.end,
                      style: const TextStyle(
                        fontSize: 11,
                        fontWeight: FontWeight.w600,
                        color: Color(0xFF6D28D9),
                      ),
                    ),
                  ),
                ),
            ],
          ),
          const SizedBox(height: 8),
          _Card(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                LocLabel(_l.locationEditNameLabel),
                TextField(
                  controller: _name,
                  focusNode: _nameFocus,
                  enabled: isAdmin,
                  maxLength: 40,
                  textCapitalization: TextCapitalization.words,
                  // The Save bar sits behind the keyboard: Done saves a
                  // changed, valid name, otherwise it just closes the keyboard.
                  textInputAction: TextInputAction.done,
                  onSubmitted: (_) {
                    if (canSave) _save(s);
                  },
                  buildCounter:
                      (
                        _, {
                        required currentLength,
                        required isFocused,
                        maxLength,
                      }) => null,
                  onChanged: (_) => setState(() => _serverError = null),
                  style: const TextStyle(
                    fontSize: 14,
                    fontWeight: FontWeight.w600,
                  ),
                  decoration:
                      locInput(
                        _l.locationEditNameHint,
                        error: dirty
                            ? (nameError ?? _serverError)
                            : _serverError,
                      ).copyWith(
                        suffixIcon: const Icon(
                          Icons.edit_outlined,
                          size: 18,
                          color: Color(0xFF94A3B8),
                        ),
                      ),
                ),
                const SizedBox(height: 14),
                Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    // TODO(backend): facility type column.
                    Expanded(
                      child: ComingSoon(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            LocLabel(_l.locationEditType),
                            _FakeField(
                              _l.locationAddTypeHub,
                              trailing: Icons.keyboard_arrow_down_rounded,
                            ),
                          ],
                        ),
                      ),
                    ),
                    const SizedBox(width: 12),
                    // TODO(backend): identifier code (WH-001) sequence column.
                    Expanded(
                      child: ComingSoon(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            LocLabel(_l.locationEditCode),
                            const _FakeField(
                              'WH-—',
                              mono: true,
                              readOnly: true,
                            ),
                          ],
                        ),
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
          const SizedBox(height: 20),
          if (isAdmin) ...[
            _Eyebrow(_l.locationFormStaffAccess),
            const SizedBox(height: 8),
            _Card(
              child: InventoryStaffAccessSection(inventoryId: s.inventory.id),
            ),
            const SizedBox(height: 20),
          ],
          // ── Address & operations (DISABLED) ──────────────────────────────
          // TODO(backend): physical address + operations manager columns.
          _Eyebrow(_l.locationEditAddress),
          const SizedBox(height: 8),
          ComingSoon(
            message: _l.locationFormAddressSoon,
            child: _Card(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  LocLabel(_l.locationEditStorage),
                  _FakeField(
                    _l.locationEditStorageHint,
                    leading: Icons.place_outlined,
                  ),
                  const SizedBox(height: 14),
                  LocLabel(_l.locationEditOpsManager),
                  _FakeField(
                    _l.locationEditOpsManagerHint,
                    leading: Icons.person_outline_rounded,
                  ),
                ],
              ),
            ),
          ),
          const SizedBox(height: 20),

          // ── Rules & alerts (DISABLED) ────────────────────────────────────
          _Eyebrow(_l.locationEditRules),
          const SizedBox(height: 8),
          _Card(
            child: Column(
              children: [
                // TODO(backend): per-location default threshold column.
                ComingSoon(
                  child: Row(
                    children: [
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              _l.locationEditDefaultAlert,
                              style: const TextStyle(
                                fontSize: 12,
                                fontWeight: FontWeight.w600,
                              ),
                            ),
                            Text(
                              _l.locationEditDefaultAlertSub,
                              style: const TextStyle(
                                fontSize: 11,
                                color: LocDesign.muted,
                              ),
                            ),
                          ],
                        ),
                      ),
                      LocBadge(
                        _l.locationFormUnitsBadge(15),
                        bg: const Color(0xFFF1F5F9),
                        fg: LocDesign.ink,
                      ),
                    ],
                  ),
                ),
                const Divider(height: 28, color: Color(0xFFF1F5F9)),
                // TODO(backend): POS is per staff member (can_pos).
                ComingSoon(
                  child: LocToggleRow(
                    title: _l.locationEditPosTerminal,
                    subtitle: _l.locationEditPosTerminalSub,
                    value: false,
                  ),
                ),
                const Divider(height: 28, color: Color(0xFFF1F5F9)),
                // TODO(backend): push notifications are not built.
                ComingSoon(
                  child: LocToggleRow(
                    title: _l.locationEditRestock,
                    subtitle: _l.locationEditRestockSub,
                    value: true,
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 20),

          // ── Governance (LIVE) ────────────────────────────────────────────
          _Eyebrow(_l.locationEditGovernance),
          const SizedBox(height: 8),
          Container(
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              color: const Color(0x80FFF1F2),
              borderRadius: BorderRadius.circular(16),
              border: Border.all(color: const Color(0xCCFECDD3)),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Icon(
                      Icons.warning_amber_rounded,
                      size: 20,
                      color: Color(0xFFF43F5E),
                    ),
                    const SizedBox(width: 10),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            _l.locationEditArchiveHeader,
                            style: const TextStyle(
                              fontSize: 12,
                              fontWeight: FontWeight.w700,
                              color: Color(0xFF4C0519),
                            ),
                          ),
                          const SizedBox(height: 2),
                          Text(
                            archiveBlock ?? _l.locationEditArchiveHint,
                            style: const TextStyle(
                              fontSize: 11,
                              height: 1.4,
                              color: Color(0xE6BE123C),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
                if (isAdmin) ...[
                  const SizedBox(height: 12),
                  // Wraps onto two lines on narrow phones.
                  Wrap(
                    alignment: WrapAlignment.end,
                    spacing: 8,
                    runSpacing: 8,
                    children: [
                      if (s.units > 0)
                        _SmallButton(
                          _l.locationEditTransferFirst,
                          onTap: _isSaving ? null : _transferOut,
                          danger: true,
                        ),
                      _SmallButton(
                        _l.locationEditArchiveButton,
                        onTap: canArchive ? () => _archive(s) : null,
                      ),
                    ],
                  ),
                ],
              ],
            ),
          ),
        ],
      ),
      bottomNavigationBar: Container(
        padding: const EdgeInsets.fromLTRB(16, 12, 16, 8),
        decoration: const BoxDecoration(
          color: Colors.white,
          border: Border(top: BorderSide(color: Color(0xFFE2E8F0))),
        ),
        child: SafeArea(
          top: false,
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              LocPrimaryButton(
                label: _l.locationEditSave,
                icon: Icons.check_rounded,
                gradient: false,
                loading: _isSaving,
                onTap: canSave ? () => _save(s) : null,
              ),
              const SizedBox(height: 10),
              SizedBox(
                width: double.infinity,
                child: OutlinedButton.icon(
                  onPressed: (s.units > 0 && !_isSaving) ? _transferOut : null,
                  icon: const Icon(
                    Icons.swap_horiz_rounded,
                    size: 16,
                    color: LocDesign.purple,
                  ),
                  label: Text(
                    _l.locationEditTransferOut(s.inventory.name),
                    overflow: TextOverflow.ellipsis,
                    style: const TextStyle(
                      fontSize: 12,
                      fontWeight: FontWeight.w600,
                      color: Color(0xFF334155),
                    ),
                  ),
                  style: OutlinedButton.styleFrom(
                    minimumSize: const Size.fromHeight(44),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(12),
                    ),
                    side: const BorderSide(color: Color(0xFFE2E8F0)),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _Eyebrow extends StatelessWidget {
  final String text;
  const _Eyebrow(this.text);
  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.symmetric(horizontal: 4),
    child: Text(
      text.toUpperCase(),
      style: const TextStyle(
        fontSize: 12,
        fontWeight: FontWeight.w700,
        letterSpacing: 0.8,
        color: Color(0xFF64748B),
      ),
    ),
  );
}

class _Card extends StatelessWidget {
  final Widget child;
  const _Card({required this.child});
  @override
  Widget build(BuildContext context) => Container(
    width: double.infinity,
    padding: const EdgeInsets.all(16),
    decoration: BoxDecoration(
      color: Colors.white,
      borderRadius: BorderRadius.circular(16),
      border: Border.all(color: const Color(0xFFE2E8F0)),
      boxShadow: const [
        BoxShadow(
          color: Color(0x0A000000),
          blurRadius: 10,
          offset: Offset(0, 2),
        ),
      ],
    ),
    child: child,
  );
}

/// Look-alike field used only for disabled placeholders.
class _FakeField extends StatelessWidget {
  final String text;
  final IconData? leading;
  final IconData? trailing;
  final bool mono;
  final bool readOnly;
  const _FakeField(
    this.text, {
    this.leading,
    this.trailing,
    this.mono = false,
    this.readOnly = false,
  });
  @override
  Widget build(BuildContext context) => Container(
    padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 12),
    decoration: BoxDecoration(
      color: readOnly ? const Color(0xFFF1F5F9) : const Color(0xFFF8FAFC),
      borderRadius: BorderRadius.circular(12),
      border: Border.all(color: const Color(0xFFE2E8F0)),
    ),
    child: Row(
      children: [
        if (leading != null) ...[
          Icon(leading, size: 16, color: const Color(0xFF6D28D9)),
          const SizedBox(width: 8),
        ],
        Expanded(
          child: Text(
            text,
            overflow: TextOverflow.ellipsis,
            style: TextStyle(
              fontSize: 13,
              fontWeight: FontWeight.w600,
              fontFamily: mono ? 'monospace' : null,
              color: const Color(0xFF334155),
            ),
          ),
        ),
        if (trailing != null)
          Icon(trailing, size: 18, color: const Color(0xFF94A3B8)),
      ],
    ),
  );
}

class _SmallButton extends StatelessWidget {
  final String label;
  final VoidCallback? onTap;
  final bool danger;
  const _SmallButton(this.label, {required this.onTap, this.danger = false});
  @override
  Widget build(BuildContext context) {
    final enabled = onTap != null;
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(12),
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
        decoration: BoxDecoration(
          color: !enabled
              ? const Color(0xFFF1F5F9)
              : (danger ? const Color(0xB3FFE4E6) : const Color(0xFFFFE4E6)),
          borderRadius: BorderRadius.circular(12),
          border: Border.all(
            color: enabled ? const Color(0xFFFECDD3) : Colors.transparent,
          ),
        ),
        child: Text(
          label,
          style: TextStyle(
            fontSize: 12,
            fontWeight: FontWeight.w600,
            color: enabled ? const Color(0xFFBE123C) : const Color(0xFF94A3B8),
          ),
        ),
      ),
    );
  }
}
