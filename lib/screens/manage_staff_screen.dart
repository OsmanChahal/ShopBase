import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import '../models/business_member.dart';
import '../providers/auth_provider.dart';
import '../providers/staff_provider.dart';
import '../theme/app_colors.dart';
import '../widgets/inventory_access_widgets.dart';
import '../utils/error_text.dart';
import '../constants/permissions.dart';
import '../l10n/app_localizations.dart';
import '../utils/staff_labels.dart';
import '../widgets/ltr_text.dart';

part 'manage_staff/edit_staff_member_sheet.dart';
part 'manage_staff/add_staff_flow_screen.dart';

class ManageStaffScreen extends ConsumerStatefulWidget {
  const ManageStaffScreen({super.key});

  @override
  ConsumerState<ManageStaffScreen> createState() => _ManageStaffScreenState();
}

class _ManageStaffScreenState extends ConsumerState<ManageStaffScreen>
    with SingleTickerProviderStateMixin {
  RealtimeChannel? _requestsChannel;
  late TabController _tabController;

  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: 2, vsync: this);
    WidgetsBinding.instance.addPostFrameCallback((_) {
      _subscribeToRequests();
    });
  }

  void _subscribeToRequests() {
    try {
      final business = ref.read(currentBusinessProvider);
      if (business != null) {
        _requestsChannel = ref
            .read(staffServiceProvider)
            .subscribeToStaffRequests(business.id, () {
              if (mounted) {
                ref.invalidate(staffInvitationsProvider);
                ref.invalidate(staffMembersProvider);
              }
            });
      }
    } catch (_) {
      // Subscription failure is non-fatal; the lists still load normally.
    }
  }

  @override
  void dispose() {
    _tabController.dispose();
    if (_requestsChannel != null) {
      ref
          .read(staffServiceProvider)
          .unsubscribeFromStaffRequests(_requestsChannel!);
    }
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final invitationsAsync = ref.watch(staffInvitationsProvider);
    final membersAsync = ref.watch(staffMembersProvider);
    final theme = Theme.of(context);
    final l = AppLocalizations.of(context);

    return Scaffold(
      appBar: AppBar(
        title: Text(l.menuManageStaff),
        bottom: TabBar(
          controller: _tabController,
          tabs: [
            Tab(text: l.staffTabMembers),
            Tab(text: l.staffTabInvitations),
          ],
        ),
      ),
      body: TabBarView(
        controller: _tabController,
        children: [
          // ── Tab 1: Staff Members ──
          membersAsync.when(
            loading: () => const Center(child: CircularProgressIndicator()),
            error: (err, _) => _message([
              Icon(
                Icons.error_outline,
                size: 48,
                color: theme.colorScheme.error,
              ),
              const SizedBox(height: 16),
              Text(l.staffMembersLoadFailed, textAlign: TextAlign.center),
              const SizedBox(height: 16),
              ElevatedButton(
                onPressed: () => ref.invalidate(staffMembersProvider),
                child: Text(l.commonRetry),
              ),
            ]),
            data: (members) {
              if (members.isEmpty) {
                return _message([
                  const Icon(
                    Icons.people_outline,
                    size: 64,
                    color: AppColors.inactiveGray,
                  ),
                  const SizedBox(height: 16),
                  Text(
                    l.staffMembersEmpty,
                    textAlign: TextAlign.center,
                    style: theme.textTheme.titleMedium?.copyWith(
                      color: AppColors.textGray,
                    ),
                  ),
                  const SizedBox(height: 24),
                  ElevatedButton.icon(
                    onPressed: () => _openAddStaffFlow(context),
                    icon: const Icon(Icons.person_add),
                    label: Text(l.staffAddButton),
                  ),
                ]);
              }

              return ListView.separated(
                padding: const EdgeInsets.all(16),
                itemCount: members.length,
                separatorBuilder: (_, __) => const SizedBox(height: 12),
                itemBuilder: (context, index) {
                  final member = members[index];
                  final isInactive = member.status == 'inactive';

                  return Card(
                    child: ListTile(
                      leading: CircleAvatar(
                        backgroundColor: isInactive
                            ? AppColors.borderGray
                            : AppColors.primaryPurple.withValues(alpha: 0.1),
                        child: Icon(
                          Icons.person,
                          color: isInactive
                              ? AppColors.textGray
                              : AppColors.primaryPurple,
                        ),
                      ),
                      title: Text(
                        member.displayName ?? l.staffMemberFallback,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: TextStyle(
                          fontWeight: FontWeight.w600,
                          color: isInactive
                              ? AppColors.textGray
                              : AppColors.accentDark,
                        ),
                      ),
                      subtitle: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Text(
                            l.staffMemberSummary(
                              member.permissions.values.where((v) => v).length,
                              staffStatusLabel(l, member.status),
                            ),
                            style: const TextStyle(
                              fontSize: 12,
                              color: AppColors.textGray,
                            ),
                          ),
                          const SizedBox(height: 6),
                          _buildStatusBadge(member.status),
                        ],
                      ),
                      trailing: const Icon(
                        Icons.chevron_right,
                        color: AppColors.textGray,
                      ),
                      onTap: () => _openEditMemberSheet(context, member),
                    ),
                  );
                },
              );
            },
          ),

          // ── Tab 2: Invitations ──
          invitationsAsync.when(
            loading: () => const Center(child: CircularProgressIndicator()),
            error: (err, _) => _message([
              Icon(
                Icons.error_outline,
                size: 48,
                color: theme.colorScheme.error,
              ),
              const SizedBox(height: 16),
              Text(l.staffInvitationsLoadFailed, textAlign: TextAlign.center),
              const SizedBox(height: 16),
              ElevatedButton(
                onPressed: () => ref.invalidate(staffInvitationsProvider),
                child: Text(l.commonRetry),
              ),
            ]),
            data: (invitations) {
              if (invitations.isEmpty) {
                return _message([
                  const Icon(
                    Icons.mail_outline,
                    size: 64,
                    color: AppColors.inactiveGray,
                  ),
                  const SizedBox(height: 16),
                  Text(
                    l.staffInvitationsEmpty,
                    textAlign: TextAlign.center,
                    style: theme.textTheme.titleMedium?.copyWith(
                      color: AppColors.textGray,
                    ),
                  ),
                  const SizedBox(height: 24),
                  ElevatedButton.icon(
                    onPressed: () => _openAddStaffFlow(context),
                    icon: const Icon(Icons.person_add),
                    label: Text(l.staffAddButton),
                  ),
                ]);
              }

              return ListView.separated(
                padding: const EdgeInsets.all(16),
                itemCount: invitations.length,
                separatorBuilder: (_, __) => const SizedBox(height: 12),
                itemBuilder: (context, index) {
                  final inv = invitations[index];
                  final awaiting = inv.status == 'awaiting_approval';
                  final canCancel = inv.status == 'invited' || awaiting;
                  return Card(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        ListTile(
                          leading: CircleAvatar(
                            backgroundColor: AppColors.primaryPurple.withValues(
                              alpha: 0.1,
                            ),
                            child: const Icon(
                              Icons.person,
                              color: AppColors.primaryPurple,
                            ),
                          ),
                          title: Text(
                            inv.staffFullName ?? inv.email,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: const TextStyle(fontWeight: FontWeight.w600),
                          ),
                          subtitle: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              if (inv.staffFullName != null)
                                Text(
                                  inv.email,
                                  maxLines: 1,
                                  overflow: TextOverflow.ellipsis,
                                ),
                              const SizedBox(height: 6),
                              _buildStatusBadge(inv.status),
                            ],
                          ),
                        ),
                        // Labelled actions on their own line, wrapping on
                        // narrow phones and large text.
                        if (canCancel)
                          Padding(
                            padding: const EdgeInsets.fromLTRB(8, 0, 8, 8),
                            child: Wrap(
                              alignment: WrapAlignment.end,
                              spacing: 4,
                              children: [
                                if (awaiting) ...[
                                  TextButton.icon(
                                    onPressed: () =>
                                        _handleDecline(context, inv.id),
                                    icon: const Icon(Icons.close),
                                    label: Text(l.staffDecline),
                                    style: TextButton.styleFrom(
                                      foregroundColor: AppColors.statusError,
                                    ),
                                  ),
                                  TextButton.icon(
                                    onPressed: () =>
                                        _handleAccept(context, inv.id),
                                    icon: const Icon(Icons.check),
                                    label: Text(l.staffAccept),
                                    style: TextButton.styleFrom(
                                      foregroundColor: AppColors.statusSuccess,
                                    ),
                                  ),
                                ],
                                TextButton.icon(
                                  onPressed: () =>
                                      _handleCancelInvitation(context, inv.id),
                                  icon: const Icon(Icons.delete_outline),
                                  label: Text(l.commonCancel),
                                  style: TextButton.styleFrom(
                                    foregroundColor: AppColors.textGray,
                                  ),
                                ),
                              ],
                            ),
                          ),
                      ],
                    ),
                  );
                },
              );
            },
          ),
        ],
      ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () => _openAddStaffFlow(context),
        icon: const Icon(Icons.person_add),
        label: Text(l.staffAddButton),
      ),
    );
  }

  Widget _buildStatusBadge(String status) {
    Color bgColor;
    Color textColor;
    final label = staffStatusLabel(
      AppLocalizations.of(context),
      status,
    ).toUpperCase();

    switch (status) {
      case 'invited':
      case 'awaiting_approval':
        bgColor = AppColors.warningOrangeBg;
        textColor = AppColors.warningOrange;
        break;
      case 'accepted':
      case 'active':
        bgColor = AppColors.statusSuccessBg;
        textColor = AppColors.statusSuccess;
        break;
      case 'declined':
      case 'inactive':
        bgColor = AppColors.statusErrorBg;
        textColor = AppColors.statusError;
        break;
      default:
        bgColor = AppColors.borderGray;
        textColor = AppColors.textGray;
    }

    return FittedBox(
      fit: BoxFit.scaleDown,
      alignment: AlignmentDirectional.centerStart,
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
        decoration: BoxDecoration(
          color: bgColor,
          borderRadius: BorderRadius.circular(12),
        ),
        child: Text(
          label,
          maxLines: 1,
          style: TextStyle(
            fontSize: 10,
            fontWeight: FontWeight.w700,
            color: textColor,
          ),
        ),
      ),
    );
  }

  /// A centred message (empty or error state) that scrolls when there isn't
  /// room, e.g. while a screen above has the keyboard open.
  Widget _message(List<Widget> children) {
    return LayoutBuilder(
      builder: (context, constraints) => SingleChildScrollView(
        padding: const EdgeInsets.all(32),
        child: ConstrainedBox(
          constraints: BoxConstraints(
            minHeight: (constraints.maxHeight - 64).clamp(0.0, double.infinity),
          ),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: children,
          ),
        ),
      ),
    );
  }

  void _openAddStaffFlow(BuildContext context) {
    Navigator.of(
      context,
    ).push(MaterialPageRoute(builder: (_) => const _AddStaffFlowScreen()));
  }

  void _openEditMemberSheet(BuildContext context, BusinessMember member) {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (_) => _EditStaffMemberSheet(member: member),
    );
  }

  Future<void> _handleAccept(BuildContext context, String invitationId) async {
    try {
      await ref
          .read(staffServiceProvider)
          .respondToInvitation(invitationId: invitationId, status: 'accepted');
      ref.invalidate(staffInvitationsProvider);
      ref.invalidate(staffMembersProvider);
    } catch (e) {
      if (context.mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(
              AppLocalizations.of(context).staffAcceptFailed(errorText(e)),
            ),
            backgroundColor: AppColors.statusError,
          ),
        );
      }
    }
  }

  Future<void> _handleDecline(BuildContext context, String invitationId) async {
    final confirm = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: Text(AppLocalizations.of(ctx).staffDeclineTitle),
        content: Text(AppLocalizations.of(ctx).staffDeclineBody),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx, false),
            child: Text(AppLocalizations.of(ctx).commonCancel),
          ),
          TextButton(
            onPressed: () => Navigator.pop(ctx, true),
            child: Text(
              AppLocalizations.of(ctx).staffDecline,
              style: const TextStyle(color: AppColors.statusError),
            ),
          ),
        ],
      ),
    );
    if (confirm != true) return;

    try {
      await ref
          .read(staffServiceProvider)
          .respondToInvitation(invitationId: invitationId, status: 'declined');
      ref.invalidate(staffInvitationsProvider);
      ref.invalidate(staffMembersProvider);
    } catch (e) {
      if (context.mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(
              AppLocalizations.of(context).staffDeclineFailed(errorText(e)),
            ),
            backgroundColor: AppColors.statusError,
          ),
        );
      }
    }
  }

  Future<void> _handleCancelInvitation(
    BuildContext context,
    String invitationId,
  ) async {
    final confirm = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: Text(AppLocalizations.of(ctx).staffCancelTitle),
        content: Text(AppLocalizations.of(ctx).staffCancelBody),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx, false),
            child: Text(AppLocalizations.of(ctx).staffCancelKeep),
          ),
          TextButton(
            onPressed: () => Navigator.pop(ctx, true),
            child: Text(
              AppLocalizations.of(ctx).staffCancelConfirm,
              style: const TextStyle(color: AppColors.statusError),
            ),
          ),
        ],
      ),
    );
    if (confirm != true) return;

    try {
      await ref.read(staffServiceProvider).cancelInvitation(invitationId);
      if (context.mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(AppLocalizations.of(context).staffCancelled),
            backgroundColor: AppColors.statusSuccess,
          ),
        );
      }
      ref.invalidate(staffInvitationsProvider);
    } catch (e) {
      if (context.mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(
              AppLocalizations.of(context).staffCancelFailed(errorText(e)),
            ),
            backgroundColor: AppColors.statusError,
          ),
        );
      }
    }
  }
}
