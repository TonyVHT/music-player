# MusicXFlow — Project Specification

- **Product Name:** MusicXFlow (Local Music Player)
- **Package ID:** `com.tonyvht.MusicXFlow`
- **Target Platforms:** Android & iOS (initial store release on Google Play; App Store distribution conditional on license resolution — see [release-and-licensing.md](./release-and-licensing.md))
- **Author:** Tony Villegas Hurtado
- **License:** GNU GPL v3 or later (`GPL-3.0-or-later`, copyleft open source)
- **Specification Version:** 1.4
- **Date:** December 23, 2026
- **Status:** Specification; implementation and device validation pending
- **Interface Languages:** English (`en`) and Spanish (`es`)
- **Development Language:** English for code, identifiers, comments, tests, and developer documentation

---

## Product Vision

MusicXFlow is an offline-first music player for audio files already stored on the user's phone. It requires no account, no internet connection, and transmits no telemetry or user data to any server. Users open the app, find their music neatly organized, play it reliably in the background, and shape the sound with a 10-band equalizer.

MusicXFlow is **open source**: anyone can inspect how it works, use the code, and propose improvements. Anyone who redistributes the app—modified or unmodified, including via Google Play—must comply with the GPL: provide the corresponding source code, preserve copyright and license notices, and document any modifications.

This specification describes the **release version** of the product. Everything in scope must be implemented and verified before publishing.

### Primary Actor

There is a single primary actor: the **Listener** — a person who has local audio files stored on their phone and wants to browse, organize, and play them.

The app uses formats decoded by the bundled `mpv_audio_kit` engine, including lossless music. The [format matrix](audio-formats.md) defines discovery, metadata, quality parameters, and the validation required for the packaged binaries. No additional codec engine or file conversion is planned.

---

## Documentation Structure

Each document owns a different part of the specification. Update related rules, stories, and checks together when behavior changes.

| Document | Purpose | Identifier Prefix |
| :--- | :--- | :--- |
| [business-rules.md](./business-rules.md) | Domain rules, file lifecycle, playback behavior, and localization | `BR-01` – `BR-18` |
| [nfr.md](./nfr.md) | Measurable quality requirements and benchmark protocol | `NFR-01` – `NFR-14` |
| [definition-of-done.md](./definition-of-done.md) | Global quality gates per User Story, DSP/Audio, and Release | Checklist |
| [use-cases.md](./use-cases.md) | Use case catalog and traceability | `UC-01` – `UC-17` |
| [user-stories.md](./user-stories.md) | Backlog and acceptance scenarios | `US-01` – `US-28` |
| [architecture.md](./architecture.md) | Component boundaries, proposed dependencies, DSP, and engine prototype | Technical |
| [audio-formats.md](./audio-formats.md) | Native format matrix, metadata, lossless sources, output policy, and mixed-format corpus | `NFR-05` / Audio |
| [coding-standards.md](./coding-standards.md) | Language, naming, formatting, errors, resource ownership, and localization | Development |
| [testing-strategy.md](./testing-strategy.md) | Test scope, coverage calculation, migrations, devices, and CI | Verification |
| [release-and-licensing.md](./release-and-licensing.md) | GPLv3 compliance, Google Play 16 KB/SDK/manifest rules, iOS store note, public repo checklist | Policy |

See the repository [README](../README.md), [contribution guide](../CONTRIBUTING.md), and [license](../LICENSE) for project status and participation.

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
- Formats requiring additional decoders, custom codec builds, or file conversion beyond the bundled engine.
- Audio tag editing and synchronized lyrics.
- Dedicated bit-perfect/exclusive-output modes and guaranteed high-resolution device output.
- Android Auto and Apple CarPlay.
- Per-track or per-headset equalizer profiles.
