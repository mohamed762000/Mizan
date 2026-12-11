import 'dart:convert';
import 'dart:typed_data';

import 'package:sodium/sodium_sumo.dart';

/// All cryptography MIZAN uses, on top of libsodium (Phase 0 §6.2, D4).
/// Nothing here is hand-written cryptography: only libsodium primitives.
///
/// - XChaCha20-Poly1305 for records and backup files.
/// - X25519 sealed boxes to hand the vault key to a device.
/// - Argon2id to turn a backup password into a key.
/// - BLAKE2b (generic hash) for derived tokens and the pairing check code.
class VaultCrypto {
  VaultCrypto(this.sodium);

  static Future<VaultCrypto> create() async => VaultCrypto(await SodiumSumoInit.init());

  final SodiumSumo sodium;

  static const keyBytes = 32;

  Uint8List randomBytes(int n) => sodium.randombytes.buf(n);

  // ---- Device keys -------------------------------------------------------

  /// Returns (publicKey, secretKey) as raw bytes, to keep in secure storage.
  (Uint8List, Uint8List) newDeviceKeyPair() {
    final pair = sodium.crypto.box.keyPair();
    try {
      return (Uint8List.fromList(pair.publicKey), pair.secretKey.extractBytes());
    } finally {
      pair.secretKey.dispose();
    }
  }

  /// Seals [message] (a vault key) so only the owner of [publicKey] opens it.
  Uint8List seal(Uint8List message, Uint8List publicKey) =>
      sodium.crypto.box.seal(message: message, publicKey: publicKey);

  Uint8List openSealed(Uint8List cipherText, Uint8List publicKey, Uint8List secretKey) {
    final secret = SecureKey.fromList(sodium, secretKey);
    try {
      return sodium.crypto.box.sealOpen(cipherText: cipherText, publicKey: publicKey, secretKey: secret);
    } finally {
      secret.dispose();
    }
  }

  // ---- Records -----------------------------------------------------------

  /// Encrypts [plain] with a vault key. [context] is authenticated but not
  /// secret (vault and key epoch), so a record cannot be moved elsewhere.
  ({Uint8List nonce, Uint8List cipherText}) encrypt(Uint8List plain, Uint8List key, String context) {
    final aead = sodium.crypto.aeadXChaCha20Poly1305IETF;
    final nonce = randomBytes(aead.nonceBytes);
    final k = SecureKey.fromList(sodium, key);
    try {
      final c = aead.encrypt(
        message: plain,
        nonce: nonce,
        key: k,
        additionalData: Uint8List.fromList(utf8.encode(context)),
      );
      return (nonce: nonce, cipherText: c);
    } finally {
      k.dispose();
    }
  }

  /// Throws [SodiumException] when the key is wrong or data was changed.
  Uint8List decrypt(Uint8List cipherText, Uint8List nonce, Uint8List key, String context) {
    final k = SecureKey.fromList(sodium, key);
    try {
      return sodium.crypto.aeadXChaCha20Poly1305IETF.decrypt(
        cipherText: cipherText,
        nonce: nonce,
        key: k,
        additionalData: Uint8List.fromList(utf8.encode(context)),
      );
    } finally {
      k.dispose();
    }
  }

  // ---- Passwords ---------------------------------------------------------

  int get saltBytes => sodium.crypto.pwhash.saltBytes;

  /// Argon2id. Limits are stored with the backup so they can change later.
  Uint8List passwordKey(String password, Uint8List salt, {required int opsLimit, required int memLimit}) {
    final key = sodium.crypto.pwhash.callStr(
      outLen: keyBytes,
      password: password,
      alg: CryptoPwhashAlgorithm.argon2id13,
      salt: salt,
      opsLimit: opsLimit,
      memLimit: memLimit,
    );
    try {
      return key.extractBytes();
    } finally {
      key.dispose();
    }
  }

  // ---- Derived values ----------------------------------------------------

  Uint8List hash(Uint8List message, {Uint8List? key, int outLen = 32}) {
    if (key == null) return sodium.crypto.genericHash(message: message, outLen: outLen);
    final k = SecureKey.fromList(sodium, key);
    try {
      return sodium.crypto.genericHash(message: message, outLen: outLen, key: k);
    } finally {
      k.dispose();
    }
  }

  Uint8List _derive(Uint8List secret, String label) =>
      hash(Uint8List.fromList(utf8.encode(label)), key: secret);

  /// Key pair that the recovery key opens. Only its public half is uploaded.
  (Uint8List, Uint8List) recoveryKeyPair(Uint8List recoveryKey) {
    final seed = SecureKey.fromList(sodium, _derive(recoveryKey, 'mizan.recovery.box.v1'));
    try {
      final pair = sodium.crypto.box.seedKeyPair(seed);
      try {
        return (Uint8List.fromList(pair.publicKey), pair.secretKey.extractBytes());
      } finally {
        pair.secretKey.dispose();
      }
    } finally {
      seed.dispose();
    }
  }

  /// Token sent to the server to find the vault; the server keeps only its hash.
  Uint8List recoveryToken(Uint8List recoveryKey) => _derive(recoveryKey, 'mizan.recovery.auth.v1');

  /// What the server compares when a device answers a pairing code.
  Uint8List pairingProof(Uint8List secret) => _derive(secret, 'mizan.pairing.proof.v1');

  /// Six digits both devices show, so the person can see they talk to each
  /// other and not to someone in the middle.
  String pairingCheckCode(Uint8List secret, Uint8List joinerPublicKey) {
    final h = hash(joinerPublicKey, key: _derive(secret, 'mizan.pairing.sas.v1'), outLen: 16);
    final n = ((h[0] << 24) | (h[1] << 16) | (h[2] << 8) | h[3]) & 0x7fffffff;
    return (n % 1000000).toString().padLeft(6, '0');
  }
}

/// Recovery key shown once to the person: 32 random bytes in Crockford
/// Base32 with a 2-character check, in groups that are easy to copy.
abstract final class RecoveryKeyText {
  static const _alphabet = '0123456789ABCDEFGHJKMNPQRSTVWXYZ';

  static String encode(Uint8List key, Uint8List Function(Uint8List) checksum) {
    final body = _toBase32(key);
    final check = _toBase32(checksum(key)).substring(0, 2);
    final all = body + check;
    final groups = <String>[];
    for (var i = 0; i < all.length; i += 6) {
      groups.add(all.substring(i, i + 6 > all.length ? all.length : i + 6));
    }
    return groups.join('-');
  }

  /// Returns null if the text is not a valid recovery key (typo or wrong length).
  static Uint8List? decode(String text, Uint8List Function(Uint8List) checksum) {
    final clean = text
        .toUpperCase()
        .replaceAll(RegExp(r'[\s\-]'), '')
        .replaceAll('O', '0')
        .replaceAll(RegExp('[IL]'), '1');
    if (clean.length != 54 || clean.split('').any((c) => !_alphabet.contains(c))) return null;
    final key = _fromBase32(clean.substring(0, 52), 32);
    final check = _toBase32(checksum(key)).substring(0, 2);
    return check == clean.substring(52) ? key : null;
  }

  static String _toBase32(Uint8List data) {
    final out = StringBuffer();
    var buffer = 0;
    var bits = 0;
    for (final b in data) {
      buffer = (buffer << 8) | b;
      bits += 8;
      while (bits >= 5) {
        out.write(_alphabet[(buffer >> (bits - 5)) & 31]);
        bits -= 5;
      }
      buffer &= (1 << bits) - 1;
    }
    if (bits > 0) out.write(_alphabet[(buffer << (5 - bits)) & 31]);
    return out.toString();
  }

  static Uint8List _fromBase32(String text, int length) {
    final out = <int>[];
    var buffer = 0;
    var bits = 0;
    for (final c in text.split('')) {
      buffer = (buffer << 5) | _alphabet.indexOf(c);
      bits += 5;
      if (bits >= 8) {
        out.add((buffer >> (bits - 8)) & 0xff);
        bits -= 8;
        buffer &= (1 << bits) - 1;
      }
    }
    return Uint8List.fromList(out.take(length).toList());
  }
}
