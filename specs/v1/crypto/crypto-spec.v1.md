<!-- SPDX-License-Identifier: Apache-2.0 -->

# LifeVault v1 Cryptographic Specification

**Status:** Phase 1 — Step 1 Specification Draft *(Argon2id parameters are benchmark candidates, NOT final constants)*  
**Applies To:** Android (Flutter/Dart) & Web/PWA (React/TypeScript)  
**License:** Apache-2.0

---

## 1. Cryptographic Primitives

| Role | Primitive | Status |
|---|---|---|
| **Password KDF** | **Argon2id** (RFC 9106) | Candidate parameters pending Phase 1 Benchmark `B1` |
| **Subkey Derivation** | **HKDF-SHA-256** (RFC 5869) | Fixed for v1 |
| **Authenticated Encryption (AEAD)** | **AES-256-GCM** (NIST SP 800-38D, 256-bit key, 96-bit nonce, 128-bit tag) | Fixed primary cipher (`cipher_id = 0x01`) |
| **Integrity Digest** | **SHA-256** | Fixed for v1 |

Custom, unreviewed, or unauthenticated cryptographic primitives are strictly forbidden.

---

## 2. Key Hierarchy (Envelope Encryption)

### 2.1 Master & Wrapping Keys
1. **Vault Master Key (`VMK`):** 32 cryptographically random bytes generated via CSPRNG on vault creation.
2. **Passphrase Key Slot (`key_slot_passphrase`):**
   - Generate 16 random bytes `kdf_salt`.
   - Derive 32-byte `KEK_pass = Argon2id(passphrase_utf8, kdf_salt, m_kib, t_iters, p_lanes)`.
   - Wrap `VMK` using `AES-256-GCM(key = KEK_pass, nonce = nonce_96, plaintext = VMK, aad = canonical_slot_aad)`.
3. **Android Biometric Key Slot (`key_slot_biometric`, Optional Convenience Only):**
   - **Mandatory Rule:** Biometric authentication is **never** a replacement for the master passphrase. A vault cannot be created or backed up without a user-chosen master passphrase, and `key_slot_passphrase` always remains primary.
   - When enabled on Android, a hardware-backed AES-256-GCM key is generated inside **Android Keystore** with `setUserAuthenticationRequired(true)` and `setInvalidatedByBiometricEnrollment(true)`.
   - That Keystore key wraps a copy of `VMK` into `key_slot_biometric`. On device transfer, Keystore invalidation, or recovery, the user unlocks with their master passphrase.

### 2.2 Domain-Separated Subkeys via HKDF-SHA-256
From `VMK` (32 bytes), derive root domain keys using `HKDF-SHA-256(ikm = VMK, salt = vault_id_bytes_16, info = domain_string)`:

- `K_db` (`info = "lifevault-v1-db"`): Key material for local encrypted metadata database (SQLCipher / encrypted IDB records).
- `K_blob_root` (`info = "lifevault-v1-blob-root"`): Root key for attachment blob subkeys.
- `K_search` (`info = "lifevault-v1-search"`): Optional encrypted local search index key (if stored separately from `K_db`).

### 2.3 Per-Blob & Per-Chunk Subkey + Nonce Uniqueness, Assumptions & Limits
**Mandatory Condition — Unique AES-GCM Nonces Per Key:**  
An `(AES-256-GCM key, 96-bit nonce)` pair must **never** be reused. To guarantee mathematical uniqueness across edits, retries, and chunked writes:

1. **Per-Blob Key Derivation Guarantee:**
   - Every blob write or revision **must** generate a fresh 16-byte `blob_salt` from the platform OS CSPRNG (`Random.secure()` in Dart, `crypto.getRandomValues()` in Web/PWA) and derive an isolated 256-bit key:
     `K_blob = HKDF-SHA-256(ikm = K_blob_root, salt = blob_salt, info = "lifevault-v1-blob:" || blob_id_ascii)`
   - Because each rewrite generates a fresh 128-bit `blob_salt`, `K_blob` is scoped to a single revision of a single blob; modifying or re-uploading a document never reuses a previous `K_blob` even when `blob_id` or attachment identity stays constant.
   - Each `K_blob` stays far below NIST SP 800-38D per-key invocation limits (which require ≤ $2^{32}$ invocations for random 96-bit nonces and single-message bounds of $2^{39}-256$ bits; each chunk here is ≤ 1 MiB).
2. **Nonce Construction & CSPRNG Assumptions:**
   - Every blob write generates an 8-byte `nonce_prefix` from the OS CSPRNG (`64` bits) and forms chunk `i` nonce as:
     `nonce_i = nonce_prefix (8 bytes) || uint32_be(i) (4 bytes)`
   - **Explicit Assumptions:** Uniqueness relies on (a) a properly seeded OS CSPRNG for `blob_salt` and `nonce_prefix`, and (b) strictly monotonic `i = 0, 1, 2, ...` during a single sequential write without resuming or cloning a partial header with the same `(blob_salt, nonce_prefix)`. On any failed/interrupted write, the retry **must** generate a brand-new `blob_salt` and `nonce_prefix`.
3. **Chunk-Index Limits & Overflow Rejection:**
   - `chunk_index` is an unsigned 32-bit big-endian integer (`0 <= i <= 2^32 - 1`, i.e., max `4,294,967,295`).
   - With `chunk_size = 1,048,576` bytes (1 MiB), the protocol ceiling is $2^{32} \times 1\text{ MiB} = 4\text{ PiB}$ (well above practical client file limits).
   - **Hard Overflow Rule:** Implementations **must** check `chunk_index <= 0xFFFFFFFF` before incrementing and abort immediately if exceeded; wrapping a 32-bit `chunk_index` back to `0` would catastrophically reuse a nonce under `K_blob`.
   - `total_plaintext_size` per chunk (`1 MiB`) is strictly below AES-GCM's per-invocation limit ($2^{36} - 32$ bytes).

---

## 3. Mandatory Chunk Metadata Authentication (AAD)

**Mandatory Condition:** Every AEAD encryption call (key slot wrapping, metadata encryption, and every blob/archive chunk) **must** authenticate its framing metadata via Additional Authenticated Data (AAD).

For chunk `i` of a blob (`<blob_id>.enc`):
```
aad_chunk = "LVBL-CHUNK-v1" (13 bytes)
         || version (1 byte, 0x01)
         || cipher_id (1 byte, 0x01)
         || blob_uuid (16 bytes)
         || blob_salt (16 bytes)
         || chunk_size_u32_be (4 bytes)
         || total_plaintext_size_u64_be (8 bytes)
         || chunk_index_u32_be (4 bytes)
         || is_final_byte (1 byte: 0x01 if last chunk, else 0x00)
```
This prevents silent chunk reordering, chunk duplication, prefix/suffix truncation, or swapping chunks across blobs.

---

## 4. Argon2id Benchmark Candidate Parameters

**Mandatory Condition:** Argon2id parameters in v1 are **benchmark candidates**, NOT hardcoded constants. All headers and `.lvault` manifests **must** store `(m_kib, t_iters, p_lanes)` explicitly so implementations honor whatever parameters protected a given vault or archive.

| Profile | Memory (`m_kib`) | Iterations (`t_iters`) | Parallelism (`p_lanes`) | Status |
|---|---|---|---|---|
| **Primary Candidate** | `32768` (32 MiB) | `3` | `1` | Pending Phase 1 Benchmark `B1` |
| **Low-RAM Fallback Candidate** | `19456` (19 MiB) | `4` | `1` | Pending Phase 1 Benchmark `B1` (OWASP floor) |

*Note:* If Benchmark `B1` shows `32 MiB` causes OOM or exceeds 600 ms on target mobile Safari/Chrome WASM or 4 GB Android devices, the default creation profile will fall back to `19 MiB, t=4, p=1` (or tuned `t` within OWASP guidelines).

---

## 5. Key Material Lifecycle & Memory Hygiene

1. **Web Worker Isolation (Web/PWA):** `VMK`, `KEK`, and derived subkeys must live only inside the Dedicated Web Worker—never serialized into React state, `localStorage`, or `sessionStorage`.
2. **Zeroization on Lock:** On manual lock, auto-lock timeout, or visibility/background lock (as configured), clients must drop references and overwrite mutable key byte buffers (`fill(0)`).
3. **No Plaintext Persistence:** Decrypted attachments for viewing must not be written to public OS media storage (`MediaStore`) or browser Cache API.
