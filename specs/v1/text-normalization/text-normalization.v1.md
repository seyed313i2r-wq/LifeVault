<!-- SPDX-License-Identifier: Apache-2.0 -->

# LifeVault v1 Persian & English Text Normalization Specification

**Status:** Phase 1 — Step 1 Specification Draft  
**Applies To:** Android (Flutter/Dart) & Web/PWA (React/TypeScript)  
**License:** Apache-2.0

---

## 1. Purpose

Bilingual users search across mixed Persian (`fa-IR`) and English (`en-US`) text where documents frequently contain Arabic keyboard glyphs (`ي`, `ك`), Persian vs. Latin digits (`۱۴۰۵` vs `1405`), optional diacritics, and inconsistent Zero-Width Non-Joiner (`U+200C`, نیم‌فاصله) spacing.

Both Dart and TypeScript **must implement this exact deterministic pipeline** so search results are 100% identical across platforms. **Normalization applies only to search index tokens and search queries—original display text must never be mutated.**

---

## 2. Deterministic Character Normalization (`normalizeTextForSearch`)

Given an input UTF-8 string `s`, apply the following steps in strict order:

1. **Unicode Normalization:** Apply Unicode **NFC**.
2. **Strip Invisible Control / Formatting Marks (except `U+200C` ZWNJ & whitespace):**
   - Remove `U+200B` (ZWSP), `U+200D` (ZWJ), `U+200E` (LRM), `U+200F` (RLM), `U+202A`–`U+202E`, `U+2066`–`U+2069`, `U+FEFF` (BOM).
   - Keep `U+200C` (ZWNJ) temporarily for Step 7 tokenization.
3. **Strip Arabic/Persian Diacritics & Tatweel (Kashida):**
   - Remove `U+064B`–`U+065F` (Fathatan through Hamza below/above, Shadda, Sukun, Maddah), `U+0670` (Superscript Alef), and `U+0640` (Tatweel `ـ`).
4. **Canonicalize Persian/Arabic Letter Variants:**
   - `U+064A` (`ي`), `U+0649` (`ى`), `U+06D2` (`ے`), `U+06CD` (`ۍ`), `U+06CE` (`ێ`) → `U+06CC` (`ی`).
   - `U+0626` (`ئ`) → `U+06CC` (`ی`) *(for search recall across spelling variants like `مسئول`/`مسول`/`مسؤول`? Wait: folding `ئ` → `ی` in search index only improves recall while preserving `ئ` in display! Keep `ئ`→`ی` and `ؤ`→`و`? Let's keep explicit mapping table so both platforms match 100%: `ي`/`ى` → `ی`, `ك`/`ګ` → `ک`, `ة`/`ۀ` → `ه`, `أ`/`إ`/`آ`/`ٱ` → `ا`, `ؤ` → `و`, `ئ` → `ی`)*.
   - `U+0643` (`ك`), `U+06AA` (`ڪ`) → `U+06A9` (`ک`).
   - `U+0629` (`ة`), `U+06C0` (`ۀ`) → `U+0647` (`ه`).
   - `U+0622` (`آ`), `U+0623` (`أ`), `U+0625` (`إ`), `U+0671` (`ٱ`) → `U+0627` (`ا`).
   - `U+0624` (`ؤ`) → `U+0648` (`و`).
   - `U+0626` (`ئ`) → `U+06CC` (`ی`).
5. **Fold Numerals to ASCII `0–9`:**
   - Persian digits `۰–۹` (`U+06F0`–`U+06F9`) → `'0'`–`'9'`.
   - Arabic-Indic digits `٠–٩` (`U+0660`–`U+0669`) → `'0'`–`'9'`.
6. **Latin Case Folding:**
   - Convert ASCII uppercase `'A'`–`'Z'` (and Unicode lowercase for Latin scripts) to lowercase.

---

## 3. ZWNJ (`U+200C`) Dual-Token Expansion (`tokenizeForIndex` & `tokenizeQuery`)

### 3.1 Punctuation & Delimiter Splitting
- Split normalized string on whitespace and punctuation (`\s`, `/`, `-`, `_`, `.`, `,`, `،`, `؛`, `:`, `(`, `)`, `[`, `]`, `"`, `'`, `«`, `»`), **while keeping `U+200C` inside candidate words first**.
  - *Exception for structured codes:* Tokens containing `-` or `/` inside alphanumeric reference numbers (e.g. `IR-1403-8891` or `1405/08/15`) should also emit the compact punctuation-stripped or segment tokens (`ir`, `1403`, `8891` and `1405`, `08`, `15`). Standard delimiter splitting naturally produces `ir`, `1403`, `8891` and `1405`, `08`, `15`!

### 3.2 Index Token Expansion (`tokenizeForIndex`)
For each whitespace/punctuation-delimited word `w`:
- If `w` does **not** contain `U+200C`: emit `[w]`.
- If `w` contains `U+200C` (e.g., `"کارت‌ملی"` or `"می‌خواهم"`):
  1. Emit the ZWNJ-stripped joined form (`"کارتملی"`, `"میخواهم"`).
  2. Split `w` on `U+200C` and emit each non-empty segment (`"کارت"`, `"ملی"`, `"می"`, `"خواهم"`).
- Deduplicate emitted tokens per field.

### 3.3 Query Tokenization (`tokenizeQuery`)
For a user search query:
- Apply `normalizeTextForSearch`.
- Replace `U+200C` with space (`' '`) when splitting into query terms AND/OR test both forms so:
  - Query `"کارت ملی"` → terms `["کارت", "ملی"]` (matches `"کارت‌ملی"` and `"کارت ملی"`).
  - Query `"کارت‌ملی"` → terms `["کارت", "ملی"]` (or `["کارتملی"]` — matching both spaced and joined forms!).
  - Query `"کارتملی"` → term `["کارتملی"]` (matches joined token emitted from `"کارت‌ملی"`!).

---

## 4. Display-Layer BiDi Rules (UI Contract)

1. Mixed-script fields (`title`, `notes`, `tags`) must render with `unicode-bidi: plaintext` (Web) / `TextDirection` auto-detection per paragraph (Flutter) so English phrases inside Persian notes do not scramble word order.
2. Structured identifiers (`reference_number`, file extensions, ISO dates, URLs) must render with explicit `LTR` directionality + BiDi isolation (`dir="ltr"` + `unicode-bidi: isolate`).
