# Third-Party Notices & Attribution Policy

LifeVault maintains a strict **100% FOSS, F-Droid-compliant** dependency policy. All bundled libraries and fonts retain their original copyright notices and license texts.

## Attribution & License Rules

1. **Application Layer Compatibility (`GPL-3.0-or-later`):**
   - Android (`Flutter/Dart`) and Web/PWA (`React/TypeScript`) dependencies must use OSI-approved, GPL-3.0-compatible licenses (`Apache-2.0`, `MIT`, `BSD-2-Clause`, `BSD-3-Clause`, `ISC`, `Zlib`, `MPL-2.0`, `LGPL-2.1+`, `GPL-3.0+`).
   - Prebuilt proprietary binaries, Google Play Services, ML Kit closed models, and telemetry SDKs are prohibited.
2. **Font Assets:**
   - **Vazirmatn** (`apps/android/assets/fonts/Vazirmatn-*.ttf`) — Copyright (c) 2015, Saber Rastikerdar, licensed under **SIL Open Font License 1.1 (OFL-1.1)**.

## Android (`apps/android`) Direct Dependencies

| Package | Purpose | License |
|---|---|---|
| `flutter` / `flutter_localizations` / `intl` | UI framework & ICU localization | BSD-3-Clause |
| `flutter_riverpod` | Reactive state management | MIT |
| `cryptography` / `cryptography_flutter` | Argon2id, HKDF-SHA-256, AES-256-GCM, SHA-256 | Apache-2.0 |
| `path_provider` / `path` | Platform-private directories & path helpers | BSD-3-Clause |
| `file_picker` | Native PDF/image document import picker | MIT |
| `local_auth` | AndroidX `BiometricPrompt` convenience unlock | BSD-3-Clause |
| `flutter_secure_storage` | Android Keystore / EncryptedSharedPreferences convenience wrapper | BSD-3-Clause |
| `flutter_lints` | Static analysis lints (dev dependency) | BSD-3-Clause |

## Web / PWA (`apps/web`) Direct Dependencies

| Package | Purpose | License |
|---|---|---|
| `react` / `react-dom` | UI framework & DOM renderer | MIT |
| `hash-wasm` | WebAssembly Argon2id key derivation | MIT |
| `lucide-react` | Vector icon set | ISC |
| `vite` / `vite-plugin-pwa` / `vitest` / `typescript` | Build, Workbox offline PWA, & testing (dev dependencies) | MIT / Apache-2.0 |

---

*This registry is updated whenever new dependencies or assets are introduced in Android or Web/PWA.*
