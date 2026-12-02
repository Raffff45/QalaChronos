/// Copy your Project URL and publishable (or legacy anon) key here.
/// Never put a secret or service_role key in a Flutter application.
class SupabaseConfig {
  static const url = 'https://ixmqtfrtykvdlayaqahd.supabase.co';
  static const publishableKey = 'sb_publishable_f2Nu7aPaGxueOqUqLGSW_w_VXmA46sy';
  static bool ready = false;

  static bool get configured =>
      url.trim().isNotEmpty && publishableKey.trim().isNotEmpty;
}
