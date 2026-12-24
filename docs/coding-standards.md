# Coding Standards

These rules apply to first-party Dart, native platform code, tests, scripts, and configuration. Follow [Effective Dart](https://dart.dev/effective-dart) for Dart style and API design. Use the established Kotlin and Swift conventions for native code.

## Language and names

- Write code, identifiers, file names, comments, doc comments, test descriptions, log messages, and developer documentation in English. Preserve proper names, copyright notices, user content, and original third-party notices.
- Use `UpperCamelCase` for Dart types, `lowerCamelCase` for members and constants, and `lowercase_with_underscores` for Dart files and directories.
- Use descriptive English names for variables, parameters, fields, functions, and types. Prefer `selectedTrack`, `playbackPosition`, `canRequestAds`, and `latestBuildNumber` over `data`, `value`, `flag`, `temp`, or unexplained abbreviations. Boolean names state a condition (`isPlaying`, `hasUpdate`, `canRequestAds`); collection names describe their contents (`queuedTracks`). Include units where ambiguous (`timeoutSeconds`, `positionMilliseconds`).
- Use `Track`, `Playlist`, and `EqualizerPreset` consistently. Avoid generic class names such as `Manager` when a specific responsibility is available. Short conventional names are acceptable only in a small scope where their meaning is evident; do not expand names into redundant sentences.
- Put user-facing text in localization resources. English source strings and Spanish translations belong in `app_en.arb` and `app_es.arb`; resource keys and translator descriptions use English. Spanish strings and multilingual test fixtures are expected data, not exceptions to the code language rule.

## Formatting and analysis

- Use `dart format` with the SDK pinned by the project. Keep its default 80-character width; do not hand-align code against the formatter.
- When Flutter is initialized, add an exact version of [`flutter_lints`](https://pub.dev/packages/flutter_lints) compatible with the selected SDK and include `package:flutter_lints/flutter.yaml` in `analysis_options.yaml`.
- Enable analyzer `strict-casts`, `strict-inference`, and `strict-raw-types`. Treat analyzer errors, warnings, and infos as failures in CI.
- Suppress a lint only at the narrowest necessary scope and explain the reason. Fix the underlying issue when possible.
- Keep UTF-8 files, LF line endings, and a final newline. Do not edit generated code by hand.

## Responsibilities

Follow the [component boundaries](architecture.md#component-boundaries). Widgets render state and forward user actions. Repositories coordinate data and enforce business rules; platform and database adapters handle external APIs. Add a separate use-case class only when an operation needs shared or complex orchestration.

Keep models and exposed state immutable. Inject dependencies through Riverpod so tests can replace them. Do not access Drift, file APIs, or `mpv_audio_kit` directly from widgets. All engine-specific playback calls belong in the `AudioEngine` adapter.

Split code when responsibilities diverge. Avoid arbitrary limits on lines or class counts and avoid abstractions without an actual use.

## Errors and asynchronous work

- Validate names, gains, paths, and limits at the boundary that accepts them. Enforce database constraints for invariants that concurrent operations could violate.
- Represent expected failures with typed results or domain failures, such as `PermissionDenied`, `StorageFull`, or `UnavailableTrack`. Convert platform exceptions at adapter boundaries; do not show raw exceptions to users.
- Await work whose result or failure matters. Intentional background work must have an owner, cancellation policy, and error handling. Do not use empty `catch` blocks or silently discard a future.
- Avoid `dynamic`, unchecked casts, `late`, and null assertions unless an external API or documented invariant requires them.
- Dispose subscriptions, controllers, players, and file handles through their owning lifecycle. Keep playback resources alive across screen changes; closing a screen must not dispose the active playback session.
- Serialize conflicting library, queue, and import mutations. Ignore stale search results and canceled operations so older responses cannot replace newer state.
- Keep scanning, hashing, metadata extraction, and database work off the UI isolate when they would block rendering. Measure before adding caching or concurrency.

## Persistence and file handling

Use transactions for related database updates and version every schema change. Commit schema snapshots and test upgrades from supported released versions. Never use destructive database recreation as an upgrade strategy.

Follow `BR-13` through `BR-16` for file operations. Filesystem changes and database transactions are separate operations; use an import journal and recovery steps to make interrupted work recoverable. Resolve imported files under the app-owned directory and reject paths that escape it. Original audio files are read-only, and imports retain their bytes. Use the bundled engine's codec/container probing under [audio-formats.md](audio-formats.md); do not add external decoders, transcoding, or MP3-only filters.

Use query parameters for values. Never build SQL by concatenating user input. Do not persist localized labels as entity IDs, uniqueness keys, or status values.

## Interface and localization

Support English (`en`) and Spanish (`es`) under `BR-18`. Follow [Flutter's localization setup](https://docs.flutter.dev/ui/internationalization), generate both resource files, and validate key and placeholder parity. Use placeholders and plural messages instead of concatenating translated fragments. Format numbers through the selected locale while keeping stored values locale-independent.

Honor safe areas, system text scaling, focus order, and semantic labels. Provide localized loading, empty-results, denied-access, and recoverable-error states. Display user names and metadata as provided; do not translate them.

## Code Review and Code Smells

Review changed code for duplicated business rules, functions/classes with mixed responsibilities, deeply nested branches, long parameter lists, unexplained literals, mutable global state, hidden service lookups, unnecessary abstractions, and unreachable or unused code. Extract named policies/constants and smaller responsibilities when they clarify behavior; do not create abstractions solely to remove similar-looking lines.

Keep network and SDK side effects out of widget `build()` methods. Make asynchronous ownership and failures explicit. Empty error handlers, swallowed exceptions, discarded futures, and callbacks that outlive their owner require correction. Review descriptive names as part of readability, including variable names and measurement units.

The analyzer and lints automate part of this review; passing analysis does not prove the absence of code smells. Record a reason and focused follow-up for a necessary exception. Avoid arbitrary class/function line limits; use responsibility and testability to decide when to split.

## Comments, logging, and tests

Write comments and doc comments in English. Explain a non-obvious reason, platform constraint, invariant, workaround, or resource contract; do not narrate statements or repeat a descriptive variable/function name. Prefer clearer names or a smaller function when they remove the need for an explanatory comment.

Document public interfaces, failure behavior, units, and resource ownership with concise `///` comments. Keep comments accurate when behavior changes. Remove commented-out code, obsolete notes, decorative headings, tool-generated boilerplate, and speculative comments with no concrete purpose. A `TODO` identifies a specific remaining task and an issue reference when available; it must not hide an unfinished acceptance criterion.

First-party diagnostic logs stay local; advertising SDK transmissions are separately documented in [network-and-services.md](network-and-services.md). Do not log full paths, song metadata, audio content, or credentials by default. Use operation names and typed error codes. Detailed diagnostics must be opt-in and redacted before sharing.

Test observable behavior, including errors and boundaries. Use fake engines and repositories for deterministic tests; reserve real devices for platform, audio, and performance checks. See the [testing strategy](testing-strategy.md) for coverage scope and required evidence.
