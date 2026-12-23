# Definition of Done (DoD)

This Definition of Done establishes the shared quality bar required before any User Story or Release is considered complete (Scrum Guide). Individual stories in GitHub Issues inherit these global gates without repeating them.

---

## 1. Story-Level DoD (Required for every User Story / PR)

- [ ] **Acceptance Criteria Met:** Every Gherkin scenario (`Given / When / Then`) and referenced Business Rule (`BR-*`) in the issue is implemented and verified.
- [ ] **Static Analysis Clean:** `flutter analyze` completes with **0 errors and 0 warnings** (`NFR-10`).
- [ ] **Automated Tests Passing:** Unit and widget tests cover happy paths, edge cases, and error states; business logic maintains **≥ 80% test coverage** (`NFR-10`).
- [ ] **Architecture Boundaries Respected:** Audio engine access goes exclusively through the `AudioEngine` interface; state is managed via Riverpod; persistence via Drift (`architecture.md`).
- [ ] **Data & File Safety:** Original user MP3 files are never mutated; database writes use transactions where atomicity is required (`NFR-06`).
- [ ] **Accessibility Verified:** New/modified UI respects safe areas, minimum touch targets (48×48 dp Android / 44×44 pt iOS), ≥ 4.5:1 contrast, and semantic labels for TalkBack/VoiceOver (`NFR-07`).
- [ ] **Layout Verified:** No visual overflows across 4.7" to 6.9" viewports (`NFR-04`).
- [ ] **Offline & Least-Privilege Preserved:** No network calls introduced (`NFR-08`); no unnecessary permissions added (`NFR-09`).
- [ ] **CI Green:** All automated checks pass on the target branch before merge.

---

## 2. Audio & DSP DoD (Required for Playback & Equalizer Stories)

- [ ] **Latency Verified:** Playback start ≤ 1 s (`NFR-01`) and EQ band adjustment ≤ 200 ms without clicks or dropouts (`NFR-11`).
- [ ] **Cross-Platform Parity:** Digital PCM output matches within ±0.5 dB (20 Hz–20 kHz) on Android and iOS (`NFR-11`).
- [ ] **Clipping Protection:** Output limiter prevents sample peaks above −1 dBFS with EQ enabled (`BR-12`, `NFR-11`).
- [ ] **System Interruption Handling:** Verified against background playback, lock screen/Bluetooth controls, phone calls, and headset disconnection (`UC-02`).

---

## 3. Release-Level DoD (Required before Publishing a Version)

- [ ] **Performance Benchmarks Passed:** Full benchmark protocol (`NFR-01`, `NFR-02`, `NFR-03`, `NFR-11`) executed and documented on reference hardware with the 5,000-MP3 corpus.
- [ ] **Merged Manifest Audited:** Release AAB `AndroidManifest.xml` has no `INTERNET`, no `READ_PHONE_STATE`, and no broad storage permissions (`NFR-09`).
- [ ] **16 KB Page Size Verified:** All native libraries (`Flutter`, `SQLite`, `libmpv`) verified for 16 KB memory page alignment and tested in a 16 KB environment (`NFR-13`).
- [ ] **Android Target SDK Current:** `minSdk = 26`; `targetSdk` and `compileSdk` meet current Google Play requirements (API 36+ as of Dec 2026) (`NFR-13`).
- [ ] **License & Source Compliance:**
  - `LICENSE`, `THIRD_PARTY_LICENSES.md`, and dependency/native binary inventory updated (`NFR-12`).
  - Release git tag and downloadable corresponding source archive published with build instructions (excluding signing keys) (`NFR-12`, `BR-11`).
  - In-app **About** screen and Google Play listing point to the exact version's source archive (`BR-11`).
- [ ] **Play Console Checks Passed:** Data safety section, privacy policy URL, and Play Console pre-launch checks completed without blockers (`NFR-13`).
