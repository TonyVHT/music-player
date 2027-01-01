# Testing Strategy

Tests verify the behavior in [user-stories.md](user-stories.md), [business-rules.md](business-rules.md), and [nfr.md](nfr.md). Record the commit, toolchain, commands, environment, and outcome for checks used to accept a story or release. An unexecuted check remains pending.

## Checks by stage

| Stage or change | Required checks |
| :--- | :--- |
| Documentation only | Relative links and anchors resolve; requirement IDs exist and traceability is current; examples and requirements agree. |
| Flutter initialization | Pin the SDK and dependencies, commit the lockfile, configure formatting and lints, add localization generation, and establish CI before merging application features. |
| Engine prototype | Execute the bounded experiment in [architecture.md](architecture.md#audio-engine-validation-spike). Prototype results do not replace product tests. |
| Dart or UI change | Formatting, analysis, relevant unit/widget tests, localization generation, and coverage checks. Run platform integration tests when the change affects platform behavior. |
| Schema or file lifecycle change | Migration, transaction, interrupted-operation, and recovery tests in addition to relevant application tests. |
| Release | Both-platform functional tests, full benchmarks, accessibility walkthroughs in both languages, native artifact audit, and source/license checks. Google Play checks apply to Android distribution. |

The project has localization and database generators, unit and widget suites, and a coverage gate. Run:

```sh
flutter pub get --enforce-lockfile
flutter gen-l10n
dart run build_runner build
dart format --output=none --set-exit-if-changed lib test tool
flutter analyze --fatal-infos --fatal-warnings
flutter test --coverage test/unit
dart run tool/check_coverage.dart
flutter test test/widget
```

Regenerate committed database files and fail CI if they differ. Generated localization files are build outputs and must be reproducible from the ARB resources. Configure an untranslated-message report and fail CI when it contains missing messages; compare resource keys and placeholder types separately because generation alone does not establish complete translations.

Place unit tests in `test/unit/` and widget tests in `test/widget/`. Add `integration_test/` when introducing platform integration suites and include it in formatting checks then. Collect business-logic coverage from the unit suite only; widget and integration runs are separate checks.

## Unit and widget tests

Test naming validation, Unicode normalization, capacity limits, album identity, track identity, duplicate imports, history retention, preset payloads, and queue transitions. Cover empty and full collections, repeated actions, and failures, not just successful examples.

Use fake repositories, a fake `AudioEngine`, a controlled clock, and a seeded random source. Do not use timing sleeps to assert asynchronous state changes. Test loading, empty, unavailable, and error states. Verify English and Spanish messages, placeholders, plural forms, screen-reader labels, and locale persistence.

Cover shuffled visit history independently of queue order, duplicate occurrence
identity, and removal of previously visited entries. Verify localized equalizer
decimals in values, tooltips, preamp labels, and accessibility announcements.
Use fake storage-channel events to test volume identity and file-root matching,
malformed events, monitoring failure, removal during a pending open, retained
references, and explicit retry after reinsertion. An all-unreadable 2,000-track
fixture must leave the original queue intact with at most one provisional
continuation candidate, even when no volume event identifies the access loss.
Distinguish an active SD removal from reaching a track on an already absent card:
mixed phone/SD queues skip the latter on completion, selection, and manual Next,
including while paused. Repeated removal events must not stop that traversal.
After active removal, verify manual navigation to phone storage in both locales.
Retry tests must distinguish the selected source from the last accepted engine
source: a failed switch starts at zero, while retry of that same opened source
retains its position. Keep ordered Previous navigation covered separately from
shuffled visit history.

## Coverage gate

The threshold is **at least 80% line coverage** for first-party Dart files in `lib/features/**/domain/`, `lib/features/**/application/`, `lib/features/**/data/repositories/`, and handwritten `lib/core/` code. All business-rule logic must live in this scope. CI must list the included paths and calculate covered executable lines divided by total executable lines from LCOV; an empty measured scope is a setup failure once business logic exists.

Exclude generated `.g.dart`, `.freezed.dart`, generated localization files, and vendored code. Widgets and native adapters are verified by widget and integration tests but do not change this business-logic denominator. Document and review additional exclusions; do not exclude difficult logic to meet the threshold. Widget or integration results must not be presented as unit-test coverage.

Run `dart run tool/check_coverage.dart` after the unit suite. It discovers scoped Dart files independently of test imports, lists measured paths, merges duplicate LCOV line records, and fails below 80%, when a required file is absent or has no executable records, or when the measured scope is empty. Vendored sources are identified by `vendor/` or `vendored/` directories. CI runs this gate before the separate widget suite.

The declaration-only `lib/core/audio/audio_engine.dart` and `lib/core/audio/audio_engine_failure.dart` are exempt from the required-file inventory because LCOV reports no executable lines for them. Remove that exemption if either gains executable members. New declaration-only exemptions require review and documentation; missing library coverage must not be silently ignored.

`lib/features/equalizer/application/built_in_presets.dart` is also exempt from the required-file inventory: it contains only a compile-time constant table, which produces no executable LCOV records. Unit tests select every built-in preset and verify the ten-band payload through `EqualizerController`; the controller remains in the measured scope. Remove this exemption if executable code is added to the table library.

`lib/features/equalizer/domain/equalizer_repository.dart` is exempt because it only declares the storage contract. Its Drift implementation remains in the measured scope.

The native adapter `lib/core/audio/mpv_audio_engine.dart` is explicitly excluded from this business-logic denominator. Its Dart boundary behavior remains covered by unit tests, while bundled-engine and device behavior require the separate native checks above.

`test/unit/core/audio/mpv_equalizer_test.dart` runs the bundled engine of the development computer and measures the audio it produces: the response against the curve shown by the app, the output rate, the limiter ceiling, unchanged samples without the equalizer, and smooth transitions. It needs no speakers. It does not establish device output or audible latency.

`test/unit/core/audio/mpv_audio_probe_test.dart` also runs that engine, on one short generated tone per family of the format matrix (`test/fixtures/audio/`, written by `generate.sh`) and on invalid files. It does not establish which decoders the Android and iOS binaries contain.

The percentage does not waive explicit tests for data loss, permission loss, playback interruption, duplicate imports, and migration behavior.

## Database and recovery tests

Commit a Drift schema snapshot for each schema version. Test upgrades from every supported released schema, seed representative data before migration, and assert that tracks, playlist order, favorites, history, queue, locale, and presets survive. Validate both resulting schema and retained data using [Drift migration testing](https://drift.simonbinder.eu/migrations/tests/).

After changing `lib/core/database/tables.drift`, regenerate the code, the snapshot, and the test schemas, and commit them:

```sh
dart run build_runner build
dart run drift_dev schema dump lib/core/database/app_database.dart drift_schemas/
dart run drift_dev schema generate drift_schemas/ test/support/generated_schemas/
dart format lib test
```

Raise `schemaVersion` and add a migration instead of editing a committed version, and test it from every earlier snapshot (`migration_test.dart`). CI fails when generated files differ from the schema.

Inject failures before and after temporary copy, final rename, database commit, file deletion, and reference cleanup. Recovery must be repeatable without duplicating tracks or deleting unrelated files. Verify that denied permissions, unavailable volumes, and incomplete scans preserve references. Use writable test directories and disposable databases, never the contributor's library.

## Device and integration tests

On December 28, 2026, a debug x86_64 build was exercised on emulators with generated audio, one file per family of the format matrix:

- **API 35:** first scan, denied, blocked, revoked, and restored access, removal of the current track, a rescan with an ejected virtual SD card, and restart. MP3, FLAC 24-bit/192 kHz, ALAC, AAC (M4A and ADTS), WAV, Opus, and Vorbis were indexed and advanced during playback. Covers were shown for MP3, FLAC, ALAC, and AAC files and for an image next to the file; a damaged cover kept the placeholder. Chosen covers were tested with a design, the photo picker, and the document picker of older versions, including a rotated photo and a restart. Covers inside Opus and Vorbis files were not tested.

Background playback was checked on December 28, 2026 on an Android 15 emulator (debug build): leaving the app with Back, screen off, track changes with the screen off, lock-screen and notification controls with notifications not granted, headset and Bluetooth key events sent with `cmd media_session dispatch`, simulated calls, a pause before a call, and closing the app from the recent apps. The disconnection during a call used an artificial event in a temporary build, because the emulator has no external outputs. Real headsets, Bluetooth, long sessions, other Android versions, and iOS remain untested.

The equalizer was checked on December 29, 2026 on the same emulator with FLAC files of 24-bit/192 kHz and 16-bit/44.1 kHz: activation, a preset, tuning, bypass, a track change, and restart. The output stayed in 32-bit floating point at 48 kHz, the native rate of the emulator, and in the same stream when the equalizer was turned on. The process used about 10% of one host core with the equalizer and 9% without it. Audible output, latency (`NFR-11`), and iOS remain untested.
- **API 28:** permission, scan with legacy volumes and genres, and playback. Scrolling through 600 songs with embedded covers added about 8 MiB to the debug process.
- **API 26:** not run; the system image does not boot on the host used.

Codec probing was checked on January 1, 2027 on the API 35 emulator (debug build) with 613 files: one per family of the format matrix, 600 copies of MP3, AAC, and Vorbis files, and five with misleading or damaged contents. Repeated first scans left out only the two files without decodable audio. A rescan of 600 modified files kept every track, and the song that was playing advanced without interruption in the same media session. Older Android versions and SD cards remain untested.

On the same day, a release build ran on a Redmi 9 (Android 12, 3 GB RAM, 31% battery), which is not the reference device. Probing 600 files took 24.5 s one at a time, 13.1 s with two probes, and 10.3 to 11.8 s with four; six gained nothing. With the volume at zero, 11 sample songs in MP3, AAC, Opus, Vorbis, WAV, FLAC, and ALAC, up to 24-bit/192 kHz, reached the mixer within 0.2 s of the tap, plus about 0.14 s of output latency. Ten cold starts took 0.44 to 1.49 s. Sound, headsets, Bluetooth, and calls remain unchecked there.

This is not evidence of audible output, timing, battery use, or behavior on a physical device.

Test Android API 26, API 32, API 33, and the chosen target API, plus the minimum supported iOS version and the current supported iOS version at release. Record exact versions in the report. Emulators can cover permission flows and layout; real reference devices are required for audio timing, interruptions, and performance.

Cover first scan, rescan, iOS file/folder import, cancellation, insufficient storage, removal, restart recovery, background and lock-screen controls, wired/Bluetooth disconnection, transient/permanent audio focus loss, and manual pause during interruptions. Test notification permission both granted and denied. A revoked permission is not a deleted library.

On Android reference devices with removable storage, verify orderly eject,
unexpected SD removal, unmount, and reinsertion during playback and a pending
open. Include API 26, API 30, and API 33 or later to cover volume identity and
receiver registration branches. Check file URIs, volume-specific MediaStore
URIs, and legacy aggregate MediaStore URIs tagged with their source volume by
discovery. Assert that the queue does not grow, references and position survive,
and reinsertion waits for explicit retry. Channel fakes and APK compilation do
not establish that native broadcasts are delivered correctly on a device; this
physical SD validation remains pending.

### Native format checks

Use [audio-formats.md](audio-formats.md) for codec/container combinations, tag systems, source rates/depths, and capability reporting. Read the decoder inventory from each actual bundled native binary; keep the decoder and demuxer information with the report. Do not install a desktop codec to make a mobile fixture pass.

For each advertised combination, verify discovery/import, original/copy byte integrity, available metadata and artwork, play/pause, seek, end-of-track, background controls, and EQ on/off. Include 16/24-bit lossless sources up to 192 kHz, 32-bit float WAV, uppercase extensions, untagged files, and mixed-codec/rate queues. Unsupported codecs and corrupt inputs use the separate negative-fixture set and must not trigger decoder downloads or conversion.

Capture decoded source parameters, EQ-stage parameters, and negotiated device output separately. With EQ on or off, assert that app settings keep the rate of the file and do not force a 16-bit format. A phone outputting 48 kHz does not invalidate decoding a 192 kHz file, and it is not evidence of native-rate or bit-perfect hardware output. Validate bypass transitions for the timing/click limits in `NFR-11`.

For layouts, record logical viewport size rather than diagonal alone. Test at least 320×568 and 430×932 logical pixels in portrait and swap width/height for landscape, at 100%, 150%, and 200% text scaling, in English and Spanish. Verify safe areas, scrolling, focus order, and TalkBack/VoiceOver interaction, including EQ sliders.

## Advertising, Updates, and Provider Tests

Use Riverpod overrides with fake consent/banner services, an HTTP client, a clock, and a URL opener. Verify independent state, disposal, single initialization, request deduplication, and stale callbacks. Startup must render without awaiting ads, consent requests, or the update endpoint.

Test `BR-19` through `BR-21` with unknown/granted/denied/revoked consent; SDK errors; privacy options; offline/no-fill; screen disposal; background playback; and banners next to controls at all supported layouts/scales. Use test IDs exclusively. Real SDK/device checks must confirm that banners do not interrupt audio. Inspect first-party request data and SDK behavior against disclosures; local library information must never be sent.

Parse the documented JSON through a fake client. Cover all required fields/types, unsupported schema, duplicate matching releases, platform/channel/ID mismatch, numerical build comparisons (including 9 versus 10), equal/older builds, invalid or redirected URLs, oversized bodies, invalid certificates, deadline/offline failures, manual throttling, 24-hour scheduling, clock rollback, cached timestamps, disabled checks, and missing configuration. Check that only explicit user action opens the allowlisted store destination and that no installer/download capability is invoked. Validate English/Spanish notices and modal ordering with consent.

Before release, exercise the actual configured HTTPS feed with controlled published metadata and archive SDK/license/configuration evidence. A pending URL or provider license review cannot be reported as a completed integration.

## Audio and performance evidence

Use the fixed, redistributable 5,000-file mixed-format library in [audio-formats.md](audio-formats.md#test-library) and reference hardware in [nfr.md](nfr.md#performance-benchmark-protocol). Do not download commercial recordings as test data. Store fixture provenance and measurement scripts with the report; do not include personal libraries in the repository. Start-latency samples cover every format family and the high-rate lossless boundaries under `NFR-01`.

Record every latency trial, frame count and janky-frame count, peak process RSS, DSP comparison settings, and limiter result. Identify the tap and audible-output measurement points and measurement resolution. A progress log or a mock-engine test cannot establish audible latency.

Cold-start time runs from OS launch request to the first usable library screen, with the app process stopped and the library indexed. All 10 launches must meet `NFR-02`; also report mean and maximum. Run latency and memory checks in release mode and frame measurements in profile mode as specified by the benchmark protocol.

## CI and release builds

The initial workflow in [`.github/workflows/ci.yml`](../.github/workflows/ci.yml) runs on pull requests targeting `main`, pushes to `main`, and manual dispatch. It uses Flutter 3.50.4 on Ubuntu and checks locked dependencies, localization generation, generated database code, formatting, static analysis, unit tests with LCOV collection, and widget tests. Keep its Flutter version aligned with the approved local SDK. This workflow does not publish the app. Configure `Flutter checks` as a required status check in the branch rules to block merging when it fails.

Actions are pinned to full commit SHAs. Verify upstream commits when updating those pins. The workflow uses read-only repository permissions and does not persist checkout credentials. New runs cancel superseded runs for the same pull request; pushes to `main` and manual runs use separate concurrency groups for each run.

The unit suite verifies the audio adapter, the engine provider, and the playback controller using fake engines and replaying state streams. Controller checks cover unknown duration, initialization failures, serialized commands across controller recreation, asynchronous failures, cancellation, and stale completions after disposal or engine replacement. The command queue shares the engine's app scope rather than the controller's lifecycle. CI enforces the business-logic coverage gate. Translation completeness checks, documentation checks, and native release builds remain pending; the workflow does not establish full compliance with this strategy.

Output-device failures, including the SDK's fallback-to-null error signal, must reach the application's failure stream. A failed open or playback failure blocks queued play/seek commands until a new open succeeds; pause remains available. Test both these policies with fakes before native-device validation. Media-session commands use the same coordinator policies.

Run automated application checks on code pull requests and on the resulting `main` commit. Documentation-only changes use documentation checks. A green check on the previous target-branch commit does not validate an incoming change.

After initialization, CI must resolve the locked dependency set, generate code/localizations, check formatting and analysis, run tests, and enforce coverage. Build a release Android AAB and an iOS release build without signing on a macOS runner when validating the baseline or changing native dependencies. Signed distribution and reference-device benchmarks remain separate release gates.

Archive reports with each release. Record approved SDK revisions, native binary checksums/provenance, merged manifests, 16 KB environment results, and corresponding sources. A passing build is not evidence that physical-device tests passed.
