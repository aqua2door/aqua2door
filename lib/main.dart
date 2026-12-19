import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

import 'core/config/supabase_config.dart';
import 'core/theme/app_theme.dart';
import 'features/app/presentation/pages/app_shell.dart';
import 'features/app/presentation/pages/setup_required_page.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();

  if (SupabaseConfig.isConfigured) {
    await Supabase.initialize(
      url: SupabaseConfig.url,
      anonKey: SupabaseConfig.anonKey,
      authOptions: const FlutterAuthClientOptions(
        authFlowType: AuthFlowType.pkce,
      ),
    );
  }

  runApp(const ProviderScope(child: Aqua2DoorApp()));
}

class Aqua2DoorApp extends StatelessWidget {
  const Aqua2DoorApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'TankerGo',
      debugShowCheckedModeBanner: false,
      theme: AppTheme.light,
      home: SupabaseConfig.isConfigured
          ? const AppShell()
          : const SetupRequiredPage(),
    );
  }
}
