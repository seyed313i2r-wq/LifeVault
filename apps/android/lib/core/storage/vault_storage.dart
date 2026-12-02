// SPDX-License-Identifier: GPL-3.0-or-later

import 'dart:convert';
import 'dart:io';
import 'dart:isolate';
import 'dart:typed_data';

import 'package:path/path.dart' as p;
import 'package:path_provider/path_provider.dart';

import '../calendar/jalali_calendar.dart';
import '../crypto/vault_crypto.dart';
import '../models/vault_models.dart';

class StartupUiPreferences {
  const StartupUiPreferences({
    this.preferredLanguage = 'fa-IR',
    this.defaultCalendar = CalendarOrigin.jalali,
    this.themePreference = AppThemePreference.system,
    this.activeVaultId,
  });

  final String preferredLanguage;
  final CalendarOrigin defaultCalendar;
  final AppThemePreference themePreference;
  final String? activeVaultId;

  StartupUiPreferences copyWith({
    String? preferredLanguage,
    CalendarOrigin? defaultCalendar,
    AppThemePreference? themePreference,
    String? activeVaultId,
  }) =>
      StartupUiPreferences(
        preferredLanguage: preferredLanguage ?? this.preferredLanguage,
        defaultCalendar: defaultCalendar ?? this.defaultCalendar,
        themePreference: themePreference ?? this.themePreference,
        activeVaultId: activeVaultId ?? this.activeVaultId,
      );

  Map<String, dynamic> toJson() => {
        'preferred_language': preferredLanguage,
        'default_calendar': defaultCalendar.toJson(),
        'theme_preference': themePreference.name,
        'active_vault_id': activeVaultId,
      };

  factory StartupUiPreferences.fromJson(Map<String, dynamic> json) =>
      StartupUiPreferences(
        preferredLanguage: json['preferred_language'] as String? ?? 'fa-IR',
        defaultCalendar:
            CalendarOrigin.fromJson(json['default_calendar'] as String? ?? 'jalali'),
        themePreference:
            AppThemePreference.fromJson(json['theme_preference'] as String?),
        activeVaultId: json['active_vault_id'] as String?,
      );
}

/// Encrypted local-first storage engine scoping all vault data under `vaults/<vault_id>/`.
class VaultStorage {
  VaultStorage({
    this.rootDirectoryOverride,
    VaultCrypto? crypto,
  }) : _crypto = crypto ?? VaultCrypto();

  final Directory? rootDirectoryOverride;
  final VaultCrypto _crypto;

  Future<Directory> _getBaseDir() async {
    if (rootDirectoryOverride != null) return rootDirectoryOverride!;
    return getApplicationSupportDirectory();
  }

  Future<File> _prefsFile() async {
    final base = await _getBaseDir();
    return File(p.join(base.path, 'startup_prefs.json'));
  }

  Future<Directory> _vaultDir(String vaultId) async {
    final base = await _getBaseDir();
    return Directory(p.join(base.path, 'vaults', vaultId));
  }

  Future<Directory> _blobsDir(String vaultId) async {
    final vDir = await _vaultDir(vaultId);
    return Directory(p.join(vDir.path, 'blobs'));
  }

  Future<StartupUiPreferences> loadStartupPreferences() async {
    final file = await _prefsFile();
    if (!await file.exists()) {
      return const StartupUiPreferences();
    }
    final decoded = jsonDecode(await file.readAsString()) as Map<String, dynamic>;
    return StartupUiPreferences.fromJson(decoded);
  }

  Future<void> saveStartupPreferences(StartupUiPreferences prefs) async {
    final file = await _prefsFile();
    await _atomicWriteBytes(
      file,
      Uint8List.fromList(utf8.encode(jsonEncode(prefs.toJson()))),
    );
  }

  Future<VaultEnvelopeHeader?> loadVaultHeader(String vaultId) async {
    final vDir = await _vaultDir(vaultId);
    final headerFile = File(p.join(vDir.path, 'vault_header.json'));
    if (!await headerFile.exists()) return null;
    final map = jsonDecode(await headerFile.readAsString()) as Map<String, dynamic>;
    return VaultEnvelopeHeader.fromJson(map);
  }

  /// Creates a new encrypted vault in an isolated background isolate for Argon2id KDF.
  Future<({VaultEnvelopeHeader header, VaultKeys keys, VaultSnapshot snapshot})>
      createVault({
    required String passphrase,
    required String preferredLanguage,
    required CalendarOrigin defaultCalendar,
    required AppThemePreference themePreference,
    Argon2idParams kdfParams = VaultCrypto.lowRamFallbackKdf,
  }) async {
    final vaultId = _crypto.generateUuidV4();
    final now = DateTime.now().toUtc();

    final initResult = await Isolate.run(() async {
      final crypto = VaultCrypto();
      return crypto.initializeVault(
        vaultId: vaultId,
        passphrase: passphrase,
        kdfParams: kdfParams,
      );
    });

    final snapshot = VaultSnapshot(
      metadata: VaultMetadata(
        vaultId: vaultId,
        displayName: 'LifeVault',
        preferredLanguage: preferredLanguage,
        defaultCalendar: defaultCalendar,
        themePreference: themePreference,
        flagSecureEnabled: true,
        biometricEnabled: false,
        createdAt: now,
        updatedAt: now,
      ),
      categories: CategoryRecord.defaultCategories(),
      documents: const [],
    );

    final vDir = await _vaultDir(vaultId);
    final bDir = await _blobsDir(vaultId);
    await vDir.create(recursive: true);
    await bDir.create(recursive: true);

    await _atomicWriteBytes(
      File(p.join(vDir.path, 'vault_header.json')),
      Uint8List.fromList(utf8.encode(jsonEncode(initResult.header.toJson()))),
    );
    await saveSnapshot(keys: initResult.keys, snapshot: snapshot);

    await saveStartupPreferences(
      StartupUiPreferences(
        preferredLanguage: preferredLanguage,
        defaultCalendar: defaultCalendar,
        themePreference: themePreference,
        activeVaultId: vaultId,
      ),
    );

    return (header: initResult.header, keys: initResult.keys, snapshot: snapshot);
  }

  Future<({VaultEnvelopeHeader header, VaultKeys keys, VaultSnapshot snapshot})>
      unlockVault({
    required String vaultId,
    required String passphrase,
  }) async {
    final header = await loadVaultHeader(vaultId);
    if (header == null) {
      throw StateError('Vault header missing for $vaultId');
    }

    final keys = await Isolate.run(() async {
      final crypto = VaultCrypto();
      return crypto.unlockWithPassphrase(header: header, passphrase: passphrase);
    });

    try {
      final snapshot = await loadSnapshot(keys: keys);
      return (header: header, keys: keys, snapshot: snapshot);
    } catch (_) {
      keys.zeroizeAll();
      rethrow;
    }
  }

  Future<VaultSnapshot> unlockWithStoredVmk({
    required String vaultId,
    required Uint8List vmkBytes,
  }) async {
    final keys = await _crypto.deriveDomainKeys(vaultId: vaultId, vmk: vmkBytes);
    try {
      return await loadSnapshot(keys: keys);
    } catch (_) {
      keys.zeroizeAll();
      rethrow;
    }
  }

  Future<VaultKeys> keysFromVmk({
    required String vaultId,
    required Uint8List vmkBytes,
  }) {
    return _crypto.deriveDomainKeys(vaultId: vaultId, vmk: vmkBytes);
  }

  Future<VaultSnapshot> loadSnapshot({required VaultKeys keys}) async {
    final vDir = await _vaultDir(keys.vaultId);
    final indexFile = File(p.join(vDir.path, 'vault_index.enc'));
    final encoded = await indexFile.readAsBytes();
    final plain = await _crypto.decryptIndexPayload(
      dbKey: keys.dbKey,
      vaultId: keys.vaultId,
      encoded: encoded,
    );
    final map = jsonDecode(utf8.decode(plain)) as Map<String, dynamic>;
    return VaultSnapshot.fromJson(map);
  }

  Future<void> saveSnapshot({
    required VaultKeys keys,
    required VaultSnapshot snapshot,
  }) async {
    final vDir = await _vaultDir(keys.vaultId);
    final plain = Uint8List.fromList(utf8.encode(jsonEncode(snapshot.toJson())));
    final encrypted = await _crypto.encryptIndexPayload(
      dbKey: keys.dbKey,
      vaultId: keys.vaultId,
      plaintext: plain,
    );
    await _atomicWriteBytes(File(p.join(vDir.path, 'vault_index.enc')), encrypted);
  }

  Future<AttachmentSummary> writeEncryptedAttachment({
    required VaultKeys keys,
    required String originalFilename,
    required String mimeType,
    required Uint8List plaintextBytes,
  }) async {
    final attachmentId = _crypto.generateUuidV4();
    final blobId = _crypto.generateUuidV4();
    final digest = await _crypto.sha256Hex(plaintextBytes);
    final encryptedBlob = await _crypto.encryptBlobChunked(
      blobRootKey: keys.blobRootKey,
      blobId: blobId,
      plaintext: plaintextBytes,
    );
    final bDir = await _blobsDir(keys.vaultId);
    await bDir.create(recursive: true);
    await _atomicWriteBytes(
      File(p.join(bDir.path, '$blobId.enc')),
      encryptedBlob,
    );
    return AttachmentSummary(
      attachmentId: attachmentId,
      kind: mimeType == 'application/pdf' ? 'pdf' : 'image_set',
      blobId: blobId,
      originalFilename: originalFilename,
      mimeType: mimeType,
      byteSizePlaintext: plaintextBytes.length,
      sha256Plaintext: digest,
      createdAt: DateTime.now().toUtc(),
    );
  }

  Future<Uint8List> readAndVerifyAttachment({
    required VaultKeys keys,
    required AttachmentSummary attachment,
  }) async {
    final bDir = await _blobsDir(keys.vaultId);
    final file = File(p.join(bDir.path, '${attachment.blobId}.enc'));
    final encoded = await file.readAsBytes();
    final plain = await _crypto.decryptBlobChunked(
      blobRootKey: keys.blobRootKey,
      expectedBlobId: attachment.blobId,
      encoded: encoded,
    );
    final actualDigest = await _crypto.sha256Hex(plain);
    if (actualDigest != attachment.sha256Plaintext) {
      throw const FormatException('Plaintext SHA-256 mismatch after AEAD decryption');
    }
    return plain;
  }

  Future<void> deleteBlob({
    required String vaultId,
    required String blobId,
  }) async {
    final bDir = await _blobsDir(vaultId);
    final file = File(p.join(bDir.path, '$blobId.enc'));
    if (await file.exists()) {
      await file.delete();
    }
  }

  Future<void> _atomicWriteBytes(File target, Uint8List bytes) async {
    await target.parent.create(recursive: true);
    final tmp = File('${target.path}.${_crypto.randomBytes(4).map((b) => b.toRadixString(16)).join()}.tmp');
    final raf = await tmp.open(mode: FileMode.write);
    try {
      await raf.writeFrom(bytes);
      await raf.flush();
    } finally {
      await raf.close();
    }
    if (await target.exists()) {
      await target.delete();
    }
    await tmp.rename(target.path);
  }
}
