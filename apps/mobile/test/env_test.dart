import 'dart:convert';

import 'package:flutter_test/flutter_test.dart';
import 'package:mizan/app/env.dart';

String fakeJwt(String role) {
  String part(Map<String, Object> m) => base64Url.encode(utf8.encode(jsonEncode(m))).replaceAll('=', '');
  return '${part({'alg': 'HS256'})}.${part({'role': role, 'ref': 'x'})}.sig';
}

void main() {
  const url = 'https://example.supabase.co';

  test('publishable and anon keys are accepted', () {
    expect(validateSupabaseConfig(url, 'sb_publishable_abc'), isNull);
    expect(validateSupabaseConfig(url, fakeJwt('anon')), isNull);
  });

  test('secret and service_role keys are rejected', () {
    expect(validateSupabaseConfig(url, 'sb_secret_abc'), isNotNull);
    expect(validateSupabaseConfig(url, fakeJwt('service_role')), isNotNull);
  });

  test('missing values and non-https urls are rejected', () {
    expect(validateSupabaseConfig('', 'sb_publishable_abc'), 'missing');
    expect(validateSupabaseConfig('http://example.supabase.co', 'sb_publishable_abc'), isNotNull);
  });

  test('without --dart-define the app runs offline-only', () {
    expect(Env.hasSupabase, isFalse);
  });
}
