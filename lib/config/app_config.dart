enum AuthMode { mock, supabase }

enum AppEnvironment { local, production }

class AppConfig {
  const AppConfig({
    required this.authMode,
    required this.environment,
    this.supabaseUrl,
    this.supabasePublishableKey,
  });

  final AuthMode authMode;
  final AppEnvironment environment;
  final String? supabaseUrl;
  final String? supabasePublishableKey;

  factory AppConfig.fromEnvironment() {
    const mode = String.fromEnvironment('AUTH_MODE', defaultValue: 'mock');
    const environment = String.fromEnvironment(
      'APP_ENV',
      defaultValue: 'local',
    );
    const url = String.fromEnvironment('SUPABASE_URL');
    const publishableKey = String.fromEnvironment('SUPABASE_PUBLISHABLE_KEY');

    if (mode != 'mock' && mode != 'supabase') {
      throw StateError('AUTH_MODE must be either mock or supabase.');
    }
    if (environment != 'local' && environment != 'production') {
      throw StateError('APP_ENV must be either local or production.');
    }

    return AppConfig(
      authMode: mode == 'supabase' ? AuthMode.supabase : AuthMode.mock,
      environment: environment == 'production'
          ? AppEnvironment.production
          : AppEnvironment.local,
      supabaseUrl: url.isEmpty ? null : url,
      supabasePublishableKey: publishableKey.isEmpty ? null : publishableKey,
    );
  }

  bool get useSupabase =>
      authMode == AuthMode.supabase &&
      supabaseUrl != null &&
      supabasePublishableKey != null;

  bool get isProduction => environment == AppEnvironment.production;
}
