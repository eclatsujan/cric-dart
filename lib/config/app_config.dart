enum AuthMode { mock, supabase }

class AppConfig {
  const AppConfig({
    required this.authMode,
    this.supabaseUrl,
    this.supabasePublishableKey,
  });

  final AuthMode authMode;
  final String? supabaseUrl;
  final String? supabasePublishableKey;

  factory AppConfig.fromEnvironment() {
    const mode = String.fromEnvironment('AUTH_MODE', defaultValue: 'mock');
    const url = String.fromEnvironment('SUPABASE_URL');
    const publishableKey = String.fromEnvironment('SUPABASE_PUBLISHABLE_KEY');

    return AppConfig(
      authMode: mode == 'supabase' ? AuthMode.supabase : AuthMode.mock,
      supabaseUrl: url.isEmpty ? null : url,
      supabasePublishableKey: publishableKey.isEmpty ? null : publishableKey,
    );
  }

  bool get useSupabase =>
      authMode == AuthMode.supabase &&
      supabaseUrl != null &&
      supabasePublishableKey != null;
}
