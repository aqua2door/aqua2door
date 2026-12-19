class SupabaseConfig {
  const SupabaseConfig._();

  static const url = String.fromEnvironment('SUPABASE_URL');
  static const anonKey = String.fromEnvironment('SUPABASE_ANON_KEY');
  static const devBypassAuth =
      bool.fromEnvironment('DEV_BYPASS_AUTH', defaultValue: false);

  static bool get isConfigured =>
      url.startsWith('https://') && anonKey.isNotEmpty;
}
