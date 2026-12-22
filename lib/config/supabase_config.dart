/// Environment-configurable Supabase connection settings.
///
/// Override at build time using `--dart-define`:
/// `flutter build web --dart-define=SUPABASE_URL=... --dart-define=SUPABASE_PUBLISHABLE_KEY=...`
///
/// SECURITY NOTE: Only a Supabase *publishable* (anon) key belongs in client code.
/// Never embed a `service_role` / `sb_secret_` key in Flutter.
abstract final class SupabaseConfig {
  static const String restBaseUrl = String.fromEnvironment(
    'SUPABASE_REST_URL',
    defaultValue: 'https://zevojyhbujsyieftyamz.supabase.co/rest/v1',
  );

  static const String publishableKey = String.fromEnvironment(
    'SUPABASE_PUBLISHABLE_KEY',
    defaultValue: 'sb_publishable_Bd47fXo0VbPcf-XthjB8YA_QCUC892Y',
  );

  /// Enforce HTTPS-only transport to prevent MITM / credential downgrade.
  static Uri buildTableUri(String table, [Map<String, String>? queryParameters]) {
    final cleanBase = restBaseUrl.endsWith('/')
        ? restBaseUrl.substring(0, restBaseUrl.length - 1)
        : restBaseUrl;
    final uri = Uri.parse('$cleanBase/$table').replace(
      queryParameters: queryParameters,
    );
    if (uri.scheme != 'https') {
      throw StateError('Insecure Supabase URL rejected: HTTPS is required.');
    }
    return uri;
  }
}
