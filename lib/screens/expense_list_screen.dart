import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../models/expense.dart';
import '../providers/expense_provider.dart';
import '../widgets/offline_scope_boundary.dart';
import 'expense_form_screen.dart';
import '../utils/error_text.dart';
import '../l10n/app_localizations.dart';

class ExpenseListScreen extends ConsumerWidget {
  const ExpenseListScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final theme = Theme.of(context);
    final expensesAsync = ref.watch(expenseListProvider);
    final l = AppLocalizations.of(context);

    return Scaffold(
      appBar: AppBar(
        title: Text(l.dashboardExpenses),
        actions: [
          IconButton(
            icon: const Icon(Icons.refresh),
            tooltip: l.commonRefresh,
            onPressed: () => ref.invalidate(expenseListProvider),
          ),
        ],
      ),
      body: OfflineScopeBoundary(
        child: expensesAsync.when(
        loading: () => const Center(child: CircularProgressIndicator()),
        error: (error, _) => _message(
            Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Icon(Icons.error_outline,
                    size: 56, color: theme.colorScheme.error),
                const SizedBox(height: 16),
                Text(l.expenseLoadFailed,
                    style: theme.textTheme.titleMedium
                        ?.copyWith(fontWeight: FontWeight.w600)),
                const SizedBox(height: 8),
                Text(errorText(error),
                    textAlign: TextAlign.center),
                const SizedBox(height: 24),
                ElevatedButton.icon(
                  onPressed: () => ref.invalidate(expenseListProvider),
                  icon: const Icon(Icons.refresh),
                  label: Text(l.commonRetry),
                ),
              ],
            ),
        ),
        data: (expenses) {
          if (expenses.isEmpty) {
            return _message(
                Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Icon(Icons.receipt_long_outlined,
                        size: 72,
                        color:
                            theme.colorScheme.primary.withValues(alpha: 0.3)),
                    const SizedBox(height: 16),
                    Text(l.expenseEmpty,
                        textAlign: TextAlign.center,
                        style: theme.textTheme.headlineSmall?.copyWith(
                          fontWeight: FontWeight.w600,
                          color: theme.colorScheme.onSurface
                              .withValues(alpha: 0.7),
                        )),
                    const SizedBox(height: 8),
                    Text(l.expenseEmptyHint,
                        textAlign: TextAlign.center,
                        style: theme.textTheme.bodyMedium?.copyWith(
                          color: theme.colorScheme.onSurface
                              .withValues(alpha: 0.5),
                        )),
                  ],
                ),
            );
          }

          // Separate recurring and one-off
          final groups = ExpenseGroups(expenses);
          final recurring = groups.recurring;
          final oneOff = groups.oneOff;

          return RefreshIndicator(
            onRefresh: () async {
              ref.invalidate(expenseListProvider);
              await ref.read(expenseListProvider.future);
            },
            child: ListView(
              padding: const EdgeInsets.only(bottom: 80),
              children: [
                if (recurring.isNotEmpty) ...[
                  _SectionHeader(
                    title: l.expenseRecurringSection(recurring.length),
                    total: groups.recurringTotal,
                    theme: theme,
                  ),
                  ...recurring.map((e) => _ExpenseTile(
                        expense: e,
                        onTap: () => _navigateToEdit(context, e),
                      )),
                ],
                if (oneOff.isNotEmpty) ...[
                  _SectionHeader(
                    title: l.expenseOneOffSection(oneOff.length),
                    total: groups.oneOffTotal,
                    theme: theme,
                  ),
                  ...oneOff.map((e) => _ExpenseTile(
                        expense: e,
                        onTap: () => _navigateToEdit(context, e),
                      )),
                ],
              ],
            ),
          );
        },
      ),
    ),
    floatingActionButton: FloatingActionButton(
        onPressed: () => Navigator.of(context).push(
          MaterialPageRoute(builder: (_) => const ExpenseFormScreen()),
        ),
        tooltip: l.expenseAddTooltip,
        child: const Icon(Icons.add),
      ),
    );
  }

  /// A centred message (empty or error state) that scrolls when there isn't
  /// room (small phones, large text, long error messages).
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

  void _navigateToEdit(BuildContext context, Expense expense) {
    Navigator.of(context).push(
      MaterialPageRoute(
        builder: (_) => ExpenseFormScreen(expense: expense),
      ),
    );
  }
}

class _SectionHeader extends StatelessWidget {
  /// The section name with its count, e.g. "Recurring Monthly (3)".
  final String title;
  final double total;
  final ThemeData theme;

  const _SectionHeader({
    required this.title,
    required this.total,
    required this.theme,
  });

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(20, 16, 20, 4),
      child: Row(
        children: [
          Expanded(
            child: Text(
              title,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: theme.textTheme.labelMedium?.copyWith(
                color: theme.colorScheme.primary,
                fontWeight: FontWeight.w600,
                letterSpacing: 0.5,
              ),
            ),
          ),
          const SizedBox(width: 8),
          Text(
            '\$${total.toStringAsFixed(2)}',
            style: theme.textTheme.labelMedium?.copyWith(
              color: theme.colorScheme.onSurface.withValues(alpha: 0.5),
              fontWeight: FontWeight.w600,
            ),
          ),
        ],
      ),
    );
  }
}

class _ExpenseTile extends StatelessWidget {
  final Expense expense;
  final VoidCallback onTap;

  const _ExpenseTile({required this.expense, required this.onTap});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return Card(
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(12),
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
          child: Row(
            children: [
              // Icon
              Container(
                width: 40,
                height: 40,
                decoration: BoxDecoration(
                  color: expense.isRecurring
                      ? const Color(0xFFEDE9FE)
                      : const Color(0xFFFEF3C7),
                  borderRadius: BorderRadius.circular(10),
                ),
                child: Icon(
                  expense.isRecurring
                      ? Icons.repeat_rounded
                      : Icons.receipt_outlined,
                  size: 20,
                  color: expense.isRecurring
                      ? const Color(0xFF7C3AED)
                      : const Color(0xFFD97706),
                ),
              ),
              const SizedBox(width: 14),

              // Label
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      expense.label,
                      style: theme.textTheme.titleSmall?.copyWith(
                        fontWeight: FontWeight.w600,
                      ),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                    ),
                    const SizedBox(height: 2),
                    Text(
                      expense.isRecurring
                          ? AppLocalizations.of(context).expenseMonthly
                          : AppLocalizations.of(context).expenseOneOff,
                      style: theme.textTheme.bodySmall?.copyWith(
                        color: theme.colorScheme.onSurface
                            .withValues(alpha: 0.4),
                      ),
                    ),
                  ],
                ),
              ),

              // Amount: natural width, capped and shrunk to fit so the label
              // keeps its room on small phones and with large text.
              ConstrainedBox(
                constraints: BoxConstraints(
                  maxWidth: MediaQuery.sizeOf(context).width * 0.4,
                ),
                child: FittedBox(
                  fit: BoxFit.scaleDown,
                  child: Text(
                    '\$${expense.amountUsd.toStringAsFixed(2)}',
                    style: theme.textTheme.titleSmall?.copyWith(
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                ),
              ),
              const SizedBox(width: 4),
              Icon(Icons.chevron_right,
                  color: theme.colorScheme.onSurface.withValues(alpha: 0.3)),
            ],
          ),
        ),
      ),
    );
  }
}
