import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../constants/business_types.dart';
import '../../l10n/app_localizations.dart';
import '../../providers/auth_provider.dart';
import '../../theme/app_colors.dart';
import '../../utils/error_text.dart';

/// Business name and type, each with its own Save button.
class BusinessProfileForm extends ConsumerStatefulWidget {
  const BusinessProfileForm({super.key});

  @override
  ConsumerState<BusinessProfileForm> createState() =>
      _BusinessProfileFormState();
}

class _BusinessProfileFormState extends ConsumerState<BusinessProfileForm> {
  late TextEditingController _businessNameController;
  late TextEditingController _customBusinessTypeController;

  String? _selectedBusinessType;
  bool _isSavingName = false;
  String? _nameErrorText;

  bool _isSavingType = false;
  String? _businessTypeErrorText;

  @override
  void initState() {
    super.initState();
    final business = ref.read(currentBusinessProvider);
    _businessNameController = TextEditingController(text: business?.name ?? '');

    final currentType = business?.businessType;
    if (currentType != null && currentType.isNotEmpty) {
      if (kBusinessTypes.contains(currentType)) {
        _selectedBusinessType = currentType;
        _customBusinessTypeController = TextEditingController();
      } else {
        _selectedBusinessType = kOtherBusinessType;
        _customBusinessTypeController = TextEditingController(
          text: currentType,
        );
      }
    } else {
      _selectedBusinessType = null;
      _customBusinessTypeController = TextEditingController();
    }
  }

  @override
  void dispose() {
    _businessNameController.dispose();
    _customBusinessTypeController.dispose();
    super.dispose();
  }

  Future<void> _saveBusinessName() async {
    final name = _businessNameController.text.trim();
    if (name.isEmpty) {
      setState(() => _nameErrorText = 'Business name cannot be empty');
      return;
    }

    setState(() {
      _isSavingName = true;
      _nameErrorText = null;
    });

    try {
      await ref.read(authProvider.notifier).updateBusinessName(name);
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('Business name updated successfully'),
            backgroundColor: AppColors.statusSuccess,
          ),
        );
      }
    } catch (e) {
      if (mounted) {
        setState(() {
          _nameErrorText = errorText(e);
        });
      }
    } finally {
      if (mounted) {
        setState(() => _isSavingName = false);
      }
    }
  }

  Future<void> _saveBusinessType() async {
    if (_selectedBusinessType == null || _selectedBusinessType!.isEmpty) {
      setState(() => _businessTypeErrorText = 'Please select a business type');
      return;
    }

    final String typeToSave;
    if (_selectedBusinessType == kOtherBusinessType) {
      final customText = _customBusinessTypeController.text.trim();
      if (customText.isEmpty) {
        setState(
          () => _businessTypeErrorText = 'Please specify your business type',
        );
        return;
      }
      typeToSave = customText;
    } else {
      typeToSave = _selectedBusinessType!;
    }

    setState(() {
      _isSavingType = true;
      _businessTypeErrorText = null;
    });

    try {
      await ref.read(authProvider.notifier).updateBusinessType(typeToSave);
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('Business type updated successfully'),
            backgroundColor: AppColors.statusSuccess,
          ),
        );
      }
    } catch (e) {
      if (mounted) {
        setState(() {
          _businessTypeErrorText = errorText(e);
        });
      }
    } finally {
      if (mounted) {
        setState(() => _isSavingType = false);
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: AppColors.baseWhite,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: AppColors.borderGray),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          TextField(
            controller: _businessNameController,
            textCapitalization: TextCapitalization.words,
            decoration: InputDecoration(
              labelText: 'Business Name',
              prefixIcon: const Icon(Icons.storefront_outlined),
              errorText: _nameErrorText,
            ),
          ),
          const SizedBox(height: 12),
          SizedBox(
            width: double.infinity,
            child: ElevatedButton(
              onPressed: _isSavingName ? null : _saveBusinessName,
              child: _isSavingName
                  ? const SizedBox(
                      height: 20,
                      width: 20,
                      child: CircularProgressIndicator(
                        strokeWidth: 2,
                        color: Colors.white,
                      ),
                    )
                  : const Text('Save Business Name'),
            ),
          ),
          const SizedBox(height: 20),
          const Divider(height: 1),
          const SizedBox(height: 16),
          DropdownButtonFormField<String>(
            initialValue: _selectedBusinessType,
            isExpanded: true,
            decoration: InputDecoration(
              labelText: 'Business Type',
              prefixIcon: const Icon(Icons.category_outlined),
              errorText: _businessTypeErrorText,
            ),
            items: [
              ...kBusinessTypes.map(
                (type) => DropdownMenuItem(
                  value: type,
                  child: Text(
                    businessTypeLabel(AppLocalizations.of(context), type),
                    overflow: TextOverflow.ellipsis,
                  ),
                ),
              ),
              DropdownMenuItem(
                value: kOtherBusinessType,
                child: Text(
                  businessTypeLabel(
                    AppLocalizations.of(context),
                    kOtherBusinessType,
                  ),
                ),
              ),
            ],
            onChanged: (value) {
              setState(() {
                _selectedBusinessType = value;
                _businessTypeErrorText = null;
              });
            },
          ),
          if (_selectedBusinessType == kOtherBusinessType) ...[
            const SizedBox(height: 12),
            TextField(
              controller: _customBusinessTypeController,
              textCapitalization: TextCapitalization.words,
              decoration: const InputDecoration(
                labelText: 'Specify Business Type',
                prefixIcon: Icon(Icons.edit_outlined),
                hintText: 'e.g. Pet Salon, Antique Shop',
              ),
              onChanged: (_) {
                if (_businessTypeErrorText != null) {
                  setState(() => _businessTypeErrorText = null);
                }
              },
            ),
          ],
          const SizedBox(height: 12),
          SizedBox(
            width: double.infinity,
            child: ElevatedButton(
              onPressed: _isSavingType ? null : _saveBusinessType,
              child: _isSavingType
                  ? const SizedBox(
                      height: 20,
                      width: 20,
                      child: CircularProgressIndicator(
                        strokeWidth: 2,
                        color: Colors.white,
                      ),
                    )
                  : const Text('Save Business Type'),
            ),
          ),
        ],
      ),
    );
  }
}
