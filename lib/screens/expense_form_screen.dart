import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../models/expense.dart';
import '../providers/auth_provider.dart';
import '../providers/expense_provider.dart';
import '../widgets/loading_overlay.dart';
import '../utils/error_text.dart';
import '../l10n/app_localizations.dart';

class ExpenseFormScreen extends ConsumerStatefulWidget {
  final Expense? expense;

  const ExpenseFormScreen({super.key, this.expense});

  @override
  ConsumerState<ExpenseFormScreen> createState() => _ExpenseFormScreenState();
}

class _ExpenseFormScreenState extends ConsumerState<ExpenseFormScreen> {
  final _formKey = GlobalKey<FormState>();
  late final TextEditingController _labelController;
  late final TextEditingController _amountController;
  late bool _isRecurring;

  bool _isLoading = false;
  bool get _isEditing => widget.expense != null;

  @override
  void initState() {
    super.initState();
    _labelController =
        TextEditingController(text: widget.expense?.label ?? '');
    _amountController = TextEditingController(
      text: widget.expense != null
          ? widget.expense!.amountUsd.toStringAsFixed(2)
          : '',
    );
    _isRecurring = widget.expense?.isRecurring ?? true;
  }

  AppLocalizations get _l => AppLocalizations.of(context);

  @override
  void dispose() {
    _labelController.dispose();
    _amountController.dispose();
    super.dispose();
  }

  String? _validateRequired(String? value) {
    if (value == null || value.trim().isEmpty) return _l.customerFormRequired;
    return null;
  }

  String? _validatePositiveNumber(String? value) {
    if (value == null || value.trim().isEmpty) return _l.customerFormRequired;
    final num = double.tryParse(value.trim());
    if (num == null || num <= 0) return _l.expenseInvalidAmount;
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

    try {
      final actions = ref.read(expenseActionsProvider);

      final expense = Expense(
        id: widget.expense?.id,
        businessId: business.id,
        label: _labelController.text.trim(),
        amountUsd: double.parse(_amountController.text.trim()),
        isRecurring: _isRecurring,
      );

      if (_isEditing) {
        await actions.updateExpense(expense);
      } else {
        await actions.addExpense(expense);
      }

      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
              content:
                  Text(_isEditing ? _l.expenseUpdated : _l.expenseAdded)),
        );
        Navigator.of(context).pop();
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
        title: Text(_l.expenseDeleteTitle),
        content: Text(_l.expenseDeleteBody),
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
          .read(expenseActionsProvider)
          .deleteExpense(widget.expense!.id!);

      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text(_l.expenseDeleted)),
        );
        Navigator.of(context).pop();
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
    final theme = Theme.of(context);

    return Scaffold(
      appBar: AppBar(
        title: Text(_isEditing ? _l.expenseEditTitle : _l.expenseAddTitle),
        actions: [
          if (_isEditing)
            IconButton(
              icon: const Icon(Icons.delete_outline),
              tooltip: _l.expenseDeleteTooltip,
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
                  controller: _labelController,
                  textInputAction: TextInputAction.next,
                  decoration: InputDecoration(
                    labelText: _l.expenseLabel,
                    prefixIcon: const Icon(Icons.label_outline),
                    hintText: _l.expenseLabelHint,
                  ),
                  validator: _validateRequired,
                ),
                const SizedBox(height: 16),
                TextFormField(
                  controller: _amountController,
                  keyboardType: const TextInputType.numberWithOptions(
                      decimal: true),
                  textInputAction: TextInputAction.done,
                  inputFormatters: [
                    FilteringTextInputFormatter.allow(RegExp(r'[\d.]')),
                  ],
                  decoration: InputDecoration(
                    labelText: _l.expenseAmount,
                    prefixText: '\$ ',
                  ),
                  validator: _validatePositiveNumber,
                ),
                const SizedBox(height: 24),

                // Recurring toggle
                Container(
                  padding: const EdgeInsets.all(16),
                  decoration: BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.circular(12),
                    border: Border.all(
                      color: theme.colorScheme.outlineVariant
                          .withValues(alpha: 0.5),
                    ),
                  ),
                  child: Row(
                    children: [
                      Icon(
                        _isRecurring
                            ? Icons.repeat_rounded
                            : Icons.receipt_outlined,
                        color: _isRecurring
                            ? const Color(0xFF7C3AED)
                            : const Color(0xFFD97706),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              _l.expenseRecurringQuestion,
                              style: theme.textTheme.titleSmall?.copyWith(
                                fontWeight: FontWeight.w600,
                              ),
                            ),
                            Text(
                              _isRecurring
                                  ? _l.expenseRecurringHint
                                  : _l.expenseOneOffHint,
                              style: theme.textTheme.bodySmall?.copyWith(
                                color: theme.colorScheme.onSurface
                                    .withValues(alpha: 0.5),
                              ),
                            ),
                          ],
                        ),
                      ),
                      Switch(
                        value: _isRecurring,
                        onChanged: (val) =>
                            setState(() => _isRecurring = val),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 32),

                SizedBox(
                  height: 52,
                  child: ElevatedButton.icon(
                    onPressed: _isLoading ? null : _handleSave,
                    icon: Icon(_isEditing ? Icons.save : Icons.add),
                    label: Text(
                        _isEditing ? _l.expenseUpdate : _l.expenseAddTitle),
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
