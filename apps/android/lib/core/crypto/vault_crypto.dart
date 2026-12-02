// SPDX-License-Identifier: GPL-3.0-or-later

import 'dart:convert';
import 'dart:math';
import 'dart:typed_data';

import 'package:cryptography/cryptography.dart';
import 'package:flutter/foundation.dart';

/// Cryptographic core implementing `specs/v1/crypto/crypto-spec.v1.md`.
///
/// Uses:
/// - Argon2id (RFC 9106) with parameters read dynamically from header metadata
/// - HKDF-SHA-256 (RFC 5869) for domain & per-blob key separation
/// - AES-256-GCM (NIST SP 800-38D) with unique per-key nonces & mandatory AAD
class VaultCrypto {
  VaultCrypto({
    AesGcm? aesGcm,
    Hkdf? hkdf,
    Sha256? sha256,
  })  : _aesGcm = aesGcm ?? AesGcm.with256bits(),
        _hkdf = hkdf ?? Hkdf(hmac: Hmac.sha256(), outputLength: 32),
        _sha256 = sha256 ?? Sha256();

  static const int chunkSizeBytes = 1048576; // 1 MiB
  static const int maxChunkIndex = 0xFFFFFFFF; // uint32 max

  /// Candidate Argon2id profile pending cross-platform benchmark confirmation.
  static const Argon2idParams primaryCandidateKdf = Argon2idParams(
    memoryKiB: 32768, // 32 MiB
    iterations: 3,
    parallelism: 1,
  );

  static const Argon2idParams lowRamFallbackKdf = Argon2idParams(
    memoryKiB: 19456, // 19 MiB (OWASP floor)
    iterations: 4,
    parallelism: 1,
  );

  final AesGcm _aesGcm;
  final Hkdf _hkdf;
  final Sha256 _sha256;
  final Random _csprng = Random.secure();

  Uint8List randomBytes(int length) {
    final out = Uint8List(length);
    for (var i = 0; i < length; i++) {
      out[i] = _csprng.nextInt(256);
    }
    return out;
  }

  /// Generates a fresh RFC 4122 UUIDv4 string using OS CSPRNG.
  String generateUuidV4() {
    final b = randomBytes(16);
    b[6] = (b[6] & 0x0f) | 0x40;
    b[8] = (b[8] & 0x3f) | 0x80;
    final hex = bytesToHex(b);
    return '${hex.substring(0, 8)}-${hex.substring(8, 12)}-'
        '${hex.substring(12, 16)}-${hex.substring(16, 20)}-${hex.substring(20, 32)}';
  }

  Future<Uint8List> deriveKek({
    required String passphrase,
    required Uint8List salt,
    required Argon2idParams params,
  }) async {
    final kdf = Argon2id(
      memory: params.memoryKiB,
      parallelism: params.parallelism,
      iterations: params.iterations,
      hashLength: 32,
    );
    final secretKey = await kdf.deriveKey(
      secretKey: SecretKey(utf8.encode(passphrase)),
      nonce: salt,
    );
    return Uint8List.fromList(await secretKey.extractBytes());
  }

  Future<VaultEnvelopeHeader> createVaultEnvelope({
    required String vaultId,
    required String passphrase,
    Argon2idParams kdfParams = lowRamFallbackKdf,
  }) async {
    final vmk = randomBytes(32);
    try {
      final salt = randomBytes(16);
      final kek = await deriveKek(
        passphrase: passphrase,
        salt: salt,
        params: kdfParams,
      );
      try {
        final slot = await _wrapVmk(
          vaultId: vaultId,
          vmk: vmk,
          kek: kek,
          salt: salt,
          kdfParams: kdfParams,
        );
        return VaultEnvelopeHeader(
          formatVersion: 1,
          vaultId: vaultId,
          cipherId: 'aes-256-gcm',
          passphraseSlot: slot,
        );
      } finally {
        zeroize(kek);
      }
    } finally {
      zeroize(vmk);
    }
  }

  /// Creates an envelope and returns both the header and an active unlocked [VaultKeys].
  Future<({VaultEnvelopeHeader header, VaultKeys keys})> initializeVault({
    required String vaultId,
    required String passphrase,
    Argon2idParams kdfParams = lowRamFallbackKdf,
  }) async {
    final vmk = randomBytes(32);
    final salt = randomBytes(16);
    final kek = await deriveKek(
      passphrase: passphrase,
      salt: salt,
      params: kdfParams,
    );
    try {
      final slot = await _wrapVmk(
        vaultId: vaultId,
        vmk: vmk,
        kek: kek,
        salt: salt,
        kdfParams: kdfParams,
      );
      final header = VaultEnvelopeHeader(
        formatVersion: 1,
        vaultId: vaultId,
        cipherId: 'aes-256-gcm',
        passphraseSlot: slot,
      );
      final keys = await deriveDomainKeys(vaultId: vaultId, vmk: vmk);
      return (header: header, keys: keys);
    } finally {
      zeroize(kek);
      zeroize(vmk);
    }
  }

  Future<VaultKeys> unlockWithPassphrase({
    required VaultEnvelopeHeader header,
    required String passphrase,
  }) async {
    final slot = header.passphraseSlot;
    final salt = base64UrlDecodeNoPad(slot.saltB64);
    final kek = await deriveKek(
      passphrase: passphrase,
      salt: salt,
      params: slot.kdfParams,
    );
    try {
      final vmk = await _unwrapVmk(
        vaultId: header.vaultId,
        slot: slot,
        kek: kek,
      );
      try {
        return await deriveDomainKeys(vaultId: header.vaultId, vmk: vmk);
      } finally {
        zeroize(vmk);
      }
    } finally {
      zeroize(kek);
    }
  }

  Future<PassphraseKeySlot> _wrapVmk({
    required String vaultId,
    required Uint8List vmk,
    required Uint8List kek,
    required Uint8List salt,
    required Argon2idParams kdfParams,
  }) async {
    final nonce = randomBytes(12);
    final aad = _passphraseSlotAad(vaultId, salt, kdfParams);
    final box = await _aesGcm.encrypt(
      vmk,
      secretKey: SecretKey(kek),
      nonce: nonce,
      aad: aad,
    );
    return PassphraseKeySlot(
      kdfParams: kdfParams,
      saltB64: base64UrlEncodeNoPad(salt),
      nonceB64: base64UrlEncodeNoPad(nonce),
      wrappedVmkB64: base64UrlEncodeNoPad(Uint8List.fromList(box.cipherText)),
      tagB64: base64UrlEncodeNoPad(Uint8List.fromList(box.mac.bytes)),
    );
  }

  Future<Uint8List> _unwrapVmk({
    required String vaultId,
    required PassphraseKeySlot slot,
    required Uint8List kek,
  }) async {
    final salt = base64UrlDecodeNoPad(slot.saltB64);
    final nonce = base64UrlDecodeNoPad(slot.nonceB64);
    final cipherText = base64UrlDecodeNoPad(slot.wrappedVmkB64);
    final tag = base64UrlDecodeNoPad(slot.tagB64);
    final aad = _passphraseSlotAad(vaultId, salt, slot.kdfParams);
    final box = SecretBox(cipherText, nonce: nonce, mac: Mac(tag));
    final plain = await _aesGcm.decrypt(
      box,
      secretKey: SecretKey(kek),
      aad: aad,
    );
    return Uint8List.fromList(plain);
  }

  Future<VaultKeys> deriveDomainKeys({
    required String vaultId,
    required Uint8List vmk,
  }) async {
    final vaultIdBytes = uuidToBytes(vaultId);
    final kDb = await _hkdfDerive(
      ikm: vmk,
      salt: vaultIdBytes,
      info: utf8.encode('lifevault-v1-db'),
    );
    final kBlobRoot = await _hkdfDerive(
      ikm: vmk,
      salt: vaultIdBytes,
      info: utf8.encode('lifevault-v1-blob-root'),
    );
    return VaultKeys(
      vaultId: vaultId,
      vmkCopy: Uint8List.fromList(vmk),
      dbKey: kDb,
      blobRootKey: kBlobRoot,
    );
  }

  Future<Uint8List> deriveBlobKey({
    required Uint8List blobRootKey,
    required Uint8List blobSalt,
    required String blobId,
  }) async {
    return _hkdfDerive(
      ikm: blobRootKey,
      salt: blobSalt,
      info: utf8.encode('lifevault-v1-blob:$blobId'),
    );
  }

  Future<Uint8List> _hkdfDerive({
    required Uint8List ikm,
    required List<int> salt,
    required List<int> info,
  }) async {
    final key = await _hkdf.deriveKey(
      secretKey: SecretKey(ikm),
      nonce: salt,
      info: info,
    );
    return Uint8List.fromList(await key.extractBytes());
  }

  /// Encrypts an arbitrary JSON/UTF-8 index payload using `dbKey` and authenticated AAD.
  Future<Uint8List> encryptIndexPayload({
    required Uint8List dbKey,
    required String vaultId,
    required Uint8List plaintext,
  }) async {
    final nonce = randomBytes(12);
    final aad = utf8.encode('LV-INDEX-v1:$vaultId');
    final box = await _aesGcm.encrypt(
      plaintext,
      secretKey: SecretKey(dbKey),
      nonce: nonce,
      aad: aad,
    );
    final out = BytesBuilder(copy: false)
      ..add(utf8.encode('LVIDX1'))
      ..add(nonce)
      ..add(box.mac.bytes)
      ..add(box.cipherText);
    return out.toBytes();
  }

  Future<Uint8List> decryptIndexPayload({
    required Uint8List dbKey,
    required String vaultId,
    required Uint8List encoded,
  }) async {
    if (encoded.length < 6 + 12 + 16) {
      throw const FormatException('Corrupt encrypted index payload');
    }
    final magic = utf8.decode(encoded.sublist(0, 6));
    if (magic != 'LVIDX1') {
      throw FormatException('Unsupported index format: $magic');
    }
    final nonce = encoded.sublist(6, 18);
    final mac = Mac(encoded.sublist(18, 34));
    final cipherText = encoded.sublist(34);
    final aad = utf8.encode('LV-INDEX-v1:$vaultId');
    final plain = await _aesGcm.decrypt(
      SecretBox(cipherText, nonce: nonce, mac: mac),
      secretKey: SecretKey(dbKey),
      aad: aad,
    );
    return Uint8List.fromList(plain);
  }

  /// Encrypts a document payload into chunked `LVBL` v1 framing with:
  /// - Fresh 16-byte `blob_salt` (unique `K_blob`)
  /// - Fresh 8-byte `nonce_prefix` + `uint32_be(chunk_index)`
  /// - Mandatory per-chunk AAD authentication
  Future<Uint8List> encryptBlobChunked({
    required Uint8List blobRootKey,
    required String blobId,
    required Uint8List plaintext,
    int chunkSize = chunkSizeBytes,
  }) async {
    final blobUuidBytes = uuidToBytes(blobId);
    final blobSalt = randomBytes(16);
    final noncePrefix = randomBytes(8);
    final kBlob = await deriveBlobKey(
      blobRootKey: blobRootKey,
      blobSalt: blobSalt,
      blobId: blobId,
    );

    try {
      final totalLen = plaintext.length;
      final totalChunks = totalLen == 0 ? 1 : ((totalLen + chunkSize - 1) ~/ chunkSize);
      if (totalChunks - 1 > maxChunkIndex) {
        throw StateError('Blob exceeds uint32 chunk_index limit');
      }

      final builder = BytesBuilder(copy: false);
      // Header: magic(4) | ver(1) | cipher(1) | uuid(16) | salt(16) | nonce_prefix(8) | chunk_size(4) | total_len(8)
      builder
        ..add(utf8.encode('LVBL'))
        ..addByte(1)
        ..addByte(1)
        ..add(blobUuidBytes)
        ..add(blobSalt)
        ..add(noncePrefix)
        ..add(_uint32Be(chunkSize))
        ..add(_uint64Be(totalLen));

      for (var i = 0; i < totalChunks; i++) {
        final start = i * chunkSize;
        final end = min(start + chunkSize, totalLen);
        final chunkPlain = plaintext.sublist(start, end);
        final isFinal = i == totalChunks - 1;
        final nonce = _chunkNonce(noncePrefix, i);
        final aad = _chunkAad(
          blobUuidBytes: blobUuidBytes,
          blobSalt: blobSalt,
          chunkSize: chunkSize,
          totalPlaintextSize: totalLen,
          chunkIndex: i,
          isFinal: isFinal,
        );
        final box = await _aesGcm.encrypt(
          chunkPlain,
          secretKey: SecretKey(kBlob),
          nonce: nonce,
          aad: aad,
        );
        final frameLen = box.cipherText.length + box.mac.bytes.length;
        builder
          ..add(_uint32Be(frameLen))
          ..add(box.cipherText)
          ..add(box.mac.bytes);
      }
      return builder.toBytes();
    } finally {
      zeroize(kBlob);
    }
  }

  Future<Uint8List> decryptBlobChunked({
    required Uint8List blobRootKey,
    required String expectedBlobId,
    required Uint8List encoded,
  }) async {
    const headerLen = 4 + 1 + 1 + 16 + 16 + 8 + 4 + 8; // 58 bytes
    if (encoded.length < headerLen) {
      throw const FormatException('Corrupt LVBL blob header');
    }
    final magic = utf8.decode(encoded.sublist(0, 4));
    if (magic != 'LVBL' || encoded[4] != 1 || encoded[5] != 1) {
      throw FormatException('Unsupported LVBL blob version/cipher: $magic');
    }
    final blobUuidBytes = encoded.sublist(6, 22);
    final expectedUuidBytes = uuidToBytes(expectedBlobId);
    if (!_bytesEqual(blobUuidBytes, expectedUuidBytes)) {
      throw const FormatException('Blob UUID mismatch');
    }
    final blobSalt = encoded.sublist(22, 38);
    final noncePrefix = encoded.sublist(38, 46);
    final chunkSize = _readUint32Be(encoded, 46);
    final totalLen = _readUint64Be(encoded, 50);

    final kBlob = await deriveBlobKey(
      blobRootKey: blobRootKey,
      blobSalt: blobSalt,
      blobId: expectedBlobId,
    );

    try {
      final out = BytesBuilder(copy: false);
      var offset = headerLen;
      var chunkIndex = 0;
      final expectedChunks = totalLen == 0 ? 1 : ((totalLen + chunkSize - 1) ~/ chunkSize);

      while (offset < encoded.length) {
        if (chunkIndex > maxChunkIndex) {
          throw const FormatException('Chunk index overflow');
        }
        if (offset + 4 > encoded.length) {
          throw const FormatException('Truncated chunk length');
        }
        final frameLen = _readUint32Be(encoded, offset);
        offset += 4;
        if (frameLen < 16 || offset + frameLen > encoded.length) {
          throw const FormatException('Invalid or truncated chunk payload');
        }
        final ctLen = frameLen - 16;
        final ct = encoded.sublist(offset, offset + ctLen);
        final mac = Mac(encoded.sublist(offset + ctLen, offset + frameLen));
        offset += frameLen;

        final isFinal = chunkIndex == expectedChunks - 1;
        final nonce = _chunkNonce(noncePrefix, chunkIndex);
        final aad = _chunkAad(
          blobUuidBytes: blobUuidBytes,
          blobSalt: blobSalt,
          chunkSize: chunkSize,
          totalPlaintextSize: totalLen,
          chunkIndex: chunkIndex,
          isFinal: isFinal,
        );
        final plain = await _aesGcm.decrypt(
          SecretBox(ct, nonce: nonce, mac: mac),
          secretKey: SecretKey(kBlob),
          aad: aad,
        );
        out.add(plain);
        chunkIndex++;
      }

      if (chunkIndex != expectedChunks) {
        throw const FormatException('Missing or extra blob chunks');
      }
      final result = out.toBytes();
      if (result.length != totalLen) {
        throw const FormatException('Decrypted blob length mismatch');
      }
      return result;
    } finally {
      zeroize(kBlob);
    }
  }

  Future<String> sha256Hex(Uint8List bytes) async {
    final hash = await _sha256.hash(bytes);
    return bytesToHex(Uint8List.fromList(hash.bytes));
  }

  Uint8List _passphraseSlotAad(
    String vaultId,
    Uint8List salt,
    Argon2idParams params,
  ) {
    return Uint8List.fromList([
      ...utf8.encode('LV-SLOT-PASS-v1:$vaultId:${params.memoryKiB}:${params.iterations}:${params.parallelism}:'),
      ...salt,
    ]);
  }

  Uint8List _chunkNonce(Uint8List prefix8, int chunkIndex) {
    return Uint8List(12)
      ..setRange(0, 8, prefix8)
      ..setRange(8, 12, _uint32Be(chunkIndex));
  }

  Uint8List _chunkAad({
    required Uint8List blobUuidBytes,
    required Uint8List blobSalt,
    required int chunkSize,
    required int totalPlaintextSize,
    required int chunkIndex,
    required bool isFinal,
  }) {
    final b = BytesBuilder(copy: false)
      ..add(utf8.encode('LVBL-CHUNK-v1'))
      ..addByte(1)
      ..addByte(1)
      ..add(blobUuidBytes)
      ..add(blobSalt)
      ..add(_uint32Be(chunkSize))
      ..add(_uint64Be(totalPlaintextSize))
      ..add(_uint32Be(chunkIndex))
      ..addByte(isFinal ? 1 : 0);
    return b.toBytes();
  }

  static void zeroize(Uint8List bytes) {
    bytes.fillRange(0, bytes.length, 0);
  }

  static Uint8List uuidToBytes(String uuid) {
    final clean = uuid.replaceAll('-', '');
    if (clean.length != 32) {
      throw FormatException('Invalid UUID string: $uuid');
    }
    return hexToBytes(clean);
  }

  static String bytesToHex(Uint8List bytes) {
    final sb = StringBuffer();
    for (final b in bytes) {
      sb.write(b.toRadixString(16).padLeft(2, '0'));
    }
    return sb.toString();
  }

  static Uint8List hexToBytes(String hex) {
    final out = Uint8List(hex.length ~/ 2);
    for (var i = 0; i < out.length; i++) {
      out[i] = int.parse(hex.substring(i * 2, i * 2 + 2), radix: 16);
    }
    return out;
  }

  static String base64UrlEncodeNoPad(Uint8List bytes) =>
      base64Url.encode(bytes).replaceAll('=', '');

  static Uint8List base64UrlDecodeNoPad(String input) {
    final padLen = (4 - (input.length % 4)) % 4;
    return Uint8List.fromList(base64Url.decode('$input${'=' * padLen}'));
  }

  static Uint8List _uint32Be(int v) =>
      Uint8List(4)..buffer.asByteData().setUint32(0, v, Endian.big);

  static Uint8List _uint64Be(int v) =>
      Uint8List(8)..buffer.asByteData().setUint64(0, v, Endian.big);

  static int _readUint32Be(Uint8List bytes, int offset) =>
      ByteData.sublistView(bytes, offset, offset + 4).getUint32(0, Endian.big);

  static int _readUint64Be(Uint8List bytes, int offset) =>
      ByteData.sublistView(bytes, offset, offset + 8).getUint64(0, Endian.big);

  static bool _bytesEqual(Uint8List a, Uint8List b) {
    if (a.length != b.length) return false;
    var diff = 0;
    for (var i = 0; i < a.length; i++) {
      diff |= a[i] ^ b[i];
    }
    return diff == 0;
  }
}

@immutable
class Argon2idParams {
  const Argon2idParams({
    required this.memoryKiB,
    required this.iterations,
    required this.parallelism,
    this.version = 19,
  });

  final int memoryKiB;
  final int iterations;
  final int parallelism;
  final int version;

  Map<String, dynamic> toJson(String saltB64) => {
        'algorithm': 'argon2id',
        'version': version,
        'm_kib': memoryKiB,
        't_iters': iterations,
        'p_lanes': parallelism,
        'salt_b64': saltB64,
      };

  factory Argon2idParams.fromJson(Map<String, dynamic> json) => Argon2idParams(
        version: json['version'] as int? ?? 19,
        memoryKiB: json['m_kib'] as int,
        iterations: json['t_iters'] as int,
        parallelism: json['p_lanes'] as int,
      );
}

@immutable
class PassphraseKeySlot {
  const PassphraseKeySlot({
    required this.kdfParams,
    required this.saltB64,
    required this.nonceB64,
    required this.wrappedVmkB64,
    required this.tagB64,
  });

  final Argon2idParams kdfParams;
  final String saltB64;
  final String nonceB64;
  final String wrappedVmkB64;
  final String tagB64;

  Map<String, dynamic> toJson() => {
        'kdf': kdfParams.toJson(saltB64),
        'nonce_b64': nonceB64,
        'wrapped_vmk_b64': wrappedVmkB64,
        'tag_b64': tagB64,
      };

  factory PassphraseKeySlot.fromJson(Map<String, dynamic> json) {
    final kdf = json['kdf'] as Map<String, dynamic>;
    return PassphraseKeySlot(
      kdfParams: Argon2idParams.fromJson(kdf),
      saltB64: kdf['salt_b64'] as String,
      nonceB64: json['nonce_b64'] as String,
      wrappedVmkB64: json['wrapped_vmk_b64'] as String,
      tagB64: json['tag_b64'] as String,
    );
  }
}

@immutable
class VaultEnvelopeHeader {
  const VaultEnvelopeHeader({
    required this.formatVersion,
    required this.vaultId,
    required this.cipherId,
    required this.passphraseSlot,
  });

  final int formatVersion;
  final String vaultId;
  final String cipherId;
  final PassphraseKeySlot passphraseSlot;

  Map<String, dynamic> toJson() => {
        'format_version': formatVersion,
        'vault_id': vaultId,
        'cipher_id': cipherId,
        'key_slots': {
          'passphrase': passphraseSlot.toJson(),
          'android_biometric': null,
        },
      };

  factory VaultEnvelopeHeader.fromJson(Map<String, dynamic> json) {
    final slots = json['key_slots'] as Map<String, dynamic>;
    return VaultEnvelopeHeader(
      formatVersion: json['format_version'] as int,
      vaultId: json['vault_id'] as String,
      cipherId: json['cipher_id'] as String,
      passphraseSlot: PassphraseKeySlot.fromJson(slots['passphrase'] as Map<String, dynamic>),
    );
  }
}

class VaultKeys {
  VaultKeys({
    required this.vaultId,
    required this.vmkCopy,
    required this.dbKey,
    required this.blobRootKey,
  });

  final String vaultId;
  final Uint8List vmkCopy;
  final Uint8List dbKey;
  final Uint8List blobRootKey;

  void zeroizeAll() {
    VaultCrypto.zeroize(vmkCopy);
    VaultCrypto.zeroize(dbKey);
    VaultCrypto.zeroize(blobRootKey);
  }
}
