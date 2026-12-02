# LifeVault Licensing & Boundaries

LifeVault uses a **hybrid open-source licensing model** to protect application users with strong copyleft while keeping data format specifications and conformance test vectors permissively reusable by any independent tool or recovery utility.

## Directory-Level License Mapping

| Path / Scope | License | SPDX Identifier | Notes |
|---|---|---|---|
| **Repository Root & Application Code** (`apps/android/`, `apps/web/`, planned) | GNU General Public License v3.0 or later | `GPL-3.0-or-later` | See [LICENSE](LICENSE). Applies to all Android (Flutter/Dart) and Web/PWA (React/TypeScript) application source code and distributed binaries. |
| **Shared Specifications** (`specs/**`) | Apache License 2.0 | `Apache-2.0` | See [specs/LICENSE](specs/LICENSE). Covers vault schemas, cryptographic envelope specs, `.lvault` container specs, normalization rules, and calendar specs. |
| **Shared Test Vectors** (`test-vectors/**`) | Apache License 2.0 | `Apache-2.0` | See [test-vectors/LICENSE](test-vectors/LICENSE). Covers all deterministic conformance fixtures and vectors. |
| **Product & Architecture Documentation** (`docs/**`, `README*.md`) | Apache License 2.0 / Repository Governance | `Apache-2.0` | Specification and planning documentation aligned with `specs/` unless explicitly stated otherwise. |

## Mandatory Dependency & Contribution Rules

1. **100% FOSS Policy (F-Droid Compliance):** All dependencies introduced into the Android or Web/PWA applications must be licensed under OSI-approved, GPL-3.0-compatible free/open-source licenses (e.g., MIT, BSD-2-Clause, BSD-3-Clause, ISC, Apache-2.0, MPL-2.0, LGPL-2.1+, GPL-3.0+).
2. **Prohibited Dependencies:** Proprietary SDKs (such as Google Play Services, Firebase, Google ML Kit closed binaries, Crashlytics, or commercial source-available licenses like Syncfusion Community) are strictly forbidden.
3. **File-Level Headers:** New source files in `specs/` and `test-vectors/` must carry `SPDX-License-Identifier: Apache-2.0`. Planned application source files in `apps/` must carry `SPDX-License-Identifier: GPL-3.0-or-later`.
4. **Compatibility Verification:** Every contribution adding a dependency must update [THIRD_PARTY_NOTICES.md](THIRD_PARTY_NOTICES.md) and verify license compatibility in CI.
