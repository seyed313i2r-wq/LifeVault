# LifeVault

**Language / زبان:** English | [فارسی](README.fa.md)

**LifeVault** is an open-source, privacy-first, local-first personal document management platform designed to help people securely store, organize, search, and manage important personal and family documents offline—with first-class **Persian (`fa-IR`)** and **English (`en-US`)** support.

> **Project Status: Phase 0 — Product Definition & Planning**  
> Application code has not been created yet. This repository currently contains the Phase 0 product specification, roadmap, and architectural decision log.

---

## Target Platforms (Planned)

- **Android (Primary):** Flutter + Dart
- **Web / PWA (Desktop & Browser):** React + TypeScript

Both clients are planned to operate locally and offline with zero mandatory cloud services, sharing a unified cryptographic specification and portable `.lvault` encrypted backup format.

---

## Phase 0 Documentation

| Document | English | فارسی |
|---|---|---|
| **Product Requirements Document (PRD)** | [docs/en/PRD.md](docs/en/PRD.md) | [docs/fa/PRD.md](docs/fa/PRD.md) |
| **Development Roadmap** | [docs/en/ROADMAP.md](docs/en/ROADMAP.md) | [docs/fa/ROADMAP.md](docs/fa/ROADMAP.md) |
| **Product & Architectural Decisions** | [docs/en/PRODUCT_DECISIONS.md](docs/en/PRODUCT_DECISIONS.md) | [docs/fa/PRODUCT_DECISIONS.md](docs/fa/PRODUCT_DECISIONS.md) |

---

## Core Design Principles

- **Privacy & Ownership First:** Local encryption at rest, zero telemetry, zero mandatory backend, and portable open exports.
- **Bilingual From Day One:** Full RTL/LTR & BiDi support, dual Jalali (Solar Hijri) and Gregorian calendars, and normalized Persian/English search.
- **Engineering Discipline:** Solve user problems before picking technologies; keep Phase 1 specifications and cross-platform test vectors ahead of UI expansion.
