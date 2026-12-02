# LifeVault — Phase 1 Technical Architecture & Decision Proposal

**Language / زبان:** English | [فارسی](../fa/ARCHITECTURE.md)  
**Document Status:** Phase 1 — Architecture Review & Decision Proposal *(Pending Approval)*  
**Last Updated:** 2026-12-02  
**References:** [PRD](PRD.md) · [Roadmap](ROADMAP.md) · [Product Decisions](PRODUCT_DECISIONS.md)

> **Phase 1 Scope Notice:** This document is a technical architecture proposal and evaluation. No application code, UI, or package dependencies have been created. Implementation begins only after maintainer review and approval of the open decisions summarized in Section 12.

---

## 1. High-Level System Architecture

LifeVault is architected as a **dual-client, local-first, zero-knowledge personal vault**. There is no mandatory server, no network dependency, and no shared runtime UI codebase between platforms. Instead, **Android (Flutter + Dart)** and **Web/PWA (React + TypeScript)** share a **Canonical Specification & Conformance Suite** (`specs/` + `test-vectors/`) that guarantees cryptographic, schema, calendar, and bilingual search parity across both stacks.

```
┌───────────────────────────────────────────────────────────────────────────┐
│                 SHARED CANONICAL LAYER (Language-Agnostic)                │
│  • specs/vault-schema.v1.json        • test-vectors/crypto.json           │
│  • specs/crypto-lvault.v1.md         • test-vectors/jalali-dates.json     │
│  • specs/search-normalization.v1.md  • test-vectors/persian-search.json   │
└───────────────────┬───────────────────────────────────┬───────────────────┘
                    │ implements & verifies             │ implements & verifies
                    ▼                                   ▼
┌───────────────────────────────────────┐ ┌─────────────────────────────────┐
│     ANDROID CLIENT (Flutter/Dart)     │ │    WEB / PWA CLIENT (React/TS)  │
│                                       │ │                                 │
│  [Presentation: Material + BiDi UI]   │ │ [Presentation: Split UI + BiDi] │
│  [Domain: Vault, Search, Calendar]    │ │ [Domain: Vault, Search, Calendar│
│  [Crypto: Argon2id FFI + AES-256-GCM] │ │ [Crypto: Argon2id WASM + WebCryp│
│  [Auth: Passphrase + Keystore Biom.]  │ │ [Auth: Passphrase + Inactivity] │
│  [Storage: Drift/SQLCipher + Blobs]   │ │ [Storage: Worker + OPFS/IDB]    │
└───────────────────┬───────────────────┘ └────────────────┬────────────────┘
                    │                                      │
                    └────────── .lvault Encrypted ─────────┘
                             Portable Archive (v1)
```

### Core Architectural Invariants
1. **Strict Offline Core:** Zero network permissions or telemetry in MVP builds; all processing runs on-device.
2. **Envelope Encryption Separation:** Metadata/indexes and binary attachments are encrypted under keys derived from a single random `Vault Master Key (VMK)`, allowing instant passphrase changes and hardware-backed biometric wrapping without re-encrypting stored documents.
3. **Stream-Safe Attachment Handling:** Large PDFs and multi-page scans are stored outside the relational database as chunked encrypted blobs so viewing or backing up never exhausts mobile or browser tab memory.
4. **Canonical Parity via Shared Vectors:** Neither Dart nor TypeScript is treated as the sole source of truth; both must pass identical JSON conformance vectors on every CI run.

---

## 2. Component Boundaries

Both clients mirror the same clean four-layer boundary internally so security and domain rules remain independent of UI frameworks:

| Layer | Responsibility | Android (Dart) Boundary | Web/PWA (TypeScript) Boundary |
|---|---|---|---|
| **1. Presentation & Localization** | RTL/LTR mirroring, BiDi text isolation, bundled fonts, dual-calendar pickers, responsive layouts | Flutter Material 3 widgets, `ARB`/ICU l10n, `Directionality` + BiDi helpers | React components, `i18next` ICU JSON, CSS Logical Properties (`inline-start/end`), keyboard shortcuts |
| **2. Application & Domain** | Vault lifecycle (lock/unlock/timeout), document CRUD, expiry evaluation, `.lvault` export/import orchestration | Pure Dart use-cases & Riverpod/state controllers (zero Flutter UI imports) | Pure TS state store + **Dedicated Web Worker** for crypto, search & file I/O |
| **3. Core Engines (Spec-Bound)** | Crypto envelope, Argon2id/HKDF/AEAD, Jalali↔Gregorian math, Persian normalizer, PDF text extraction | Pure Dart + vetted FFI crypto/PDFium bindings | TypeScript + WebCrypto + Argon2id WASM + `pdf.js` Worker |
| **4. Platform Persistence & OS** | Encrypted DB/index, atomic encrypted blob store, biometrics, camera capture, Share Sheet, notifications | Drift + SQLCipher, app-private `filesDir`, AndroidX `BiometricPrompt`, `CameraX`, local alarms | `OPFS` (primary blobs) / `IndexedDB` (fallback + metadata), `navigator.locks`, `storage.persist()` |

**Key Boundary Rule (Web/PWA):** All decryption, Argon2id KDF, search indexing, and `.lvault` streaming **must execute inside a Dedicated Web Worker** rather than the React main thread—preventing UI freezes during unlock/import and keeping raw key material isolated from UI component state.

---

## 3. Data Flow & Encryption Architecture

### 3.1 Key Hierarchy (Envelope Encryption)
To support fast passphrase changes, hardware-backed Android biometric unlock, and cross-platform `.lvault` portability without weakening security:

```
User Passphrase + Salt_16B ──▶ Argon2id(m, t, p) ──▶ KEK (256-bit)
                                                       │
                                                       ▼ (AES-256-GCM wrap)
Random VMK (256-bit) ◀────────────────────────── [key_slot_passphrase]
       │
       ├──(Android optional)──▶ Wrapped by Android Keystore AES key ──▶ [key_slot_biometric]
       │                        (requires BiometricPrompt user auth)
       │
       └──▶ HKDF-SHA-256(VMK, domain_info)
               ├── "lifevault-v1-db"     ──▶ K_db   (SQLCipher / encrypted metadata key)
               ├── "lifevault-v1-blob"   ──▶ K_blob_root
               │                               └── HKDF(K_blob_root, blob_id || rev) ──▶ K_blob
               └── "lifevault-v1-export" ──▶ K_export (optional same-key archive export)
```

- **Passphrase Change:** Only re-derives a new `KEK` and re-wraps the 32-byte `VMK` in `key_slot_passphrase` (and invalidates/re-wraps `key_slot_biometric` on Android). Zero document re-encryption required.
- **Biometric Unlock Security (Android):** `key_slot_biometric` wraps `VMK` using an Android Keystore hardware-backed AES-256-GCM key configured with `setUserAuthenticationRequired(true)` and invalidated on new biometric enrollment (`setInvalidatedByBiometricEnrollment(true)`).

### 3.2 AEAD Choice: `AES-256-GCM` vs. `XChaCha20-Poly1305`

| Criterion | `AES-256-GCM` *(Recommended Primary)* | `XChaCha20-Poly1305` |
|---|---|---|
| **Web/PWA Native Speed** | Native hardware-accelerated `SubtleCrypto` in all target browsers; zero WASM copy overhead for 50 MB PDFs. | Not supported in WebCrypto; requires JS/WASM implementation for every blob read/write. |
| **Android Speed** | Hardware AES-CE on almost all ARMv8 64-bit devices (API 26+). | Fast in software on rare legacy ARMv7 devices lacking AES instructions. |
| **Nonce Safety** | Requires strict 96-bit nonce uniqueness per `(key, nonce)` pair. | 192-bit nonce makes random-nonce collision negligible under a shared key. |
| **Mitigation of Nonce Risk** | Derive a **fresh 256-bit `K_blob` per blob/revision** via `HKDF(K_blob_root, blob_uuid || chunk_index)` + deterministic/counter nonce. | N/A |

**Recommendation:** Standardize on **`AES-256-GCM` with per-blob HKDF subkeys and deterministic chunk nonces**. This achieves native WebCrypto speed on browsers, hardware speed on Android, and eliminates nonce-reuse risk mathematically—while the cipher ID field in headers (`0x01 = AES-256-GCM`) leaves room for future cipher agility.

### 3.3 Argon2id Parameters & Benchmarking Strategy
- Hardcoding high memory (e.g., 64–128 MiB) risks crashing WebAssembly tabs on 4 GB mobile browsers (especially iOS Safari).
- **Design:** Store `(algorithm, version, m_kib, t_iters, p_lanes, salt)` explicitly in the vault header and `.lvault` manifest.
- **Candidate Starting Parameters (subject to Phase 1 benchmark gate):**
  - Target baseline: **`m = 32768` KiB (32 MiB), `t = 3`, `p = 1`** (above OWASP minimum 19 MiB).
  - Fallback floor if mobile browser WASM fails latency/OOM gate: **`m = 19456` KiB (19 MiB), `t = 4`, `p = 1`**.
  - Target unlock latency: **250–600 ms** on mid-range Android / desktop browsers.

### 3.4 Chunked Blob & `.lvault` Portable Archive Flow
To satisfy `NFR-08` (bounded memory for large PDFs/scans), blobs are **never encrypted/decrypted as monolithic buffers** above 1 MiB:

1. **Per-Blob Storage Format (`<blob_uuid>.enc`):**
   - Header (authenticated via AAD): `magic("LVBL") | version(1) | cipher_id(1) | blob_uuid(16) | chunk_size(4) | total_plaintext_size(8)`
   - Sequence of **1 MiB plaintext chunks**, each encrypted with `AES-256-GCM(key=K_blob, nonce=derive_nonce(chunk_idx), aad=header || chunk_idx || is_final_flag)`.
   - Binding `chunk_idx` and `is_final_flag` into AAD prevents chunk reordering, deletion, or truncation attacks.
2. **`.lvault` Portable Archive Format (`v1`):**
   - Header: `magic("LVLT") | version(1) | kdf_params | salt(16) | cipher_id(1) | wrapped_archive_key`
   - Encrypted Manifest JSON (schema version, categories, documents metadata, attachment list, SHA-256 integrity hashes of plaintext chunks/blobs)
   - Streamed encrypted attachment payloads (chunked 1 MiB blocks).
   - **Restore Flow:** Validate passphrase → decrypt & validate manifest JSON → verify vault schema compatibility → prompt user on conflicts (skip / overwrite / keep both) → stream-decrypt and re-encrypt into local vault atomically.
3. **Temp File & Memory Hygiene (`NFR-03`):**
   - Zero plaintext written to Android `MediaStore` or browser Cache API.
   - Images/PDFs render from decrypted memory buffers or ephemeral stream objects (`URL.createObjectURL` revoked immediately on document close / lock on Web; in-memory `Uint8List` / restricted `cacheDir` wiped on lock on Android).

---

## 4. Platform Storage & Database Architecture

### 4.1 Android Storage Architecture (Flutter/Dart)
- **Structured Store & Search Index:** **`Drift` (type-safe SQLite) over `SQLCipher 4`** (`vault.db` in app-private `getApplicationSupportDirectory()`).
  - *Why Drift + SQLCipher?* ACID transactions (`NFR-04`), schema migrations, relational queries for expiry/category/owner facets, and full-database AES-256 encryption at rest without storing plaintext titles/notes/tags on disk.
  - *Search:* SQLite `FTS5` virtual table populated with **Dart-normalized tokens** (never relying on SQLite's built-in Unicode61 tokenizer alone for Persian).
- **Attachment Store:** Separate encrypted chunked files under `filesDir/vaults/<vault_id>/blobs/<blob_id>.enc` + encrypted thumbnails (`thumbs/<doc_id>.enc`).
  - *Why separate files instead of SQLite BLOBs?* Avoids multi-hundred-MB SQLite WAL bloat, simplifies atomic write (`write .tmp` → `flush` → `rename`), and enables streaming 1 MiB decryption.

### 4.2 Web/PWA Storage Architecture (React/TypeScript): OPFS vs. IndexedDB
Evaluating both browser primitives against LifeVault's constraints:

| Criterion | OPFS (Origin Private File System) | IndexedDB |
|---|---|---|
| **Large Binary Streaming (20–100 MB PDFs)** | High throughput, true byte-offset/chunked reads in Worker (`FileSystemSyncAccessHandle`), low JS heap spikes. | Stores `Blob`/`ArrayBuffer` well, but less ideal for fine-grained streaming writes; high variation across browsers. |
| **Browser & Private Mode Compatibility** | Chrome/Edge 102+, Firefox 111+, Safari 15.2+ (some Private Browsing modes restrict OPFS or `SyncAccessHandle`). | Universal across virtually all browsers and modes. |
| **SQLite WASM (`wa-sqlite`) Support** | Ideal backing store for `wa-sqlite` VFS. | Slow/fragile for SQLite page VFS compared to OPFS. |
| **Multi-Tab Concurrency** | `SyncAccessHandle` enforces exclusive single-worker access per file (good for safety, requires `navigator.locks` tab coordination). | Native transactional locking across tabs, though vault key state still requires `navigator.locks`. |

**Recommended Web Storage Strategy:**
- **Blobs (Encrypted Document Payloads):** **OPFS Primary + IndexedDB Fallback** behind a unified `BlobChunkStore` interface. At startup, the Worker probes OPFS `createSyncAccessHandle()` availability; if supported, stores encrypted 1 MiB chunks as OPFS files (`vaults/<id>/blobs/<uuid>.enc`). If restricted (e.g., certain private browsing modes), transparently falls back to IndexedDB object store chunks (`blob_chunks`).
- **Metadata & Search Index (Phase 1 Benchmark Decision):** Evaluate **`wa-sqlite` (on OPFS)** vs. **Encrypted IndexedDB Store + In-Worker Normalized Inverted Index**. Because an average personal vault of 1,000–5,000 documents has only ~1–5 MB of metadata/text, an encrypted IndexedDB metadata store paired with an in-worker inverted index (loaded on unlock) may deliver faster search (< 20 ms), smaller WASM bundle size, and 100% private-mode compatibility without `wa-sqlite` OPFS lock complexity. **Phase 1 Benchmark Gate 4 will select the winner empirically.**
- **Persistence & Eviction Defense (`NFR-05`):** Request `navigator.storage.persist()` on vault creation, inspect `navigator.storage.estimate()`, display persistence status in Settings/Header, and prompt `.lvault` backup downloads when persistence is denied.

---

## 5. Bilingual Engine: Persian Normalization, Search & Dual Calendar

### 5.1 Persian & Bilingual Search Normalization Spec
All indexed fields (`title`, `tags`, `category`, `owner_label`, `reference_number`, `notes`, `extracted_text`) and every search query pass through the **exact same deterministic pipeline** in both Dart and TypeScript:

1. **Unicode Normalization:** NFC.
2. **Persian/Arabic Script Canonicalization (Search Index Only — Display Text Unchanged):**
   - `ي` (`U+064A`), `ى` (`U+0649`), `ئ` (`U+0626` -> optional or preserved; recommend normalizing `ي`/`ى` → `ی` `U+06CC` and keeping `ئ` distinct or folding `ئ` → `ی`—tested via vectors; folding `ي`/`ى` → `ی` and `ك` (`U+0643`) → `ک` (`U+06A9`) is mandatory; `ة`/`ۀ` → `ه`; `أ`/`إ`/`آ` → `ا`).
3. **Diacritics & Kashida Removal:** Strip `U+064B–U+065F`, `U+0670`, and Tatweel `U+0640`.
4. **Numeral Folding:** Map Persian `۰–۹` (`U+06F0–U+06F9`) and Arabic-Indic `٠–٩` (`U+0660–U+0669`) → ASCII `0–9`.
5. **Latin Case Folding:** Lowercase ASCII/Latin tokens.
6. **ZWNJ (`U+200C`, Half-Space) Dual-Token Expansion:**
   - Split on whitespace/punctuation AND emit both split and ZWNJ-joined forms for tokens containing `U+200C` (e.g., `کارت‌ملی` indexes `کارت`, `ملی`, and `کارتملی`), while stripping ZWNJ from query tokens or expanding similarly—so `کارت ملی`, `کارت‌ملی`, and `کارتملی` all match regardless of keyboard input.

### 5.2 Dual-Calendar Engine (Jalali & Gregorian)
- **Canonical Storage Rule:** Dates are stored as ISO-8601 Gregorian calendar dates (`YYYY-MM-DD`, no timezone shift) plus an explicit `calendar_origin` field (`"jalali" | "gregorian"`) indicating how the user originally entered and expects to see that document's date.
- **Why Not Rely on `Intl` / OS Locale APIs:** Browser `Intl.DateTimeFormat` varies across ICU builds and lacks bidirectional Jalali → Gregorian parsing.
- **Exact Iranian Calendar Accuracy:** Pure Birashk 2820-year arithmetic diverges by 1 day from the official astronomical Iranian calendar in certain leap years (notably **1403 SH**, where Esfand had 30 days officially on 2025-03-20). LifeVault will implement a **table-assisted Borkowski/astronomical Jalali converter** verified across **1250–1550 SH** (explicitly asserting 1399, 1403, 1404, 1407, 1408 leap boundaries) in `test-vectors/jalali-dates.json` across both Dart and TypeScript.

### 5.3 Typography & BiDi Guarantees
- Bundle open-source **Vazirmatn** (Persian + compatible Latin metrics) and **Inter** (or Vazirmatn + Inter pair) directly inside Android assets and PWA static assets so rendering never degrades across OEM Android ROMs or Linux/Windows browsers.
- Enforce `unicode-bidi: plaintext` for freeform notes/titles and explicit `dir="ltr"` + `unicode-bidi: isolate` on structured reference codes (passport numbers, National IDs, IBAN/Sheba, ISO dates, filenames).

---

## 6. Recommended Technology Stack (F-Droid & Privacy-Clean)

### 6.1 Android Client (Flutter + Dart)
*All selected dependencies must be 100% FOSS and F-Droid-buildable (no Google Play Services, no ML Kit, no Firebase, no Syncfusion).*

| Concern | Recommended Choice | Alternatives & Justification |
|---|---|---|
| **Framework & State** | Flutter (Stable) + Riverpod (or BLoC) | Standard testable reactive state; clean separation of domain from widgets. |
| **Database & Encryption** | `drift` + `sqlcipher_flutter_libs` | Type-safe SQLite with full-DB AES-256 encryption + FTS5 support. |
| **Argon2id & AEAD** | `cryptography` / vetted native FFI (`libsodium` or `libargon2` + BoringSSL/OpenSSL AES-GCM via FFI) | Pure-Dart Argon2id is too slow (~5–10x slower than native C); native C via FFI gives ~300ms unlock without Play Services. *Verify F-Droid CMake build in Phase 1.* |
| **Biometrics & Keystore** | `local_auth` + AndroidX `BiometricPrompt` / Keystore platform channel | Direct AndroidX Jetpack API; zero Google Play dependency; supports `CryptoObject` AES key wrapping. |
| **Camera Capture** | `camera` (CameraX-backed) + FOSS Flutter cropper/rotator (`image` / custom UI) | Avoids proprietary ML Kit Document Scanner; keeps APK lean and F-Droid compliant. |
| **PDF View & Text Extract** | `pdfrx` (Apache-2.0 PDFium) or `pdfx` *(verify F-Droid source build in Phase 1)* | Needs Phase 1 verification for F-Droid reproducible native build + RTL PDF text extraction order. |
| **PDF Generation (Export)** | `pdf` (pure Dart, Apache-2.0) | Generates standard PDFs from encrypted `image_set` pages on demand. |
| **Local Notifications** | `flutter_local_notifications` + `timezone` | Offline `AlarmManager`/`WorkManager` scheduling without FCM push. |
| **Localization** | Flutter `intl` + `ARB` files | Compile-time safe keys, pluralization, ICU support. |

### 6.2 Web / PWA Client (React + TypeScript)

| Concern | Recommended Choice | Alternatives & Justification |
|---|---|---|
| **Framework & Build** | React 18/19 + TypeScript + Vite + `vite-plugin-pwa` (Workbox) | Fast static bundle, deterministic offline precaching, strong TS typing. |
| **Crypto** | Native `SubtleCrypto` (`AES-256-GCM`, `HKDF`, `SHA-256`) + Argon2id WASM (`hash-wasm` or `@noble` / vetted C-WASM) | WebCrypto gives hardware-speed AES-GCM; Argon2id WASM provides strong KDF in Dedicated Worker. |
| **Storage** | Worker-managed `OPFS` (blobs) + IndexedDB fallback & metadata/index *(vs `wa-sqlite` pending Phase 1 spike)* | Resilient across browsers; prevents main-thread jank. |
| **PDF View & Text Extract** | `pdfjs-dist` (`pdf.js`, Apache-2.0) running in Worker | Industry-standard, completely offline-bundlable, extracts embedded PDF text layers. |
| **PDF Generation (Export)** | `pdf-lib` (MIT) | Lightweight client-side assembly of multi-page images into PDF on export. |
| **Localization & Styling** | `i18next` + `react-i18next` + CSS Logical Properties (`Tailwind` logical utilities or CSS Modules) | Enforces RTL/LTR correctness (`ms-`, `me-`, `ps-`, `pe-`) via lint rules. |

---

## 7. Decision Matrix for Unresolved Phase 0 Questions

| # | Question | Options Evaluated | Recommended Choice | Why It Fits LifeVault | Reversibility |
|---|---|---|---|---|---|
| **1** | **Open-Source License** | `Apache-2.0` vs. `GPL-3.0` vs. `AGPL-3.0` | **Hybrid: `GPL-3.0-or-later` (Apps) + `Apache-2.0` (`specs/` & `test-vectors/`)** *(Runner-up: `Apache-2.0` everywhere)* | Copyleft protects user trust against closed-source Android clones while Apache-2.0 specs keep `.lvault` openly adoptable by third-party recovery tools. | **Irreversible** once external contributions arrive — requires approval before Phase 1 code. |
| **2** | **F-Droid Compatibility** | Mandatory FOSS-only vs. Play-first (ML Kit/etc.) | **Mandatory F-Droid FOSS Compliance** | Privacy-conscious and Iranian users heavily rely on F-Droid and verifiable GitHub APKs; avoids proprietary Google SDKs. | High cost to reverse later (requires replacing camera/PDF libs). |
| **3** | **Min Android API & Browsers** | API 23 vs. **API 26** vs. API 29; Browser baselines | **Android API 26 (8.0)+**; **Chrome/Edge ≥110, Firefox ≥115, Safari ≥16.4** | Balances 95%+ device reach (including older family phones) with `NotificationChannel`, AndroidX `BiometricPrompt`, OPFS Worker, and modern CSS logical properties. | Moderate (easy to raise later, hard to lower). |
| **4** | **Single vs. Multiple Vaults** | Single Vault only vs. Multi-Vault UI vs. **Namespaced Single Vault** | **Single Vault UX in MVP with `vaults/<id>/` Storage Namespace** | Zero onboarding confusion in MVP while avoiding future storage migrations if multi-vault switching is added in Phase 3+/4. | Easy to extend cleanly. |
| **5** | **Multi-Page Scan Storage** | Compile to PDF on save vs. **Encrypted Image Set + On-Demand PDF** | **Hybrid: Native encrypted PDF for PDFs; encrypted WebP/JPEG `image_set` for camera/image scans** | Smaller size, lossless/non-destructive page reorder/rotation/delete, lazy page decryption, and OCR-ready for Phase 4. | Moderate (migration script possible, better chosen now). |
| **6** | **AEAD Cipher** | **AES-256-GCM (+ per-blob HKDF)** vs. XChaCha20-Poly1305 | **`AES-256-GCM` with per-blob HKDF subkeys** | Native WebCrypto speed in browsers + ARMv8 AES hardware speed on Android; HKDF subkeys neutralize nonce-collision risk. | **Format-level decision** (hard once `.lvault` v1 freezes). |
| **7** | **Android DB Architecture** | Encrypted JSON vs. **Drift + SQLCipher + FTS5 + Blob Files** | **Drift + SQLCipher + FTS5 (metadata/search) + chunked `.enc` files (blobs)** | Transactional crash safety, encrypted metadata at rest, fast FTS5 search, and streamable blob files outside SQLite. | Moderate before beta; hard post-v1.0. |
| **8** | **Web Storage Engine** | OPFS-only (`wa-sqlite`) vs. IndexedDB-only vs. **OPFS Blobs (IDB fallback) + Benchmarked Index** | **OPFS chunked blobs (IDB fallback) + Phase 1 spike: `wa-sqlite` vs. Encrypted IDB + Worker Index** | Protects against Safari/Incognito OPFS quirks while preserving streaming I/O for large PDFs. | Moderate within Web worker abstraction. |
| **9** | **Persian Search & Jalali** | SQLite/Intl built-ins vs. **Deterministic App Normalizer + Verified Jalali Table/Algorithm** | **Shared Pure-Code Normalizer (ZWNJ expansion) + Astronomical-Verified Jalali Engine** | Guarantees 100% identical search & 1403/1404 leap-year accuracy across Dart and TypeScript. | Easy to maintain if locked by test vectors. |

---

## 8. Performance Benchmark Plan (Phase 1 Spikes)

Before committing final Phase 1 storage/crypto parameters, small isolated benchmark harnesses (disposable spike tests, not production UI) must measure and pass the following gates:

| Benchmark | Target Hardware / Environment | Test Workload | Pass / Fail Gate |
|---|---|---|---|
| **B1: Argon2id KDF Latency & Memory** | Mid-range Android (4 GB RAM, e.g., Snapdragon 6xx/Helio G8x) & Mobile Safari / Chrome WASM | Run Argon2id `(32 MiB, t=3, p=1)` and `(19 MiB, t=4, p=1)` 10 times consecutively | **Pass:** 250–600 ms latency, **0** WASM OOM/tab reloads. |
| **B2: Chunked Encryption Throughput** | Mid-range Android + Desktop & Mobile Browser | Stream-encrypt & decrypt a 50 MB PDF in 1 MiB AES-256-GCM chunks | **Pass:** < 1.5 s total, peak heap delta < 25 MB. |
| **B3: `.lvault` Archive Round-Trip** | Android ↔ Web/PWA | Export 200-doc / 150 MB synthetic vault on Android → import on Web/PWA and reverse | **Pass:** < 10 s export/import, 100% SHA-256 parity. |
| **B4: Metadata & Search Latency** | Android (Drift+SQLCipher+FTS5) & Web (`wa-sqlite` OPFS vs. Encrypted IDB + Worker Index) | 1,000 synthetic bilingual docs (mixed Persian/English/ZWNJ/PDF text) | **Pass:** Cold unlock + list load < 1.5 s (excl. KDF); search query **< 100 ms** (`NFR-07`). |
| **B5: F-Droid Native Build Check** | Clean Linux Docker/NDK environment (no Play Services) | Build minimal `sqlcipher` + `libargon2` + `pdfrx` APK from source | **Pass:** Clean reproducible FOSS build, base APK < 35 MB. |

---

## 9. Security Threat Considerations

| Threat Vector | Concrete Risk | Architectural Mitigation |
|---|---|---|
| **Device Theft / Physical Access (Android)** | Attacker extracts unencrypted files or reads unlocked app/recents preview. | Full-DB SQLCipher + per-blob AES-256-GCM; Android Keystore `BiometricPrompt` crypto binding; `FLAG_SECURE` blocking screenshots/recents; configurable idle/background auto-lock. |
| **Gallery / Other App Leakage (Android)** | Decrypted scans or thumbnails appear in `MediaStore` / shared storage. | Store everything exclusively inside app-private `filesDir`; render PDFs/images in memory or restricted ephemeral cache wiped on close/lock. |
| **XSS / Browser Extension / Memory Inspection (Web/PWA)** | Malicious script or browser tab snooping reads `VMK` or plaintext docs. | Strict Content Security Policy (CSP), zero third-party runtime CDN scripts (fully self-hosted fonts/WASM), crypto & `VMK` isolated inside Dedicated Web Worker, auto-lock clears `Uint8Array` key buffers (`fill(0)`), clear warning against using untrusted public/shared computers. |
| **Browser Storage Eviction (Web/PWA)** | OS clears browser cache/IDB/OPFS under low disk space, destroying unbacked-up vault. | Request `navigator.storage.persist()` upfront, surface storage health banner, and nudge periodic `.lvault` exports. |
| **Multi-Tab Race Corruption (Web/PWA)** | Two open browser tabs write simultaneously to OPFS/IDB index. | Acquire `navigator.locks.request("lifevault-lock")` in the Worker; run Web client in read-locked or single-active-tab mode with clear secondary-tab notice. |
| **Offline Brute-Force on Stolen `.lvault` or Device DB** | Attacker cracks weak user passphrase via GPU farm. | Argon2id memory-hard KDF (19–32 MiB) + strong passphrase strength meter rejecting common/trivial PINs during setup. |
| **`.lvault` Tampering / Chunk Reordering** | Attacker truncates, swaps, or modifies encrypted chunks inside backup file. | AEAD authentication tags on every chunk with `blob_uuid + chunk_idx + is_final` in AAD + manifest SHA-256 verification before committing restore. |

---

## 10. Phase 1 Implementation Sequence

Once open decisions are approved, Phase 1 executes in five strict, gated steps:

1. **Step 1 — Governance & Repository Initialization:**
   - Apply approved license (`LICENSE` files) and initialize Git repository with CI workflow templates.
2. **Step 2 — Canonical Specs & Conformance Vectors (`specs/` & `test-vectors/`):**
   - Publish `vault-schema.v1.json`, `crypto-lvault.v1.md`, `search-normalization.v1.md`, and generate deterministic JSON vectors (`crypto.json`, `jalali-dates.json`, `persian-search.json`).
3. **Step 3 — Disposable Phase 1 Benchmark Spikes (`B1`–`B5`):**
   - Run isolated benchmarks for Argon2id WASM/FFI, `wa-sqlite` vs. Encrypted IDB+Worker Index, and F-Droid C/NDK compilation of SQLCipher/PDFium. Record winning parameters in architecture addendum.
4. **Step 4 — Pure Core Modules & Cross-Platform Vector Tests:**
   - Implement Dart and TypeScript packages for Crypto/AEAD/Argon2id, Jalali Calendar, and Persian Text Normalizer; enforce 100% vector pass rate in CI.
5. **Step 5 — Bilingual Foundations & Runnable App Skeletons:**
   - Wire up `ARB`/ICU (Flutter) and `i18next`/CSS-logical (React) with bundled Vazirmatn/Inter fonts, BiDi primitives, encrypted storage engines, and minimal smoke-test unlock screen (readying Phase 2 feature work).

---

## 11. Risks & Validation Criteria

### Key Phase 1 Risks
- **F-Droid Native C/C++ Build Friction:** `pdfrx` (PDFium) or custom `libargon2` CMake builds can complicate F-Droid's reproducible build server. *Validation:* Pass Benchmark `B5` in Phase 1 before selecting final PDF/crypto bindings.
- **Mobile Safari WASM / OPFS Quirks:** iOS Safari enforces stricter WASM memory ceilings and Private Browsing OPFS restrictions than desktop Chrome. *Validation:* Test Benchmarks `B1`, `B2`, and storage fallback on real iOS Safari / WebKit early.
- **SQLCipher + FTS5 Bundling Size & Variance:** Ensuring `FTS5` is enabled in the chosen Android SQLCipher binary. *Validation:* Verify `PRAGMA compile_options` in the Phase 1 Android spike.
- **Dart ↔ TS Subtle Serialization Mismatches:** Canonical JSON key ordering or UTF-8 normalization differences causing `.lvault` tag verification failures. *Validation:* Round-trip cross-platform tests (`Dart -> TS` and `TS -> Dart`) in Benchmark `B3`.

### Phase 1 Exit Criteria
Phase 1 is complete only when:
1. All `specs/` and `test-vectors/` are frozen and documented.
2. Benchmarks `B1`–`B5` pass all numeric gates on target hardware/browsers.
3. Both Flutter Android and React/TS PWA skeletons pass 100% of shared crypto, calendar, and Persian normalization test vectors in CI.
4. Both skeletons load bundled Persian/English fonts, switch `fa-IR` ↔ `en-US` cleanly with RTL/LTR mirroring, and create/unlock/lock an empty encrypted local vault offline.

---

## 12. Decisions Requiring Maintainer Approval

Please review and confirm (or adjust) the following **6 decisions** before Phase 1 execution begins:

1. **License Choice:** Approve **`GPL-3.0-or-later` for Android & Web clients + `Apache-2.0` for `specs/` & `test-vectors/`** (or opt for **`Apache-2.0` everywhere**).
2. **F-Droid Mandate:** Confirm **mandatory F-Droid FOSS compliance** (forbids Google Play Services, ML Kit, and proprietary SDKs).
3. **Platform Baselines:** Approve **Android 8.0 (API 26)+** and **Chrome/Edge ≥110, Firefox ≥115, Safari ≥16.4**.
4. **Vault Cardinality in MVP:** Approve **Single Vault UX in MVP** backed by a multi-vault-ready `vaults/<id>/` storage namespace.
5. **Multi-Page Scan Format:** Approve **Hybrid Storage** (imported PDFs stay encrypted PDFs; camera/image scans stored as encrypted `image_set` pages with on-demand PDF export).
6. **Cryptographic Baseline:** Approve **`AES-256-GCM` (with per-blob HKDF subkeys) + Argon2id (`32 MiB, t=3, p=1` candidate, pending Benchmark B1)** and the chunked `.lvault` v1 container design.
