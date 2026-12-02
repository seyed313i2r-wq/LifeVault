<!-- SPDX-License-Identifier: Apache-2.0 -->

# LifeVault v1 Jalali & Gregorian Calendar Interchange Specification

**Status:** Phase 1 — Step 1 Specification Draft  
**Applies To:** Android (Flutter/Dart) & Web/PWA (React/TypeScript)  
**License:** Apache-2.0

---

## 1. Canonical Storage & Interchange Format

Every stored or exported document date (`issue_date`, `expiry_date`) uses a two-field JSON structure:

```json
{
  "iso_date": "2025-03-20",
  "calendar_origin": "jalali"
}
```

- **`iso_date`:** Always a valid proleptic Gregorian calendar date formatted strictly as `YYYY-MM-DD` (no time-of-day, no UTC timezone offset—dates are pure calendar dates so traveling across timezones never shifts an expiry date by ±1 day!).
- **`calendar_origin`:** `"jalali"` | `"gregorian"`. Records which calendar the user used to enter the date so the UI can preserve and badge the document's original calendar accurately.

---

## 2. Why OS / Browser `Intl` APIs Are Forbidden for Core Date Math

- Browser `Intl.DateTimeFormat('fa-IR-u-ca-persian')` varies across ICU versions and platforms, and provides no standard reverse parser (`Jalali -> Gregorian`).
- Both Dart and TypeScript **must** implement an identical pure-code Jalali ↔ Gregorian conversion engine verified against `test-vectors/calendar/`.

---

## 3. Jalali Leap-Year & Astronomical Accuracy Rules

1. **Supported Guaranteed Range:** `1250-01-01` SH to `1550-12-29` SH (approx. 1871–2172 CE), covering all historical birth certificates (`شناسنامه`) and long-term property/identity records.
2. **Official Iranian Astronomical Leap Alignment:**
   - Pure 2820-year Birashk arithmetic diverges by 1 day from the official Iranian Solar Hijri calendar around certain equinox boundary years (notably **`1403` SH**, which is an official Iranian leap year with `1403-12-30` = `2025-03-20`, followed by `1404-01-01` = `2025-03-21`).
   - Implementations must use a **table-verified Borkowski / official Iranian astronomical leap-year algorithm** covering **1250–1550 SH**.
   - **Verification Status Note:** Initial Step 1 fixture alignment was checked against `.NET System.Globalization.PersianCalendar`; however, `.NET PersianCalendar` compatibility alone does **not** independently establish official Iranian astronomical calendar accuracy across all centuries/boundary years. Calendar test vectors remain marked pending independent verification against official Iranian astronomical ephemeris / calendar tables before `specs/v1` freeze.
3. **Validation Rules:**
   - Months `1..6`: 31 days (`1..31`).
   - Months `7..11`: 30 days (`1..30`).
   - Month `12` (`Esfand`): `1..30` if `isJalaliLeapYear(jy) == true`, else `1..29`.
   - Invalid dates (e.g., `1404-12-30`, `1403-07-31`, `2025-02-29`) **must** be rejected deterministically.

---

## 4. Expiration & Reminder Calculation

- Days-until-expiry is computed strictly in **calendar days** between `today_local_gregorian_date` and `expiry_date.iso_date` (avoiding DST/timezone hour-offset bugs).
- Expiry sorting operates directly on `iso_date` strings (since ISO-8601 `YYYY-MM-DD` lexicographical order equals chronological order across both Jalali and Gregorian origins!).
