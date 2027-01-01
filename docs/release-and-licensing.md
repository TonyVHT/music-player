# Release, Store Distribution & Open-Source Licensing

This document specifies MusicXFlow's licensing obligations, Google Play release checklist, iOS App Store status, and public repository standards.

---

## 1. Project License & Redistribution (`GPL-3.0-or-later`)

First-party code is licensed under **GNU GPL v3 or later** (SPDX: `GPL-3.0-or-later`), retaining `Copyright (C) 2026 Tony Villegas Hurtado` while each contributor retains authorship of their contributions. The normative reference is the [official GPL-3.0-or-later text](https://spdx.org/licenses/GPL-3.0-or-later.html) (especially Sections 4, 5, and 6); this summary adds no extra restrictions.

- Anyone may use, study, modify, redistribute, and sell the app without being required to modify it first.
- Redistributing binaries—including unmodified copies or Google Play releases—requires providing recipients with the **corresponding source code** for that exact version under GPL terms, including modifications and build scripts. Linking only to an upstream repo does not cover downstream modifications.
- Copyright notices, GPL license text, and dated modification notices must be preserved. The in-app **About** screen presents the notices required by `BR-11`. This does not impose advertising, fees, prior approval, or special store-listing credits.
- Private modifications carry no publication obligation, and contributors are never forced to submit upstream pull requests.
- Official releases will publish corresponding source code via versioned git tags and downloadable source archives. Contributions are accepted under `GPL-3.0-or-later`. Any future relicensing requires authorization from all affected copyright holders and components.

*(Rationale: MIT also preserves authorship notices but permits proprietary redistribution of modified binaries; GPLv3 ensures redistributed versions remain open source — see [GPLv3](https://choosealicense.com/licenses/gpl-3.0/) vs. [MIT](https://choosealicense.com/licenses/mit/).)*

---

## 2. Google Play Release Checklist (Android)

Google Play is the initial release channel. Before uploading any release build:

1. **SDK Levels:** Keep `minSdk = 26` (Android 8.0). Configure `targetSdk` and `compileSdk` separately; as of December 2026, new apps and updates must target **API 36 or higher**. Verify the [current Google Play target API policy](https://support.google.com/googleplay/android-developer/answer/11926878) on every release.
2. **Signed AAB & 16 KB Page Size:** Build a signed AAB including `arm64-v8a`. Verify [16 KB memory page-size compatibility](https://developer.android.com/guide/practices/page-sizes) for all native libraries (`Flutter`, `SQLite`, `libmpv`) and test installation and playback in a 16 KB environment (`NFR-13`).
3. **Minimal Permissions:** Request `READ_MEDIA_AUDIO` on API 33+ and `READ_EXTERNAL_STORAGE` with `maxSdkVersion="32"` on API 26–32. Declare only the foreground playback service and permissions required by the target SDK. `mpv_audio_kit` adds `FOREGROUND_SERVICE`, `FOREGROUND_SERVICE_MEDIA_PLAYBACK`, and `POST_NOTIFICATIONS`; the app never requests the last one because media controls do not need it. Never request broad storage access (`MANAGE_EXTERNAL_STORAGE`) or phone-state permissions (`READ_PHONE_STATE`). Verify background playback and denied-permission UX with notifications both allowed and denied.
4. **Merged Manifest & Privacy Policy:** Inspect the final merged AAB manifest to ensure `INTERNET` is present for approved ads/consent/update requests, cleartext traffic is disabled, and only justified permissions remain (`NFR-09`). Complete Google Play's Data Safety form and publish an accurate privacy policy per [Google Play User Data policies](https://support.google.com/googleplay/android-developer/answer/10144311) explaining local-only music access, banner/consent SDK data collection and sharing, the JSON endpoint and its hosting logs, and user privacy controls. Do not declare zero collection without matching evidence from all bundled SDKs.
5. **Corresponding Source Package:** Publish alongside each release the corresponding source archive, build instructions (with own signing key), dependency inventory, and legal texts. Link to it from both the Google Play listing and the in-app **About** screen (`BR-11`, `NFR-12`). Archive exact sources, patches, and build scripts for native libraries—linking to a moving upstream `latest` branch is insufficient.

---

## Advertising and Update Release Checks

Only banners are approved. Configure production ad IDs and privacy messages, use test ads outside production, audit SDK/native privacy manifests, and verify privacy-options access. Review [network-and-services.md](network-and-services.md) and the [UMP requirements](https://developers.google.com/admob/flutter/privacy). Purchases and other ad formats are not included.

Keep the first-party GPL license unchanged. Audit the advertising plugin and native/UMP SDK licenses separately before distribution. A permissive wrapper does not establish compatibility for the complete binary. An incompatible native SDK blocks the ad-enabled release until a compatible integration or an explicitly authorized licensing decision exists.

The feed URL and hosting/log-retention policy are pending. Before enabling updates, publish validated metadata only after the build is available in the matching store, confirm application ID/build/channel and HTTPS destination, and test malformed/offline responses. Google Play builds open their matching store listing only after user action; the JSON cannot deliver code or trigger direct installation. Follow [Google Play policy](https://support.google.com/googleplay/android-developer/answer/16559646).

## 3. iOS & App Store Distribution Note

iOS remains a supported technical target with local import and playback (`UC-01`, `UC-15`). However, **App Store distribution is not assumed compatible with GPLv3** by default:

- Before committing to an App Store release, evaluate whether Apple's App Store distribution terms allow compliance with GPLv3 and bundled LGPL library obligations.
- If an exception or alternative license is required, explicit authorization must be obtained from all affected copyright holders. Changing first-party licensing does not remove LGPL obligations for `libmpv`.
- Document the formal licensing decision before committing to App Store publication.

---

## 4. Public Repository Checklist

The public repository must maintain:

- `LICENSE` — Full text of GNU GPL v3 (with `README.md` and source headers specifying "v3 or later").
- `README.md` — Screenshots, build instructions, and project status.
- [Specification index](README.md), [coding standards](coding-standards.md), and [testing strategy](testing-strategy.md) — Current behavior and contributor checks.
- `CONTRIBUTING.md` — Bug reporting and contribution guidelines.
- `THIRD_PARTY_LICENSES.md` — Complete third-party license notices.
- [Native format matrix](audio-formats.md) — Decoder/container capabilities and limitations verified for the exact shipped binaries. Do not infer codec availability or license compliance from a full desktop FFmpeg installation.
- `pubspec.lock` — Committed once the Flutter project is initialized, paired with a per-release inventory of Dart dependencies and native libraries with their licenses and sources.
- Versioned git tags and downloadable corresponding source archives for every distributed binary, including build instructions.

Before an installable app exists, the root README must state the actual project stage. Add build instructions after toolchain validation and screenshots after the UI exists; do not publish placeholder commands or invented screenshots. The third-party notices file must distinguish proposed dependencies from audited release contents.

Before release, verify English and Spanish app strings, screenshots, and store text for the locales being published. Keep original license texts intact and available offline regardless of interface language (`BR-18`).

**Never commit** signing keys, credentials, or audio without redistribution rights. Test audio in every format must be self-authored with the necessary rights or covered by a license that permits the intended redistribution, with attribution and terms preserved.
