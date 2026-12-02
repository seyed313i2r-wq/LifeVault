# LifeVault — Product & Architectural Decisions

**Language / زبان:** English | [فارسی](../fa/PRODUCT_DECISIONS.md)  
**Document Status:** Phase 0 — Initial Decision Log  
**Last Updated:** 2026-12-02

This document records major product decisions made in Phase 0, alternatives evaluated, explicit trade-offs, open questions, assumptions needing user validation, and technical decisions intentionally deferred until Phase 1 prototyping.

---

## 1. Major Product Decisions

### PD-01: Local-First, Zero-Mandatory-Backend Architecture
- **Decision:** LifeVault v1.0 operates completely locally and offline on each device, with no mandatory cloud server, user account, or hosted sync service.
- **Alternatives Considered:**
  1. *Cloud-first backend with E2EE:* Faster cross-device sync, but requires hosting infrastructure, authentication, abuse prevention, ongoing server costs, and increases user trust burden.
  2. *Self-hosted Docker server required for sync:* Too high a technical barrier for everyday Android/family users.
- **Reasoning & Trade-Offs:**
  - *Pros:* Maximum privacy, zero operational cost for an open-source project, instant offline reliability, and zero risk of server breaches or shutdowns.
  - *Cons:* Users must manage backups and transfer `.lvault` files manually between Android and Desktop Web/PWA during MVP. We mitigate this via first-class encrypted `.lvault` export/import and planned Phase 5 LAN/BYO-cloud sync.

### PD-02: Separate Native-Stack Clients (Flutter Android + React/TS Web/PWA) Sharing Canonical Specs
- **Decision:** Build Android with **Flutter + Dart** and Web/PWA with **React + TypeScript**, connected by a shared language-agnostic specification (`specs/` + `test-vectors/`) rather than compiling one codebase for both platforms.
- **Alternatives Considered:**
  1. *Flutter Web for the Web/PWA client:* Single codebase, but produces heavy CanvasKit/WASM bundles, poor desktop text-selection/accessibility ergonomics, weaker SEO/browser integration, and non-native Web keyboard UX.
  2. *React Native / Capacitor for Android:* Weakens native Android security integrations (Keystore, BiometricPrompt, camera document scanning, Share Sheet, local exact alarms) and degrades performance on budget Android devices.
- **Reasoning & Trade-Offs:**
  - *Pros:* Best-in-class UX and platform security on both mobile (Flutter) and desktop browsers (React + TS).
  - *Cons:* Requires maintaining two UI/client implementations and strictly enforcing parity at the crypto, schema, and behavioral levels. Shared JSON conformance test vectors are mandatory to prevent subtle divergence.

### PD-03: Bilingual (`fa-IR` / `en-US`), RTL/LTR & Dual-Calendar Support as Day-One Foundation
- **Decision:** Treat Persian (`fa-IR`), English (`en-US`), full RTL/LTR BiDi handling, Persian search normalization, and Jalali/Gregorian dual calendars as Phase 1 foundational requirements—never post-MVP retrofits.
- **Alternatives Considered:**
  1. *Launch English-only MVP and localize later:* Faster initial UI mockups, but inevitably bakes LTR assumptions, Gregorian-only date logic, and ASCII-only search tokenization into schemas and components, causing expensive rewrites.
- **Reasoning & Trade-Offs:**
  - A core user base deals daily with mixed Persian/English records and both calendars. Designing canonical UTC/ISO date storage + calendar origin metadata + string-externalized i18n from day one enables easy expansion to Arabic, Turkish, or European languages later.

### PD-04: Cross-Platform Cryptographic Envelope Compatibility Over Platform-Specific Silos
- **Decision:** Both Android and Web/PWA must implement an identical cryptographic specification for `.lvault` portable archives (and compatible blob encryption primitives) using Argon2id + standard AEAD (`AES-256-GCM` or `XChaCha20-Poly1305`), while allowing platform-appropriate local storage engines underneath.
- **Alternatives Considered:**
  1. *Platform-native encrypted backups only (e.g., Android SQLCipher raw file export):* Blocks Android ↔ Web/PWA portability.
  2. *PBKDF2 everywhere because WebCrypto supports it natively:* Weaker against GPU/ASIC cracking than Argon2id for user-chosen passphrases.
- **Reasoning & Trade-Offs:**
  - Using Argon2id (native/FFI on Android, WASM on Web) + standard AEAD guarantees strong passphrase resistance and seamless cross-platform restore. The trade-off is bundling a small WASM module on Web/PWA and calibrating Argon2id memory parameters so low-RAM mobile browsers do not crash.

### PD-05: Structured Metadata + Embedded PDF Text in MVP; Defer Offline OCR to Phase 2/4
- **Decision:** MVP includes fast document capture/import, structured metadata, normalized search across metadata/notes, and pure-code embedded PDF text extraction; **offline bilingual OCR (`fas` + `eng`) is excluded from MVP** and scheduled post-MVP.
- **Alternatives Considered:**
  1. *Ship Tesseract `fas+eng` in MVP on both Android and Web WASM:* Would add 20–40+ MB of language models, require image deskewing/preprocessing pipelines, and create high accuracy/UX frustration on noisy Persian ID cards.
  2. *Use Google ML Kit Text Recognition:* Does not support Persian (`fas`) script in its standard offline Latin/CJK/Devanagari models.
  3. *Use cloud OCR APIs:* Violates privacy-first, offline-capable vision.
- **Reasoning & Trade-Offs:**
  - Keeping OCR out of MVP lets us ship a fast, rock-solid encrypted vault sooner while reserving an `extracted_text` field in the Phase 1 database schema so OCR drops in cleanly later without schema breakage.

### PD-06: Defer AI / LLM Features Until Concrete User Value Is Proven
- **Decision:** Exclude local or cloud LLMs from MVP and near-term roadmap until deterministic search, templates, and offline OCR prove insufficient for specific user tasks.
- **Reasoning & Trade-Offs:**
  - Prevents multi-hundred-MB model downloads, battery drain, hallucinated legal/medical dates, and privacy compromises. If explored later (Phase 4+), it must be strictly opt-in, local-only, and backed by measurable accuracy gains over deterministic extraction.

### PD-07: Household Organization via "Owner / Person" Labels Rather Than Multi-User Accounts
- **Decision:** Support organizing family documents in MVP using lightweight `Owner / Person` labels (e.g., Self, Spouse, Parent, Child) inside a single vault, rather than multi-user accounts or per-person encryption keys.
- **Reasoning & Trade-Offs:**
  - Solves Reza's family caregiver workflow immediately with near-zero UX and cryptographic complexity. Note: this assumes one vault holder manages the shared household archive; separate isolated vaults remain possible by exporting/importing distinct `.lvault` files (or optional multiple local vaults later).

### PD-08: Explicit Zero-Recovery Passphrase Model Backed by Guided Backup Export
- **Decision:** LifeVault does not store recovery keys on any server and cannot reset a forgotten vault passphrase. Onboarding must make this unmistakable and encourage creating an offline emergency backup / printable recovery sheet.
- **Reasoning & Trade-Offs:**
  - Essential for honest zero-knowledge security. The main risk is user data loss if someone forgets their passphrase; mitigated via clear UX warnings, optional Android biometric convenience (which still relies on remembering the passphrase on device transfer), and export reminders.

---

## 2. Open Questions (Requiring Resolution Before/During Phase 1)

1. **Open-Source License Selection:** Should LifeVault use **Apache-2.0** (permissive, patent grant, widely adopted in Flutter/TS ecosystems), **GPL-3.0**, or **AGPL-3.0** (strong copyleft preventing closed commercial forks)? *Must be decided by project maintainers before publishing initial code.*
2. **Minimum Supported Platforms:**
   - What minimum Android API level should Flutter target (e.g., Android 8.0 / API 26 vs. Android 10 / API 29 for Scoped Storage & BiometricPrompt consistency)?
   - Which minimum desktop/mobile browsers must the Web/PWA support (specifically regarding **OPFS** availability in Safari/iOS/Firefox vs. IndexedDB fallback)?
3. **Distribution Channels for Android:** Target **GitHub Releases + F-Droid** (strictly open-source dependencies, reproducible builds, no proprietary Google Play Services) in addition to Google Play? Choosing F-Droid compatibility constrains camera/PDF/biometric dependencies early.
4. **Multiple Local Vaults vs. Single Vault in MVP:** Should a single app installation allow switching between multiple independent local vaults (e.g., "Personal" vs. "Work"), or keep one primary vault in MVP to simplify unlock/UX?
5. **Document Storage Format for Multi-Page Camera Scans:** Store multi-page camera captures internally as encrypted ordered JPEG/WebP images (smaller, re-editable, easy page reorder/delete) with on-demand PDF export, OR immediately compile them into a PDF on save?

---

## 3. Assumptions Requiring User Validation

1. **Manual Metadata Willingness Without OCR:** We assume users are willing to type a short title, category, and optional expiry date when saving important documents if the form is fast (< 15 seconds) and uncluttered. *Needs validation via Phase 2 clickable prototype / beta testing with 10–15 bilingual users.*
2. **Cross-Device Frequency:** We assume most users primarily use Android as their daily vault and only occasionally transfer `.lvault` backups to/from Desktop Web/PWA (e.g., monthly or during visa/tax season), making manual encrypted file transfer acceptable for MVP. *If users demand daily seamless sync immediately, Phase 5 LAN sync priority may need to move up.*
3. **Passphrase vs. PIN Ergonomics:** We assume users accept creating a strong passphrase once if Android Biometric Unlock handles daily unlocks—and on Web/PWA, users accept typing a passphrase per browser session. *Needs usability testing to ensure passphrase friction does not push users toward trivial weak passwords like `123456`.*
4. **Web/PWA Eviction Risk Comprehension:** We assume clear UI warnings and backup prompts are sufficient to prevent users from treating an unbacked-up browser PWA as their sole permanent copy of critical IDs.

---

## 4. Technical Decisions Intentionally Left Undecided (Pending Phase 1 Investigation)

Per engineering discipline, the following implementation choices must **not** be locked in prematurely and require small Phase 1 benchmarks/spikes before committing:

| Topic | Candidate Options | What Must Be Investigated in Phase 1 |
|---|---|---|
| **AEAD Cipher Choice** | `AES-256-GCM` vs. `XChaCha20-Poly1305` | Hardware AES acceleration on target Android devices + native `SubtleCrypto` support for `AES-GCM` in browsers (note: WebCrypto does not natively expose ChaCha20-Poly1305, requiring WASM/JS, whereas AES-GCM is native in WebCrypto—must benchmark nonce-management safety and speed). |
| **Android Local Encrypted Database** | `Drift (SQLite) + SQLCipher` vs. encrypted JSON/SQLite + FTS5 | FTS5 custom tokenizer behavior for Persian/Arabic normalization and ZWNJ handling on Android SQLite/SQLCipher builds. |
| **Web/PWA Local Storage Engine** | `OPFS` + `wa-sqlite` vs. `IndexedDB` encrypted blobs + in-memory/indexed search | Browser compatibility (Firefox/Safari/Chrome private mode), multi-tab locking behavior, and performance on 1,000+ documents / 500 MB vaults. |
| **Argon2id Tuning Across Platforms** | Memory (`m`), iterations (`t`), parallelism (`p`) | Must find parameters strong enough for security yet executable in < 600ms without OOM crashes inside Safari/Chrome WASM on 4 GB RAM phones. |
| **PDF Rendering & Text Extraction** | Flutter: `pdfx` / `pdfrx` / `syncfusion` (license check!); Web: `pdf.js` | Bundle size, permissive open-source licensing (F-Droid compatibility), and Persian RTL PDF text-layer extraction accuracy (visual vs. logical order in PDFs). |
| **Android Camera Document Scanner** | Custom CameraX + OpenCV edge detection vs. lightweight cropper | APK size impact, open-source license compatibility (avoiding proprietary ML Kit dependencies if targeting F-Droid). |
| **Phase 4 Offline Persian OCR** | `Tesseract 5 (fas+eng)` vs. `PaddleOCR` / `ONNX` models | Real-world accuracy benchmark on Iranian National Cards, Shenasnameh pages, utility bills, and English passports. |
