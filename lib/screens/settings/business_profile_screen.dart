import 'package:flutter/material.dart';

import '../../widgets/offline_scope_boundary.dart';
import 'business_profile_form.dart';

/// Business name and type, opened from the side menu.
class BusinessProfileScreen extends StatelessWidget {
  const BusinessProfileScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Business profile')),
      body: const OfflineScopeBoundary(
        child: SingleChildScrollView(
          padding: EdgeInsets.all(16),
          child: BusinessProfileForm(),
        ),
      ),
    );
  }
}
