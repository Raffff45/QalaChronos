import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

import 'app.dart';
import 'services/supabase_config.dart';
import 'state/app_state.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  final prefs = await SharedPreferences.getInstance();
  if (SupabaseConfig.configured) {
    try {
      await Supabase.initialize(
        url: SupabaseConfig.url,
        anonKey: SupabaseConfig.publishableKey,
      );
      SupabaseConfig.ready = true;
    } catch (_) {
      // The offline guide should remain usable even if auth initialization fails.
      debugPrint('Supabase initialization failed');
    }
  }
  runApp(QalaApp(state: AppState(prefs)));
}
