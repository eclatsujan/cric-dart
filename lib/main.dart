import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

import 'config/app_config.dart';
import 'screens/app_menu_screen.dart';
import 'screens/login_screen.dart';
import 'services/auth_gateway.dart';
import 'services/auth_service.dart';
import 'services/club_repository.dart';
import 'services/mock_auth_gateway.dart';
import 'services/mock_club_repository.dart';
import 'services/match_repository.dart';
import 'services/mock_match_repository.dart';
import 'services/supabase_match_repository.dart';
import 'services/supabase_auth_gateway.dart';
import 'services/supabase_club_repository.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  final config = AppConfig.fromEnvironment();

  if ((config.authMode == AuthMode.supabase || config.isProduction) &&
      !config.useSupabase) {
    throw StateError(
      'Production and Supabase mode require SUPABASE_URL and '
      'SUPABASE_PUBLISHABLE_KEY.',
    );
  }

  AuthGateway gateway;
  late final ClubRepository clubRepository;
  late final MatchRepository matchRepository;
  if (config.useSupabase) {
    await Supabase.initialize(
      url: config.supabaseUrl!,
      publishableKey: config.supabasePublishableKey!,
    );
    gateway = SupabaseAuthGateway(
      Supabase.instance.client,
      supabaseUrl: config.supabaseUrl!,
      publishableKey: config.supabasePublishableKey!,
    );
    clubRepository = SupabaseClubRepository(Supabase.instance.client);
    matchRepository = SupabaseMatchRepository(Supabase.instance.client);
  } else {
    gateway = MockAuthGateway();
    clubRepository = MockClubRepository();
    matchRepository = MockMatchRepository();
  }

  runApp(
    MultiProvider(
      providers: [
        ChangeNotifierProvider(
          create: (_) => AuthService(gateway: gateway),
        ),
        Provider<ClubRepository>.value(value: clubRepository),
        Provider<MatchRepository>.value(value: matchRepository),
      ],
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
      home: const AuthGate(),
    );
  }
}

class AuthGate extends StatelessWidget {
  const AuthGate({super.key});

  @override
  Widget build(BuildContext context) {
    return Consumer<AuthService>(
      builder: (context, authService, _) {
        if (authService.isLoading) {
          return const Scaffold(
            body: Center(child: CircularProgressIndicator()),
          );
        }
        return authService.isAuthenticated
            ? const AppMenuScreen()
            : const LoginScreen();
      },
    );
  }
}
