# Third-party licenses

The application's **About → Licenses** screen uses Flutter's `LicenseRegistry`
and `LicensePage` to display original license texts offline. Flutter collects
runtime Dart/Flutter dependency notices into the build's `NOTICES` asset. The
app also registers the native notices and Unicode data notice below, without
creating an audio engine. This document describes the source integration; it is
not an audit of a distributed Android or iOS binary.

## Resolved direct components

| Component | Resolved version | Notice |
| :--- | :--- | :--- |
| Flutter and Flutter localizations | 3.50.4 SDK | BSD-3-Clause and bundled component notices |
| flutter_riverpod | 3.5.0 | MIT |
| material_ui | 1.14.0 | BSD-3-Clause |
| intl | 0.20.3 | BSD-3-Clause |
| characters | 1.4.1 | BSD-3-Clause |
| unorm_dart | 0.3.2 | MIT; Unicode 17.0 normalization data |
| mpv_audio_kit | 0.9.4 | BSD-3-Clause wrapper; separate native component terms |
| drift | 2.36.0 | MIT |
| sqlite3 | 3.9.4 | MIT wrapper; bundled SQLite is public domain |
| path_provider | 2.1.7 | BSD-3-Clause |
| Unicode CaseFolding data | 17.0.0 | Unicode License v3 |

`pubspec.lock` records the resolved Dart dependencies. Keep the original package
license texts collected by Flutter; the app's GPL does not replace those terms.

## Native audio and Unicode data

`assets/legal/native_licenses.json` contains the 48 native notice groups provided
by the resolved `mpv_audio_kit` 0.9.4 package for libmpv release `r32`, including
libmpv, FFmpeg and their bundled components. Texts and component names are copied
unchanged from that package's generated native notice data. The manifest records
the package version, native release and source SHA-256. Regenerate it after a
native dependency change with `python3 tool/export_native_licenses.py`, then
review the resulting notices against the actual target binaries.

The app uses libmpv under LGPL-3.0-or-later; its components retain their respective
terms. Full texts are accessible through the offline licenses screen even before
playback initializes. The existence of those texts does not establish native
binary provenance, corresponding-source availability, or distribution compliance.

`lib/core/text/unicode_case_folding.g.dart` is generated from the Unicode 17.0.0
[CaseFolding.txt](https://www.unicode.org/Public/17.0.0/ucd/CaseFolding.txt), using
the default full `C`/`F` mappings. `tool/generate_case_folding.py` verifies the
source SHA-256 before generation. The original Unicode License v3 text is
preserved in `assets/legal/unicode.txt` and registered for offline display.
NFC/NFD normalization uses the exact `unorm_dart` 0.3.2 dependency on both
platforms. Updating this data or dependency requires reviewing identity-key
compatibility before persistent data is introduced.

## Release inventory

Before distributing a binary, complete an inventory of the components actually
included in that binary. Record each component's name, exact version or native
build revision, license, copyright notices, source location, and any patches.
Verify that required texts are included in the distribution and available offline.

Cover transitive Dart packages, the Flutter engine, SQLite, libmpv, FFmpeg, and their bundled components. The proposed banner integration also requires separate inventory and license compatibility review of the Flutter ad plugin, native ad SDKs, and consent SDKs; these are not approved by selecting an open-source wrapper. `pubspec.lock` alone does not describe native binary contents.

Keep corresponding sources and build scripts for the exact native artifacts distributed, including instructions for replacing libraries where required. Follow [release and licensing](docs/release-and-licensing.md) before publishing.
