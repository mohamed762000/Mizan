import 'dart:convert';

/// Build-time configuration passed with `--dart-define` (see codemagic.yaml).
///
/// Only public values belong here. The Supabase publishable key is designed
/// to ship inside apps; access is enforced by Row Level Security. A secret or
/// service-role key must never be compiled into the app.
abstract final class Env {
  static const supabaseUrl = String.fromEnvironment('SUPABASE_URL');
  static const supabasePublishableKey = String.fromEnvironment('SUPABASE_PUBLISHABLE_KEY');

  /// True when both values are present and look safe to use.
  static bool get hasSupabase =>
      validateSupabaseConfig(supabaseUrl, supabasePublishableKey) == null;
}

/// Returns null when the pair is usable, otherwise the reason it is not.
String? validateSupabaseConfig(String url, String key) {
  if (url.isEmpty || key.isEmpty) return 'missing';
  final uri = Uri.tryParse(url);
  if (uri == null || uri.scheme != 'https' || uri.host.isEmpty) return 'url must be https';
  if (key.startsWith('sb_secret_')) return 'secret key must not be shipped in the app';
  if (_isServiceRoleJwt(key)) return 'service_role key must not be shipped in the app';
  return null;
}

bool _isServiceRoleJwt(String key) {
  final parts = key.split('.');
  if (parts.length != 3) return false;
  try {
    final normalized = parts[1].padRight((parts[1].length + 3) ~/ 4 * 4, '=');
    final payload = String.fromCharCodes(_base64UrlDecode(normalized));
    return payload.contains('"role":"service_role"');
  } on FormatException {
    return false;
  }
}

List<int> _base64UrlDecode(String input) =>
    const Base64Codec.urlSafe().decode(input);
