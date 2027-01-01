# Architecture & Technical Decisions

This document defines component responsibilities, the proposed dependency baseline, the equalizer signal chain, and the experiment required to adopt the audio engine. Development follows [coding-standards.md](coding-standards.md); verification follows [testing-strategy.md](testing-strategy.md).

---

## Core Design Decisions

| Area | Decision | Rationale |
| :--- | :--- | :--- |
| **Framework** | Flutter (pinned baseline below) | Single codebase for Android and iOS. |
| **State & DI** | Root `ProviderScope`, Riverpod providers/controllers; no code generation initially | Manage application state and inject replaceable audio, preferences, ads/consent, and update services. |
| **Local Database** | Drift (SQLite) | Type-safe reactive queries with schema migrations. Persists library, playlists, favorites, history, playback queue, and EQ presets. |
| **Audio Engine** | `mpv_audio_kit` with bundled LGPL `libmpv` (subject to prototype validation) | Identical DSP filter chain on Android and iOS plus media session APIs. Must pass the validation spike before full build-out. |
| **Engine Boundary** | Custom `AudioEngine` interface | Decouples the app from the underlying package so the engine can be swapped without rewriting domain or UI layers. |
| **License** | `GPL-3.0-or-later` | Guarantees corresponding source availability on redistribution while preserving authorship notices. |
| **iOS File Storage** | App-owned copy referenced by **relative path** | Absolute iOS sandbox container paths can change across app updates. |

---

## Component Boundaries

Organize features under `lib/features/<feature>/` with `presentation/`, `application/`, `domain/`, and `data/` directories as needed. Keep shared contracts, failures, and infrastructure under `lib/core/`, and startup, routing, and dependency assembly under `lib/app/`. Do not create empty layers just to match this layout.

| Component | Responsibility | Dependencies |
| :--- | :--- | :--- |
| Presentation | Widgets, navigation, accessible labels, and localized output | Application controllers and immutable view state |
| Application | Riverpod controllers; coordinate user actions and playback lifecycle | Domain contracts and rules |
| Domain | Entities, value validation, playback policies, repository and engine contracts | Dart only; no Flutter, Drift, or player package imports |
| Data repositories | Implement domain contracts, enforce persistence invariants, and coordinate storage operations | Domain, Drift DAOs, and platform adapters |
| Platform adapters | MediaStore, iOS document access, native media session, and libmpv integration | Platform APIs and the contracts they implement |

Repositories own persisted entities; the playback coordinator owns the active queue, playback state, and snapshot schedule. A single app-scoped `AudioEngine` adapter owns the player and media-session resources. The coordinator routes screen, lock-screen, and headset commands through the same policies (`BR-17`). Screens subscribe to state; they do not create or dispose the playback session.

Application code depends on contracts and receives implementations through Riverpod providers assembled at startup. Repositories do not import widgets or other feature repositories. Put operations spanning repositories in an application service. Add domain use-case classes only when shared or complex rules need them. See the [Flutter architecture guidance](https://docs.flutter.dev/app-architecture/recommendations).

Drift is accessed through DAOs and repositories. Export schema snapshots for every schema version and preserve user data on upgrade. `PersistenceController` (`lib/app/persistence.dart`) restores the saved state before the interface accepts input and stores later changes; feature controllers stay synchronous and unaware of storage. If saved data cannot be read, the app reports it and writes nothing over it. The import service journals filesystem work before copying and recovers incomplete imports before exposing the library. Reconciliation must distinguish unavailable storage from confirmed deletion (`BR-13` through `BR-16`). Android backups are disabled because they would upload the library and history (`NFR-08`).

System controls and background playback use the media session of `mpv_audio_kit`, which runs Android's foreground service, requests audio focus, and handles calls. `MpvAudioEngine` exposes it as `AudioEngineSystemControls`; `nowPlayingProvider` publishes the current track and its cover, and `PlaybackSessionController` applies the commands. The package applies play, pause, and seeking to the open source by itself, so the coordinator only decides when another source must play. Two gaps are covered by the app:

- The package stops watching headphones while paused, so it would resume through the phone's speaker if they were disconnected during a call. `AudioOutputEvents.kt` reports the disconnection and the coordinator cancels the resumption.
- On the first screen, Flutter answers Back by finishing the activity, which stops the engine. `MainActivity` moves the app to the background instead.

Three presses of a wired headset button reach the package as Next followed by a pause, and it offers no way to replace that. The app does not guess the gesture from the timing, because unplugging a headset can produce false presses.

A single-button press pauses or resumes. iOS reports it as a toggle, which the coordinator resolves from the requested playback, even while a track opens. Android resolves it before the app does, from the state the engine reports, so a press in the brief moment in which a track opens arrives as play and is honored as one.

Android discovery reads MediaStore in pages through `MusicIndex.kt`, on a background task queue, and never opens the files. `LibraryScanner` probes the new and changed ones with the engine (see [Native Audio Formats](#native-audio-formats)) and stages every page in `scanned_tracks`; `DriftTrackScanRepository` then applies the whole scan in one transaction, so a canceled or failed one changes nothing:

- `tracks` stores the codec and container found in each file together with its revision, made of the size and modification date that MediaStore reports. A rescan does not open a file whose path and revision have not changed.
- A new file that the engine cannot decode is left out and counted in the result; later scans try it again. A stored track whose file becomes unreadable keeps its references (`BR-16`) and is checked in every scan.
- A track keeps its ID while its volume and media ID match. When the system rebuilds its index (`MediaStore.getVersion` changes) and reassigns those IDs, tracks are matched once by their path in the volume.
- Removals are confirmed only for volumes that were mounted, with the same index version, before and after the scan, and while the system was not indexing.
- After the commit, `LibraryController.replaceTracks` drops references to missing tracks and emptied albums, and the playback coordinator selects the next available entry at `0:00`, paused.

MediaStore supplies the tags, with known gaps. Before Android 11 it has no album artist, so `BR-08` falls back to the track artist. It reports the folder name for a missing album without saying so, which `AndroidMusicSource` detects only for files without an artist or placed directly in a shared folder such as `Music`. Files whose duration MediaStore cannot read are skipped because the 30-second rule cannot be checked; on the Android 9 emulator this affected a 192 kHz FLAC file, and that version did not index ALAC or `.opus` files at all. Engine probing would recover the former. Alarm sounds are excluded with ringtones and notifications.

Covers in audio files are read on demand and never stored by the app. Images chosen by the Listener are stored in the `cover_images` table, so an image and the choice that uses it are saved and deleted by the same database. `CoverArt` asks `ArtworkSource` for the size it needs, rounded up to a few steps so that similar widgets share one image. Flutter's image cache keeps up to 48 MiB, including the fact that a track has no cover, and `Image` waits while a list scrolls fast. A finished scan advances `artworkRevisionProvider`, which reads the covers again. On Android, `ArtworkReader.kt` uses three threads and returns pixels:

- Up to 320 px, from Android 10, it prefers the system's thumbnails, which are stored on disk and also use images next to the file.
- Larger covers, and every cover before Android 10, come from the picture embedded in the file. Before Android 10, images next to the file are not used.
- `CoverBitmaps.sampleSize` limits the decoded size on both sides, because a small file can hold a picture a million pixels long.

Generate localizations from `app_en.arb` and `app_es.arb`. Persist the locale preference independently of translated labels, and store stable keys for built-in presets and missing metadata. Runtime translations never become database identity keys (`BR-18`).

---

## Pinned Technical Baseline

The versions below were selected on **December 22, 2026** as a proposed stable baseline. They have not been resolved or compiled together. Exact-version links document the proposal; adoption requires the builds and device evidence below. A newer release does not automatically change this baseline.

| Component | Baseline Version | License | Purpose |
| :--- | :--- | :--- | :--- |
| [Flutter](https://github.com/flutter/flutter/releases/tag/3.50.4) | **3.50.4** (stable) | BSD-3-Clause for Flutter; retain component notices | UI and build toolchain. Use bundled Dart SDK (`>=3.12.0 <4.0.0`). |
| [flutter_riverpod](https://pub.dev/packages/flutter_riverpod/versions/3.5.0) | **3.5.0** | MIT | State management and dependency injection (start without codegen API). |
| [drift](https://pub.dev/packages/drift/versions/2.36.0) | **2.36.0** | MIT | Library and state persistence. |
| [drift_dev](https://pub.dev/packages/drift_dev/versions/2.36.0) | **2.36.0** | MIT | Dev-time code generation. |
| [sqlite3 (Dart)](https://pub.dev/packages/sqlite3/versions/3.9.4) | **3.9.4** | MIT for package; SQLite core is public domain | Native SQLite bindings. Also inventory exact bundled SQLite binary version. |
| [path_provider](https://pub.dev/packages/path_provider/versions/2.1.7) | **2.1.7** | BSD-3-Clause | Locate the app-private directory holding the database. |
| [build_runner](https://pub.dev/packages/build_runner/versions/2.17.2) | **2.17.2** | BSD-3-Clause | Dev-time execution of Drift code generation. |
| [mpv_audio_kit](https://pub.dev/packages/mpv_audio_kit/versions/0.9.0) | **0.9.0** | BSD-3-Clause for wrapper; **LGPL-3.0-or-later** for bundled `libmpv` and component notices | Playback, metadata, DSP effects, and media controls. Requires Flutter `>=3.41.0` and Dart `^3.10.0`. |

### Dependency Governance Notes

- MIT and BSD licenses of third-party dependencies **are preserved**; project GPL does not overwrite third-party notices or ownership.
- Use the **LGPL** `libmpv` binary shipped by `mpv_audio_kit` without enabling the GPL Rubber Band build (unneeded here). Both LGPLv3 and GPLv3 are open source; this simply avoids unnecessary components. See [mpv_audio_kit licenses](https://pub.dev/packages/mpv_audio_kit/versions/0.9.0#licenses).
- Pin direct versions in `pubspec.yaml`, commit `pubspec.lock`, and log exact Flutter version/commit in CI.
- Android storage access uses `MediaStore` and `content://` URIs; iOS uses the system document picker. Custom platform channels may be used if no maintained package meets requirements.
- Select and pin compatible versions of `build_runner`, `flutter_lints`, and any Unicode, file-picker, or permission dependencies during initialization. Record their licenses and avoid adding packages when the SDK already provides the required behavior.
- Before approving a baseline, CI must resolve dependencies, run codegen/localization generation, static analysis, tests, a release AAB build, and an unsigned iOS release build on macOS. Record the bundled Dart SDK, Xcode and native build tools, and the identifiers and sources of all packaged native binaries; `pubspec.lock` alone does not capture their provenance.

---

## Online Services and Startup

The [advertising and update specification](network-and-services.md) defines service interfaces and failure policies. Keep `main()` focused on binding initialization, dependency assembly, and `ProviderScope`/app startup. Controllers/services own asynchronous startup work; network operations do not block the first usable screen.

Use separate interfaces for consent/banner eligibility and `UpdateRepository`; inject SDK adapters, HTTP client, clock, platform/channel configuration, and URL opener through Riverpod. Audio, preferences, ads, and updates have independent lifecycles. Domain models stay Dart-only. Test providers through isolated overrides.

The proposed `google_mobile_ads` plugin and native/UMP SDKs are pending version and license review. Choose the HTTP/package-info/link-opening adapters during implementation and pin approved versions; this document does not install or approve them. The update feed URL remains pending, with a no-request `notConfigured` state.

---

## Native Audio Formats

Use the existing `mpv_audio_kit` decoder and container support for local music, including lossless FLAC/ALAC and PCM WAV. The [format matrix](audio-formats.md#format-matrix) lists the families and profiles to validate against the exact bundled binaries. Do not add another codec package, a custom codec build, or a transcoding path to satisfy the matrix.

`MpvAudioProbe` checks the codec and container before a file is indexed: it opens the file paused and waits until the engine has decoded its first samples. It uses a player of its own, without an output device or media session, created for each scan, so probing never starts audible playback or replaces the active queue. `restrictToLocalFiles` keeps the probe and the playback engine from opening what a playlist, cue sheet, or manifest named like a song refers to, on the network or on the device (`BR-19`). Android scanning probes the files whose extension belongs to the format matrix and takes their tags from MediaStore. The iOS import must probe its copies in the same way. Android discovery considers MediaStore audio entries across formats; the iOS picker and folder importer use the native audio format set. File extension and MIME are discovery hints, not decoder validation.

Record decoder availability per native artifact during `SPIKE-01` and repeat the matrix on engine/native dependency changes. Upstream FFmpeg capabilities do not establish what the shipped build contains. Any absent format/profile is a documented baseline limitation; revise the support list and test corpus before release rather than introducing an extra decoder.

---

## Equalizer DSP Specification

- **Processing Format:** The enabled EQ chain uses 64-bit floating-point PCM at the **rate of the file**, from 44.1 to 384 kHz. Only files below 44.1 kHz are resampled, because the highest bands do not fit in them.
- **Bypass & Output:** The app asks for 32-bit floating-point output, which holds 24-bit samples; Android's `audiotrack` would otherwise reduce them to 16 bits. That output plays at most at the native rate of the device, usually 48 kHz. Do not force a fixed sample rate from app settings. Let libmpv, the OS, and the device negotiate output; native-rate hardware output and bit-perfect playback are not guaranteed. Enabling EQ does not re-encode the source or change the stored file.
- **Filter Topology:** 10 cascaded second-order filters, by default peaking with **Q = 1.41** at **31, 62, 125, 250, 500 Hz; 1, 2, 4, 8, 16 kHz**, identical for both channels. The Listener can tune the frequency and Q of each one and turn the first and last into shelves. `equalizer_response.dart` computes the same curve for the chart, at the rate of the open file (48 kHz before any opens), and for the automatic preamp, at the least favorable rate: the shape of the highest bands depends on it.
- **Range & Step:** `−12.0` to `+12.0 dB` in `0.5 dB` steps, or `0.1 dB` when tuning a band.
- **Cross-Platform Parity:** Both Android and iOS run this exact `libmpv`/FFmpeg filter chain. Resampling and hardware output conversion occur outside the digital parity comparison in `NFR-11`.
- **Smoothing:** `MpvEqualizer` keeps a fixed chain and changes its parameters in ten steps over 150 ms, because adding or removing a filter interrupts the audio. The filters use direct form I, the structure that measured the least noise while changing, and the preamp is a first-order shelf from 1 Hz, which changes gain without a step in the signal. The engine applies a step between two decoded blocks, so large blocks (up to 93 ms in FLAC) make transitions coarser.
- **Preamp & Limiter:** Governed by `BR-12` (Preamp `−24` to `0 dB` in `0.5 dB` steps, auto-preamp from the combined curve, output limiter ceiling `−1 dBFS`, `5 ms` attack, `50 ms` release, auto makeup gain off). Output limiting prevents digital clipping from band summation; it does not repair clipping already baked into the source file or introduced by output hardware.
- **Custom Preset Payload:** Persists the gain, frequency, Q, and shelf of the 10 bands, auto/manual preamp mode, and manual preamp value. The master EQ enable toggle is independent of presets and persisted separately (`BR-10`).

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

`SPIKE-01` evaluates the proposed engine behind `AudioEngine` in a minimal test harness. Allow **five working days (up to 40 hours of implementation and investigation)**. Missing hardware or build access is recorded as a blocker. At the limit, record pass, fail, or inconclusive with evidence; do not silently extend the experiment.

This gates adoption of the engine and features that depend on it. Documentation, repository setup, data modeling, and independent features may proceed. A production library browser, playlists, and database recovery are not prerequisites for the experiment.

On both reference devices in [nfr.md](nfr.md#performance-benchmark-protocol), verify:

1. Playback and seek for each family in [audio-formats.md](audio-formats.md#format-matrix), using only the bundled decoders; include 16-bit/44.1 kHz and 24-bit/192 kHz lossless boundaries, container-specific tags, all 10 live EQ bands, digital parity, and limiter behavior (`NFR-05`, `NFR-11`). Record source/output parameters and mixed-rate bypass transitions separately.
2. Background and screen-locked playback with system, wired-headset, and Bluetooth controls.
3. Transient/permanent interruptions and cancellation of auto-resume after manual pause or headphone disconnection during a call.
4. Playback latency (`NFR-01`), opening at a requested position while paused, and local source access through Android `content://` and iOS app-owned paths.
5. Release AAB and unsigned iOS release builds, minimal permissions, and installation/playback in an additional Android 16 KB page-size environment. The Android 13 reference phone alone cannot establish 16 KB compatibility.
6. The actual bundled components, license texts, corresponding sources, and a documented way to rebuild with a replaced library and the contributor's own signing key.

Deliver a short report with the commit, dependency/native revisions, native decoder/container inventory, devices, fixture IDs, commands, measurements, unsupported profiles, failures, and adoption decision. Keep legal audio fixtures and the test harness reproducible. Untested items remain open.

Full 5,000-track scrolling and memory benchmarks (`NFR-03`), database-backed restoration, migration, import recovery, and final distribution audits are product/release checks in [testing-strategy.md](testing-strategy.md). Passing the experiment does not mark those checks complete.

### Fallback Policy

**If the spike fails**, `mpv_audio_kit` is blocked and an alternative prototype must be evaluated behind `AudioEngine` using the same DSP chain and requirements. Android's built-in system `Equalizer` is **not** adopted automatically because its band count and frequencies are vendor-dependent and cannot guarantee the 10-band specification. Any change to bands, latency, or target platforms requires updating the specification and test suite before approval.
