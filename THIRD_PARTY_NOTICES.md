# Third-Party Notices & Attribution Policy

LifeVault is currently in **Phase 1 — Step 1 (Governance & Specifications)**. **No third-party runtime packages or dependencies are installed in this repository yet.**

This file establishes the mandatory attribution and notice requirements that apply as soon as dependencies, fonts, or native libraries are introduced in later phases.

## Attribution & Notice Requirements

1. **License & Copyright Preservation:**
   - All third-party libraries, fonts, WASM modules, and native C/C++ libraries bundled into LifeVault releases must retain their original copyright notices, license texts, and `NOTICE` files inside distributed source trees and release artifacts (including an in-app "Open Source Licenses" view in both Android and Web/PWA).
2. **GPL-3.0-or-later Compatibility (Application Layer):**
   - Android (`Flutter/Dart`) and Web/PWA (`React/TypeScript`) dependencies must be compatible with `GPL-3.0-or-later` and F-Droid source-build policies.
   - Dependencies using `Apache-2.0`, `MIT`, `BSD-2-Clause`, `BSD-3-Clause`, `ISC`, `Zlib`, `MPL-2.0`, or `LGPL-2.1+`/`GPL-3.0+` are permitted; `GPL-2.0-only` and proprietary/non-commercial licenses are prohibited.
3. **Planned Asset & Library Attribution Categories (To Be Populated When Added):**
   - **Typography:** Bundled Persian/Latin open-source fonts (planned: *Vazirmatn* / *Inter*, SIL OFL 1.1 — note OFL font files remain under OFL-1.1 alongside attribution).
   - **Cryptography & Database:** Planned native/WASM Argon2id, SQLCipher, and Web/Dart crypto primitives.
   - **PDF Rendering:** Planned FOSS PDFium / `pdf.js` (`Apache-2.0`) bindings.
4. **No Proprietary Binary Blobs:**
   - Prebuilt closed binaries, Google Play Services, ML Kit closed models, and telemetry SDKs are prohibited.

---

*This registry will be updated in every phase whenever a third-party dependency or bundled asset is added.*
