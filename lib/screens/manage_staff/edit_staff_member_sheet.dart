part of '../manage_staff_screen.dart';

class _EditStaffMemberSheet extends ConsumerStatefulWidget {
  final BusinessMember member;
  const _EditStaffMemberSheet({required this.member});

  @override
  ConsumerState<_EditStaffMemberSheet> createState() =>
      _EditStaffMemberSheetState();
}

class _EditStaffMemberSheetState extends ConsumerState<_EditStaffMemberSheet> {
  late Map<String, bool> _permissions;
  bool _isSaving = false;

  final Map<String, String> _permissionLabels = Permissions.shortLabels;

  AppLocalizations get _l => AppLocalizations.of(context);

  @override
  void initState() {
    super.initState();
    _permissions = Map<String, bool>.from(widget.member.permissions);
    for (final key in _permissionLabels.keys) {
      _permissions.putIfAbsent(key, () => false);
    }
  }

  Future<void> _savePermissions() async {
    setState(() => _isSaving = true);
    final l = _l;
    try {
      await ref
          .read(staffServiceProvider)
          .updateMemberPermissions(widget.member.id, _permissions);
      ref.invalidate(staffMembersProvider);
      if (mounted) {
        Navigator.pop(context);
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(l.staffEditSaved),
            backgroundColor: AppColors.statusSuccess,
          ),
        );
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(l.staffEditSaveFailed(errorText(e))),
            backgroundColor: AppColors.statusError,
          ),
        );
      }
    } finally {
      if (mounted) setState(() => _isSaving = false);
    }
  }

  Future<void> _toggleStatus() async {
    final newStatus = widget.member.status == 'active' ? 'inactive' : 'active';
    final deactivate = newStatus == 'inactive';
    final l = _l;

    final confirm = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: Text(
          deactivate ? l.staffEditDeactivateTitle : l.staffEditReactivateTitle,
        ),
        content: Text(
          deactivate ? l.staffEditDeactivateBody : l.staffEditReactivateBody,
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx, false),
            child: Text(l.commonCancel),
          ),
          TextButton(
            onPressed: () => Navigator.pop(ctx, true),
            child: Text(
              deactivate ? l.staffEditDeactivate : l.staffEditReactivate,
              style: TextStyle(
                color: newStatus == 'inactive'
                    ? AppColors.statusError
                    : AppColors.statusSuccess,
              ),
            ),
          ),
        ],
      ),
    );
    if (confirm != true) return;

    setState(() => _isSaving = true);
    try {
      await ref
          .read(staffServiceProvider)
          .updateMemberStatus(widget.member.id, newStatus);
      ref.invalidate(staffMembersProvider);
      if (mounted) {
        Navigator.pop(context);
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(l.staffEditNowStatus(staffStatusLabel(l, newStatus))),
            backgroundColor: AppColors.statusSuccess,
          ),
        );
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(l.staffEditStatusFailed(errorText(e))),
            backgroundColor: AppColors.statusError,
          ),
        );
      }
    } finally {
      if (mounted) setState(() => _isSaving = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final isInactive = widget.member.status == 'inactive';

    return Container(
      height: MediaQuery.of(context).size.height * 0.85,
      decoration: const BoxDecoration(
        color: AppColors.baseWhite,
        borderRadius: BorderRadius.vertical(top: Radius.circular(25)),
      ),
      // Its own Material, so the checkboxes' tap ripples show above the
      // white background.
      child: Material(
        type: MaterialType.transparency,
        child: Column(
          children: [
            const SizedBox(height: 12),
            Center(
              child: Container(
                width: 40,
                height: 4,
                decoration: BoxDecoration(
                  color: AppColors.borderGray,
                  borderRadius: BorderRadius.circular(2),
                ),
              ),
            ),
            const SizedBox(height: 16),
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 24),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          widget.member.displayName ?? _l.staffMemberFallback,
                          style: const TextStyle(
                            fontSize: 18,
                            fontWeight: FontWeight.bold,
                          ),
                          overflow: TextOverflow.ellipsis,
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(width: 12),
                  Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 10,
                      vertical: 4,
                    ),
                    decoration: BoxDecoration(
                      color: isInactive
                          ? AppColors.statusErrorBg
                          : AppColors.statusSuccessBg,
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: Text(
                      staffStatusLabel(_l, widget.member.status).toUpperCase(),
                      style: TextStyle(
                        fontSize: 10,
                        fontWeight: FontWeight.bold,
                        color: isInactive
                            ? AppColors.statusError
                            : AppColors.statusSuccess,
                      ),
                    ),
                  ),
                ],
              ),
            ),
            const Divider(height: 24),
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 24),
              child: Align(
                alignment: AlignmentDirectional.centerStart,
                child: Text(
                  _l.staffEditPermissions,
                  style: const TextStyle(
                    fontWeight: FontWeight.w600,
                    color: AppColors.textGray,
                  ),
                ),
              ),
            ),
            Expanded(
              child: ListView(
                padding: const EdgeInsets.symmetric(horizontal: 12),
                children: [
                  ..._permissionLabels.keys.map((key) {
                    return CheckboxListTile(
                      title: Text(permissionLabel(_l, key)),
                      value: _permissions[key] ?? false,
                      activeColor: AppColors.primaryPurple,
                      onChanged: (val) {
                        setState(() => _permissions[key] = val ?? false);
                      },
                    );
                  }),
                  const Divider(height: 32),
                  Padding(
                    padding: const EdgeInsets.fromLTRB(12, 0, 12, 8),
                    child: Text(
                      _l.staffEditLocationAccess,
                      style: const TextStyle(
                        fontWeight: FontWeight.w600,
                        color: AppColors.textGray,
                      ),
                    ),
                  ),
                  Padding(
                    padding: const EdgeInsets.fromLTRB(12, 0, 12, 16),
                    child: StaffLocationAccessSection(member: widget.member),
                  ),
                ],
              ),
            ),
            Padding(
              padding: const EdgeInsets.all(16),
              child: Row(
                children: [
                  Expanded(
                    child: OutlinedButton(
                      onPressed: _isSaving ? null : _toggleStatus,
                      style: OutlinedButton.styleFrom(
                        foregroundColor: isInactive
                            ? AppColors.statusSuccess
                            : AppColors.statusError,
                        side: BorderSide(
                          color: isInactive
                              ? AppColors.statusSuccess
                              : AppColors.statusError,
                        ),
                      ),
                      child: Text(
                        isInactive
                            ? _l.staffEditReactivate
                            : _l.staffEditDeactivate,
                      ),
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: ElevatedButton(
                      onPressed: _isSaving ? null : _savePermissions,
                      child: _isSaving
                          ? const SizedBox(
                              width: 20,
                              height: 20,
                              child: CircularProgressIndicator(
                                strokeWidth: 2,
                                color: Colors.white,
                              ),
                            )
                          : Text(_l.staffEditSave),
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
