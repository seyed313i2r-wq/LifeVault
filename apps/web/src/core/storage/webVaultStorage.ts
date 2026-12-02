// SPDX-License-Identifier: GPL-3.0-or-later

import { CalendarOrigin } from '../calendar/jalaliCalendar';
import {
  Argon2idParams,
  VaultEnvelopeHeader,
  VaultKeys,
  decryptBlobChunked,
  decryptIndexPayload,
  encryptBlobChunked,
  encryptIndexPayload,
  generateUuidV4,
  initializeVaultCrypto,
  LOW_RAM_FALLBACK_KDF,
  sha256Hex,
  unlockWithPassphrase,
} from '../crypto/vaultCrypto';
import {
  AttachmentSummary,
  LanguageCode,
  ThemePreference,
  VaultSnapshot,
  defaultCategories,
} from '../models/vaultModels';

const DB_NAME = 'lifevault_store_v1';
const DB_VERSION = 1;
const STORE_META = 'meta';
const STORE_BLOBS = 'blobs';

const textEncoder = new TextEncoder();
const textDecoder = new TextDecoder();

export interface StartupUiPreferences {
  preferred_language: LanguageCode;
  default_calendar: CalendarOrigin;
  theme_preference: ThemePreference;
  active_vault_id: string | null;
}

export interface BrowserStorageCapabilities {
  hasWebCrypto: boolean;
  hasWasm: boolean;
  hasIndexedDb: boolean;
  hasOpfs: boolean;
  hasLocks: boolean;
  persisted: boolean | 'unsupported';
  quotaBytes: number | null;
  usageBytes: number | null;
}

export async function detectStorageCapabilities(): Promise<BrowserStorageCapabilities> {
  const hasWebCrypto = typeof crypto !== 'undefined' && typeof crypto.subtle !== 'undefined';
  const hasWasm = typeof WebAssembly !== 'undefined';
  const hasIndexedDb = typeof indexedDB !== 'undefined';
  const hasLocks = typeof navigator !== 'undefined' && 'locks' in navigator;

  let hasOpfs = false;
  if (typeof navigator !== 'undefined' && navigator.storage?.getDirectory) {
    try {
      const root = await navigator.storage.getDirectory();
      hasOpfs = Boolean(root);
    } catch {
      hasOpfs = false;
    }
  }

  let persisted: boolean | 'unsupported' = 'unsupported';
  if (typeof navigator !== 'undefined' && navigator.storage?.persisted) {
    try {
      persisted = await navigator.storage.persisted();
    } catch {
      persisted = 'unsupported';
    }
  }

  let quotaBytes: number | null = null;
  let usageBytes: number | null = null;
  if (typeof navigator !== 'undefined' && navigator.storage?.estimate) {
    try {
      const est = await navigator.storage.estimate();
      quotaBytes = est.quota ?? null;
      usageBytes = est.usage ?? null;
    } catch {
      // Ignore estimate errors in restricted modes.
    }
  }

  return {
    hasWebCrypto,
    hasWasm,
    hasIndexedDb,
    hasOpfs,
    hasLocks,
    persisted,
    quotaBytes,
    usageBytes,
  };
}

export async function requestPersistentStorage(): Promise<boolean> {
  if (typeof navigator === 'undefined' || !navigator.storage?.persist) {
    return false;
  }
  try {
    return await navigator.storage.persist();
  } catch {
    return false;
  }
}

function openDb(): Promise<IDBDatabase> {
  return new Promise((resolve, reject) => {
    const req = indexedDB.open(DB_NAME, DB_VERSION);
    req.onupgradeneeded = () => {
      const db = req.result;
      if (!db.objectStoreNames.contains(STORE_META)) {
        db.createObjectStore(STORE_META);
      }
      if (!db.objectStoreNames.contains(STORE_BLOBS)) {
        db.createObjectStore(STORE_BLOBS);
      }
    };
    req.onsuccess = () => resolve(req.result);
    req.onerror = () => reject(req.error);
  });
}

async function idbGet<T>(storeName: string, key: string): Promise<T | undefined> {
  const db = await openDb();
  return new Promise((resolve, reject) => {
    const tx = db.transaction(storeName, 'readonly');
    const req = tx.objectStore(storeName).get(key);
    req.onsuccess = () => resolve(req.result as T | undefined);
    req.onerror = () => reject(req.error);
  });
}

async function idbPut(storeName: string, key: string, value: unknown): Promise<void> {
  const db = await openDb();
  return new Promise((resolve, reject) => {
    const tx = db.transaction(storeName, 'readwrite');
    tx.objectStore(storeName).put(value, key);
    tx.oncomplete = () => resolve();
    tx.onerror = () => reject(tx.error);
  });
}

async function idbDelete(storeName: string, key: string): Promise<void> {
  const db = await openDb();
  return new Promise((resolve, reject) => {
    const tx = db.transaction(storeName, 'readwrite');
    tx.objectStore(storeName).delete(key);
    tx.oncomplete = () => resolve();
    tx.onerror = () => reject(tx.error);
  });
}

async function writeOpfsBlob(vaultId: string, blobId: string, data: Uint8Array): Promise<boolean> {
  if (!navigator.storage?.getDirectory) return false;
  try {
    const root = await navigator.storage.getDirectory();
    const vaultsDir = await root.getDirectoryHandle('vaults', { create: true });
    const vDir = await vaultsDir.getDirectoryHandle(vaultId, { create: true });
    const bDir = await vDir.getDirectoryHandle('blobs', { create: true });
    const handle = await bDir.getFileHandle(`${blobId}.enc`, { create: true });
    if (!handle.createWritable) return false;
    const writable = await handle.createWritable();
    const copy = new Uint8Array(data.length);
    copy.set(data);
    await writable.write(copy.buffer);
    await writable.close();
    return true;
  } catch {
    return false;
  }
}

async function readOpfsBlob(vaultId: string, blobId: string): Promise<Uint8Array | null> {
  if (!navigator.storage?.getDirectory) return null;
  try {
    const root = await navigator.storage.getDirectory();
    const vaultsDir = await root.getDirectoryHandle('vaults');
    const vDir = await vaultsDir.getDirectoryHandle(vaultId);
    const bDir = await vDir.getDirectoryHandle('blobs');
    const handle = await bDir.getFileHandle(`${blobId}.enc`);
    const file = await handle.getFile();
    return new Uint8Array(await file.arrayBuffer());
  } catch {
    return null;
  }
}

async function deleteOpfsBlob(vaultId: string, blobId: string): Promise<void> {
  if (!navigator.storage?.getDirectory) return;
  try {
    const root = await navigator.storage.getDirectory();
    const vaultsDir = await root.getDirectoryHandle('vaults');
    const vDir = await vaultsDir.getDirectoryHandle(vaultId);
    const bDir = await vDir.getDirectoryHandle('blobs');
    await bDir.removeEntry(`${blobId}.enc`);
  } catch {
    // Ignore if absent or using IDB fallback.
  }
}

export async function withVaultLock<T>(fn: () => Promise<T>): Promise<T> {
  if (typeof navigator !== 'undefined' && navigator.locks?.request) {
    return navigator.locks.request('lifevault-vault-lock', fn);
  }
  return fn();
}

export async function loadStartupPreferences(): Promise<StartupUiPreferences> {
  const stored = await idbGet<StartupUiPreferences>(STORE_META, 'startup_prefs');
  return (
    stored ?? {
      preferred_language: 'fa-IR',
      default_calendar: 'jalali',
      theme_preference: 'system',
      active_vault_id: null,
    }
  );
}

export async function saveStartupPreferences(prefs: StartupUiPreferences): Promise<void> {
  await idbPut(STORE_META, 'startup_prefs', prefs);
}

export async function loadVaultHeader(vaultId: string): Promise<VaultEnvelopeHeader | null> {
  return (await idbGet<VaultEnvelopeHeader>(STORE_META, `vaults/${vaultId}/header`)) ?? null;
}

export async function createWebVault(params: {
  passphrase: string;
  preferredLanguage: LanguageCode;
  defaultCalendar: CalendarOrigin;
  themePreference: ThemePreference;
  kdfParams?: Argon2idParams;
}): Promise<{ header: VaultEnvelopeHeader; keys: VaultKeys; snapshot: VaultSnapshot }> {
  const vaultId = generateUuidV4();
  const now = new Date().toISOString();
  const { header, keys } = await initializeVaultCrypto(
    vaultId,
    params.passphrase,
    params.kdfParams ?? LOW_RAM_FALLBACK_KDF,
  );

  const snapshot: VaultSnapshot = {
    schema_version: 1,
    vault: {
      vault_id: vaultId,
      display_name: 'LifeVault',
      preferred_language: params.preferredLanguage,
      default_calendar: params.defaultCalendar,
      theme_preference: params.themePreference,
      numeral_preference: 'locale',
      created_at: now,
      updated_at: now,
    },
    categories: defaultCategories(),
    documents: [],
  };

  await requestPersistentStorage();
  await withVaultLock(async () => {
    await idbPut(STORE_META, `vaults/${vaultId}/header`, header);
    await saveWebSnapshot(keys, snapshot);
    await saveStartupPreferences({
      preferred_language: params.preferredLanguage,
      default_calendar: params.defaultCalendar,
      theme_preference: params.themePreference,
      active_vault_id: vaultId,
    });
  });

  return { header, keys, snapshot };
}

export async function unlockWebVault(
  vaultId: string,
  passphrase: string,
): Promise<{ header: VaultEnvelopeHeader; keys: VaultKeys; snapshot: VaultSnapshot }> {
  const header = await loadVaultHeader(vaultId);
  if (!header) throw new Error('Vault header not found');
  const keys = await unlockWithPassphrase(header, passphrase);
  const snapshot = await loadWebSnapshot(keys);
  return { header, keys, snapshot };
}

export async function loadWebSnapshot(keys: VaultKeys): Promise<VaultSnapshot> {
  const encoded = await idbGet<Uint8Array>(STORE_META, `vaults/${keys.vaultId}/index`);
  if (!encoded) throw new Error('Vault index not found');
  const plain = await decryptIndexPayload(keys.dbKey, keys.vaultId, encoded);
  return JSON.parse(textDecoder.decode(plain)) as VaultSnapshot;
}

export async function saveWebSnapshot(keys: VaultKeys, snapshot: VaultSnapshot): Promise<void> {
  const plain = textEncoder.encode(JSON.stringify(snapshot));
  const encrypted = await encryptIndexPayload(keys.dbKey, keys.vaultId, plain);
  await idbPut(STORE_META, `vaults/${keys.vaultId}/index`, encrypted);
}

export async function writeWebEncryptedAttachment(
  keys: VaultKeys,
  originalFilename: string,
  mimeType: string,
  plaintextBytes: Uint8Array,
): Promise<AttachmentSummary> {
  const attachmentId = generateUuidV4();
  const blobId = generateUuidV4();
  const digest = await sha256Hex(plaintextBytes);
  const encrypted = await encryptBlobChunked(keys.blobRootKey, blobId, plaintextBytes);

  const wroteOpfs = await writeOpfsBlob(keys.vaultId, blobId, encrypted);
  if (!wroteOpfs) {
    await idbPut(STORE_BLOBS, `vaults/${keys.vaultId}/blobs/${blobId}`, encrypted);
  }

  return {
    attachment_id: attachmentId,
    kind: mimeType === 'application/pdf' ? 'pdf' : 'image_set',
    blob_id: blobId,
    original_filename: originalFilename,
    mime_type: mimeType,
    byte_size_plaintext: plaintextBytes.length,
    sha256_plaintext: digest,
    created_at: new Date().toISOString(),
  };
}

export async function readAndVerifyWebAttachment(
  keys: VaultKeys,
  attachment: AttachmentSummary,
): Promise<Uint8Array> {
  let encoded = await readOpfsBlob(keys.vaultId, attachment.blob_id);
  if (!encoded) {
    encoded = (await idbGet<Uint8Array>(STORE_BLOBS, `vaults/${keys.vaultId}/blobs/${attachment.blob_id}`)) ?? null;
  }
  if (!encoded) throw new Error('Encrypted blob missing');

  const plain = await decryptBlobChunked(keys.blobRootKey, attachment.blob_id, encoded);
  const actualDigest = await sha256Hex(plain);
  if (actualDigest !== attachment.sha256_plaintext) {
    throw new Error('Plaintext SHA-256 mismatch');
  }
  return plain;
}

export async function deleteWebBlob(vaultId: string, blobId: string): Promise<void> {
  await deleteOpfsBlob(vaultId, blobId);
  await idbDelete(STORE_BLOBS, `vaults/${vaultId}/blobs/${blobId}`);
}
