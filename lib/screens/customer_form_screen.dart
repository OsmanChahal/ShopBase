import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl_phone_field/intl_phone_field.dart';
import '../models/customer.dart';
import '../providers/auth_provider.dart';
import '../providers/customer_provider.dart';
import '../widgets/loading_overlay.dart';
import '../utils/error_text.dart';
import '../l10n/app_localizations.dart';

/// What [CustomerFormScreen] did before closing; null if the user backed out.
enum CustomerFormResult { saved, deleted }

class CustomerFormScreen extends ConsumerStatefulWidget {
  final Customer? customer;

  const CustomerFormScreen({super.key, this.customer});

  @override
  ConsumerState<CustomerFormScreen> createState() => _CustomerFormScreenState();
}

class _CustomerFormScreenState extends ConsumerState<CustomerFormScreen> {
  final _formKey = GlobalKey<FormState>();
  late final TextEditingController _nameController;

  /// Full international number to save (e.g. "+96170123456"), or null when
  /// the field has no digits.
  String? _completePhoneNumber;

  bool _isLoading = false;
  bool get _isEditing => widget.customer != null;
  AppLocalizations get _l => AppLocalizations.of(context);

  @override
  void initState() {
    super.initState();
    _nameController = TextEditingController(text: widget.customer?.name ?? '');
    _completePhoneNumber = widget.customer?.phone;
  }

  @override
  void dispose() {
    _nameController.dispose();
    super.dispose();
  }

  String? _validateRequired(String? value) {
    if (value == null || value.trim().isEmpty) {
      return _l.customerFormRequired;
    }
    return null;
  }

  Future<void> _handleSave() async {
    if (!_formKey.currentState!.validate()) return;

    final business = ref.read(currentBusinessProvider);
    if (business == null) {
      _showError(_l.productNoBusiness);
      return;
    }

    setState(() => _isLoading = true);

    // If phone field is empty, set phone to null
    final phoneToSave =
        (_completePhoneNumber != null &&
            _completePhoneNumber!.trim().isNotEmpty)
        ? _completePhoneNumber!.trim()
        : null;

    try {
      // Now uses the same local-first path as POS's inline customer
      // creation, so the customer list (which only reads local data)
      // picks it up immediately instead of waiting for a full pull.
      final actions = ref.read(customerActionsProvider);

      if (_isEditing) {
        await actions.updateCustomer(
          id: widget.customer!.id,
          businessId: business.id,
          name: _nameController.text.trim(),
          phone: phoneToSave,
        );
      } else {
        await actions.addCustomer(
          businessId: business.id,
          name: _nameController.text.trim(),
          phone: phoneToSave,
        );
      }

      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(
              _isEditing ? _l.customerFormUpdated : _l.customerFormAdded,
            ),
          ),
        );
        Navigator.of(context).pop(CustomerFormResult.saved);
      }
    } catch (e) {
      _showError(errorText(e));
    } finally {
      if (mounted) setState(() => _isLoading = false);
    }
  }

  Future<void> _handleDelete() async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: Text(_l.customerFormDeleteTitle),
        content: Text(
          _l.customerFormDeleteBody(widget.customer!.name),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(context).pop(false),
            child: Text(_l.commonCancel),
          ),
          TextButton(
            onPressed: () => Navigator.of(context).pop(true),
            style: TextButton.styleFrom(
              foregroundColor: Theme.of(context).colorScheme.error,
            ),
            child: Text(_l.commonDelete),
          ),
        ],
      ),
    );

    if (confirmed != true) return;

    setState(() => _isLoading = true);

    try {
      await ref
          .read(customerActionsProvider)
          .deleteCustomer(widget.customer!.id);

      if (mounted) {
        ScaffoldMessenger.of(
          context,
        ).showSnackBar(SnackBar(content: Text(_l.customerFormDeleted)));
        Navigator.of(context).pop(CustomerFormResult.deleted);
      }
    } catch (e) {
      _showError(errorText(e));
    } finally {
      if (mounted) setState(() => _isLoading = false);
    }
  }

  void _showError(String message) {
    if (mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(message),
          backgroundColor: Theme.of(context).colorScheme.error,
        ),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(
          _isEditing ? _l.customerFormEditTitle : _l.customerPickerAddTitle,
        ),
        actions: [
          if (_isEditing)
            IconButton(
              icon: const Icon(Icons.delete_outline),
              tooltip: _l.customerFormDeleteTooltip,
              onPressed: _handleDelete,
            ),
        ],
      ),
      body: LoadingOverlay(
        isLoading: _isLoading,
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(16),
          child: Form(
            key: _formKey,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                TextFormField(
                  controller: _nameController,
                  textInputAction: TextInputAction.next,
                  decoration: InputDecoration(
                    labelText: _l.customerFormName,
                    prefixIcon: const Icon(Icons.person_outline),
                  ),
                  validator: _validateRequired,
                ),
                const SizedBox(height: 16),
                // No controller: IntlPhoneField only shows initialValue when
                // it owns the text. A stored number that starts with '+'
                // picks its own country; otherwise default to Lebanon.
                Directionality(
                  // Phone numbers read left-to-right, country code first,
                  // also in Arabic.
                  textDirection: TextDirection.ltr,
                  child: IntlPhoneField(
                    initialCountryCode:
                        (widget.customer?.phone?.startsWith('+') ?? false)
                            ? null
                            : 'LB',
                    initialValue: widget.customer?.phone,
                    decoration: InputDecoration(
                      labelText: _l.customerFormPhone,
                      border: const OutlineInputBorder(),
                    ),
                    invalidNumberMessage: _l.customerPickerInvalidPhone,
                    onChanged: (phone) {
                      // completeNumber is just the dial code ("+961") when the
                      // field is empty, so treat no digits as no phone.
                      _completePhoneNumber = phone.number.trim().isEmpty
                          ? null
                          : phone.completeNumber;
                    },
                  ),
                ),
                const SizedBox(height: 32),
                SizedBox(
                  height: 52,
                  child: ElevatedButton.icon(
                    onPressed: _isLoading ? null : _handleSave,
                    icon: Icon(_isEditing ? Icons.save : Icons.person_add),
                    label: Text(
                      _isEditing
                          ? _l.customerFormUpdate
                          : _l.customerPickerAddTitle,
                    ),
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
