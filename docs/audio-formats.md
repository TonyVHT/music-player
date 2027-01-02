# Audio Formats

MusicXFlow uses the decoders and container readers included in the pinned `mpv_audio_kit` native binaries. It does not add a second playback engine, download codecs, or transcode files to make them playable. The source files and imported copies retain their original bytes.

The engine's bundled libmpv/FFmpeg build determines format availability. The [upstream build scripts](https://github.com/ales-drnz/libmpv-scripts) allow individual decoders to be enabled or removed, so the formats supported by a full FFmpeg installation are not proof of support in a packaged mobile binary. `SPIKE-01` records the actual decoder inventory and verifies files on Android and iOS before the release support list is published.

## Format matrix

The matrix covers common local music formats to verify with the bundled engine. It is a validation baseline, not a claim that this repository already contains tested application builds. No external decoder is introduced to satisfy a row. If a bundled binary lacks a format or profile, record the limitation and update this matrix before adopting the baseline.

| Codec / audio format | Common containers and extensions | Metadata to read when present | Reference fixtures |
| :--- | :--- | :--- | :--- |
| MP3 | MPEG audio, `.mp3` | ID3v1, ID3v2.3, ID3v2.4 | CBR/VBR, 32–320 kbps; 44.1/48 kHz |
| FLAC (lossless) | Native FLAC, `.flac` | Vorbis comments and FLAC picture blocks | 16/24-bit PCM; 44.1, 48, 88.2, 96, 176.4, and 192 kHz |
| ALAC (lossless) | MP4 audio, `.m4a` | MP4/iTunes metadata atoms and embedded cover art | 16/24-bit PCM; 44.1, 48, 88.2, 96, 176.4, and 192 kHz |
| WAV (uncompressed PCM) | RIFF/WAVE, `.wav` | RIFF INFO and embedded ID3 where exposed by the engine | 16/24-bit integer and 32-bit float; 44.1, 48, 88.2, 96, 176.4, and 192 kHz |
| AAC | MP4 audio `.m4a`, or ADTS `.aac` | MP4/iTunes atoms for M4A; raw ADTS may have no tags or artwork | AAC-LC, HE-AAC, and HE-AAC v2 profiles present in the bundled decoder; 44.1/48 kHz decoded output |
| Opus | Ogg, `.opus` and `.ogg` | OpusTags comments and embedded artwork when exposed by the engine | Mono/stereo; 48 kHz decoded output |
| Vorbis | Ogg, `.ogg` and `.oga` | Vorbis comments and embedded artwork when exposed by the engine | Mono/stereo; 44.1/48 kHz |

M4A and Ogg identify containers, not one codec. Probe the contents to distinguish AAC from ALAC and Vorbis from Opus. An extension or MIME type helps discovery but does not establish whether a stream is valid or playable. Do not apply the MP3 bitrate range to lossless formats or treat lossy-codec sample format as the original recording's bit depth.

Other local audio formats already exposed by the same bundled engine can be indexed and played after validation. Keep the published support list tied to the exact engine version and native artifacts; do not claim every format supported by upstream FFmpeg. Formats requiring an extra decoder, a custom codec build, DRM access, or conversion are outside this release scope. Advertising and update metadata traffic described in [network-and-services.md](network-and-services.md) does not enable music streaming or remote music imports.

## Discovery and metadata

Android scanning considers the supported local audio entries returned by MediaStore rather than filtering to `audio/mpeg`. Files that the provider does not index are outside automatic scanning; do not request broad storage permissions to find them. The existing duration, ringtone, and notification exclusions still apply.

The iOS document picker allows audio files and folders for the native format set. Accept case-insensitive extensions and use engine probing to validate contents. Unsupported streams are reported and skipped without losing successfully imported files or existing references (`BR-15`, `BR-16`).

Normalize available title, artist, album artist, album, genre, track number, duration, and cover art into the existing domain model. Use the metadata systems in the matrix and `BR-05` fallbacks when fields are absent. The app reads tags; tag editing remains out of scope. For ID3, test only encodings valid for each tag version: ID3v1 Latin-1, ID3v2.3 Latin-1/UTF-16, and ID3v2.4 Latin-1/UTF-16/UTF-16BE/UTF-8. Do not require every container to carry every field or embedded artwork.

Record codec, container, source sample rate, source bit depth when meaningful, and channel count in diagnostic test reports. Missing format-specific metadata must not prevent otherwise valid playback.

## Decoding, equalizer, and output

Lossless decoding preserves the encoded PCM content; device output is a separate step. Do not re-encode imports or convert a FLAC/ALAC/WAV file into MP3 for playback.

- **EQ enabled:** The app's EQ chain runs on 64-bit floating-point PCM at the rate of the file, as defined in [architecture.md](architecture.md#equalizer-dsp-specification). A 24-bit/192 kHz source is equalized at 192 kHz. Only files below 44.1 kHz are resampled.
- **Surround files:** The engine mixes them down to the channels of the output and lowers the level so that the sum cannot clip.
- **EQ disabled:** Bypass the app's preamp, bands, and limiter. Do not force a sample rate or a 16-bit format from application settings; 32-bit floating-point output keeps 24-bit samples on Android. Let the engine negotiate output with the OS and device. The OS, audio route, or hardware may still resample or convert the signal.
- **Output claims:** File decoding support does not guarantee 192 kHz hardware output, exclusive output, Bluetooth losslessness, or bit-perfect playback. Dedicated output modes and those guarantees are outside this release scope.

The cross-platform EQ response comparison uses a 48 kHz source and stays at the DSP output before device conversion. Test mixed-rate queue transitions and bypass changes separately for clicks, interruptions, correct positions, and state persistence. Test source rates and bit depths from the matrix without assuming that the phone's output uses the same values.

## Test library

The fixed performance library contains **5,000 local audio files** with this composition:

| Format family | File count |
| :--- | ---: |
| MP3 | 1,500 |
| FLAC | 1,000 |
| ALAC / M4A | 500 |
| PCM WAV | 500 |
| AAC / M4A and ADTS | 500 |
| Opus / Ogg | 500 |
| Vorbis / Ogg | 500 |
| **Total** | **5,000** |

Include mono/stereo files, varied durations, tagged/untagged files, and artwork where supported. Distribute the PCM source rates and bit depths from the matrix across the lossless families, with at least one fixture per listed rate and depth for each applicable family; include both combinations at the low/high boundaries, including 24-bit/192 kHz. AAC fixtures cover each advertised profile/container combination available in the bundled engine.

The manifest records file paths, sizes, durations, checksums, codec/container, sample rate, meaningful source bit depth, channel count, metadata expectations, artwork presence, and provenance/redistribution terms. Pin the manifest and fixture version with benchmark reports. A format/profile missing from the actual binary must be resolved in the documented baseline and corpus before measurements establish a release baseline; do not silently replace its files with MP3s.

Use a separate negative-fixture set for unsupported codecs, misleading extensions, DRM, corrupted/truncated files, and invalid metadata. Do not include non-playable files in playback timing samples. Use existing, redistributable fixtures with recorded provenance; fixture acquisition is a separate implementation task.

## Validation report

For each platform/native binary, record the library version/build revision, available decoders and container readers, fixture IDs, tag/artwork extraction, play/pause, seek, natural completion, and results with EQ on/off. In the prototype, exercise each baseline format and the 16-bit/44.1 kHz and 24-bit/192 kHz lossless boundaries; the complete matrix is a release check.

Archive source and output parameter observations separately. Decoder presence alone does not prove that the full codec/container/metadata combination works. Build/license changes require this check again. See the [mpv manual](https://mpv.io/manual/stable/) for decoder information and audio-output negotiation, and [FFmpeg codecs](https://ffmpeg.org/ffmpeg-codecs.html) for codec terminology.
