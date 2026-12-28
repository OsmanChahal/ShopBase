import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../l10n/app_localizations.dart';
import '../../models/tag.dart';
import '../../providers/tag_provider.dart';
import '../../theme/app_colors.dart';
import '../../utils/error_text.dart';

// ── Manage Tags Section ───────────────────────────────────────────────────────

class ManageTagsSection extends ConsumerStatefulWidget {
  const ManageTagsSection({super.key});

  @override
  ConsumerState<ManageTagsSection> createState() => _ManageTagsSectionState();
}

class _ManageTagsSectionState extends ConsumerState<ManageTagsSection> {
  /// Narrowest the tag name field may get beside the Add button, at normal
  /// text size.
  static const _minFieldWidth = 160.0;

  /// About the Add button's width at normal text size.
  static const _buttonWidth = 90.0;

  final _tagController = TextEditingController();
  bool _isAdding = false;
  String? _tagError;

  @override
  void dispose() {
    _tagController.dispose();
    super.dispose();
  }

  Future<void> _addTag() async {
    final label = _tagController.text.trim();
    if (label.isEmpty) {
      setState(() => _tagError = AppLocalizations.of(context).tagsNameEmpty);
      return;
    }

    setState(() {
      _isAdding = true;
      _tagError = null;
    });

    try {
      await ref.read(tagActionsProvider).addTag(label);
      _tagController.clear();
    } catch (e) {
      if (mounted) {
        setState(() {
          _tagError = errorText(e);
        });
      }
    } finally {
      if (mounted) setState(() => _isAdding = false);
    }
  }

  Future<void> _confirmDeleteTag(Tag tag) async {
    final l = AppLocalizations.of(context);
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
        title: Text(l.tagsDeleteTitle),
        content: Text(l.tagsDeleteBody(tag.label)),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(ctx).pop(false),
            child: Text(l.commonCancel),
          ),
          TextButton(
            onPressed: () => Navigator.of(ctx).pop(true),
            style: TextButton.styleFrom(foregroundColor: AppColors.statusError),
            child: Text(l.commonDelete),
          ),
        ],
      ),
    );

    if (confirmed == true) {
      try {
        await ref.read(tagActionsProvider).deleteTag(tag.id);
        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content: Text(l.tagsDeleted(tag.label)),
              backgroundColor: AppColors.statusSuccess,
            ),
          );
        }
      } catch (e) {
        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content: Text(l.tagsDeleteFailed(errorText(e))),
            ),
          );
        }
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final tagsAsync = ref.watch(tagListProvider);
    final l = AppLocalizations.of(context);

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
          Row(
            children: [
              const Icon(
                Icons.label_outline_rounded,
                size: 20,
                color: AppColors.primaryPurple,
              ),
              const SizedBox(width: 8),
              Expanded(
                child: Text(
                  l.tagsLibrary,
                  style: theme.textTheme.titleSmall?.copyWith(
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),

          // Tag list
          tagsAsync.when(
            loading: () => const Center(
              child: Padding(
                padding: EdgeInsets.all(12),
                child: CircularProgressIndicator(),
              ),
            ),
            error: (err, _) => Text(
              l.tagsLoadFailed('$err'),
              style: const TextStyle(
                color: AppColors.statusError,
                fontSize: 13,
              ),
            ),
            data: (tags) {
              if (tags.isEmpty) {
                return Padding(
                  padding: const EdgeInsets.symmetric(vertical: 12),
                  child: Row(
                    children: [
                      const Icon(
                        Icons.label_off_outlined,
                        size: 18,
                        color: AppColors.inactiveGray,
                      ),
                      const SizedBox(width: 8),
                      Expanded(
                        child: Text(
                          l.tagsEmpty,
                          style: const TextStyle(
                            color: AppColors.textSecondary,
                            fontSize: 13,
                          ),
                        ),
                      ),
                    ],
                  ),
                );
              }

              return Wrap(
                spacing: 8,
                runSpacing: 6,
                children: tags.map((tag) {
                  return Chip(
                    label: Text(
                      tag.label,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                    ),
                    labelStyle: const TextStyle(
                      fontWeight: FontWeight.w600,
                      fontSize: 13,
                      color: AppColors.primaryPurple,
                    ),
                    backgroundColor: AppColors.primaryPurple.withValues(
                      alpha: 0.06,
                    ),
                    side: BorderSide(
                      color: AppColors.primaryPurple.withValues(alpha: 0.2),
                    ),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(20),
                    ),
                    deleteIcon: const Icon(Icons.close, size: 16),
                    deleteIconColor: AppColors.primaryPurple,
                    onDeleted: () => _confirmDeleteTag(tag),
                  );
                }).toList(),
              );
            },
          ),

          const SizedBox(height: 14),
          const Divider(height: 1),
          const SizedBox(height: 12),

          // Add new tag: the button sits beside the field when the field
          // keeps a usable width, under it otherwise (small phone, large
          // text).
          LayoutBuilder(
            builder: (context, constraints) {
              final field = TextField(
                controller: _tagController,
                textCapitalization: TextCapitalization.words,
                enabled: !_isAdding,
                decoration: InputDecoration(
                  hintText: l.tagsNewHint,
                  errorText: _tagError,
                  isDense: true,
                  contentPadding: const EdgeInsets.symmetric(
                    horizontal: 14,
                    vertical: 12,
                  ),
                ),
                onSubmitted: (_) => _addTag(),
              );
              final button = ElevatedButton.icon(
                onPressed: _isAdding ? null : _addTag,
                icon: _isAdding
                    ? const SizedBox(
                        width: 16,
                        height: 16,
                        child: CircularProgressIndicator(
                          strokeWidth: 2,
                          color: Colors.white,
                        ),
                      )
                    : const Icon(Icons.add, size: 18),
                label: Text(
                  l.commonAdd,
                  style: const TextStyle(fontWeight: FontWeight.w700),
                ),
                style: ElevatedButton.styleFrom(
                  minimumSize: const Size(0, 44),
                  padding: const EdgeInsets.symmetric(horizontal: 14),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(10),
                  ),
                ),
              );
              final scaler = MediaQuery.textScalerOf(context);
              if (constraints.maxWidth >=
                  scaler.scale(_minFieldWidth + _buttonWidth) + 10) {
                return Row(
                  children: [
                    Expanded(child: field),
                    const SizedBox(width: 10),
                    button,
                  ],
                );
              }
              return Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [field, const SizedBox(height: 8), button],
              );
            },
          ),
        ],
      ),
    );
  }
}
