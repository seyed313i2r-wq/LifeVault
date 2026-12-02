<!-- SPDX-License-Identifier: Apache-2.0 -->

# LifeVault v1 Vault Schema Specification

**Status:** Phase 1 — Step 1 Specification Draft  
**Applies To:** Android (Flutter/Dart) & Web/PWA (React/TypeScript)  
**License:** Apache-2.0

---

## 1. Purpose & Platform Independence

This specification defines the canonical entity model, relationships, attachment structures, and storage invariants for a LifeVault vault (`schema_version = 1`). It is intentionally independent of SQLite (`Drift`/`SQLCipher`), `wa-sqlite`, or `IndexedDB` implementation details so both Android and Web/PWA clients interoperate seamlessly through `.lvault` archives.

---

## 2. Vault Namespace & Cardinality

- **MVP User Experience:** Single active local vault in onboarding and navigation.
- **Storage Namespace (Multi-Vault Ready):** Implementations **must** scope all persistent vault files and databases under a `vault_id` namespace (e.g., `vaults/<vault_id>/`), defaulting to a generated UUIDv4 (or `"default"` alias mapped to a UUID) in MVP. Global singletons assuming only one vault can ever exist are prohibited.

---

## 3. Core Entities & Relationships

```
VaultHeader (1) ──< (N) Category
VaultHeader (1) ──< (N) PersonOwner
VaultHeader (1) ──< (N) Document
Document    (1) ──< (N) Attachment  (kind: "pdf" | "image_set")
Attachment  (1) ──< (N) AttachmentPage  (ordered 0..k-1 for image_set; 1 binary for pdf)
Document    (N) ──< (M) Tag (normalized tag strings or Tag entity)
```

### 3.1 `VaultMetadata`
- `schema_version`: integer (`1`).
- `vault_id`: UUIDv4 string.
- `display_name`: string (default localized vault label).
- `preferred_language`: `"fa-IR" | "en-US"`.
- `default_calendar`: `"jalali" | "gregorian"`.
- `numeral_preference`: `"locale" | "persian" | "latin"`.
- `created_at` / `updated_at`: UTC RFC 3339 timestamps.

### 3.2 `DocumentRecord`
- `doc_id`: UUIDv4 string (stable across `.lvault` exports/imports).
- `title`: UTF-8 string (1–200 chars; BiDi `plaintext` display).
- `category_id`: UUIDv4 or built-in canonical category key (nullable only during migration).
- `owner_id`: nullable UUIDv4 referencing `PersonOwner` (e.g., Self, Spouse, Child, Parent).
- `tags`: array of distinct tag strings (trimmed, max 50 tags per doc).
- `reference_number`: nullable string (e.g., passport number, national ID, IBAN/Sheba; **must always be rendered LTR with BiDi isolation**).
- `issue_date`: nullable `CalendarDateValue` (`{ iso_date: "YYYY-MM-DD", calendar_origin: "jalali" | "gregorian" }`).
- `expiry_date`: nullable `CalendarDateValue`.
- `reminder_days`: array of non-negative integers (e.g., `[90, 30, 7]`; empty array disables reminders).
- `notes`: UTF-8 string (nullable/empty; mixed Persian/English supported).
- **`extracted_text`**: nullable UTF-8 string — **reserved in v1 for future offline OCR (Phase 4) and embedded PDF text-layer extraction (MVP)**. Indexing pipelines must treat `extracted_text` as searchable when non-null, and `.lvault` exports/imports must preserve it faithfully.
- `is_pinned`: boolean (default `false`).
- `is_archived`: boolean (default `false`).
- `created_at` / `updated_at`: UTC RFC 3339 timestamps.
- `revision`: monotonically increasing integer (`>= 1`) per document mutation (used for conflict detection on `.lvault` import/merge).

### 3.3 Hybrid Attachment Model (`AttachmentRecord`)
MVP uses a **Hybrid Attachment Model**:

1. **`kind: "pdf"`**
   - Used for imported PDF files.
   - Stored as a single encrypted chunked blob (`blob_id`), preserving original vector content, embedded text layers, and digital signatures.
   - `page_count`: integer (`>= 1`, determined on import if readable).
   - `pdf_text_extracted`: boolean indicating whether embedded text layer was indexed into `extracted_text`.

2. **`kind: "image_set"`**
   - Used for Android camera multi-page document captures and multi-image imports.
   - Contains an ordered array `pages` of `AttachmentPage` objects (`page_index: 0..N-1`), where each page references its own encrypted chunked blob (`blob_id`), `mime_type` (`"image/webp"` | `"image/jpeg"` | `"image/png"`), `width`, `height`, `rotation_deg` (`0 | 90 | 180 | 270`), and `byte_size_plaintext`.
   - **Rationale:** Enables non-destructive page reordering, deletion, rotation, and appending, lazy per-page decryption (`NFR-08`), direct Phase 4 OCR input, and on-demand client-side PDF generation on export.

---

## 4. Web/PWA Storage Capability & Eviction Honesty Rules

Because browser storage is subject to OS/browser quota pressure and Private Browsing restrictions:
1. Web/PWA implementations **must detect capabilities dynamically at runtime** (probing `navigator.storage`, OPFS `createSyncAccessHandle()`, `IndexedDB`, `SubtleCrypto`, `WebAssembly`, and `navigator.locks`) rather than trusting User-Agent or browser version strings alone.
2. On vault creation and unlock, Web/PWA must request `navigator.storage.persist()` and inspect `navigator.storage.estimate()`.
3. If persistent storage is denied or unsupported, the UI **must honestly inform the user** that the browser may evict local data under disk pressure and prompt periodic `.lvault` encrypted backups.
