// SPDX-License-Identifier: GPL-3.0-or-later

import 'dart:convert';
import 'dart:io';
import 'dart:typed_data';

import 'package:flutter_test/flutter_test.dart';
import 'package:lifevault/core/calendar/jalali_calendar.dart';
import 'package:lifevault/core/crypto/vault_crypto.dart';
import 'package:lifevault/core/models/vault_models.dart';
import 'package:lifevault/core/storage/vault_storage.dart';

void main() {
  test('VaultCrypto Argon2id timing & envelope + multi-chunk LVBL AEAD round-trip', () async {
    final crypto = VaultCrypto();
    final vaultId = crypto.generateUuidV4();

    final sw = Stopwatch()..start();
    final init = await crypto.initializeVault(
      vaultId: vaultId,
      passphrase: 'strong-bilingual-passphrase-۱۴۰۵',
      kdfParams: VaultCrypto.lowRamFallbackKdf,
    );
    sw.stop();
    // ignore: avoid_print
    print('Argon2id (19 MiB, t=4, p=1) Dart VM time: ${sw.elapsedMilliseconds} ms');

    // Wrong passphrase must fail AEAD authentication.
    await expectLater(
      crypto.unlockWithPassphrase(
        header: init.header,
        passphrase: 'wrong-passphrase',
      ),
      throwsException,
    );

    // Correct passphrase unlocks matching domain keys.
    final unlocked = await crypto.unlockWithPassphrase(
      header: init.header,
      passphrase: 'strong-bilingual-passphrase-۱۴۰۵',
    );
    expect(unlocked.dbKey, init.keys.dbKey);
    expect(unlocked.blobRootKey, init.keys.blobRootKey);

    // Multi-chunk (> 1 MiB) encrypted blob round-trip & tamper detection.
    final blobId = crypto.generateUuidV4();
    final bigPlain = Uint8List.fromList(
      List<int>.generate(1048576 + 12345, (i) => i % 251),
    );
    final encBlob = await crypto.encryptBlobChunked(
      blobRootKey: unlocked.blobRootKey,
      blobId: blobId,
      plaintext: bigPlain,
    );
    final decBlob = await crypto.decryptBlobChunked(
      blobRootKey: unlocked.blobRootKey,
      expectedBlobId: blobId,
      encoded: encBlob,
    );
    expect(decBlob, bigPlain);

    // Flip 1 byte in encrypted payload -> AEAD verification must fail.
    final tampered = Uint8List.fromList(encBlob);
    tampered[tampered.length - 20] ^= 0xFF;
    await expectLater(
      crypto.decryptBlobChunked(
        blobRootKey: unlocked.blobRootKey,
        expectedBlobId: blobId,
        encoded: tampered,
      ),
      throwsException,
    );

    init.keys.zeroizeAll();
    unlocked.zeroizeAll();
  });

  test('VaultStorage creates, saves encrypted documents/blobs, locks, and unlocks', () async {
    final tempDir = await Directory.systemTemp.createTemp('lifevault_test_');
    try {
      final storage = VaultStorage(rootDirectoryOverride: tempDir);
      final created = await storage.createVault(
        passphrase: 'my-test-passphrase-2026',
        preferredLanguage: 'fa-IR',
        defaultCalendar: CalendarOrigin.jalali,
        themePreference: AppThemePreference.dark,
      );

      final payload = Uint8List.fromList(utf8.encode('Secret Passport PDF bytes'));
      final att = await storage.writeEncryptedAttachment(
        keys: created.keys,
        originalFilename: 'passport.pdf',
        mimeType: 'application/pdf',
        plaintextBytes: payload,
      );

      final doc = DocumentRecord(
        docId: VaultCrypto().generateUuidV4(),
        title: 'گذرنامه',
        categoryId: created.snapshot.categories.first.categoryId,
        ownerLabel: 'خودم',
        tags: const ['travel'],
        referenceNumber: 'P1234567',
        createdAt: DateTime.now().toUtc(),
        updatedAt: DateTime.now().toUtc(),
        attachments: [att],
      );

      await storage.saveSnapshot(
        keys: created.keys,
        snapshot: VaultSnapshot(
          metadata: created.snapshot.metadata,
          categories: created.snapshot.categories,
          documents: [doc],
        ),
      );
      created.keys.zeroizeAll();

      // Re-open with passphrase and verify both metadata and attachment integrity.
      final reopened = await storage.unlockVault(
        vaultId: created.snapshot.metadata.vaultId,
        passphrase: 'my-test-passphrase-2026',
      );
      expect(reopened.snapshot.documents.length, 1);
      expect(reopened.snapshot.documents.first.title, 'گذرنامه');
      final verifiedBytes = await storage.readAndVerifyAttachment(
        keys: reopened.keys,
        attachment: reopened.snapshot.documents.first.attachments.first,
      );
      expect(verifiedBytes, payload);
      reopened.keys.zeroizeAll();
    } finally {
      if (await tempDir.exists()) {
        await tempDir.delete(recursive: true);
      }
    }
  });
}
