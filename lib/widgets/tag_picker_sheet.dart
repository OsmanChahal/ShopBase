import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../models/tag.dart';
import '../l10n/app_localizations.dart';
import '../providers/tag_provider.dart';
import '../theme/app_colors.dart';

/// Maximum number of tags allowed per customer.
const int kMaxTagsPerCustomer = 4;

/// Opens [TagPickerSheet] for a customer as a rounded bottom sheet.
void showTagPicker(
  BuildContext context, {
  required String customerId,
  required List<Tag> currentTags,
}) {
  showModalBottomSheet(
    context: context,
    isScrollControlled: true,
    shape: const RoundedRectangleBorder(
      borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
    ),
    builder: (_) => TagPickerSheet(
      customerId: customerId,
      currentTags: currentTags,
    ),
  );
}

/// A reusable bottom-sheet picker for attaching tags to a customer.
///
/// Shows the business's tag library (minus already-attached tags),
/// with an inline quick-create field for new tags.
class TagPickerSheet extends ConsumerStatefulWidget {
  final String customerId;
  final List<Tag> currentTags;

  const TagPickerSheet({
    super.key,
    required this.customerId,
    required this.currentTags,
  });

  @override
  ConsumerState<TagPickerSheet> createState() => _TagPickerSheetState();
}

class _TagPickerSheetState extends ConsumerState<TagPickerSheet> {
  /// Narrowest the new-tag field may get beside its button, at normal text
  /// size.
  static const _minFieldWidth = 140.0;

  /// About the "Create & Add" button's width at normal text size.
  static const _buttonWidth = 110.0;

  final _newTagController = TextEditingController();
  bool _isCreating = false;
  String? _errorText;

  AppLocalizations get _l => AppLocalizations.of(context);

  Set<String> get _attachedIds => widget.currentTags.map((t) => t.id).toSet();

  @override
  void dispose() {
    _newTagController.dispose();
    super.dispose();
  }

  Future<void> _attachTag(Tag tag) async {
    Navigator.of(context).pop();
    try {
      await ref.read(tagActionsProvider).attachTagToCustomer(
            widget.customerId,
            tag.id,
          );
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(
              _l.tagPickerAddFailed(
                e.toString().replaceAll('Exception: ', ''),
              ),
            ),
          ),
        );
      }
    }
  }

  Future<void> _createAndAttach() async {
    final label = _newTagController.text.trim();
    if (label.isEmpty) {
      setState(() => _errorText = _l.tagsNameEmpty);
      return;
    }

    setState(() {
      _isCreating = true;
      _errorText = null;
    });

    try {
      await ref.read(tagActionsProvider).addAndAttachTag(
            label,
            widget.customerId,
          );
      if (mounted) Navigator.of(context).pop();
    } catch (e) {
      if (mounted) {
        setState(() {
          _isCreating = false;
          _errorText = e.toString().replaceAll('Exception: ', '');
        });
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final allTagsAsync = ref.watch(tagListProvider);
    final media = MediaQuery.of(context);
    final keyboard = media.viewInsets.bottom;

    // Sits on top of the keyboard and scrolls when the tags, the create
    // field and the keyboard don't all fit.
    return Padding(
      padding: EdgeInsets.only(bottom: keyboard),
      child: ConstrainedBox(
        constraints: BoxConstraints(
          maxHeight: ((media.size.height - media.padding.top - keyboard) * 0.9)
              .clamp(0.0, double.infinity),
        ),
        child: SingleChildScrollView(
          padding: const EdgeInsets.fromLTRB(20, 16, 20, 20),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Drag handle
              Center(
                child: Container(
                  width: 40,
                  height: 4,
                  decoration: BoxDecoration(
                    color: theme.colorScheme.onSurface.withValues(alpha: 0.2),
                    borderRadius: BorderRadius.circular(2),
                  ),
                ),
              ),
              const SizedBox(height: 14),

              // Header
              Row(
                children: [
                  const Icon(Icons.label_outline_rounded,
                      size: 22, color: AppColors.primaryPurple),
                  const SizedBox(width: 8),
                  Expanded(
                    child: Text(
                      _l.tagPickerTitle,
                      style: theme.textTheme.titleMedium?.copyWith(
                        fontWeight: FontWeight.w700,
                        color: AppColors.textPrimary,
                      ),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 14),

              // Available tags
              allTagsAsync.when(
                loading: () => const Center(
                  child: Padding(
                    padding: EdgeInsets.all(20),
                    child: CircularProgressIndicator(),
                  ),
                ),
                error: (err, _) => Center(
                  child: Text(
                    _l.tagsLoadFailed('$err'),
                    textAlign: TextAlign.center,
                    style: const TextStyle(color: AppColors.statusError),
                  ),
                ),
                data: (allTags) {
                  final available = allTags
                      .where((t) => !_attachedIds.contains(t.id))
                      .toList();

                  if (allTags.isEmpty) {
                    // Business has no tags at all
                    return Container(
                      padding: const EdgeInsets.symmetric(vertical: 24),
                      width: double.infinity,
                      child: Column(
                        children: [
                          const Icon(Icons.label_off_outlined,
                              size: 36, color: AppColors.inactiveGray),
                          const SizedBox(height: 8),
                          Text(
                            _l.tagPickerEmpty,
                            textAlign: TextAlign.center,
                            style: const TextStyle(
                              color: AppColors.textSecondary,
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                          const SizedBox(height: 4),
                          Text(
                            _l.tagPickerEmptyHint,
                            style: const TextStyle(
                              color: AppColors.textSecondary,
                              fontSize: 12,
                            ),
                            textAlign: TextAlign.center,
                          ),
                        ],
                      ),
                    );
                  }

                  if (available.isEmpty) {
                    return Container(
                      padding: const EdgeInsets.symmetric(vertical: 16),
                      width: double.infinity,
                      child: Text(
                        _l.tagPickerAllAttached,
                        style: const TextStyle(
                          color: AppColors.textSecondary,
                          fontSize: 13,
                        ),
                        textAlign: TextAlign.center,
                      ),
                    );
                  }

                  return Wrap(
                    spacing: 8,
                    runSpacing: 6,
                    children: available.map((tag) {
                      return ActionChip(
                        label: Text(
                          tag.label,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                        ),
                        avatar: const Icon(Icons.add, size: 16),
                        onPressed: () => _attachTag(tag),
                        backgroundColor:
                            AppColors.primaryPurple.withValues(alpha: 0.06),
                        labelStyle: const TextStyle(
                          color: AppColors.primaryPurple,
                          fontWeight: FontWeight.w600,
                          fontSize: 13,
                        ),
                        side: BorderSide(
                          color: AppColors.primaryPurple.withValues(alpha: 0.2),
                        ),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(20),
                        ),
                      );
                    }).toList(),
                  );
                },
              ),

              const SizedBox(height: 16),
              const Divider(height: 1),
              const SizedBox(height: 12),

              // Quick-create new tag
              Text(
                _l.tagPickerOrCreate,
                style: theme.textTheme.labelMedium?.copyWith(
                  color: AppColors.textSecondary,
                  fontWeight: FontWeight.w600,
                ),
              ),
              const SizedBox(height: 8),
              _createRow(),
            ],
          ),
        ),
      ),
    );
  }

  /// The new-tag field with its "Create & Add" button: side by side when the
  /// field keeps a usable width, the button under it otherwise.
  Widget _createRow() {
    final field = TextField(
      controller: _newTagController,
      textCapitalization: TextCapitalization.words,
      enabled: !_isCreating,
      decoration: InputDecoration(
        hintText: _l.tagPickerHint,
        errorText: _errorText,
        isDense: true,
        contentPadding: const EdgeInsets.symmetric(
          horizontal: 14,
          vertical: 12,
        ),
      ),
      onSubmitted: (_) => _createAndAttach(),
    );
    final button = ElevatedButton(
      onPressed: _isCreating ? null : _createAndAttach,
      style: ElevatedButton.styleFrom(
        minimumSize: const Size(0, 44),
        padding: const EdgeInsets.symmetric(horizontal: 16),
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(10),
        ),
      ),
      child: _isCreating
          ? const SizedBox(
              width: 18,
              height: 18,
              child: CircularProgressIndicator(
                strokeWidth: 2,
                color: Colors.white,
              ),
            )
          : Text(
              _l.tagPickerCreate,
              textAlign: TextAlign.center,
              style: const TextStyle(
                fontWeight: FontWeight.w700,
                fontSize: 13,
              ),
            ),
    );

    return LayoutBuilder(
      builder: (context, constraints) {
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
    );
  }
}
