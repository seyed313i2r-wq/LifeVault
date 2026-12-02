# LifeVault — Product Requirements Document (PRD)

**Language / زبان:** English | [فارسی](../fa/PRD.md)  
**Document Status:** Phase 0 — Baseline Product Definition  
**Last Updated:** 2026-12-02

---

## 1. Product Vision & Problem Statement

### 1.1 Vision
LifeVault is an open-source, privacy-first, local-first personal document management platform. Its purpose is to give individuals and families a secure, offline-capable, bilingual (`fa-IR` / `en-US`) vault on Android and Desktop Web/PWA where critical life documents can be stored, organized, searched, understood, and preserved under the user's complete ownership—with zero mandatory cloud servers, zero telemetry, and zero vendor lock-in.

### 1.2 Problem Statement
People depend on critical personal documents—passports, national IDs, birth certificates, visas, leases, medical lab results, prescriptions, insurance policies, vehicle titles, tax filings, and warranties—yet manage them in fragmented, insecure, and unreliable ways:

1. **Fragile & scattered storage:** Scans and PDFs sit inside messaging app threads ("Saved Messages"), generic phone photo galleries, browser `Downloads` folders, or scattered email attachments.
2. **Urgent offline retrieval failures:** When standing at an airport counter, clinic, bank, embassy, or roadside checkpoint, finding the exact document or page quickly—often with weak or no internet access—is slow and stressful.
3. **Privacy exposure:** Sensitive identity and health documents stored in standard photo galleries are exposed to cloud auto-backups, apps with broad media permissions, or anyone briefly holding an unlocked phone. Conversely, uploading them to commercial cloud document apps hands sensitive personal records to third-party servers.
4. **Silent document expirations:** Passports, IDs, insurance policies, visas, and warranties expire unnoticed, leading to missed travel, fines, or lapsed coverage.
5. **Bilingual & dual-calendar friction:** Bilingual users (especially Persian/English users) constantly deal with documents spanning two scripts and two calendar systems—e.g., an Iranian National Card or lease using the **Solar Hijri (Jalali)** calendar alongside a passport, visa, or software invoice using the **Gregorian** calendar. Generic tools break RTL layout, scramble mixed RTL/LTR strings (such as IBANs or passport numbers inside Persian notes), fail to match Persian/Arabic character variants (`ی`/`ي`, `ک`/`ك`), and ignore Persian numerals (`۰-۹`).
6. **Vendor lock-in:** Proprietary vault apps often trap documents inside undocumented databases or paid subscriptions, making long-term preservation and migration difficult.

---

## 2. Target Users & Needs

### 2.1 Primary Target Segments
1. **Everyday Mobile-First Individuals (Primary — Android):** People who photograph or receive documents on their phones and need instant, locked, offline access on the go.
2. **Bilingual / Cross-Border Professionals & Students (Primary — Android + Web/PWA):** Users managing mixed Persian and English records (IDs, transcripts, visas, contracts, tax/banking papers) across mobile and desktop browsers.
3. **Family Record Keepers:** Adults organizing identity, medical, educational, and property documents for children, spouses, or aging parents.
4. **Privacy-Conscious & Open-Source Users:** Individuals who refuse mandatory cloud storage for sensitive files and require transparent cryptography and portable, user-owned backups.

### 2.2 Core User Needs
- **Fast capture & ingestion:** Import PDFs/images from files, share sheets, or camera without friction.
- **Immediate offline access:** View, zoom, copy reference numbers, and share/export documents without network access.
- **Strong local privacy:** Encrypted storage at rest and quick lock/unlock (biometrics on Android, passphrase/auto-lock on Web/PWA).
- **Reliable retrieval:** Find any document in seconds via categories, tags, person profiles/labels, or bilingual search—even when mixing Persian/Arabic glyphs, half-spaces (ZWNJ), or Persian/Latin digits.
- **Proactive expiration awareness:** Track expiry and renewal dates across both Jalali and Gregorian calendars.
- **Portability & longevity:** Export encrypted backups or raw unencrypted files at any time; never be locked into LifeVault.

---

## 3. User Personas

### Persona 1: Sara — Bilingual Professional & Traveler (29, Tehran)
- **Context:** Uses an Android phone daily and a laptop browser when completing visa, banking, or remote-work forms.
- **Documents:** National ID (`کارت ملی`), birth certificate (`شناسنامه`), passport, Schengen/work visas, university degree + official translations, rental lease, employment contracts.
- **Pain Points:** Mixing Jalali expiry dates (e.g., national ID/car insurance) with Gregorian dates (passport/visas); accidentally exposing passport photos when showing vacation photos in her phone gallery; struggling to find a specific PDF sent on Telegram six months ago.
- **Goal:** One locked place accessible in Persian or English, with clear expiration warnings and easy desktop access when filling forms.

### Persona 2: Reza — Family Caregiver & Household Organizer (42)
- **Context:** Manages documents for himself, two children, and elderly parents primarily on Android.
- **Documents:** Medical prescriptions, blood test PDFs, vaccination records, vehicle registration & third-party insurance, property deeds, appliance warranties.
- **Pain Points:** Multi-page medical lab results split into 6 separate gallery photos; forgetting vehicle insurance renewal dates; fear of losing everything if his phone breaks or gets stolen.
- **Goal:** Group multi-page scans into single documents, filter by family member, get renewal reminders, and keep encrypted backups on external storage/PC.

### Persona 3: Nadia — Privacy-First Freelancer (34)
- **Context:** Works on desktop browser (Linux/Windows) and Android; distrusts proprietary cloud vaults.
- **Documents:** Client contracts, NDAs, tax receipts, invoices, IDs, banking records.
- **Pain Points:** Cloud apps scanning files or forcing accounts; proprietary formats that break after a subscription ends.
- **Goal:** Open-source local encryption, fast keyboard-driven desktop Web/PWA interface, and portable encrypted vault exports between her laptop and phone.

---

## 4. Main User Journeys & Scenarios

### Journey 1: First-Run Setup & Vault Creation
1. User opens LifeVault (Android or Web/PWA) and selects preferred language (**فارسی** or **English**) and default calendar (**Jalali** or **Gregorian**).
2. User creates a **Vault Passphrase** (with clear strength feedback and an explicit explanation that LifeVault has no server to reset a forgotten passphrase).
3. On Android, user optionally enables **Biometric Unlock** (backed by Android Keystore). On Web/PWA, user sees a clear explanation of local browser storage persistence (`IndexedDB`/`OPFS`) and backup best practices.
4. App initializes the encrypted local vault with sensible starter categories (Identity, Health, Finance & Tax, Housing & Property, Vehicles, Education & Work, Warranties & Receipts).

### Journey 2: Capturing or Importing a Document
1. **Mobile Camera / Share Sheet (Android):** User photographs a 3-page paper rental contract (or shares a PDF directly from WhatsApp/Telegram/Files via Android Share Sheet). User reorders/rotates/crops pages and saves them as one unified document.
2. **Desktop Upload (Web/PWA):** User drags and drops one or more PDFs/images into the browser workspace.
3. User sets core metadata: Title, Category, Owner/Person label (e.g., "Self", "Mom"), Tags, Document Reference Number (e.g., Passport No. or National Code), Issue/Expiry Date (selectable in Jalali or Gregorian), and optional Notes.
4. LifeVault encrypts the file(s) and metadata immediately and indexes searchable text locally.

### Journey 3: Urgent Offline Retrieval
1. At an airport check-in or clinic without reliable data, user opens LifeVault and authenticates (biometrics or passphrase).
2. User either taps a pinned/favorite shortcut (e.g., "Passport") or types `پاسپورت` / `passport` / `1405` in the search bar.
3. User views the crisp multi-page document offline, copies the LTR-formatted passport/ID number with one tap (never scrambled in RTL UI), or temporarily exports/shares a clean copy if requested.

### Journey 4: Expiry Monitoring & Renewal
1. User opens the **Expiring Soon** view (or receives a local Android notification 30/14/7 days before expiration).
2. The dashboard lists upcoming expirations accurately in the user's chosen calendar while preserving the document's original calendar badge (e.g., `۱۴۰۵/۰۸/۱۵` alongside `2026-11-06` tooltip/detail).
3. After renewing the document, user attaches the new scan/PDF as the updated version or new document and marks the old one archived.

### Journey 5: Encrypted Backup & Cross-Device Portability
1. Before switching phones or clearing a browser profile, user triggers **Export Encrypted Backup (`.lvault`)** using their vault passphrase (or a dedicated backup passphrase).
2. On their new Android phone or Desktop Web/PWA browser, user selects **Restore / Import Encrypted Backup**, enters the passphrase, and recovers documents, metadata, tags, and attachments identically—without touching any cloud server.

---

## 5. Functional Requirements

Requirements use stable IDs (`FR-xx`) shared across documentation and roadmap milestones.

### 5.1 Vault Security & Access Control
- **FR-01 — Passphrase-Protected Local Vault:** Users must be able to create, unlock, lock, and change the passphrase of an encrypted local vault. No account registration or internet connection is required.
- **FR-02 — Per-Document Encryption at Rest:** Document files (images, PDFs, thumbnails) and sensitive metadata must be encrypted locally before persistence using authenticated encryption (see `PRODUCT_DECISIONS.md` for cryptographic specification alignment).
- **FR-03 — Platform-Appropriate Quick Unlock & Auto-Lock:**
  - *Android:* Optional biometric unlock (fingerprint/face via Android Keystore) after initial passphrase setup, plus configurable idle/background auto-lock and screenshot/recents masking (`FLAG_SECURE`).
  - *Web/PWA:* Configurable inactivity auto-lock, manual lock shortcut, and memory clearing of unlocked keys upon lock or tab close.
- **FR-04 — Explicit Recovery Key / Backup Warning:** Because no server exists to reset passphrases, onboarding must provide a verifiable backup/recovery workflow or explicit user acknowledgment of zero-recovery passphrase loss risk.

### 5.2 Document Ingestion & Management
- **FR-05 — Multi-Format Import:** Support importing PDFs and common raster images (`JPEG`, `PNG`, `WebP`) from device storage (Android & Web/PWA) and via Android OS Share Sheet.
- **FR-06 — Multi-Page Document Assembly & Capture (Android Priority):** On Android, capture multi-page documents via camera with basic crop/rotation/page-reordering and store them either as an ordered page set or bundled PDF. On Web/PWA, support multi-file drag-and-drop and page ordering/rotation for images.
- **FR-07 — Document Metadata & Structured Fields:** Each document supports:
  - Title
  - Category (predefined starter set + user-customizable categories)
  - Tags (freeform, multi-tag)
  - Owner / Person label (e.g., Self, Spouse, Child, Parent)
  - Document / Reference Number (stored and rendered strictly LTR regardless of UI direction)
  - Issue Date & Expiry Date (with calendar origin flag: `jalali` or `gregorian`)
  - Reminder lead time (e.g., 90 / 30 / 7 days before expiry, or off)
  - Freeform Notes (supporting mixed Persian/English text)
  - Pinned / Favorite flag and Archive flag
- **FR-08 — Document Viewer & Safe Export:** Built-in offline viewer for multi-page PDFs and zoomable images, one-tap copy for reference numbers, and explicit user-triggered export/share of an individual decrypted file (with clear warning before exporting outside the vault).
- **FR-09 — Edit, Replace & Safe Delete:** Edit metadata, append/remove/reorder pages, archive expired records, and permanently delete documents (purging both index entries and encrypted blobs).

### 5.3 Bilingual (`fa-IR` / `en-US`), RTL/LTR & Dual-Calendar Support
- **FR-10 — Live Language Switching:** Users can switch between Persian (`fa-IR`) and English (`en-US`) in settings at any time without losing data. Zero hardcoded user-facing strings; all UI copy loaded from structured localization resources extensible to additional languages.
- **FR-11 — Full Directional Integrity (RTL/LTR & BiDi):**
  - Mirror navigation, layouts, icons with directional semantics, and reading flow cleanly between RTL (`fa-IR`) and LTR (`en-US`).
  - Handle mixed Persian/English strings safely (`unicode-bidi` plaintext isolation) and enforce LTR directionality on structured codes (ID numbers, IBANs, dates in ISO form, URLs, file extensions).
- **FR-12 — Dual-Calendar Engine (Jalali & Gregorian):**
  - Users can view and pick dates in either Solar Hijri (Jalali) or Gregorian calendars independently of UI language (though defaulting sensibly to Jalali for `fa-IR` and Gregorian for `en-US`).
  - Internal storage uses a single canonical date representation alongside the user's preferred display calendar for that date, ensuring exact leap-year conversion and cross-calendar sorting/reminders.
- **FR-13 — Locale-Aware Formatting & Typography:** Render Persian numerals (`۰-۹`) or Latin numerals (`0-9`) consistently per user/locale preference, bundle appropriate Persian + Latin fonts (e.g., Vazirmatn + Inter/system fallback) for consistent cross-platform legibility.

### 5.4 Search, Filtering & Organization
- **FR-14 — Bilingual Normalized Full-Text Search:** Instant offline search across document titles, tags, categories, owner labels, reference numbers, notes, and extracted PDF text layer (where PDFs contain embedded text). Must normalize:
  - Arabic/Persian character variants (`ي`→`ی`, `ك`→`ک`, Alef forms)
  - Zero-width non-joiner (`U+200C`, نیم‌فاصله) tolerant matching
  - Diacritics removal
  - Persian/Arabic-Indic/Latin numeral folding (`۰-۹`, `٠-٩` → `0-9`)
- **FR-15 — Faceted Filtering & Quick Views:** Filter by Category, Tag, Owner/Person, Expiration Status (Expired, Expiring Soon, Valid), and Pinned/Archived status.

### 5.5 Expiration Tracking & Reminders
- **FR-16 — Expiration Dashboard:** Dedicated view sorting documents by nearest upcoming expiry and highlighting already-expired documents.
- **FR-17 — Local Expiration Notifications (Android MVP / Web Best-Effort):**
  - *Android:* Schedule reliable offline local notifications for upcoming expiry milestones without background network polling.
  - *Web/PWA:* Highlight upcoming/expired documents prominently inside the app; optional browser Notification API alerts when the app is active (explicitly documenting browser limitations when closed).

### 5.6 Backup, Restore & Data Portability
- **FR-18 — Cross-Platform Encrypted Vault Backup (`.lvault`):** Export the complete vault (or selected subset) as a self-contained, password-encrypted archive whose format specification is identical across Android and Web/PWA.
- **FR-19 — Backup Verification & Restore/Merge:** Import a `.lvault` archive on either platform with integrity verification (authenticated encryption + checksum/manifest validation) and conflict handling (skip, overwrite, or keep both).
- **FR-20 — Plaintext Standard Export (User-Initiated):** Allow exporting documents as standard unencrypted PDFs/images + JSON metadata folder/zip so users are never locked into LifeVault.

---

## 6. Non-Functional Requirements

### 6.1 Privacy & Security
- **NFR-01 — Zero Mandatory Network / Zero Telemetry:** Application must function 100% offline. No analytics SDKs, crash-reporting third-party trackers, ad networks, or external API calls are permitted in core builds.
- **NFR-02 — Auditable Standard Cryptography:** Use well-reviewed, standard cryptographic primitives (Argon2id for KDF, AES-256-GCM or XChaCha20-Poly1305 for AEAD)—never custom or obscure encryption algorithms.
- **NFR-03 — Clean Memory & Temp File Hygiene:** Decrypted document bytes for viewing must be kept in memory or ephemeral protected cache and wiped promptly when closed or locked; avoid leaving unencrypted thumbnails/pages in public Android media galleries (`MediaStore`).

### 6.2 Offline Reliability & Storage Safety
- **NFR-04 — Atomic Writes & Corruption Resistance:** Document imports, metadata edits, and deletions must be transactional so a crash or battery loss never leaves orphan unencrypted files or corrupt index state.
- **NFR-05 — Web/PWA Storage Persistence Transparency:** Request `navigator.storage.persist()` on Web/PWA, display storage quota usage, and warn users clearly before critical operations if persistent storage is not granted by the browser.

### 6.3 Performance
- **NFR-06 — Responsive Cold Start & Unlock:** Vault unlock (excluding deliberate Argon2id KDF target ~300–600ms) and primary list load should feel instantaneous (< 1.5s to interactive document list on mid-range Android hardware for vaults of 500 documents).
- **NFR-07 — Instant Local Search:** Search queries across 1,000 indexed documents should return ranked results in < 100ms locally.
- **NFR-08 — Bounded Memory for Large Scans:** Viewing a 20-page PDF or high-resolution camera scan must stream/paginate pages without causing Out-Of-Memory crashes on mid-range Android devices or browser tabs.

### 6.4 Usability, Accessibility & Localization Quality
- **NFR-09 — Responsive Dual-Platform UX:**
  - *Android:* Touch-first ergonomics, bottom navigation / thumb-friendly actions, single-handed search & quick view.
  - *Web/PWA:* Desktop-optimized split layout (navigation sidebar, document list, inline preview + metadata inspector) with full keyboard shortcuts (`/` or `Ctrl+K` for search, `Esc` to close/lock).
- **NFR-10 — Accessibility Baseline:** Minimum WCAG AA contrast, semantic labels/screen-reader support in both `fa-IR` and `en-US`, and dynamic font scaling without clipped Persian ascenders/descenders.
- **NFR-11 — Open-Source Maintainability:** Clean modular separation between domain/crypto specifications, localization assets, and UI layers; automated tests covering crypto compatibility, Jalali/Gregorian conversions, and RTL layouts.

---

## 7. MVP Scope Summary

The **v1.0.0 MVP** delivers a complete, genuinely useful, daily-driver local-first vault across **Android (Flutter)** and **Web/PWA (React/TypeScript)** containing:

1. Local passphrase-encrypted vault (`FR-01`–`FR-04`) with Android biometric unlock & Web/PWA auto-lock.
2. Multi-format import (PDF, JPEG, PNG, WebP), Android camera capture + Share Sheet ingestion, and multi-page ordering (`FR-05`, `FR-06`).
3. Structured metadata, customizable categories, tags, owner labels, notes, pinned/archive states (`FR-07`, `FR-09`).
4. Offline image & PDF viewer with LTR-safe reference number copying and safe export (`FR-08`).
5. Full `fa-IR` / `en-US` localization, RTL/LTR + BiDi isolation, bundled Persian/Latin typography, and dual Jalali/Gregorian calendar engine (`FR-10`–`FR-13`).
6. Bilingual normalized full-text search across metadata, notes, and embedded PDF text layers + faceted filtering (`FR-14`, `FR-15`).
7. Expiration dashboard (`FR-16`) + offline local notifications on Android (`FR-17`).
8. Cross-platform `.lvault` encrypted backup/restore and standard unencrypted export (`FR-18`–`FR-20`).

---

## 8. Explicitly Excluded from MVP

The following features are **explicitly out of scope for v1.0.0 MVP** to preserve quality, security, and delivery focus:

| Excluded Feature | Rationale for Exclusion | Target Phase |
|---|---|---|
| **Offline Bilingual OCR (`fas` + `eng`)** | Reliable Persian OCR on mobile/WASM requires heavy trained models (~20–40 MB), image preprocessing pipelines, and accuracy tuning; including it in MVP risks delaying the core vault and bloating bundles. Schema reserves `extracted_text` for seamless addition later. | Phase 2 |
| **Cloud / Multi-Device Real-Time Sync** | Conflicts with the zero-mandatory-backend MVP principle and introduces major CRDT/conflict-resolution and key-sync complexity. Cross-device transfer in MVP uses encrypted `.lvault` files. | Phase 3 |
| **AI / LLM Document Summarization or Auto-Extraction** | Heavy model footprint, poor reliability on scanned Persian IDs on-device, and cloud APIs violate privacy-first goals. Must only be added later if clear, verifiable local user benefit exists. | Phase 4 (Exploratory) |
| **Multi-User / Shared Family Accounts & Live Permissions** | Requires identity, delegation, and revocation cryptography; MVP solves household organization cleanly via local "Owner/Person" labels. | Phase 3+ |
| **Desktop Native Apps (Windows/macOS/Linux Electron/Tauri)** | Web/PWA already covers desktop/browser needs in MVP without maintaining 3+ build/distribution pipelines early. | Phase 3+ |
| **Built-in Digital Signatures / Government Portal Integrations** | Out of scope for a universal personal document vault and region-locked. | Out of Scope |
| **Browser Extensions / Auto-Fill Forms** | Unnecessary complexity before core vault adoption is proven. | Out of Scope (near-term) |

---

## 9. Measurable Success Criteria

Because LifeVault is privacy-first with **zero analytics telemetry**, success is measured through reproducible engineering benchmarks, security verification, open-source QA, and structured opt-in user validation—not surveillance metrics.

### 9.1 Product & UX Success Criteria (MVP Acceptance)
1. **Task Speed:** In moderated usability tests (both `fa-IR` and `en-US` testers), users can import/capture a document with an expiry date and retrieve it again via search in **≤ 30 seconds** on first use without external instructions.
2. **Bilingual Parity:** **100%** of UI screens, error messages, empty states, and date pickers exist in both `fa-IR` and `en-US` with **0** hardcoded English/Persian strings and **0** critical RTL/BiDi clipping or overlap defects.
3. **Cross-Platform Portability:** **100%** of `.lvault` encrypted archives generated on Android restore bit-for-bit identically (metadata, Jalali/Gregorian dates, attachments) on Web/PWA, and vice versa, verified by automated cross-platform test vectors.

### 9.2 Engineering & Performance Criteria
4. **Search Latency:** Bilingual normalized search over a synthetic fixture vault of **1,000 documents** completes in **< 100 ms** on both a mid-range Android device and a standard desktop browser.
5. **Unlock & Render Speed:** Cold start + unlock + initial list render for a 500-document vault completes in **< 1.5 seconds** (excluding deliberate ~400 ms KDF delay).
6. **Zero Unencrypted Leakage:** Automated storage audits confirm **0** plaintext document files, thumbnails, or database text remain persisted on disk/IndexedDB/OPFS after import or vault lock.
7. **Calendar & Search Test Coverage:** **100%** pass rate on shared Jalali/Gregorian leap-year test suite (covering 100+ year range including Esfand 29/30 edge cases) and Persian/Arabic normalization test cases.
