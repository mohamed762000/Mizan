import 'package:sodium/sodium_sumo.dart';

/// Turns a PIN into a salted Argon2id hash, so the PIN itself is never
/// stored (PRD §19).
abstract interface class PinHasher {
  Future<String> hash(String pin);
  Future<bool> verify(String pin, String hash);
}

/// libsodium `crypto_pwhash_str` (Argon2id, random salt in the output).
class SodiumPinHasher implements PinHasher {
  SodiumPinHasher._(this._sodium);

  static Future<SodiumPinHasher> create() async =>
      SodiumPinHasher._(await SodiumSumoInit.init());

  final SodiumSumo _sodium;

  @override
  Future<String> hash(String pin) async {
    final pwhash = _sodium.crypto.pwhash;
    return pwhash.str(
      password: pin,
      opsLimit: pwhash.opsLimitModerate,
      memLimit: pwhash.memLimitInteractive,
    );
  }

  @override
  Future<bool> verify(String pin, String hash) async =>
      _sodium.crypto.pwhash.strVerify(passwordHash: hash, password: pin);
}
