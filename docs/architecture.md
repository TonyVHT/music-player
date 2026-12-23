# Architecture & Technical Decisions

This document records MusicFlow's architectural decisions, pinned technical stack, equalizer DSP specification, and mandatory audio engine validation spike.

---

## Core Design Decisions

| Area | Decision | Rationale |
| :--- | :--- | :--- |
| **Framework** | Flutter (pinned baseline below) | Single codebase for Android and iOS. |
| **State & DI** | Riverpod | Reactive state, compile-time verified dependencies, and straightforward unit testing. |
| **Local Database** | Drift (SQLite) | Type-safe reactive queries with schema migrations. Persists library, playlists, favorites, history, playback queue, and EQ presets. |
| **Audio Engine** | `mpv_audio_kit` with bundled LGPL `libmpv` (subject to prototype validation) | Identical DSP filter chain on Android and iOS plus media session APIs. Must pass the validation spike before full build-out. |
| **Engine Boundary** | Custom `AudioEngine` interface | Decouples the app from the underlying package so the engine can be swapped without rewriting domain or UI layers. |
| **License** | `GPL-3.0-or-later` | Guarantees corresponding source availability on redistribution while preserving authorship notices. |
| **iOS File Storage** | App-owned copy referenced by **relative path** | Absolute iOS sandbox container paths can change across app updates. |

---

## Pinned Technical Baseline

Latest stable versions verified on **December 22, 2026** (no beta, dev, or release-candidate builds). This is the proposed baseline to implement and verify; no app binary has been compiled with this combination yet. All links point to exact versions rather than mutable `latest` tags.

| Component | Baseline Version | License | Purpose |
| :--- | :--- | :--- | :--- |
| [Flutter](https://github.com/flutter/flutter/releases/tag/3.50.4) | **3.50.4** (stable) | BSD-3-Clause for Flutter; retain component notices | UI and build toolchain. Use bundled Dart SDK (`>=3.12.0 <4.0.0`). |
| [flutter_riverpod](https://pub.dev/packages/flutter_riverpod/versions/3.5.0) | **3.5.0** | MIT | State management and dependency injection (start without codegen API). |
| [drift](https://pub.dev/packages/drift/versions/2.36.0) | **2.36.0** | MIT | Library and state persistence. |
| [drift_dev](https://pub.dev/packages/drift_dev/versions/2.36.0) | **2.36.0** | MIT | Dev-time code generation. |
| [sqlite3 (Dart)](https://pub.dev/packages/sqlite3/versions/3.9.3) | **3.9.3** | MIT for package; SQLite core is public domain | Native SQLite bindings. Also inventory exact bundled SQLite binary version. |
| [mpv_audio_kit](https://pub.dev/packages/mpv_audio_kit/versions/0.9.0) | **0.9.0** | BSD-3-Clause for wrapper; **LGPL-3.0-or-later** for bundled `libmpv` and component notices | Playback, metadata, DSP effects, and media controls. Requires Flutter `>=3.41.0` and Dart `^3.10.0`. |

### Dependency Governance Notes

- MIT and BSD licenses of third-party dependencies **are preserved**; project GPL does not overwrite third-party notices or ownership.
- Use the **LGPL** `libmpv` binary shipped by `mpv_audio_kit` without enabling the GPL Rubber Band build (unneeded here). Both LGPLv3 and GPLv3 are open source; this simply avoids unnecessary components. See [mpv_audio_kit licenses](https://pub.dev/packages/mpv_audio_kit/versions/0.9.0#licenses).
- Pin direct versions in `pubspec.yaml`, commit `pubspec.lock`, and log exact Flutter version/commit in CI.
- Android storage access uses `MediaStore` and `content://` URIs; iOS uses the system document picker. Custom platform channels may be used if no maintained package meets requirements.
- Before approving a baseline, CI must resolve dependencies, run codegen, static analysis, tests, and build a release AAB. Exact identifiers and sources of all packaged native binaries must be recorded (since `pubspec.lock` alone does not capture native binary provenance).

---

## Equalizer DSP Specification

- **Format:** Floating-point PCM at **48 kHz**.
- **Filter Topology:** 10 cascaded peaking EQ filters with **Q = √2** at **31, 62, 125, 250, 500 Hz; 1, 2, 4, 8, 16 kHz**, applying identical gains to both channels.
- **Range & Step:** `−12.0` to `+12.0 dB` in `0.5 dB` steps.
- **Cross-Platform Parity:** Both Android and iOS run this exact `libmpv`/FFmpeg filter chain. Resampling and hardware output conversion occur outside the digital parity comparison in `NFR-11`.
- **Smoothing:** Gain transitions are smoothed to meet the `≤ 200 ms` latency limit without clicks or dropouts (`NFR-11`).
- **Preamp & Limiter:** Governed by `BR-12` (Preamp `−12` to `0 dB` in `0.5 dB` steps, auto-preamp `−max(0, g1..g10)`, output limiter ceiling `−1 dBFS`, `5 ms` attack, `50 ms` release, auto makeup gain off). Output limiting prevents digital clipping from band summation; it does not repair clipping already baked into the source file or introduced by output hardware.
- **Custom Preset Payload:** Persists the 10 band gains, auto/manual preamp mode, and manual preamp value. The master EQ enable toggle is independent of presets and persisted separately (`BR-10`).

### Built-in Preset Gains (dB)

These gains are product decisions independent of device-vendor presets:

| Preset | 31 Hz | 62 Hz | 125 Hz | 250 Hz | 500 Hz | 1 kHz | 2 kHz | 4 kHz | 8 kHz | 16 kHz |
| :--- | ---: | ---: | ---: | ---: | ---: | ---: | ---: | ---: | ---: | ---: |
| **Flat** | 0 | 0 | 0 | 0 | 0 | 0 | 0 | 0 | 0 | 0 |
| **Rock** | 4 | 3 | 2 | 0 | −2 | −1 | 1 | 3 | 4 | 3 |
| **Pop** | −1 | 1 | 2 | 3 | 2 | 0 | −1 | −1 | 1 | 2 |
| **Jazz** | 3 | 2 | 1 | 0 | −1 | 0 | 1 | 2 | 3 | 2 |
| **Classical** | 2 | 1 | 0 | 0 | −1 | −1 | 0 | 1 | 2 | 3 |
| **Electronic** | 5 | 4 | 2 | 0 | −2 | −1 | 1 | 2 | 4 | 4 |
| **Hip-hop** | 5 | 4 | 3 | 1 | 0 | −1 | 0 | 1 | 2 | 1 |
| **Bass Boost** | 6 | 5 | 4 | 2 | 0 | 0 | 0 | 0 | 0 | 0 |
| **Treble Boost** | 0 | 0 | 0 | 0 | 0 | 1 | 2 | 4 | 5 | 6 |
| **Vocal** | −3 | −2 | −1 | 0 | 2 | 4 | 4 | 2 | 0 | −2 |

---

## Audio Engine Validation Spike

Because the 10-band equalizer drives the audio engine choice, the engine **must be validated via prototype before building the rest of the app** (`SPIKE-01`). The prototype must prove all 7 criteria on both reference devices ([nfr.md](./nfr.md#performance-benchmark-protocol)):

1. All 10 EQ bands adjusting live with no clicks or dropouts.
2. Background playback with screen locked and system/notification/Bluetooth media controls.
3. Accurate pause/resume behavior across phone calls and headset disconnection.
4. Compliance with `NFR-01` (start latency), `NFR-03` (scroll/memory), and `NFR-11` (EQ latency, parity, limiter).
5. Paused session restoration, missing-file reconciliation, and cancellation of auto-resume when headphones disconnect during a call.
6. Release AAB build with 16 KB page-size compatibility across all native libraries and minimal permissions (`NFR-09`, `NFR-13`).
7. Full license compliance for `mpv_audio_kit`, bundled `libmpv`, and FFmpeg subcomponents: legal texts, corresponding source availability, and ability to rebuild with a swapped library and own signing key.

### Fallback Policy

**If the spike fails**, `mpv_audio_kit` is blocked and an alternative prototype must be evaluated behind `AudioEngine` using the same DSP chain and requirements. Android's built-in system `Equalizer` is **not** adopted automatically because its band count and frequencies are vendor-dependent and cannot guarantee the 10-band specification. Any change to bands, latency, or target platforms requires updating the specification and test suite before approval.
