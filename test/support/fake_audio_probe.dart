import 'package:musixflow/core/audio/audio_probe.dart';

/// Finds MP3 audio in every file except those in [unreadable].
class FakeAudioProbe implements AudioProbe {
  final unreadable = <Uri>{};
  final probed = <Uri>[];
  int disposeCount = 0;

  /// Runs before each answer.
  void Function()? onProbe;

  @override
  Future<AudioFormat?> probe(Uri source) async {
    probed.add(source);
    onProbe?.call();
    return unreadable.contains(source) ? null : mp3Format;
  }

  @override
  Future<void> dispose() async => disposeCount++;
}

const mp3Format = AudioFormat(codec: 'mp3', container: 'mp3');
