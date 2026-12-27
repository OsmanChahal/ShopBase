import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import 'app.dart';
import 'providers/locale_provider.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();

  await Supabase.initialize(
    url: 'https://efxgqkiyorfcmosvklob.supabase.co',
    publishableKey: 'sb_publishable_Tr9g1uq3jeP1DqHjwny3Mw_dN167AUO',
  );

  // Read the saved language before the first frame.
  final prefs = await SharedPreferences.getInstance();

  runApp(
    ProviderScope(
      overrides: [
        localeProvider.overrideWith((ref) => LocaleController(prefs)),
      ],
      child: const CrmPosApp(),
    ),
  );
}
