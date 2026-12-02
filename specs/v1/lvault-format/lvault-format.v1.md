<!-- SPDX-License-Identifier: Apache-2.0 -->

# LifeVault `.lvault` Portable Archive Format Specification (v1)

**Status:** Phase 1 — Step 1 Specification Draft  
**Applies To:** Android (Flutter/Dart) & Web/PWA (React/TypeScript)  
**License:** Apache-2.0

---

## 1. Design Goals

1. **Bit-for-Bit Cross-Platform Portability:** An `.lvault` file exported from Android must decrypt and import identically on Web/PWA, and vice versa.
2. **Stream-Friendly Chunking:** Large backups (100+ MB) must stream-encrypt and stream-decrypt in fixed 1 MiB chunks without buffering the entire archive in memory.
3. **Header & Chunk Integrity:** All unencrypted header bytes and chunk positions must be authenticated via AES-256-GCM AAD so truncation, chunk swapping, or parameter tampering fails before any vault mutation occurs.

---

## 2. Binary Container Layout (`.lvault` v1)

All multi-byte integers are **big-endian (unsigned)**.

```
┌─────────────────────────────────────────────────────────────────────────┐
│ 1. Fixed Preamble (8 bytes)                                             │
│    • magic: "LVLT" (4 bytes: 0x4C 0x56 0x4C 0x54)                       │
│    • format_version: uint16 (0x0001)                                    │
│    • flags: uint16 (0x0000 reserved)                                    │
├─────────────────────────────────────────────────────────────────────────┤
│ 2. Public Header Length (uint32, 4 bytes) + Public Header UTF-8 JSON    │
│    • Contains Argon2id params (m_kib, t_iters, p_lanes, kdf_salt_b64),  │
│      cipher_id ("aes-256-gcm"), chunk_size (1048576), created_at,       │
│      wrapped_archive_key (AES-256-GCM encrypted random 32B ArchiveKey). │
│    • The raw bytes of Sections 1 + 2 form `header_aad_bytes`.           │
├─────────────────────────────────────────────────────────────────────────┤
│ 3. Encrypted Manifest Frame                                             │
│    • manifest_nonce (12 bytes, derived/unique under ArchiveKey)         │
│    • manifest_ciphertext_len (uint32, 4 bytes)                          │
│    • manifest_ciphertext_and_tag (UTF-8 JSON matching manifest schema)  │
│    • AAD = header_aad_bytes || "LVLT-MANIFEST-v1"                       │
├─────────────────────────────────────────────────────────────────────────┤
│ 4. Sequential Encrypted Blob Stream (0..M-1 blobs from manifest)        │
│    For each blob listed in manifest.blobs (in exact manifest order):    │
│      For each chunk_index = 0..num_chunks-1 (1 MiB plaintext max):      │
│        • chunk_cipher_len (uint32, 4 bytes, plaintext_len + 16 tag)     │
│        • chunk_ciphertext_and_tag (AES-256-GCM under K_blob_archive)    │
│        • Nonce = archive_blob_nonce_prefix(8B) || uint32_be(chunk_index)│
│        • AAD = header_aad_bytes || blob_uuid(16B) ||                    │
│                uint32_be(chunk_index) || is_final_byte(1B)              │
└─────────────────────────────────────────────────────────────────────────┘
```

---

## 3. Key Derivation Inside `.lvault`

1. User provides a backup passphrase (either current vault passphrase or a dedicated export passphrase).
2. Generate random 16-byte `kdf_salt` and random 32-byte `ArchiveKey` (`AK`).
3. Derive `KEK_archive = Argon2id(passphrase_utf8, kdf_salt, m_kib, t_iters, p_lanes)` (using explicit header params; never hardcoded).
4. Wrap `AK` with `AES-256-GCM(key=KEK_archive, nonce=wrap_nonce_12B, plaintext=AK, aad="LVLT-WRAP-v1" || preamble_bytes)`.
5. Derive subkeys from `AK` using `HKDF-SHA-256`:
   - `K_manifest = HKDF-SHA-256(AK, salt=kdf_salt, info="lvault-v1-manifest")`
   - For each blob `j`: `K_blob_archive[j] = HKDF-SHA-256(AK, salt=kdf_salt, info="lvault-v1-blob:" || blob_uuid_ascii)`
   - Unique nonce per chunk: random 8-byte `blob_nonce_prefix` stored per blob entry in the encrypted manifest, concatenated with `uint32_be(chunk_index)`.

Because every blob has a distinct `K_blob_archive[j]` and unique `blob_nonce_prefix || chunk_index`, **AES-GCM `(key, nonce)` uniqueness is mathematically guaranteed**.

---

## 4. Verification & Atomic Restore Semantics

Implementations importing `.lvault` **must** execute in strict order:
1. Validate `magic == "LVLT"` and `format_version == 1`. Reject unsupported future versions cleanly.
2. Parse Public Header JSON; verify `m_kib` is within safe sanity bounds before allocating Argon2id memory.
3. Unwrap `AK` and decrypt + JSON-schema-validate the Manifest **before touching the existing local vault**.
4. Verify total expected chunk counts and file lengths match stream framing.
5. Stream-decrypt each blob chunk-by-chunk, verify plaintext `SHA-256` against `manifest.blobs[j].sha256_plaintext`, and re-encrypt immediately into the local vault's chunked store (`vaults/<vault_id>/blobs/`) using local `K_blob_root`.
6. Commit metadata/index changes atomically only after all blobs succeed; on any error or tamper detection, abort and clean up temporary `.tmp` files so the existing vault remains untouched.

### Conflict Resolution Rules (Merge / Import Into Non-Empty Vault)
When an imported `doc_id` already exists locally:
- If `imported.revision == local.revision` and `imported.updated_at == local.updated_at`: identical record, skip safely.
- Otherwise, prompt user per-conflict or globally: **`skip`** (keep local), **`overwrite`** (replace local with imported), or **`keep_both`** (assign a new `doc_id` and new `blob_id`s to imported copy).
