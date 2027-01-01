import 'dart:typed_data';

/// What the system shows for the current track.
class NowPlaying {
  const NowPlaying({
    required this.title,
    required this.artist,
    required this.album,
    required this.hasNext,
    this.artwork,
  });

  /// Empty texts are not shown.
  final String title, artist, album;

  /// Whether the system offers to skip forward.
  final bool hasNext;

  /// An encoded image; null leaves the choice to the cover in the file.
  final Uint8List? artwork;
}

/// Commands from the lock screen, the notification, headsets, and cars.
enum SystemCommand { play, pause, togglePlay, next, previous }

/// Optional system controls of an engine.
///
/// While a track is shown, playback continues in the background, and the
/// engine pauses for calls, other players, and disconnected headphones. It
/// resumes by itself only after a temporary interruption.
abstract interface class AudioEngineSystemControls {
  /// Includes the pauses and resumes caused by interruptions.
  ///
  /// The engine has already applied play, pause, and seeking to the source it
  /// has open. Changing track is left to the queue's owner.
  Stream<SystemCommand> get systemCommands;

  /// Null removes the controls.
  Future<void> showNowPlaying(NowPlaying? nowPlaying);
}
