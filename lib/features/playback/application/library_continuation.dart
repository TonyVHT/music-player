import '../../../core/music/music_models.dart';

/// Library tracks that can follow an exhausted queue, each offered once.
///
/// The library is frozen when the traversal begins, so tracks added or removed
/// while playback recovers from errors cannot extend it (BR-17).
class LibraryContinuation {
  List<Track>? _library;
  Iterator<Track>? _candidates;
  final _offeredTrackIds = <String>{};

  /// Freezes [library] unless a traversal is already in progress.
  void begin(List<Track> library) => _library ??= library;

  void reset() {
    _library = null;
    _candidates = null;
    _offeredTrackIds.clear();
  }

  /// The next eligible track after [originTrackId] in library order, wrapping
  /// once. The origin only matters for the first call of a traversal.
  Track? next({
    required String? originTrackId,
    required Set<String> queuedTrackIds,
    required bool Function(Track) isAvailable,
  }) {
    final library = _library ?? const <Track>[];
    if (library.isEmpty) return null;
    final candidates = _candidates ??= _tracksAfter(originTrackId, library);
    while (candidates.moveNext()) {
      final track = candidates.current;
      if (!queuedTrackIds.contains(track.id) &&
          _offeredTrackIds.add(track.id) &&
          isAvailable(track)) {
        return track;
      }
    }
    return null;
  }

  static Iterator<Track> _tracksAfter(String? trackId, List<Track> library) {
    final origin = library.indexWhere((track) => track.id == trackId);
    return Iterable.generate(
      library.length,
      (offset) => library[(origin + offset + 1) % library.length],
    ).iterator;
  }
}
