# Definition of Done (DoD)

Use these checks before closing a story or publishing a release. Record the evidence for applicable checks and explain any item that does not apply. Documentation-only changes check links, references, and consistency; they do not require audio or application tests. See [testing-strategy.md](testing-strategy.md) for commands and test scope.

---

## 1. Story-Level DoD (Required for every User Story / PR)

- [ ] **Acceptance Criteria Met:** Every Gherkin scenario (`Given / When / Then`) and referenced Business Rule (`BR-*`) in the issue is implemented and verified.
- [ ] **Coding Standards:** English code, identifiers, comments, and test descriptions; naming, formatting, errors, and resource ownership follow [coding-standards.md](coding-standards.md). User-facing text uses localization resources.
- [ ] **Readability Reviewed:** Variables, parameters, methods, and types have descriptive English names. Comments explain necessary context without restating code; no obsolete/commented-out code remains. Review changed responsibilities, duplication, branching, hidden dependencies, and asynchronous errors against the code-smell criteria in [coding-standards.md](coding-standards.md#code-review-and-code-smells).
- [ ] **Static Analysis Clean:** Formatter checks pass; `flutter analyze --fatal-infos --fatal-warnings` reports **0 errors, warnings, or infos** (`NFR-10`).
- [ ] **Automated Tests Passing:** Unit/widget tests cover changed behavior, boundaries, and failures; business logic maintains **≥ 80% line coverage from unit tests** using the scope and exclusions in [testing-strategy.md](testing-strategy.md#coverage-gate) (`NFR-10`).
- [ ] **Architecture Boundaries Respected:** Audio engine access goes exclusively through the `AudioEngine` interface; state is managed via Riverpod; persistence via Drift (`architecture.md`).
- [ ] **Data & File Safety:** Originals are unchanged; related database writes are transactional; identity, duplicate imports, unavailable storage, and recovery follow `BR-13` through `BR-16`. Schema changes include snapshots and migration/data-preservation tests (`NFR-06`).
- [ ] **Accessibility Verified:** New/modified UI respects safe areas, minimum touch targets (48×48 dp Android / 44×44 pt iOS), ≥ 4.5:1 contrast, and semantic labels for TalkBack/VoiceOver (`NFR-07`).
- [ ] **Layout & Languages Verified:** Changed screens work in English and Spanish at the viewport sizes and 100%/150%/200% text scales in `NFR-04`; localization keys/placeholders match and no untranslated app labels remain (`BR-18`, `NFR-14`).
- [ ] **Offline Playback & Network Boundaries:** Local features work without services. New network use follows `BR-19` through `BR-21`; private library data is not uploaded and added permissions are reviewed (`NFR-08`, `NFR-09`).
- [ ] **Documentation Current:** Affected rules, stories, traceability, developer instructions, and notices agree with the change. Tests and evidence reference the relevant IDs.
- [ ] **CI Green:** Applicable checks pass for the proposed change and for the resulting `main` commit. Report unexecuted device checks as pending.

---

## 2. Audio & DSP DoD (Required for Playback & Equalizer Stories)

Run the checks affected by the change during story validation. Run the complete audio suite on both reference devices before release.

- [ ] **Latency Verified:** Playback start ≤ 1 s (`NFR-01`) and EQ band adjustment ≤ 200 ms without clicks or dropouts (`NFR-11`).
- [ ] **Cross-Platform Parity:** Digital PCM output matches within ±0.5 dB (20 Hz–20 kHz) on Android and iOS (`NFR-11`).
- [ ] **Clipping Protection:** Output limiter prevents sample peaks above −1 dBFS with EQ enabled (`BR-12`, `NFR-11`).
- [ ] **Native Format Behavior:** Changed audio paths work with the applicable compressed/lossless fixtures in [audio-formats.md](audio-formats.md), including source-rate transitions and EQ bypass. No additional decoders or transcoding are introduced (`NFR-05`).
- [ ] **Playback Policies:** Changed controls, queue/shuffle/repeat transitions, failure traversal, and paused restore conform to `BR-17`. Run affected system-interruption cases; execute the full device matrix before release (`UC-02`).

---

## 3. Release-Level DoD (Required before Publishing a Version)

- [ ] **Performance Benchmarks Passed:** Full benchmark protocol (`NFR-01`, `NFR-02`, `NFR-03`, `NFR-11`) executed on reference hardware with the fixed 5,000-file mixed-format corpus. Record the manifest/version and rate/depth coverage.
- [ ] **Format Matrix Verified:** Advertised codec/container/profile combinations, tags, artwork, source-rate/depth boundaries, and EQ on/off behavior verified in the actual Android/iOS native artifacts. Record decoder inventory and limitations under [audio-formats.md](audio-formats.md) (`NFR-05`).
- [ ] **Language & Accessibility Walkthroughs:** English and Spanish verified with TalkBack/VoiceOver, locale switching during playback, and the layout matrix. Search/sort measurements meet `NFR-14`.
- [ ] **Upgrade & Platform Checks:** Supported schema migrations preserve user data; Android and iOS builds and functional checks pass. Confirm storage recovery before paused restore.
- [ ] **Merged Manifest Audited:** Release AAB manifest includes the approved network permissions, disables cleartext traffic, and has no `READ_PHONE_STATE`, broad-storage, or installer permissions (`NFR-09`).
- [ ] **16 KB Page Size Verified:** All native libraries (`Flutter`, `SQLite`, `libmpv`) verified for 16 KB memory page alignment and tested in a 16 KB environment (`NFR-13`).
- [ ] **Android Target SDK Current:** `minSdk = 26`; `targetSdk` and `compileSdk` meet current Google Play requirements (API 36+ as of Dec 2026) (`NFR-13`).
- [ ] **License & Source Compliance:**
  - `LICENSE`, `THIRD_PARTY_LICENSES.md`, and dependency/native binary inventory updated (`NFR-12`).
  - Release git tag and downloadable corresponding source archive published with build instructions (excluding signing keys) (`NFR-12`, `BR-11`).
  - In-app **About** screen and Google Play listing point to the exact version's source archive (`BR-11`).
- [ ] **Online Features Verified:** Banner-only placements, consent/privacy options, offline/no-fill behavior, and update-feed validation/navigation pass in both languages (`NFR-15`, `NFR-16`). Production ad/consent configuration, endpoint/hosting policy, destinations, and SDK license review are complete; unconfigured placeholders do not pass release checks.
- [ ] **Play Console Checks Passed:** Data safety section, privacy policy URL, and Play Console pre-launch checks completed without blockers (`NFR-13`).
