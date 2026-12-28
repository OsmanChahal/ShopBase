part of '../manage_staff_screen.dart';

class _AddStaffFlowScreen extends ConsumerStatefulWidget {
  const _AddStaffFlowScreen();

  @override
  ConsumerState<_AddStaffFlowScreen> createState() =>
      _AddStaffFlowScreenState();
}

class _AddStaffFlowScreenState extends ConsumerState<_AddStaffFlowScreen> {
  int _currentStep = 0;

  // Step 1: Email
  final _emailController = TextEditingController();
  bool _isCheckingEmail = false;
  String? _emailError;

  // Step 2: Permissions
  final Map<String, bool> _permissions = Permissions.noneGranted();

  AppLocalizations get _l => AppLocalizations.of(context);

  // Step 3: Finish
  bool _isSubmitting = false;

  @override
  void dispose() {
    _emailController.dispose();
    super.dispose();
  }

  bool _isValidEmail(String email) {
    final regex = RegExp(r'^[^@]+@[^@]+\.[^@]+$');
    return regex.hasMatch(email);
  }

  Future<void> _handleNextFromEmail() async {
    final email = _emailController.text.trim();
    if (email.isEmpty) {
      setState(() => _emailError = _l.staffAddEmailRequired);
      return;
    }
    if (!_isValidEmail(email)) {
      setState(() => _emailError = _l.staffAddEmailInvalid);
      return;
    }

    final business = ref.read(currentBusinessProvider);
    if (business == null) return;

    setState(() {
      _isCheckingEmail = true;
      _emailError = null;
    });

    try {
      final isDuplicate = await ref
          .read(staffServiceProvider)
          .checkDuplicateInvitation(business.id, email);

      if (!mounted) return;
      if (isDuplicate) {
        setState(() {
          _emailError = _l.staffAddEmailTaken;
        });
      } else {
        setState(() => _currentStep = 1);
      }
    } catch (e) {
      if (!mounted) return;
      setState(() {
        _emailError = errorText(e);
      });
    } finally {
      if (mounted) setState(() => _isCheckingEmail = false);
    }
  }

  Future<void> _handleSubmit() async {
    final business = ref.read(currentBusinessProvider);
    if (business == null) return;

    setState(() => _isSubmitting = true);

    try {
      await ref
          .read(staffServiceProvider)
          .createInvitation(
            businessId: business.id,
            email: _emailController.text.trim(),
            permissions: _permissions,
          );

      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(_l.staffAddSent(_emailController.text.trim())),
            backgroundColor: AppColors.statusSuccess,
          ),
        );
        ref.invalidate(staffInvitationsProvider);
        Navigator.of(context).pop(); // Go back to list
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
      if (mounted) setState(() => _isSubmitting = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(_l.staffAddButton),
        leading: IconButton(
          icon: const Icon(Icons.close),
          onPressed: () => Navigator.of(context).pop(),
        ),
      ),
      body: SafeArea(
        child: Column(
          children: [
            Expanded(
              child: IndexedStack(
                index: _currentStep,
                children: [
                  _buildEmailStep(),
                  _buildPermissionsStep(),
                  _buildReviewStep(),
                ],
              ),
            ),
            _buildBottomBar(),
          ],
        ),
      ),
    );
  }

  Widget _buildEmailStep() {
    // Scrolls so the field and its error stay reachable with the keyboard
    // open.
    return SingleChildScrollView(
      padding: const EdgeInsets.all(24),
      keyboardDismissBehavior: ScrollViewKeyboardDismissBehavior.onDrag,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            _l.staffAddWho,
            style: Theme.of(
              context,
            ).textTheme.headlineSmall?.copyWith(fontWeight: FontWeight.w700),
          ),
          const SizedBox(height: 8),
          Text(
            _l.staffAddWhoHint,
            style: const TextStyle(color: AppColors.textGray),
          ),
          const SizedBox(height: 24),
          TextField(
            controller: _emailController,
            keyboardType: TextInputType.emailAddress,
            // Emails read left-to-right, also in Arabic.
            textDirection: TextDirection.ltr,
            decoration: InputDecoration(
              labelText: _l.staffAddEmailLabel,
              hintText: 'e.g. employee@example.com',
              prefixIcon: const Icon(Icons.email_outlined),
              errorText: _emailError,
            ),
            onChanged: (_) {
              if (_emailError != null) setState(() => _emailError = null);
            },
            onSubmitted: (_) => _handleNextFromEmail(),
          ),
        ],
      ),
    );
  }

  Widget _buildPermissionsStep() {
    // The heading scrolls with the list, so it never squeezes the list out.
    return ListView(
      padding: const EdgeInsets.fromLTRB(12, 24, 12, 0),
      children: [
        Padding(
          padding: const EdgeInsets.fromLTRB(12, 0, 12, 8),
          child: Text(
            _l.staffAddSetPermissions,
            style: Theme.of(
              context,
            ).textTheme.headlineSmall?.copyWith(fontWeight: FontWeight.w700),
          ),
        ),
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 12),
          child: Text(
            _l.staffAddSetPermissionsHint,
            style: const TextStyle(color: AppColors.textGray),
          ),
        ),
        const SizedBox(height: 16),
        ..._permissions.keys.map((key) {
          return CheckboxListTile(
            title: Text(permissionLabel(_l, key, detailed: true)),
            value: _permissions[key],
            activeColor: AppColors.primaryPurple,
            onChanged: (val) {
              setState(() => _permissions[key] = val ?? false);
            },
          );
        }),
      ],
    );
  }

  Widget _buildReviewStep() {
    final checkedCount = _permissions.values.where((v) => v).length;

    // IndexedStack lays this step out even while hidden, so it must scroll
    // too, or it overflows while the keyboard is open on the email step.
    return SingleChildScrollView(
      padding: const EdgeInsets.all(24),
      keyboardDismissBehavior: ScrollViewKeyboardDismissBehavior.onDrag,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            _l.staffAddReview,
            style: Theme.of(
              context,
            ).textTheme.headlineSmall?.copyWith(fontWeight: FontWeight.w700),
          ),
          const SizedBox(height: 24),
          Card(
            margin: EdgeInsets.zero,
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    _l.authEmail,
                    style: const TextStyle(color: AppColors.textGray),
                  ),
                  const SizedBox(height: 4),
                  LtrText(
                    _emailController.text.trim(),
                    style: const TextStyle(
                      fontWeight: FontWeight.w600,
                      fontSize: 16,
                    ),
                  ),
                  const Divider(height: 32),
                  Text(
                    _l.staffAddPermissions,
                    style: const TextStyle(color: AppColors.textGray),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    _l.staffAddGranted(checkedCount),
                    style: const TextStyle(
                      fontWeight: FontWeight.w600,
                      fontSize: 16,
                    ),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildBottomBar() {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: const BoxDecoration(
        color: Colors.white,
        border: Border(top: BorderSide(color: AppColors.borderLight)),
      ),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          if (_currentStep > 0)
            TextButton(
              onPressed: _isSubmitting
                  ? null
                  : () => setState(() => _currentStep--),
              child: Text(_l.staffAddBack),
            )
          else
            const SizedBox.shrink(), // Spacer

          if (_currentStep == 0)
            ElevatedButton(
              onPressed: _isCheckingEmail ? null : _handleNextFromEmail,
              child: _isCheckingEmail
                  ? const SizedBox(
                      width: 20,
                      height: 20,
                      child: CircularProgressIndicator(
                        strokeWidth: 2,
                        color: Colors.white,
                      ),
                    )
                  : Text(_l.staffAddNext),
            )
          else if (_currentStep == 1)
            ElevatedButton(
              onPressed: () => setState(() => _currentStep = 2),
              child: Text(_l.staffAddNext),
            )
          else
            ElevatedButton(
              onPressed: _isSubmitting ? null : _handleSubmit,
              child: _isSubmitting
                  ? const SizedBox(
                      width: 20,
                      height: 20,
                      child: CircularProgressIndicator(
                        strokeWidth: 2,
                        color: Colors.white,
                      ),
                    )
                  : Text(_l.staffAddFinish),
            ),
        ],
      ),
    );
  }
}
