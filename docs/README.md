# MusicFlow — Product Specification Index

- **Product Name:** MusicFlow (Local Music Player)
- **Package ID:** `com.tonyvht.musicflow`
- **Target Platforms:** Android & iOS (initial store release on Google Play; App Store distribution conditional on license resolution — see [release-and-licensing.md](./release-and-licensing.md))
- **Author:** Tony Villegas Hurtado
- **License:** GNU GPL v3 or later (`GPL-3.0-or-later`, copyleft open source)
- **Specification Version:** 1.2
- **Date:** December 22, 2026

---

## Product Vision

MusicFlow is an offline-first music player for audio files already stored on the user's phone. It requires no account, no internet connection, and transmits no telemetry or user data to any server. Users open the app, find their music neatly organized, play it reliably in the background, and shape the sound with a 10-band equalizer.

MusicFlow is **open source**: anyone can inspect how it works, use the code, and propose improvements. Anyone who redistributes the app—modified or unmodified, including via Google Play—must comply with the GPL: provide the corresponding source code, preserve copyright and license notices, and document any modifications.

This specification describes the **release version** of the product. Everything in scope must be implemented and verified before publishing.

### Primary Actor

There is a single primary actor: the **Listener** — a person who has MP3 files stored on their phone and wants to browse, organize, and play them.

---

## Documentation Structure

This documentation follows modular requirements engineering practices (Wiegers & Beatty *Software Requirements*, Cockburn *Writing Effective Use Cases*, Cohn *User Stories Applied*, ISO/IEC 25010, and Scrum Definition of Done):

| Document | Purpose | Identifier Prefix |
| :--- | :--- | :--- |
| [business-rules.md](./business-rules.md) | Atomic domain policies, invariants, and calculations | `BR-01` – `BR-13` |
| [nfr.md](./nfr.md) | Non-functional requirements (ISO/IEC 25010) and benchmark protocol | `NFR-01` – `NFR-13` |
| [definition-of-done.md](./definition-of-done.md) | Global quality gates per User Story, DSP/Audio, and Release | Checklist |
| [use-cases.md](./use-cases.md) | User-goal level use cases and traceability matrix | `UC-01` – `UC-16` |
| [user-stories.md](./user-stories.md) | INVEST product backlog with Gherkin acceptance criteria (GitHub Issues ready) | `US-01` – `US-27` |
| [architecture.md](./architecture.md) | Stack decisions, pinned versions, EQ DSP specification, and audio engine validation spike | `ADR` / Technical |
| [release-and-licensing.md](./release-and-licensing.md) | GPLv3 compliance, Google Play 16 KB/SDK/manifest rules, iOS store note, public repo checklist | Policy |

---

## ID Naming Conventions

To maintain clear end-to-end traceability between documentation, GitHub Issues, pull requests, and tests:

- **`BR-XX`** — Business Rule (domain invariant or calculation)
- **`NFR-XX`** — Non-Functional Requirement (quality attribute with verifiable fit criterion)
- **`UC-XX`** — Use Case (user-goal level, active verb-phrase naming)
- **`US-XX`** — User Story (vertical slice in GitHub Issues, referencing `UC-*`, `BR-*`, and `NFR-*`)
- **`SPIKE-XX`** — Time-boxed technical validation spike

---

## Out of Scope

The following capabilities are explicitly excluded from this release:

- Cloud streaming or cloud library synchronization.
- User accounts or profiles.
- DRM-protected audio files.
- Audio formats other than MP3.
- ID3 tag editing and synchronized lyrics.
- Android Auto and Apple CarPlay.
- Per-track or per-headset equalizer profiles.
