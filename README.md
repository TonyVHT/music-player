# MusicXFlow

An open-source music player with offline local playback, built for Android and iOS with Flutter.

MusicXFlow is in early development. The Flutter scaffold exists; release features and device validation are pending, and there is no installable release yet. The proposed audio engine must pass a prototype before it is adopted.

## Planned features

- Local music library, search, playlists, favorites, and listening history.
- Lossless and compressed formats decoded by the bundled audio engine, including FLAC, ALAC, WAV, MP3, AAC/M4A, Opus, and Vorbis; see the [format matrix](docs/audio-formats.md) and its validation status.
- Background playback with lock-screen, headset, and Bluetooth controls.
- A 10-band equalizer with built-in and custom presets.
- English and Spanish interface.
- No account required; the local music library works without a connection.
- Banner advertising with consent/privacy controls.
- Optional automatic and manual update checks through a JSON feed; the endpoint is pending.
- Riverpod for application state and dependency injection.

Network access is used for ads, consent, and update metadata. Local audio and library data are not uploaded or used for ad targeting. Advertising SDK data use must be disclosed accurately; see [advertising and update requirements](docs/network-and-services.md).

Google Play is the initial distribution target. iOS is a technical target; App Store distribution depends on resolving the licensing requirements described in [release and licensing](docs/release-and-licensing.md).

## Documentation

Start with the [project specification](docs/README.md). Development rules are in [coding standards](docs/coding-standards.md), and verification requirements are in [testing strategy](docs/testing-strategy.md).

Build and installation instructions will be completed as the toolchain and platform builds are validated. Feature tests and release/device evidence remain pending.

## Contributing

See [CONTRIBUTING.md](CONTRIBUTING.md) for bug reports, documentation changes, and code contributions. Code, comments, identifiers, and developer documentation use English. The interface supports English and Spanish.

## License

Copyright (C) 2026 Tony Villegas Hurtado.

MusicXFlow is licensed under the GNU General Public License, version 3 or later (`GPL-3.0-or-later`). You may use, modify, and redistribute it under those terms. It comes without warranty. See [LICENSE](LICENSE).

Third-party components retain their own licenses; see [THIRD_PARTY_LICENSES.md](THIRD_PARTY_LICENSES.md).
