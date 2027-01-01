# Non-Functional Requirements (NFR)

These requirements define measurable release criteria. Test scope, coverage calculation, and CI checks are in [testing-strategy.md](testing-strategy.md).

---

## Performance Benchmark Protocol

All performance measurements (`NFR-01`, `NFR-02`, `NFR-03`, `NFR-11`, and the timing checks in `NFR-14`) follow this protocol. These are release targets, not measurements already achieved:

- **Fixed Test Corpus:** **5,000 local audio files** spanning the lossless and compressed families, rate/depth boundaries, and metadata cases in [audio-formats.md](audio-formats.md#test-library). The versioned manifest records provenance, redistribution terms, file paths, sizes, durations, SHA-256 hashes, codec/container, sample rate, meaningful source bit depth, channels, and expected tags/artwork.
- **Precondition:** The library is already indexed; initial library scan time is measured separately and excluded from cold-start time.
- **Reference Hardware:**
  - **Android:** Samsung Galaxy A13 (`SM-A135F`, 4 GB RAM variant) running Android 13.
  - **iOS:** iPhone SE (3rd generation) running iOS 16.
  - Before capturing the first baseline, the test report must record exact OS version/build, free storage, app version, Flutter version, and audio engine version. These remain fixed for comparison. If reference hardware is unavailable, update this document before establishing a baseline.
- **Test Conditions:**
  - Latencies and memory are measured in **release** mode; frame timings are measured in **profile** mode.
  - Battery > 50%, power-saving mode off, display at 60 Hz, no other apps playing audio.
  - Audio latencies use the built-in speaker/output; Bluetooth is functionally verified separately.
  - Equalizer tests run both with EQ **off** and EQ **on (Rock preset)**; both states must pass.
  - Repeat startup, playback, and scrolling benchmarks with banners unavailable/offline and with a visible test banner in the approved consent state. Consent/ad/update network requests cannot extend the startup critical path.

---

## Quality Attributes Catalog

### 1. Performance Efficiency

| ID | Quality Attribute | Requirement | Fit Criterion (Verification) |
| :--- | :--- | :--- | :--- |
| **NFR-01** | Playback Start Latency | A track begins audible playback in **≤ 1 second** from tap. | 20 distinct track selections from the fixed mixed-format corpus with engine ready, covering every format family and including 24-bit/192 kHz lossless sources. Measure tap-to-first-audible-output for all 20; **every** trial must be ≤ 1 s. |
| **NFR-02** | Cold Start Time | The library screen is visible and usable in **≤ 2 seconds** on a cold launch. | 10 process-stopped launches on each reference device with the library pre-indexed, from OS launch request to usable screen. Every launch must be ≤ 2 s; record all values, mean, and maximum. |
| **NFR-03** | Scrolling Smoothness & Memory Ceiling | Scrolling a **5,000-track** list maintains a **16.67 ms** frame budget, **< 1% janky frames**, and **≤ 200 MiB** peak process RSS memory. | Three 60-second runs with a fixed automated scroll gesture while audio plays. In *profile* mode, record UI/raster frames > 16.67 ms via Flutter DevTools. In *release* mode, measure peak process RSS (including native engine memory) during the same runs. Every run must pass. |
| **NFR-11** | Equalizer Latency, Parity & Clipping Protection | Band changes, preset selection, and bypass changes become audible in **≤ 200 ms** without clicks or dropouts. Enabled-EQ frequency response between Android and iOS differs by **≤ 0.5 dB across 20 Hz – 20 kHz** at the DSP output of a 48 kHz source for identical settings. | 20 band-change measurements plus preset and bypass transitions across mixed-rate sources; all changes must meet 200 ms. Compare an identical 48 kHz / −30 dBFS sweep at the DSP output with limiter inactive; device conversion is outside the comparison. Verify all built-in presets and 44.1–192 kHz input transitions under [audio-formats.md](audio-formats.md#decoding-equalizer-and-output). Separately test near-0 dBFS signals: no sample peak may exceed **−1 dBFS** with EQ enabled. |

---

### 2. Compatibility

| ID | Quality Attribute | Requirement | Fit Criterion (Verification) |
| :--- | :--- | :--- | :--- |
| **NFR-04** | OS & Screen Compatibility | Runs on **Android 8.0 (API 26)+** and **iOS 16.0+**. Supports phone viewports **320 to 430 logical pixels wide in portrait** and their landscape rotations, including 4.7" to 6.9" reference screens, with no clipped controls or overflow. | Verify minimum and current target OS versions; test portrait and landscape for the reference viewports with English/Spanish and 100%, 150%, and 200% text scaling. Content may scroll; controls must remain reachable. See the device matrix in the testing strategy. |
| **NFR-05** | Native Audio Formats & Metadata | Plays the local codec/container combinations provided by the bundled `mpv_audio_kit` native engine without additional decoders or transcoding. The [format matrix](audio-formats.md#format-matrix) covers MP3, FLAC, ALAC/M4A, PCM WAV, AAC/M4A/ADTS, Opus, and Vorbis, including applicable 16/24-bit and 44.1–192 kHz lossless fixtures, with format-specific tags and artwork. | Verify the actual decoder inventory and every advertised combination on Android and iOS; test valid version-specific ID3 encodings, Vorbis/Opus comments, FLAC pictures, MP4 atoms, and available WAV tags with accented/non-Latin text. Check playback, seek, completion, EQ on/off, and fallbacks. Publish only formats/profile limits verified in the packaged binaries; follow [audio-formats.md](audio-formats.md). |

---

### 3. Reliability

| ID | Quality Attribute | Requirement | Fit Criterion (Verification) |
| :--- | :--- | :--- | :--- |
| **NFR-06** | Data & File Integrity | Original audio files are never modified and imports retain their original bytes. Committed user data survives process termination and supported schema upgrades; file operations recover under `BR-13` through `BR-16`. | Inject failures at import/delete transaction boundaries, repeat recovery, and verify referential integrity across the format matrix. Test every supported released schema upgrade with seeded data. Compare original/copy SHA-256 and source format parameters before/after. Verify orderly restore and checkpoint-bounded crash recovery under `BR-17`. |

---

### 4. Usability & Accessibility

| ID | Quality Attribute | Requirement | Fit Criterion (Verification) |
| :--- | :--- | :--- | :--- |
| **NFR-07** | Accessibility | Respects safe areas, minimum touch targets of **48×48 dp** (Android) and **44×44 pt** (iOS), and **≥ 4.5:1** text contrast. Supports system text scaling through 200%, logical focus order, and TalkBack/VoiceOver, including EQ values and slider actions. | Accessibility Scanner/Inspector and manual screen-reader walkthroughs in English and Spanish. Test the viewport/scaling matrix in `NFR-04`; labels, values, and errors must be announced without requiring color alone. |
| **NFR-14** | Localization & Search Responsiveness | Complete English and Spanish interface under `BR-18`. Search and sort results appear within **300 ms** of the final input/action on the indexed 5,000-track library. | Generated resources have matching keys/placeholders and no missing translations. Test System/en/es selection, unsupported-device fallback, persistence, and language changes during playback. Measure 20 query/sort actions per reference device in release mode; every trial must be ≤ 300 ms and stale results must never replace the current query. |

---

### 5. Security & Privacy

| ID | Quality Attribute | Requirement | Fit Criterion (Verification) |
| :--- | :--- | :--- | :--- |
| **NFR-08** | Offline Playback & Network Privacy | Local library, playback, EQ, playlists, favorites, and history work offline. Network use is limited to ads/consent, the JSON update feed, and explicit external links; local audio, tags, artwork, paths, library contents, and listening activity are never uploaded. SDK data use is disclosed under `BR-19`. | Exercise all local flows offline; inspect first-party payloads, SDK configuration, and traffic with consent granted/denied/unknown. Test offline and failed-service startup; SDK collection and hosting logs must match privacy disclosures. |
| **NFR-09** | Least-Privilege Permissions | Requests only the minimum permissions needed to read local audio and play in the background. The Android release includes `INTERNET` for approved network features and `ACCESS_NETWORK_STATE` only when required by the approved SDK. Cleartext traffic is disabled; no phone-state, broad-storage, or installer permissions are allowed. | Inspection of the merged release `AndroidManifest.xml` and `Info.plist`. |

---

### Online Service Behavior

| ID | Quality Attribute | Requirement | Fit Criterion (Verification) |
| :--- | :--- | :--- | :--- |
| **NFR-15** | Banner Availability & Isolation | Only approved foreground banner placements are supported. Consent and SDK failures cannot gate local playback, cover controls, interrupt audio, or create duplicate requests (`BR-19`, `BR-20`). | Test consent grant/denial/change/error, offline/no-fill, foreground/background, rotation, and 200% text scaling in both languages using test ads. Verify request eligibility, single initialization, banner disposal, and uninterrupted audio on devices. |
| **NFR-16** | Update Check Reliability | A configured update query completes or fails within 10 s and accepts at most 64 KiB of decoded JSON. Compare build numbers numerically for the matching platform/channel/app; never install code (`BR-21`). | Fake-clock/client tests cover the 24-hour automatic interval, 60-second manual limit, deduplication, missing URL, malformed/oversized responses, invalid destinations, timeout/offline, equal/older/newer builds, and cached/error states. Verify no check blocks launch/playback and store navigation requires an explicit action. |

---

### 6. Maintainability

| ID | Quality Attribute | Requirement | Fit Criterion (Verification) |
| :--- | :--- | :--- | :--- |
| **NFR-10** | Code Quality & Test Coverage | First-party code follows [coding-standards.md](coding-standards.md), formatter checks pass, analysis reports **0 errors, warnings, or infos**, and business logic achieves **≥ 80% line coverage from unit tests**. | CI enforces formatting, fatal analyzer infos/warnings, and the LCOV scope, exclusions, and calculation in [testing-strategy.md](testing-strategy.md#coverage-gate). All business-rule logic must be measured; publish included paths and coverage totals. |

---

### 7. Legal Compliance & Release Readiness

| ID | Quality Attribute | Requirement | Fit Criterion (Verification) |
| :--- | :--- | :--- | :--- |
| **NFR-12** | Open-Source License Compliance | First-party code is published under **GPL-3.0-or-later**. Every dependency, native binary, and subcomponent must have redistribution terms compatible with the application license. The proposed advertising SDK/native dependencies require a separate documented review; plugin source availability does not establish native SDK compatibility. Unresolved incompatibility blocks distribution without silently changing the project license. Every release publishes its corresponding source code and preserves third-party notices. | CI dependency/license inventory, audit of packaged native artifacts, and release source archive check per [release-and-licensing.md](./release-and-licensing.md). |
| **NFR-13** | Android Play Store Release Compliance | Signed release AAB complies with current Google Play policies, includes `arm64-v8a`, and supports **16 KB memory page sizes** across all native libraries (Flutter, SQLite, `libmpv`). | Inspect AAB and generated APKs, execute on a 16 KB page-size environment, and pass all Play Console pre-release checks. (`minSdk` and `targetSdk` configured separately per [release-and-licensing.md](./release-and-licensing.md).) |
