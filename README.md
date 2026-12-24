# MusicXFlow

An open-source, offline music player for local audio files, built for Android and iOS with Flutter.

MusicXFlow is in the specification stage. The Flutter app has not been initialized, and there is no installable release yet. The proposed audio engine must pass a prototype before it is adopted.

## Planned features

- Local music library, search, playlists, favorites, and listening history.
- Lossless and compressed formats decoded by the bundled audio engine, including FLAC, ALAC, WAV, MP3, AAC/M4A, Opus, and Vorbis; see the [format matrix](docs/audio-formats.md) and its validation status.
- Background playback with lock-screen, headset, and Bluetooth controls.
- A 10-band equalizer with built-in and custom presets.
- English and Spanish interface.
- No account, telemetry, or network access required by the app.

Google Play is the initial distribution target. iOS is a technical target; App Store distribution depends on resolving the licensing requirements described in [release and licensing](docs/release-and-licensing.md).

## Documentation

Start with the [project specification](docs/README.md). Development rules are in [coding standards](docs/coding-standards.md), and verification requirements are in [testing strategy](docs/testing-strategy.md).

Build and installation commands will be added after the Flutter project and its toolchain have been validated. There are no application tests or builds to run at this stage.

## Contributing

See [CONTRIBUTING.md](CONTRIBUTING.md) for bug reports, documentation changes, and code contributions. Code, comments, identifiers, and developer documentation use English. The interface supports English and Spanish.

## License

Copyright (C) 2026 Tony Villegas Hurtado.

MusicXFlow is licensed under the GNU General Public License, version 3 or later (`GPL-3.0-or-later`). You may use, modify, and redistribute it under those terms. It comes without warranty. See [LICENSE](LICENSE).

Third-party components retain their own licenses; see [THIRD_PARTY_LICENSES.md](THIRD_PARTY_LICENSES.md).
