# MusicXFlow — Project Specification

- **Product Name:** MusicXFlow (Local Music Player)
- **Package ID:** `com.tonyvht.musixflow`
- **Target Platforms:** Android & iOS (initial store release on Google Play; App Store distribution conditional on license resolution — see [release-and-licensing.md](./release-and-licensing.md))
- **Author:** Tony Villegas Hurtado
- **License:** GNU GPL v3 or later (`GPL-3.0-or-later`, copyleft open source)
- **Specification Version:** 1.5
- **Date:** December 24, 2026
- **Status:** Prototype interface integrated; Android music discovery and artwork, background playback, and equalizer implemented; iOS import and device validation pending
- **Interface Languages:** English (`en`) and Spanish (`es`)
- **Development Language:** English for code, identifiers, comments, tests, and developer documentation

---

## Product Vision

MusicXFlow is an offline-first music player for audio files already stored on the user's phone. No account is required. Local playback and library features work without a connection; banners, consent, and JSON update checks use the network. The app does not upload local audio, metadata, or library activity. Advertising SDK collection and hosting logs must be disclosed accurately under [network-and-services.md](network-and-services.md). Users open the app, find their music neatly organized, play it reliably in the background, and shape the sound with a 10-band equalizer.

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
| [business-rules.md](./business-rules.md) | Domain rules, file lifecycle, playback behavior, and localization | `BR-01` – `BR-21` |
| [nfr.md](./nfr.md) | Measurable quality requirements and benchmark protocol | `NFR-01` – `NFR-16` |
| [definition-of-done.md](./definition-of-done.md) | Global quality gates per User Story, DSP/Audio, and Release | Checklist |
| [use-cases.md](./use-cases.md) | Use case catalog and traceability | `UC-01` – `UC-20` |
| [user-stories.md](./user-stories.md) | Backlog and acceptance scenarios | `US-01` – `US-31` |
| [architecture.md](./architecture.md) | Component boundaries, proposed dependencies, DSP, and engine prototype | Technical |
| [network-and-services.md](./network-and-services.md) | Banner placements, consent, network boundaries, Riverpod startup, and JSON update contract | `BR-19` – `BR-21` |
| [audio-formats.md](./audio-formats.md) | Native format matrix, metadata, lossless sources, output policy, and mixed-format corpus | `NFR-05` / Audio |
| [coding-standards.md](./coding-standards.md) | Language, naming, formatting, errors, resource ownership, and localization | Development |
| [testing-strategy.md](./testing-strategy.md) | Test scope, coverage calculation, migrations, devices, and CI | Verification |
| [interface-integration.md](./interface-integration.md) | Integrated prototype screens, interaction checks, and remaining service integrations | Implementation status |
| [verification/interface-2026-12.md](./verification/interface-2026-12.md) | Historical host verification records and their limitations | Verification history |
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
- Interstitial, app-open, rewarded, and audio/video-ad placements.
- Purchases, subscriptions, and in-app review prompts.
- Remote code delivery, direct APK installation, and mandatory update gates.
- DRM-protected audio files.
- Formats requiring additional decoders, custom codec builds, or file conversion beyond the bundled engine.
- Audio tag editing and synchronized lyrics.
- Dedicated bit-perfect/exclusive-output modes and guaranteed high-resolution device output.
- Android Auto and Apple CarPlay.
- Per-track or per-headset equalizer profiles.
