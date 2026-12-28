import 'package:flutter/material.dart';

import '../../l10n/app_localizations.dart';

import '../../widgets/offline_scope_boundary.dart';
import 'manage_tags_section.dart';

/// Customer tags, opened from the side menu.
class ManageTagsScreen extends StatelessWidget {
  const ManageTagsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text(AppLocalizations.of(context).tagsTitle)),
      body: const OfflineScopeBoundary(
        child: SingleChildScrollView(
          padding: EdgeInsets.all(16),
          child: ManageTagsSection(),
        ),
      ),
    );
  }
}
