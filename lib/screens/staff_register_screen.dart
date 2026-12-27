import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../providers/staff_provider.dart';
import '../l10n/app_localizations.dart';
import '../theme/app_colors.dart';
import 'staff_waiting_screen.dart';
import '../utils/validators.dart';
import '../utils/error_text.dart';

class StaffRegisterScreen extends ConsumerStatefulWidget {
  const StaffRegisterScreen({super.key});

  @override
  ConsumerState<StaffRegisterScreen> createState() => _StaffRegisterScreenState();
}

class _StaffRegisterScreenState extends ConsumerState<StaffRegisterScreen> {
  final _formKey = GlobalKey<FormState>();
  final _fullNameController = TextEditingController();
  final _emailController = TextEditingController();
  bool _isLoading = false;

  @override
  void dispose() {
    _fullNameController.dispose();
    _emailController.dispose();
    super.dispose();
  }

  Future<void> _handleSubmit() async {
    if (!_formKey.currentState!.validate()) return;
    
    setState(() => _isLoading = true);
    
    try {
      final l = AppLocalizations.of(context);
      final staffService = ref.read(staffServiceProvider);
      final email = _emailController.text.trim();
      final result = await staffService.lookupInvitationByEmail(email);
      
      if (result == null) {
        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content: Text(l.staffJoinNoInvitation),
              backgroundColor: AppColors.statusError,
            ),
          );
        }
        return;
      }
      
      if (result.status == 'invited') {
        await staffService.submitStaffName(
          invitationId: result.id,
          fullName: _fullNameController.text.trim(),
        );
        await staffService.broadcastNewStaffRequest(result.businessId);
      } else {
        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content: Text(
                l.staffJoinAlreadyInState(
                  _invitationStatusLabel(l, result.status),
                ),
              ),
            ),
          );
        }
      }
      
      if (mounted) {
        Navigator.of(context).pushReplacement(
          MaterialPageRoute(
            builder: (_) => StaffWaitingScreen(
              invitationId: result.id,
              businessName: result.businessName,
              email: email,
            ),
          ),
        );
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(errorText(e)),
            backgroundColor: AppColors.statusError,
          ),
        );
      }
    } finally {
      if (mounted) {
        setState(() => _isLoading = false);
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    return Scaffold(
      appBar: AppBar(title: Text(l.authJoinAsStaff)),
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(32),
          child: Form(
            key: _formKey,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Text(
                  l.staffJoinHeading,
                  style: Theme.of(context).textTheme.headlineSmall?.copyWith(
                    fontWeight: FontWeight.w700,
                  ),
                ),
                const SizedBox(height: 8),
                Text(
                  l.staffJoinIntro,
                  style: const TextStyle(color: AppColors.textGray),
                ),
                const SizedBox(height: 32),
                TextFormField(
                  controller: _fullNameController,
                  textCapitalization: TextCapitalization.words,
                  decoration: InputDecoration(
                    labelText: l.authRequiredField(l.staffJoinFullName),
                    prefixIcon: const Icon(Icons.person_outline),
                  ),
                  validator: (value) => value == null || value.trim().isEmpty ? l.staffJoinFullNameRequired : null,
                ),
                const SizedBox(height: 16),
                TextFormField(
                  controller: _emailController,
                  keyboardType: TextInputType.emailAddress,
                  // Emails read left-to-right, also in Arabic.
                  textDirection: TextDirection.ltr,
                  decoration: InputDecoration(
                    labelText: l.authRequiredField(l.authEmail),
                    prefixIcon: const Icon(Icons.email_outlined),
                  ),
                  validator: (value) => validateEmailBasic(l, value),
                ),
                const SizedBox(height: 32),
                SizedBox(
                  height: 52,
                  child: ElevatedButton(
                    onPressed: _isLoading ? null : _handleSubmit,
                    child: _isLoading
                        ? const SizedBox(height: 22, width: 22, child: CircularProgressIndicator(strokeWidth: 2.5, color: Colors.white))
                        : Text(l.staffJoinContinue),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

/// The invitation status from the server, as a word in the user's language.
String _invitationStatusLabel(AppLocalizations l, String status) =>
    switch (status) {
      'invited' => l.staffInvitationStatusInvited,
      'awaiting_approval' => l.staffInvitationStatusAwaitingApproval,
      'accepted' => l.staffInvitationStatusAccepted,
      'declined' => l.staffInvitationStatusDeclined,
      _ => status,
    };
