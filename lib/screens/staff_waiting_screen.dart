import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import '../providers/staff_provider.dart';
import '../l10n/app_localizations.dart';
import '../theme/app_colors.dart';
import 'staff_password_setup_screen.dart';
import '../utils/error_text.dart';

class StaffWaitingScreen extends ConsumerStatefulWidget {
  final String invitationId;
  final String businessName;
  final String email;

  const StaffWaitingScreen({
    super.key,
    required this.invitationId,
    required this.businessName,
    required this.email,
  });

  @override
  ConsumerState<StaffWaitingScreen> createState() => _StaffWaitingScreenState();
}

class _StaffWaitingScreenState extends ConsumerState<StaffWaitingScreen> {
  RealtimeChannel? _channel;
  String _status = 'awaiting_approval';
  String? _error;

  @override
  void initState() {
    super.initState();
    _init();
  }

  Future<void> _init() async {
    setState(() {
      _error = null;
    });

    try {
      final staffService = ref.read(staffServiceProvider);
      final result = await staffService.checkInvitationStatus(widget.invitationId);
      // The screen may have closed while waiting; don't navigate, setState or
      // open a realtime channel that dispose() can no longer clean up.
      if (!mounted) return;

      _handleStatus(result.status);

      if (result.status == 'awaiting_approval') {
        _channel = staffService.subscribeToInvitationStatus(
          widget.invitationId,
          (newStatus) {
            if (mounted) {
              _handleStatus(newStatus);
            }
          },
        );
      }
    } catch (e) {
      if (mounted) {
        setState(() {
          _error = errorText(e);
        });
      }
    }
  }

  void _handleStatus(String status) {
    if (status == 'accepted') {
      Navigator.of(context).pushReplacement(
        MaterialPageRoute(
          builder: (_) => StaffPasswordSetupScreen(
            invitationId: widget.invitationId,
            email: widget.email,
          ),
        ),
      );
    } else {
      setState(() {
        _status = status;
      });
    }
  }

  @override
  void dispose() {
    if (_channel != null) {
      ref.read(staffServiceProvider).unsubscribeFromInvitationStatus(_channel!);
    }
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    if (_error != null) {
      return Scaffold(
        appBar: AppBar(title: Text(l.staffWaitingStatusTitle)),
        body: _message(
            Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                const Icon(Icons.error_outline, size: 48, color: AppColors.statusError),
                const SizedBox(height: 16),
                Text(l.staffWaitingCheckFailed, style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
                const SizedBox(height: 8),
                Text(_error!, textAlign: TextAlign.center, style: const TextStyle(color: AppColors.textGray)),
                const SizedBox(height: 24),
                ElevatedButton(onPressed: _init, child: Text(l.commonRetry)),
              ],
            ),
        ),
      );
    }

    if (_status == 'declined') {
      return Scaffold(
        appBar: AppBar(title: Text(l.staffWaitingDeclinedTitle)),
        body: _message(
            Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                const Icon(Icons.close, size: 64, color: AppColors.statusError),
                const SizedBox(height: 16),
                Text(
                  l.staffWaitingDeclinedBody(widget.businessName),
                  textAlign: TextAlign.center,
                  style: const TextStyle(fontSize: 18, fontWeight: FontWeight.w600),
                ),
                const SizedBox(height: 32),
                SizedBox(
                  width: double.infinity,
                  height: 52,
                  child: ElevatedButton(
                    onPressed: () => Navigator.of(context).popUntil((route) => route.isFirst),
                    child: Text(l.staffWaitingBackHome),
                  ),
                ),
              ],
            ),
        ),
      );
    }

    return Scaffold(
      appBar: AppBar(title: Text(l.staffWaitingPendingTitle)),
      body: _message(
          Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Text(
                widget.businessName,
                style: Theme.of(context).textTheme.headlineMedium?.copyWith(
                  fontWeight: FontWeight.w700,
                  color: AppColors.primaryPurple,
                ),
                textAlign: TextAlign.center,
              ),
              const SizedBox(height: 32),
              const CircularProgressIndicator(),
              const SizedBox(height: 24),
              Text(
                l.staffWaitingFor(widget.businessName),
                textAlign: TextAlign.center,
                style: const TextStyle(fontSize: 16, color: AppColors.textGray),
              ),
            ],
          ),
      ),
    );
  }

  /// A centred message that scrolls when there isn't room (small phones,
  /// large text, long business names).
  Widget _message(Widget child) {
    return LayoutBuilder(
      builder: (context, constraints) => SingleChildScrollView(
        padding: const EdgeInsets.all(32),
        child: ConstrainedBox(
          constraints: BoxConstraints(
            minHeight: (constraints.maxHeight - 64).clamp(0.0, double.infinity),
          ),
          child: child,
        ),
      ),
    );
  }
}
