import 'dart:math';

import '../../../core/music/music_models.dart';
import 'playback_session_state.dart';

/// Decides the next shuffled pass of a repeating queue.
///
/// The pass is planned once, so the track previewed before a wrap is the one
/// played after it.
class ShufflePassPlanner {
  ShufflePassPlanner(this._random);
  final Random _random;

  List<PlaybackEntry>? _plannedFrom;
  String? _lastTrackId;
  List<PlaybackEntry> _plan = const [];

  List<PlaybackEntry> plan(PlaybackSessionState session) {
    final lastTrackId = session.currentEntry?.trackId;
    if (identical(_plannedFrom, session.orderedEntries) &&
        _lastTrackId == lastTrackId) {
      return _plan;
    }
    final entries = [...session.orderedEntries]..shuffle(_random);
    // Avoid playing the same track twice in a row across the wrap.
    if (entries.isNotEmpty && entries.first.trackId == lastTrackId) {
      final alternative = entries.indexWhere(
        (entry) => entry.trackId != lastTrackId,
      );
      if (alternative >= 0) {
        final first = entries.first;
        entries[0] = entries[alternative];
        entries[alternative] = first;
      }
    }
    _plannedFrom = session.orderedEntries;
    _lastTrackId = lastTrackId;
    return _plan = List.unmodifiable(entries);
  }

  void discard() {
    _plannedFrom = null;
    _plan = const [];
  }
}
