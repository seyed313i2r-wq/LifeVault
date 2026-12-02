// SPDX-License-Identifier: GPL-3.0-or-later

import { argon2id } from 'hash-wasm';

export const CHUNK_SIZE_BYTES = 1048576; // 1 MiB
export const MAX_CHUNK_INDEX = 0xffffffff;

export interface Argon2idParams {
  algorithm: 'argon2id';
  version: 19;
  m_kib: number;
  t_iters: number;
  p_lanes: number;
}

export const LOW_RAM_FALLBACK_KDF: Argon2idParams = {
  algorithm: 'argon2id',
  version: 19,
  m_kib: 19456,
  t_iters: 4,
  p_lanes: 1,
};

export interface PassphraseKeySlot {
  kdf: Argon2idParams & { salt_b64: string };
  nonce_b64: string;
  wrapped_vmk_b64: string;
  tag_b64: string;
}

export interface VaultEnvelopeHeader {
  format_version: 1;
  vault_id: string;
  cipher_id: 'aes-256-gcm';
  key_slots: {
    passphrase: PassphraseKeySlot;
    android_biometric: null;
  };
}

export interface VaultKeys {
  vaultId: string;
  dbKey: Uint8Array;
  blobRootKey: Uint8Array;
}

const textEncoder = new TextEncoder();
const textDecoder = new TextDecoder();

export function randomBytes(length: number): Uint8Array {
  const out = new Uint8Array(length);
  crypto.getRandomValues(out);
  return out;
}

export function generateUuidV4(): string {
  if (typeof crypto.randomUUID === 'function') {
    return crypto.randomUUID();
  }
  const b = randomBytes(16);
  b[6] = (b[6] & 0x0f) | 0x40;
  b[8] = (b[8] & 0x3f) | 0x80;
  const h = bytesToHex(b);
  return `${h.slice(0, 8)}-${h.slice(8, 12)}-${h.slice(12, 16)}-${h.slice(16, 20)}-${h.slice(20, 32)}`;
}

export function zeroize(bytes: Uint8Array): void {
  bytes.fill(0);
}

export function zeroizeVaultKeys(keys: VaultKeys | null): void {
  if (!keys) return;
  zeroize(keys.dbKey);
  zeroize(keys.blobRootKey);
}

export function bytesToHex(bytes: Uint8Array): string {
  return Array.from(bytes)
    .map((b) => b.toString(16).padStart(2, '0'))
    .join('');
}

export function hexToBytes(hex: string): Uint8Array {
  const out = new Uint8Array(hex.length / 2);
  for (let i = 0; i < out.length; i++) {
    out[i] = parseInt(hex.slice(i * 2, i * 2 + 2), 16);
  }
  return out;
}

export function uuidToBytes(uuid: string): Uint8Array {
  const clean = uuid.replace(/-/g, '');
  if (clean.length !== 32) {
    throw new Error(`Invalid UUID: ${uuid}`);
  }
  return hexToBytes(clean);
}

export function base64UrlEncodeNoPad(bytes: Uint8Array): string {
  let bin = '';
  for (let i = 0; i < bytes.length; i++) {
    bin += String.fromCharCode(bytes[i]);
  }
  return btoa(bin).replace(/\+/g, '-').replace(/\//g, '_').replace(/=+$/, '');
}

export function base64UrlDecodeNoPad(input: string): Uint8Array {
  const norm = input.replace(/-/g, '+').replace(/_/g, '/');
  const pad = norm + '='.repeat((4 - (norm.length % 4)) % 4);
  const bin = atob(pad);
  const out = new Uint8Array(bin.length);
  for (let i = 0; i < bin.length; i++) {
    out[i] = bin.charCodeAt(i);
  }
  return out;
}

function uint32Be(v: number): Uint8Array {
  const buf = new ArrayBuffer(4);
  new DataView(buf).setUint32(0, v, false);
  return new Uint8Array(buf);
}

function uint64Be(v: number): Uint8Array {
  const buf = new ArrayBuffer(8);
  new DataView(buf).setBigUint64(0, BigInt(v), false);
  return new Uint8Array(buf);
}

function readUint32Be(bytes: Uint8Array, offset: number): number {
  return new DataView(bytes.buffer, bytes.byteOffset + offset, 4).getUint32(0, false);
}

function readUint64Be(bytes: Uint8Array, offset: number): number {
  return Number(new DataView(bytes.buffer, bytes.byteOffset + offset, 8).getBigUint64(0, false));
}

function concatBytes(...arrays: Uint8Array[]): Uint8Array {
  const total = arrays.reduce((sum, a) => sum + a.length, 0);
  const out = new Uint8Array(total);
  let offset = 0;
  for (const arr of arrays) {
    out.set(arr, offset);
    offset += arr.length;
  }
  return out;
}

function toArrayBuffer(bytes: Uint8Array): ArrayBuffer {
  const copy = new Uint8Array(bytes.length);
  copy.set(bytes);
  return copy.buffer;
}

export async function sha256Hex(bytes: Uint8Array): Promise<string> {
  const digest = await crypto.subtle.digest('SHA-256', toArrayBuffer(bytes));
  return bytesToHex(new Uint8Array(digest));
}

async function hkdfDerive(ikm: Uint8Array, salt: Uint8Array, info: string): Promise<Uint8Array> {
  const key = await crypto.subtle.importKey('raw', toArrayBuffer(ikm), 'HKDF', false, ['deriveBits']);
  const bits = await crypto.subtle.deriveBits(
    {
      name: 'HKDF',
      hash: 'SHA-256',
      salt: toArrayBuffer(salt),
      info: toArrayBuffer(textEncoder.encode(info)),
    },
    key,
    256,
  );
  return new Uint8Array(bits);
}

async function aesGcmEncryptRaw(
  keyBytes: Uint8Array,
  nonce: Uint8Array,
  plaintext: Uint8Array,
  aad: Uint8Array,
): Promise<{ cipherText: Uint8Array; tag: Uint8Array }> {
  const key = await crypto.subtle.importKey('raw', toArrayBuffer(keyBytes), 'AES-GCM', false, ['encrypt']);
  const combined = new Uint8Array(
    await crypto.subtle.encrypt(
      { name: 'AES-GCM', iv: toArrayBuffer(nonce), additionalData: toArrayBuffer(aad), tagLength: 128 },
      key,
      toArrayBuffer(plaintext),
    ),
  );
  return {
    cipherText: combined.slice(0, combined.length - 16),
    tag: combined.slice(combined.length - 16),
  };
}

async function aesGcmDecryptRaw(
  keyBytes: Uint8Array,
  nonce: Uint8Array,
  cipherText: Uint8Array,
  tag: Uint8Array,
  aad: Uint8Array,
): Promise<Uint8Array> {
  const key = await crypto.subtle.importKey('raw', toArrayBuffer(keyBytes), 'AES-GCM', false, ['decrypt']);
  const combined = concatBytes(cipherText, tag);
  const plain = await crypto.subtle.decrypt(
    { name: 'AES-GCM', iv: toArrayBuffer(nonce), additionalData: toArrayBuffer(aad), tagLength: 128 },
    key,
    toArrayBuffer(combined),
  );
  return new Uint8Array(plain);
}

function passphraseSlotAad(vaultId: string, salt: Uint8Array, params: Argon2idParams): Uint8Array {
  return concatBytes(
    textEncoder.encode(`LV-SLOT-PASS-v1:${vaultId}:${params.m_kib}:${params.t_iters}:${params.p_lanes}:`),
    salt,
  );
}

export async function deriveKek(
  passphrase: string,
  salt: Uint8Array,
  params: Argon2idParams,
): Promise<Uint8Array> {
  return argon2id({
    password: passphrase,
    salt,
    parallelism: params.p_lanes,
    iterations: params.t_iters,
    memorySize: params.m_kib,
    hashLength: 32,
    outputType: 'binary',
  });
}

export async function deriveDomainKeys(vaultId: string, vmk: Uint8Array): Promise<VaultKeys> {
  const vaultIdBytes = uuidToBytes(vaultId);
  const dbKey = await hkdfDerive(vmk, vaultIdBytes, 'lifevault-v1-db');
  const blobRootKey = await hkdfDerive(vmk, vaultIdBytes, 'lifevault-v1-blob-root');
  return { vaultId, dbKey, blobRootKey };
}

export async function initializeVaultCrypto(
  vaultId: string,
  passphrase: string,
  kdfParams: Argon2idParams = LOW_RAM_FALLBACK_KDF,
): Promise<{ header: VaultEnvelopeHeader; keys: VaultKeys }> {
  const vmk = randomBytes(32);
  const salt = randomBytes(16);
  const kek = await deriveKek(passphrase, salt, kdfParams);
  try {
    const nonce = randomBytes(12);
    const aad = passphraseSlotAad(vaultId, salt, kdfParams);
    const { cipherText, tag } = await aesGcmEncryptRaw(kek, nonce, vmk, aad);
    const header: VaultEnvelopeHeader = {
      format_version: 1,
      vault_id: vaultId,
      cipher_id: 'aes-256-gcm',
      key_slots: {
        passphrase: {
          kdf: { ...kdfParams, salt_b64: base64UrlEncodeNoPad(salt) },
          nonce_b64: base64UrlEncodeNoPad(nonce),
          wrapped_vmk_b64: base64UrlEncodeNoPad(cipherText),
          tag_b64: base64UrlEncodeNoPad(tag),
        },
        android_biometric: null,
      },
    };
    const keys = await deriveDomainKeys(vaultId, vmk);
    return { header, keys };
  } finally {
    zeroize(kek);
    zeroize(vmk);
  }
}

export async function unlockWithPassphrase(
  header: VaultEnvelopeHeader,
  passphrase: string,
): Promise<VaultKeys> {
  const slot = header.key_slots.passphrase;
  const salt = base64UrlDecodeNoPad(slot.kdf.salt_b64);
  const kek = await deriveKek(passphrase, salt, slot.kdf);
  try {
    const aad = passphraseSlotAad(header.vault_id, salt, slot.kdf);
    const vmk = await aesGcmDecryptRaw(
      kek,
      base64UrlDecodeNoPad(slot.nonce_b64),
      base64UrlDecodeNoPad(slot.wrapped_vmk_b64),
      base64UrlDecodeNoPad(slot.tag_b64),
      aad,
    );
    try {
      return await deriveDomainKeys(header.vault_id, vmk);
    } finally {
      zeroize(vmk);
    }
  } finally {
    zeroize(kek);
  }
}

export async function encryptIndexPayload(
  dbKey: Uint8Array,
  vaultId: string,
  plaintext: Uint8Array,
): Promise<Uint8Array> {
  const nonce = randomBytes(12);
  const aad = textEncoder.encode(`LV-INDEX-v1:${vaultId}`);
  const { cipherText, tag } = await aesGcmEncryptRaw(dbKey, nonce, plaintext, aad);
  return concatBytes(textEncoder.encode('LVIDX1'), nonce, tag, cipherText);
}

export async function decryptIndexPayload(
  dbKey: Uint8Array,
  vaultId: string,
  encoded: Uint8Array,
): Promise<Uint8Array> {
  if (encoded.length < 34) throw new Error('Corrupt encrypted index payload');
  const magic = textDecoder.decode(encoded.slice(0, 6));
  if (magic !== 'LVIDX1') throw new Error(`Unsupported index format: ${magic}`);
  const nonce = encoded.slice(6, 18);
  const tag = encoded.slice(18, 34);
  const cipherText = encoded.slice(34);
  return aesGcmDecryptRaw(dbKey, nonce, cipherText, tag, textEncoder.encode(`LV-INDEX-v1:${vaultId}`));
}

function chunkAad(
  blobUuidBytes: Uint8Array,
  blobSalt: Uint8Array,
  chunkSize: number,
  totalPlaintextSize: number,
  chunkIndex: number,
  isFinal: boolean,
): Uint8Array {
  return concatBytes(
    textEncoder.encode('LVBL-CHUNK-v1'),
    new Uint8Array([1, 1]),
    blobUuidBytes,
    blobSalt,
    uint32Be(chunkSize),
    uint64Be(totalPlaintextSize),
    uint32Be(chunkIndex),
    new Uint8Array([isFinal ? 1 : 0]),
  );
}

export async function encryptBlobChunked(
  blobRootKey: Uint8Array,
  blobId: string,
  plaintext: Uint8Array,
  chunkSize: number = CHUNK_SIZE_BYTES,
): Promise<Uint8Array> {
  const blobUuidBytes = uuidToBytes(blobId);
  const blobSalt = randomBytes(16);
  const noncePrefix = randomBytes(8);
  const kBlob = await hkdfDerive(blobRootKey, blobSalt, `lifevault-v1-blob:${blobId}`);
  try {
    const totalLen = plaintext.length;
    const totalChunks = totalLen === 0 ? 1 : Math.ceil(totalLen / chunkSize);
    if (totalChunks - 1 > MAX_CHUNK_INDEX) {
      throw new Error('Blob exceeds uint32 chunk_index limit');
    }
    const parts: Uint8Array[] = [
      textEncoder.encode('LVBL'),
      new Uint8Array([1, 1]),
      blobUuidBytes,
      blobSalt,
      noncePrefix,
      uint32Be(chunkSize),
      uint64Be(totalLen),
    ];
    for (let i = 0; i < totalChunks; i++) {
      const start = i * chunkSize;
      const end = Math.min(start + chunkSize, totalLen);
      const chunkPlain = plaintext.slice(start, end);
      const isFinal = i === totalChunks - 1;
      const nonce = concatBytes(noncePrefix, uint32Be(i));
      const aad = chunkAad(blobUuidBytes, blobSalt, chunkSize, totalLen, i, isFinal);
      const { cipherText, tag } = await aesGcmEncryptRaw(kBlob, nonce, chunkPlain, aad);
      parts.push(uint32Be(cipherText.length + tag.length), cipherText, tag);
    }
    return concatBytes(...parts);
  } finally {
    zeroize(kBlob);
  }
}

export async function decryptBlobChunked(
  blobRootKey: Uint8Array,
  expectedBlobId: string,
  encoded: Uint8Array,
): Promise<Uint8Array> {
  const headerLen = 58;
  if (encoded.length < headerLen) throw new Error('Corrupt LVBL blob header');
  const magic = textDecoder.decode(encoded.slice(0, 4));
  if (magic !== 'LVBL' || encoded[4] !== 1 || encoded[5] !== 1) {
    throw new Error(`Unsupported LVBL blob header: ${magic}`);
  }
  const blobUuidBytes = encoded.slice(6, 22);
  const expectedUuidBytes = uuidToBytes(expectedBlobId);
  if (blobUuidBytes.some((b, i) => b !== expectedUuidBytes[i])) {
    throw new Error('Blob UUID mismatch');
  }
  const blobSalt = encoded.slice(22, 38);
  const noncePrefix = encoded.slice(38, 46);
  const chunkSize = readUint32Be(encoded, 46);
  const totalLen = readUint64Be(encoded, 50);

  const kBlob = await hkdfDerive(blobRootKey, blobSalt, `lifevault-v1-blob:${expectedBlobId}`);
  try {
    const chunks: Uint8Array[] = [];
    let offset = headerLen;
    let chunkIndex = 0;
    const expectedChunks = totalLen === 0 ? 1 : Math.ceil(totalLen / chunkSize);

    while (offset < encoded.length) {
      if (chunkIndex > MAX_CHUNK_INDEX) throw new Error('Chunk index overflow');
      const frameLen = readUint32Be(encoded, offset);
      offset += 4;
      if (frameLen < 16 || offset + frameLen > encoded.length) {
        throw new Error('Invalid or truncated chunk payload');
      }
      const ct = encoded.slice(offset, offset + frameLen - 16);
      const tag = encoded.slice(offset + frameLen - 16, offset + frameLen);
      offset += frameLen;

      const isFinal = chunkIndex === expectedChunks - 1;
      const nonce = concatBytes(noncePrefix, uint32Be(chunkIndex));
      const aad = chunkAad(blobUuidBytes, blobSalt, chunkSize, totalLen, chunkIndex, isFinal);
      chunks.push(await aesGcmDecryptRaw(kBlob, nonce, ct, tag, aad));
      chunkIndex++;
    }

    if (chunkIndex !== expectedChunks) throw new Error('Missing or extra blob chunks');
    const out = concatBytes(...chunks);
    if (out.length !== totalLen) throw new Error('Decrypted length mismatch');
    return out;
  } finally {
    zeroize(kBlob);
  }
}
