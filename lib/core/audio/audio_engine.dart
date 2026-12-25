abstract interface class AudioEngine {
  Future<void> open(Uri source);

  Future<void> play();

  Future<void> pause();

  Future<void> seek(Duration position);

  Future<void> dispose();
}
