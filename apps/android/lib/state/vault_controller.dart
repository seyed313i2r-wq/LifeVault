// SPDX-License-Identifier: GPL-3.0-or-later

import 'dart:convert';
import 'dart:typed_data';

import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../core/calendar/jalali_calendar.dart';
import '../core/crypto/vault_crypto.dart';
import '../core/models/vault_models.dart';
import '../core/normalization/persian_normalizer.dart';
import '../core/security/security_service.dart';
import '../core/storage/vault_storage.dart';

enum VaultGateState {
  loading,
  onboarding,
  locked,
  unlocked,
}

class AppVaultState {
  const AppVaultState({
    required this.gate,
    required this.startupPrefs,
    this.header,
    this.snapshot,
    this.keys,
    this.biometricAvailable = false,
    this.isBusy = false,
    this.errorKey,
  });

  final VaultGateState gate;
  final StartupUiPreferences startupPrefs;
  final VaultEnvelopeHeader? header;
  final VaultSnapshot? snapshot;
  final VaultKeys? keys;
  final bool biometricAvailable;
  final bool isBusy;
  final String? errorKey;

  String get preferredLanguage =>
      snapshot?.metadata.preferredLanguage ?? startupPrefs.preferredLanguage;

  bool get isPersian => preferredLanguage == 'fa-IR';

  CalendarOrigin get defaultCalendar =>
      snapshot?.metadata.defaultCalendar ?? startupPrefs.defaultCalendar;

  AppThemePreference get themePreference =>
      snapshot?.metadata.themePreference ?? startupPrefs.themePreference;

  bool get flagSecureEnabled => snapshot?.metadata.flagSecureEnabled ?? true;

  bool get biometricEnabled => snapshot?.metadata.biometricEnabled ?? false;

  AppVaultState copyWith({
    VaultGateState? gate,
    StartupUiPreferences? startupPrefs,
    VaultEnvelopeHeader? header,
    VaultSnapshot? snapshot,
    VaultKeys? keys,
    bool clearKeysAndSnapshot = false,
    bool? biometricAvailable,
    bool? isBusy,
    String? errorKey,
    bool clearError = false,
  }) {
    return AppVaultState(
      gate: gate ?? this.gate,
      startupPrefs: startupPrefs ?? this.startupPrefs,
      header: header ?? this.header,
      snapshot: clearKeysAndSnapshot ? null : (snapshot ?? this.snapshot),
      keys: clearKeysAndSnapshot ? null : (keys ?? this.keys),
      biometricAvailable: biometricAvailable ?? this.biometricAvailable,
      isBusy: isBusy ?? this.isBusy,
      errorKey: clearError ? null : (errorKey ?? this.errorKey),
    );
  }
}

final vaultStorageProvider = Provider<VaultStorage>((ref) => VaultStorage());
final securityServiceProvider = Provider<SecurityService>((ref) => SecurityService());

final vaultControllerProvider =
    StateNotifierProvider<VaultController, AppVaultState>((ref) {
  return VaultController(
    storage: ref.watch(vaultStorageProvider),
    security: ref.watch(securityServiceProvider),
  )..bootstrap();
});

class VaultController extends StateNotifier<AppVaultState> {
  VaultController({
    required VaultStorage storage,
    required SecurityService security,
    VaultCrypto? crypto,
    Argon2idParams? kdfParamsOverride,
  })  : _storage = storage, // ignore: prefer_initializing_formals
        _security = security, // ignore: prefer_initializing_formals
        _crypto = crypto ?? VaultCrypto(),
        _kdfParamsOverride = kdfParamsOverride, // ignore: prefer_initializing_formals
        super(
          const AppVaultState(
            gate: VaultGateState.loading,
            startupPrefs: StartupUiPreferences(),
          ),
        );

  final VaultStorage _storage;
  final SecurityService _security;
  final VaultCrypto _crypto;
  final Argon2idParams? _kdfParamsOverride;

  Future<void> bootstrap() async {
    final prefs = await _storage.loadStartupPreferences();
    final bioAvailable = await _security.isBiometricAvailable();
    final activeId = prefs.activeVaultId;
    if (activeId == null) {
      state = AppVaultState(
        gate: VaultGateState.onboarding,
        startupPrefs: prefs,
        biometricAvailable: bioAvailable,
      );
      return;
    }

    final header = await _storage.loadVaultHeader(activeId);
    if (header == null) {
      state = AppVaultState(
        gate: VaultGateState.onboarding,
        startupPrefs: prefs,
        biometricAvailable: bioAvailable,
      );
      return;
    }

    state = AppVaultState(
      gate: VaultGateState.locked,
      startupPrefs: prefs,
      header: header,
      biometricAvailable: bioAvailable,
    );
  }

  Future<void> setPreUnlockPreferences({
    String? preferredLanguage,
    CalendarOrigin? defaultCalendar,
    AppThemePreference? themePreference,
  }) async {
    final updated = state.startupPrefs.copyWith(
      preferredLanguage: preferredLanguage,
      defaultCalendar: defaultCalendar,
      themePreference: themePreference,
    );
    state = state.copyWith(startupPrefs: updated, clearError: true);
    if (state.gate == VaultGateState.unlocked &&
        state.snapshot != null &&
        state.keys != null) {
      final updatedSnapshot = VaultSnapshot(
        metadata: state.snapshot!.metadata.copyWith(
          preferredLanguage: updated.preferredLanguage,
          defaultCalendar: updated.defaultCalendar,
          themePreference: updated.themePreference,
          updatedAt: DateTime.now().toUtc(),
        ),
        categories: state.snapshot!.categories,
        documents: state.snapshot!.documents,
      );
      state = state.copyWith(snapshot: updatedSnapshot);
      await _storage.saveStartupPreferences(updated);
      await _storage.saveSnapshot(keys: state.keys!, snapshot: updatedSnapshot);
    } else {
      await _storage.saveStartupPreferences(updated);
    }
  }

  Future<void> createVault(String passphrase) async {
    state = state.copyWith(isBusy: true, clearError: true);
    try {
      final result = await _storage.createVault(
        passphrase: passphrase,
        preferredLanguage: state.startupPrefs.preferredLanguage,
        defaultCalendar: state.startupPrefs.defaultCalendar,
        themePreference: state.startupPrefs.themePreference,
        kdfParams: _kdfParamsOverride ?? VaultCrypto.lowRamFallbackKdf,
      );
      final prefs = await _storage.loadStartupPreferences();
      await _security.setFlagSecure(result.snapshot.metadata.flagSecureEnabled);
      state = state.copyWith(
        gate: VaultGateState.unlocked,
        startupPrefs: prefs,
        header: result.header,
        snapshot: result.snapshot,
        keys: result.keys,
        isBusy: false,
        clearError: true,
      );
    } catch (_) {
      state = state.copyWith(isBusy: false, errorKey: 'create_failed');
    }
  }

  Future<bool> unlockWithPassphrase(String passphrase) async {
    final vaultId = state.header?.vaultId ?? state.startupPrefs.activeVaultId;
    if (vaultId == null) return false;
    state = state.copyWith(isBusy: true, clearError: true);
    try {
      final result = await _storage.unlockVault(
        vaultId: vaultId,
        passphrase: passphrase,
      );
      await _security.setFlagSecure(result.snapshot.metadata.flagSecureEnabled);
      final syncedPrefs = state.startupPrefs.copyWith(
        preferredLanguage: result.snapshot.metadata.preferredLanguage,
        defaultCalendar: result.snapshot.metadata.defaultCalendar,
        themePreference: result.snapshot.metadata.themePreference,
        activeVaultId: vaultId,
      );
      await _storage.saveStartupPreferences(syncedPrefs);
      state = state.copyWith(
        gate: VaultGateState.unlocked,
        startupPrefs: syncedPrefs,
        header: result.header,
        snapshot: result.snapshot,
        keys: result.keys,
        isBusy: false,
        clearError: true,
      );
      return true;
    } catch (_) {
      state = state.copyWith(isBusy: false, errorKey: 'wrong_passphrase');
      return false;
    }
  }

  Future<bool> unlockWithBiometrics(String localizedReason) async {
    final vaultId = state.header?.vaultId;
    if (vaultId == null || !state.biometricAvailable) return false;
    final storedVmk = await _security.readBiometricVmk(vaultId: vaultId);
    if (storedVmk == null) return false;
    final ok = await _security.authenticateBiometric(localizedReason: localizedReason);
    if (!ok) {
      VaultCrypto.zeroize(storedVmk);
      return false;
    }
    state = state.copyWith(isBusy: true, clearError: true);
    try {
      final keys = await _storage.keysFromVmk(vaultId: vaultId, vmkBytes: storedVmk);
      final snapshot = await _storage.loadSnapshot(keys: keys);
      await _security.setFlagSecure(snapshot.metadata.flagSecureEnabled);
      state = state.copyWith(
        gate: VaultGateState.unlocked,
        snapshot: snapshot,
        keys: keys,
        isBusy: false,
      );
      return true;
    } catch (_) {
      state = state.copyWith(isBusy: false, errorKey: 'wrong_passphrase');
      return false;
    } finally {
      VaultCrypto.zeroize(storedVmk);
    }
  }

  void lockVault() {
    state.keys?.zeroizeAll();
    state = state.copyWith(
      gate: VaultGateState.locked,
      clearKeysAndSnapshot: true,
      clearError: true,
      isBusy: false,
    );
  }

  Future<void> toggleFlagSecure(bool enabled) async {
    final snapshot = state.snapshot;
    final keys = state.keys;
    if (snapshot == null || keys == null) return;
    await _security.setFlagSecure(enabled);
    final updated = VaultSnapshot(
      metadata: snapshot.metadata.copyWith(
        flagSecureEnabled: enabled,
        updatedAt: DateTime.now().toUtc(),
      ),
      categories: snapshot.categories,
      documents: snapshot.documents,
    );
    await _storage.saveSnapshot(keys: keys, snapshot: updated);
    state = state.copyWith(snapshot: updated);
  }

  Future<void> toggleBiometricUnlock(bool enabled) async {
    final snapshot = state.snapshot;
    final keys = state.keys;
    if (snapshot == null || keys == null) return;
    if (enabled) {
      await _security.storeBiometricVmk(
        vaultId: keys.vaultId,
        vmk: keys.vmkCopy,
      );
    } else {
      await _security.clearBiometricVmk(vaultId: keys.vaultId);
    }
    final updated = VaultSnapshot(
      metadata: snapshot.metadata.copyWith(
        biometricEnabled: enabled,
        updatedAt: DateTime.now().toUtc(),
      ),
      categories: snapshot.categories,
      documents: snapshot.documents,
    );
    await _storage.saveSnapshot(keys: keys, snapshot: updated);
    state = state.copyWith(snapshot: updated);
  }

  Future<void> addDocument({
    required String title,
    required String categoryId,
    required String ownerLabel,
    String? referenceNumber,
    CalendarDateValue? expiryDate,
    required List<String> tags,
    required String notes,
    required bool isPinned,
    String? attachmentFilename,
    String? attachmentMimeType,
    Uint8List? attachmentPlainBytes,
  }) async {
    final snapshot = state.snapshot;
    final keys = state.keys;
    if (snapshot == null || keys == null) return;

    final now = DateTime.now().toUtc();
    final attachments = <AttachmentSummary>[];
    if (attachmentPlainBytes != null &&
        attachmentFilename != null &&
        attachmentMimeType != null) {
      final summary = await _storage.writeEncryptedAttachment(
        keys: keys,
        originalFilename: attachmentFilename,
        mimeType: attachmentMimeType,
        plaintextBytes: attachmentPlainBytes,
      );
      attachments.add(summary);
    }

    final doc = DocumentRecord(
      docId: _crypto.generateUuidV4(),
      title: title.trim(),
      categoryId: categoryId,
      ownerLabel: ownerLabel.trim().isEmpty ? 'Self' : ownerLabel.trim(),
      tags: tags.map((t) => t.trim()).where((t) => t.isNotEmpty).toSet().toList(),
      referenceNumber:
          (referenceNumber == null || referenceNumber.trim().isEmpty)
              ? null
              : referenceNumber.trim(),
      expiryDate: expiryDate,
      notes: notes.trim(),
      isPinned: isPinned,
      attachments: attachments,
      createdAt: now,
      updatedAt: now,
    );

    final updated = VaultSnapshot(
      metadata: snapshot.metadata.copyWith(updatedAt: now),
      categories: snapshot.categories,
      documents: [doc, ...snapshot.documents],
    );
    await _storage.saveSnapshot(keys: keys, snapshot: updated);
    state = state.copyWith(snapshot: updated);
  }

  Future<void> togglePin(String docId) async {
    final snapshot = state.snapshot;
    final keys = state.keys;
    if (snapshot == null || keys == null) return;
    final now = DateTime.now().toUtc();
    final docs = snapshot.documents
        .map((d) => d.docId == docId
            ? d.copyWith(isPinned: !d.isPinned, revision: d.revision + 1, updatedAt: now)
            : d)
        .toList();
    final updated = VaultSnapshot(
      metadata: snapshot.metadata.copyWith(updatedAt: now),
      categories: snapshot.categories,
      documents: docs,
    );
    await _storage.saveSnapshot(keys: keys, snapshot: updated);
    state = state.copyWith(snapshot: updated);
  }

  Future<void> toggleArchive(String docId) async {
    final snapshot = state.snapshot;
    final keys = state.keys;
    if (snapshot == null || keys == null) return;
    final now = DateTime.now().toUtc();
    final docs = snapshot.documents
        .map((d) => d.docId == docId
            ? d.copyWith(isArchived: !d.isArchived, revision: d.revision + 1, updatedAt: now)
            : d)
        .toList();
    final updated = VaultSnapshot(
      metadata: snapshot.metadata.copyWith(updatedAt: now),
      categories: snapshot.categories,
      documents: docs,
    );
    await _storage.saveSnapshot(keys: keys, snapshot: updated);
    state = state.copyWith(snapshot: updated);
  }

  Future<void> deleteDocument(String docId) async {
    final snapshot = state.snapshot;
    final keys = state.keys;
    if (snapshot == null || keys == null) return;
    final target = snapshot.documents.where((d) => d.docId == docId).firstOrNull;
    if (target != null) {
      for (final att in target.attachments) {
        await _storage.deleteBlob(vaultId: keys.vaultId, blobId: att.blobId);
      }
    }
    final now = DateTime.now().toUtc();
    final updated = VaultSnapshot(
      metadata: snapshot.metadata.copyWith(updatedAt: now),
      categories: snapshot.categories,
      documents: snapshot.documents.where((d) => d.docId != docId).toList(),
    );
    await _storage.saveSnapshot(keys: keys, snapshot: updated);
    state = state.copyWith(snapshot: updated);
  }

  Future<Uint8List?> decryptAttachmentForVerification(AttachmentSummary attachment) async {
    final keys = state.keys;
    if (keys == null) return null;
    return _storage.readAndVerifyAttachment(keys: keys, attachment: attachment);
  }

  Future<void> addSampleBilingualRecords() async {
    final now = DateTime.now();
    await addDocument(
      title: 'کارت ملی هوشمند',
      categoryId: '10000000-0000-4000-8000-000000000001',
      ownerLabel: state.isPersian ? 'خودم' : 'Self',
      referenceNumber: '0019283746',
      expiryDate: CalendarDateValue.fromDateTime(
        now.add(const Duration(days: 24)),
        origin: CalendarOrigin.jalali,
      ),
      tags: ['هویتی', 'national-id'],
      notes: 'کارت‌ملی هوشمند صادره از تهران',
      isPinned: true,
      attachmentFilename: 'national-id-sample.txt',
      attachmentMimeType: 'text/plain',
      attachmentPlainBytes: Uint8List.fromList(
        utf8.encode('LifeVault encrypted attachment fixture: National ID'),
      ),
    );
    await addDocument(
      title: 'Passport — گذرنامه',
      categoryId: '10000000-0000-4000-8000-000000000001',
      ownerLabel: state.isPersian ? 'خودم' : 'Self',
      referenceNumber: 'P94827105',
      expiryDate: CalendarDateValue.fromDateTime(
        now.add(const Duration(days: 420)),
        origin: CalendarOrigin.gregorian,
      ),
      tags: ['travel', 'سفر'],
      notes: 'Valid international passport for airport check-in',
      isPinned: true,
    );
    await addDocument(
      title: 'بیمه‌نامه شخص ثالث خودرو',
      categoryId: '10000000-0000-4000-8000-000000000005',
      ownerLabel: state.isPersian ? 'خانواده' : 'Family',
      referenceNumber: 'INS-1405-7742',
      expiryDate: CalendarDateValue.fromDateTime(
        now.add(const Duration(days: 12)),
        origin: CalendarOrigin.jalali,
      ),
      tags: ['بیمه', 'خودرو'],
      notes: 'تمدید سالانه بیمه شخص ثالث',
      isPinned: false,
    );
  }

  List<DocumentRecord> searchDocuments({
    required String query,
    String? categoryId,
    bool pinnedOnly = false,
    bool expiringOnly = false,
    bool archivedOnly = false,
  }) {
    final docs = state.snapshot?.documents ?? const [];
    return docs.where((doc) {
      if (archivedOnly != doc.isArchived) return false;
      if (categoryId != null && doc.categoryId != categoryId) return false;
      if (pinnedOnly && !doc.isPinned) return false;
      if (expiringOnly) {
        final days = doc.daysUntilExpiry();
        if (days == null || days > 60) return false;
      }
      if (query.trim().isNotEmpty) {
        final tokens = doc.buildSearchTokens();
        if (!PersianNormalizer.matchesQuery(indexedTokens: tokens, query: query)) {
          return false;
        }
      }
      return true;
    }).toList();
  }
}
