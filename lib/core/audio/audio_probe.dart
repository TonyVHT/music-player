/// What a file contains, which its extension does not establish.
class AudioFormat {
  const AudioFormat({required this.codec, required this.container});

  /// Names used by the engine, such as `alac` in `mov,mp4,m4a,3gp,3g2,mj2`.
  final String codec, container;
}

/// Checks files with the playback engine, without playing or changing them.
abstract interface class AudioProbe {
  /// Null when the engine cannot read [source] or decode audio from it.
  Future<AudioFormat?> probe(Uri source);
  Future<void> dispose();
}
