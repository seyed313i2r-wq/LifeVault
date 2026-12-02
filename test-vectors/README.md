<!-- SPDX-License-Identifier: Apache-2.0 -->

# LifeVault Shared Conformance Test Vectors

This directory contains language-agnostic JSON test fixtures used to verify **100% parity** between the Android (`Flutter/Dart`) and Web/PWA (`React/TypeScript`) implementations.

## Validation Status Policy

Every vector suite explicitly declares a `validation_status` on each test case:
- `"verified"` — Expected outputs are mathematically deterministic and verified (text normalization rules, plaintext SHA-256 digests).
- `"pending_validation"` — Vectors whose cryptographic outputs are intentionally `null` until generated/cross-verified in Phase 1 Steps 3–4, or calendar vectors awaiting independent verification against official Iranian astronomical calendar tables. **No expected cryptographic output is ever fabricated.**

## Suites

| Directory | Covers | Current Status |
|---|---|---|
| `calendar/` | Jalali ↔ Gregorian conversion, leap-year boundary checks (`1375`, `1379`, `1395`, `1399`, `1403`, `1408`), invalid date rejection | `pending_validation` (provisionally checked with `.NET PersianCalendar`; pending independent astronomical verification) |
| `normalization/` | Arabic/Persian glyph folding, diacritic/kashida stripping, numeral folding (`۰-۹`/`٠-٩`), ZWNJ dual-token expansion, query matching | `verified` |
| `crypto/` | Argon2id candidate parameter profiles, HKDF-SHA-256 domain separation, AES-256-GCM chunk AAD & unique nonces | `pending_validation` (inputs specified, outputs `null`) |
| `archive/` | `.lvault` v1 binary round-trip (`vault_snapshot` + verified payload SHA-256 + conflict scenarios) | `pending_validation` (inputs & plaintext SHA-256 verified, archive bytes `null`) |
