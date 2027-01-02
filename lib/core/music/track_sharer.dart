/// The song is gone or the system cannot share it.
class TrackShareFailure implements Exception {
  const TrackShareFailure();
}

/// Hands a song's file to another app, chosen by the Listener.
abstract interface class TrackSharer {
  /// Returns once the system shows its choices. Throws [TrackShareFailure].
  Future<void> share(Uri source);
}
