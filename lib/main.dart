import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

import 'config/app_config.dart';
import 'screens/home_screen.dart';
import 'screens/login_screen.dart';
import 'services/auth_gateway.dart';
import 'services/auth_service.dart';
import 'services/mock_auth_gateway.dart';
import 'services/supabase_auth_gateway.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  final config = AppConfig.fromEnvironment();

  if (config.authMode == AuthMode.supabase && !config.useSupabase) {
    throw StateError(
      'AUTH_MODE=supabase requires SUPABASE_URL and SUPABASE_PUBLISHABLE_KEY.',
    );
  }

  AuthGateway gateway;
  if (config.useSupabase) {
    await Supabase.initialize(
      url: config.supabaseUrl!,
      publishableKey: config.supabasePublishableKey!,
    );
    gateway = SupabaseAuthGateway(Supabase.instance.client);
  } else {
    gateway = MockAuthGateway();
  }

  runApp(
    ChangeNotifierProvider(
      create: (_) => AuthService(gateway: gateway),
      child: const MyApp(),
    ),
  );
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Cricket Scoreboard',
      theme: ThemeData(
        primarySwatch: Colors.blue,
        useMaterial3: true,
      ),
      home: Consumer<AuthService>(
        builder: (context, authService, _) {
          if (authService.isLoading) {
            return const Scaffold(
              body: Center(child: CircularProgressIndicator()),
            );
          }
          return authService.isAuthenticated
              ? const HomeScreen()
              : const LoginScreen();
        },
      ),
    );
  }
}
