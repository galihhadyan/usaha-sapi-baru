class SupabaseConfig {
  // Salin file ini jadi supabase_config.dart lalu isi dengan data project Supabase kamu.
  // Dashboard Supabase > Project Settings > API
  static const String url = 'https://ISI_PROJECT_URL_KAMU.supabase.co';
  static const String publishableKey = 'ISI_PUBLISHABLE_KEY_KAMU';

  static bool get isConfigured =>
      !url.contains('ISI_PROJECT_URL_KAMU') && !publishableKey.contains('ISI_PUBLISHABLE_KEY_KAMU');
}
