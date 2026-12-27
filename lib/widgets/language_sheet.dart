import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../l10n/app_localizations.dart';
import '../providers/locale_provider.dart';
import '../theme/app_colors.dart';

/// The name of the app's current language, written in that language
/// ("English" or "العربية").
String currentLanguageName(BuildContext context) {
  final l = AppLocalizations.of(context);
  return Localizations.localeOf(context).languageCode == 'ar'
      ? l.languageArabic
      : l.languageEnglish;
}

/// Lets the user pick the app's language: the phone's, English or Arabic.
/// The app switches as soon as a row is tapped, and the sheet closes.
Future<void> showLanguageSheet(BuildContext context) {
  return showModalBottomSheet<void>(
    context: context,
    isScrollControlled: true,
    useSafeArea: true,
    showDragHandle: true,
    backgroundColor: AppColors.baseWhite,
    shape: const RoundedRectangleBorder(
      borderRadius: BorderRadius.vertical(top: Radius.circular(25)),
    ),
    builder: (_) => const _LanguageSheet(),
  );
}

/// The phone's language, stored as no choice at all.
const _phone = 'phone';

class _LanguageSheet extends ConsumerWidget {
  const _LanguageSheet();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l = AppLocalizations.of(context);
    final chosen = ref.watch(localeProvider)?.languageCode ?? _phone;

    void choose(String? code) {
      if (code == null) return;
      ref
          .read(localeProvider.notifier)
          .setLocale(code == _phone ? null : Locale(code));
      Navigator.of(context).pop();
    }

    return SingleChildScrollView(
      padding: const EdgeInsetsDirectional.fromSTEB(8, 0, 8, 24),
      child: RadioGroup<String>(
        groupValue: chosen,
        onChanged: choose,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Padding(
              padding: const EdgeInsetsDirectional.fromSTEB(16, 0, 16, 8),
              child: Semantics(
                header: true,
                child: Text(
                  l.languageTitle,
                  style: Theme.of(context).textTheme.titleLarge,
                ),
              ),
            ),
            RadioListTile<String>(
              key: const Key('language-phone'),
              value: _phone,
              title: Text(l.languagePhone),
              subtitle: Text(l.languagePhoneHint),
            ),
            RadioListTile<String>(
              key: const Key('language-en'),
              value: 'en',
              title: Text(l.languageEnglish),
            ),
            RadioListTile<String>(
              key: const Key('language-ar'),
              value: 'ar',
              title: Text(l.languageArabic),
            ),
          ],
        ),
      ),
    );
  }
}
