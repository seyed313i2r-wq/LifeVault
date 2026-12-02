# LifeVault — Development Roadmap

**Language / زبان:** English | [فارسی](../fa/ROADMAP.md)  
**Document Status:** Phase 0 — Baseline Plan  
**Last Updated:** 2026-12-02

---

## 1. Roadmap Overview

LifeVault follows a disciplined, spec-first development path. Because the platform targets two distinct client stacks—**Android (Flutter + Dart)** and **Web/PWA (React + TypeScript)**—with **no mandatory backend**, cross-platform data compatibility, cryptography, bilingual normalization, and calendar logic must be specified and tested via shared test vectors *before* UI feature development scales.

### Phase Summary
- **Phase 0:** Product Definition & Planning *(Current Phase)*
- **Phase 1:** Shared Specifications, Core Architecture & Platform Foundations
- **Phase 2:** MVP Core Vault, Bilingual UX, Dual-Calendar & Search (Alpha → Beta)
- **Phase 3:** Capture Polish, Backup Interoperability, Hardening & MVP Release (`v1.0.0`)
- **Phase 4:** Post-MVP Intelligence & Convenience (Offline Bilingual OCR, Smart Templates)
- **Phase 5:** Optional User-Owned Sync & Ecosystem Expansion (LAN / WebDAV / S3 / Desktop)

---

## 2. Detailed Phases, Milestones & Deliverables

### Phase 0: Product Definition & Planning *(Current)*
**Goal:** Align product scope, bilingual requirements, key trade-offs, and open questions before writing application code.

- **Deliverables:**
  - `docs/en/PRD.md` & `docs/fa/PRD.md`
  - `docs/en/ROADMAP.md` & `docs/fa/ROADMAP.md`
  - `docs/en/PRODUCT_DECISIONS.md` & `docs/fa/PRODUCT_DECISIONS.md`
  - Bilingual repository entry points (`README.md`, `README.fa.md`) and clean `.gitignore`
- **Exit Gate:** All product boundaries, MVP vs. post-MVP exclusions, and undecided technical questions documented and reviewed.

---

### Phase 1: Architecture, Shared Specs & Platform Foundations
**Goal:** Lock down the cross-platform data model, cryptographic envelope, bilingual localization architecture, and runnable skeleton apps on both platforms.

- **Milestone 1.1 — Cross-Platform Specifications & Test Vectors (`specs/`)**
  - Vault metadata schema (versioned JSON/relational schema including reserved `extracted_text` field).
  - Cryptographic & `.lvault` archive format specification (Argon2id parameters, AEAD cipher, key hierarchy, manifest format).
  - Shared **Conformance Test Vectors** (`test-vectors/`):
    - Known plaintext/passphrase → exact expected ciphertext/manifest tests for Dart & TypeScript parity.
    - Jalali ↔ Gregorian conversion & leap-year edge-case vectors.
    - Persian/English text normalization & numeral folding vectors.
- **Milestone 1.2 — Bilingual & Typography Foundation**
  - Localization pipeline (`ARB` / ICU MessageFormat for Flutter; `i18next` / ICU JSON for React) with CI check forbidding hardcoded UI strings.
  - Bundled Persian + Latin font setup (e.g., Vazirmatn + Inter) and RTL/LTR + BiDi isolation UI primitives.
  - Dual-calendar date module (Jalali + Gregorian) verified against shared test vectors.
- **Milestone 1.3 — Platform App Skeletons & Encrypted Storage Engines**
  - Flutter Android project scaffold + selected local encrypted storage engine + Android Keystore biometric wrapper.
  - React + TypeScript + Vite PWA scaffold + service worker offline caching + OPFS/IndexedDB encrypted store + WebCrypto/WASM crypto module.
  - Both clients pass 100% of Phase 1 shared conformance test vectors.

---

### Phase 2: MVP Core Vault, Bilingual UX & Search (`v0.1.0-alpha` → `v0.2.0-beta`)
**Goal:** Deliver end-to-end encrypted document storage, organization, viewing, and bilingual search on both Android and Web/PWA.

- **Milestone 2.1 — Vault Lifecycle & Security UX (`v0.1.0-alpha`)**
  - First-run onboarding: language (`fa-IR`/`en-US`), default calendar, passphrase creation, zero-recovery warning.
  - Lock/unlock flows, passphrase change, idle/background auto-lock, Android `FLAG_SECURE` & biometric toggle, Web/PWA `navigator.storage.persist()` check & quota indicator.
- **Milestone 2.2 — Ingestion, Multi-Page Management & Viewer**
  - Import PDF, JPEG, PNG, WebP on both platforms; Android Share Sheet target.
  - Android camera document capture with basic crop, rotate, and multi-page ordering/PDF bundling.
  - Web/PWA drag-and-drop batch import + image rotation/reordering.
  - Metadata editor (categories, tags, owner/person label, LTR-enforced reference number, Jalali/Gregorian issue & expiry dates, notes, pin/archive).
  - Offline encrypted viewer (multi-page PDF + zoomable images), one-tap copy for reference numbers, safe individual file export.
- **Milestone 2.3 — Bilingual Search & Expiry Tracking (`v0.2.0-beta`)**
  - Normalized bilingual full-text search index (Persian/Arabic glyph folding, ZWNJ tolerance, numeral folding) + embedded PDF text extraction.
  - Faceted filtering (category, tag, owner, expiry status, pinned/archived).
  - Expiration dashboard + Android local scheduled offline notifications (30/14/7 days configurable).

---

### Phase 3: Portability, Hardening & Public MVP Release (`v1.0.0`)
**Goal:** Ensure zero-lock-in backups, cross-platform migration reliability, accessibility, and security verification.

- **Milestone 3.1 — `.lvault` Backup & Standard Export**
  - Export/import full or filtered `.lvault` encrypted archives identically on Android and Web/PWA.
  - Conflict resolution UI (skip, overwrite, keep both) + archive integrity verification before mutating existing vault.
  - Plaintext standard export (PDF/images + readable JSON metadata) for zero lock-in.
- **Milestone 3.2 — Bilingual QA, Accessibility & Security Audit**
  - Comprehensive RTL/LTR visual audit across phone screens and desktop viewports.
  - Screen-reader, keyboard navigation (`Web/PWA`), and dynamic font-scaling fixes.
  - Independent/community cryptographic & storage-leakage review (verifying zero unencrypted artifacts on disk/gallery/browser cache).
  - Performance benchmarking against PRD targets (1,000-doc search < 100ms, 500-doc cold unlock < 1.5s).
- **Milestone 3.3 — `v1.0.0` Stable MVP Release**
  - Signed reproducible/verifiable Android APK (and F-Droid / Play readiness checklist) + deployable static PWA build.
  - Complete user documentation in Persian and English (`BACKUP_GUIDE`, `SECURITY`, `CONTRIBUTING`).

---

### Phase 4: Post-MVP Document Understanding (Offline OCR)
**Goal:** Reduce manual metadata entry and make scanned image-only documents searchable—strictly offline.

- **Milestone 4.1 — Offline Bilingual OCR (`fas` + `eng`)**
  - Integrate offline OCR pipeline (evaluating Tesseract `fas+eng` vs. lightweight on-device models) behind an opt-in or lazy-downloaded language pack so base app size stays lean.
  - Populate the schema's `extracted_text` field with background indexing on Android and Web Worker execution on Web/PWA.
- **Milestone 4.2 — Assisted Metadata Suggestions (Rule-Based First)**
  - Deterministic regex/pattern extractors (with zero LLM bloat) to suggest candidate national IDs, passport numbers, IBANs, and Jalali/Gregorian dates from OCR text—always requiring user confirmation.

---

### Phase 5: Optional Zero-Knowledge Sync & Ecosystem Expansion
**Goal:** Provide convenience across devices *without* sacrificing privacy or introducing a mandatory LifeVault cloud.

- **Milestone 5.1 — Local LAN / Peer-to-Peer Sync**
  - Encrypted device-to-device sync over local Wi-Fi (e.g., QR-code authenticated handshake between Android and Desktop browser) with zero internet dependency.
- **Milestone 5.2 — User-Owned Remote Sync (BYO Storage)**
  - Optional end-to-end encrypted sync adapters for user-controlled **WebDAV**, **S3-compatible storage**, or folder sync (Syncthing-friendly encrypted delta chunks).
- **Milestone 5.3 — Future Languages & Native Desktop Evaluation**
  - Add community-contributed locales (e.g., Arabic, Turkish, German, French) using the existing i18n framework; evaluate Tauri/Flutter Desktop only if PWA proves insufficient.

---

## 3. Feature Dependency Map

```
[Phase 1: Crypto & Schema Spec] ──┬──▶ [Android Encrypted Store + Keystore]
                                  ├──▶ [Web/PWA Encrypted Store + WASM/WebCrypto]
                                  └──▶ [Phase 3: .lvault Cross-Platform Backup]

[Phase 1: Bilingual & BiDi UI] ───┬──▶ [Metadata Editor & Viewer]
[Phase 1: Dual-Calendar Engine] ──┴──▶ [Expiry Dashboard & Android Notifications]

[Metadata + PDF Text Layer] ─────────▶ [Bilingual Normalized Search Index]
                                              ▲
                                              │ (extends in Phase 4)
                                     [Phase 4: Offline OCR Pack]
```

Key sequential dependencies:
1. **Crypto & Schema Spec before Platform Persistence:** Changing blob format or KDF after users store real documents requires risky migrations; spec stability comes first.
2. **Test Vectors before Feature UI:** Both Dart and TypeScript implementations must match identical test vectors for encryption, Jalali dates, and Persian normalization before building UI around them.
3. **i18n + BiDi Primitives before Screens:** Retrofitting RTL and BiDi isolation onto completed screens causes high rework; layout primitives are built in Phase 1.
4. **Core Vault & Search before OCR:** OCR feeds the `extracted_text` index; without reliable encryption, viewing, and normalized search, OCR provides little value.

---

## 4. Testing Strategy

Because LifeVault handles irreplaceable personal documents across two tech stacks, testing focuses on **correctness, interoperability, security hygiene, and bilingual fidelity**:

1. **Cross-Platform Vector Testing (Dart & TypeScript CI):**
   - A single repository `test-vectors/` folder defines canonical inputs/outputs for:
     - Argon2id + AEAD encryption/decryption and `.lvault` archive round-trips (Dart encrypts → TS decrypts, and TS encrypts → Dart decrypts).
     - Jalali ↔ Gregorian conversion across 1300–1500 SH (including leap years and invalid-date rejection).
     - Persian/Arabic character, ZWNJ, and numeral normalization.
   - Both Flutter (`flutter test`) and Web (`vitest`) run against the exact same JSON vectors on every PR.
2. **Unit & Storage Integrity Tests:**
   - Crash/interruption simulation for document write/delete transactions (no orphan plaintext or broken index rows).
   - Migration tests across schema versions.
3. **Bilingual & Visual Regression Testing:**
   - Golden/snapshot tests in both `en-US` (LTR) and `fa-IR` (RTL) across narrow mobile and wide desktop viewports.
   - Dedicated mixed-script test fixtures (e.g., Persian title + English filename + LTR passport number + Jalali date) to catch BiDi scrambling or text clipping.
4. **Offline & PWA Resilience Tests:**
   - End-to-end Playwright tests with network completely disabled (`offline: true`) verifying cold PWA boot, unlock, document import, search, and export.
5. **Security & Leakage Checks:**
   - Static checks forbidding network permissions (unless Phase 5 sync is built as an isolated optional module) and forbidding third-party analytics dependencies.
   - Automated Android/browser verification confirming no unencrypted thumbnails or PDFs are written to shared external storage.

---

## 5. Release Milestones

| Milestone | Target Scope | Quality & Verification Gate |
|---|---|---|
| **`v0.1.0-alpha`** | Internal/Contributor Preview | Phase 1 specs complete; both apps unlock encrypted local vaults, import/view basic files, switch `fa-IR`/`en-US`; crypto & calendar vectors 100% green. |
| **`v0.2.0-beta`** | Public Bilingual Beta | All core MVP vault, camera/PWA capture, dual-calendar expiry, Android notifications, and normalized bilingual search working end-to-end. Explicit beta warning regarding backup before updates. |
| **`v0.9.0-rc`** | Release Candidate | `.lvault` Android ↔ Web/PWA round-trip verified; full RTL/accessibility QA; performance benchmarks passed; external/community security review fixes landed. |
| **`v1.0.0`** | **Stable MVP Release** | Schema & `.lvault` v1 format frozen with backward-compatibility commitment; zero known P0/P1 security or data-loss bugs; full bilingual user & contributor docs. |
