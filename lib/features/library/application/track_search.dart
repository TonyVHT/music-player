import 'dart:async';

import 'package:flutter/foundation.dart';

import '../../../core/music/music_models.dart';
import '../../../core/text/text_normalization.dart';

/// Filters tracks in short slices so a large library never blocks a frame.
///
/// The first slice runs inside [update], so ordinary libraries finish
/// synchronously. Longer searches keep the previous [results] and notify
/// listeners once they complete; a newer update cancels them.
class TrackSearch extends ChangeNotifier {
  TrackSearch({this.sliceBudget = const Duration(milliseconds: 6)});

  /// Leaves the rest of a 16 ms frame for building and painting.
  final Duration sliceBudget;
  static const _tracksPerClockCheck = 64;

  List<Track>? _source;
  String _key = '';
  List<Track>? _completedSource;
  String _completedKey = '';
  List<Track> _results = const [];
  int _generation = 0;

  List<Track> get results => _results;

  /// Whether [results] still belong to an earlier update.
  bool get isSearching =>
      !identical(_source, _completedSource) || _key != _completedKey;

  /// Safe to call while building: it never notifies synchronously.
  void update(List<Track> source, String query) {
    final key = searchable(query);
    if (identical(source, _source) && key == _key) return;
    _source = source;
    _key = key;
    final generation = ++_generation;
    if (key.isEmpty) {
      _complete(source);
      return;
    }
    // Extending a query can only narrow the matches already found.
    final candidates =
        identical(source, _completedSource) && key.contains(_completedKey)
        ? _results
        : source;
    final iterator = candidates.iterator;
    final matches = <Track>[];
    if (_runSlice(iterator, key, matches)) {
      _complete(List.unmodifiable(matches));
    } else {
      unawaited(_continue(iterator, key, matches, generation));
    }
  }

  Future<void> _continue(
    Iterator<Track> iterator,
    String key,
    List<Track> matches,
    int generation,
  ) async {
    var finished = false;
    while (!finished) {
      await Future<void>.delayed(Duration.zero);
      if (generation != _generation) return;
      finished = _runSlice(iterator, key, matches);
    }
    _complete(List.unmodifiable(matches));
    notifyListeners();
  }

  bool _runSlice(Iterator<Track> iterator, String key, List<Track> matches) {
    final clock = Stopwatch()..start();
    var visited = 0;
    while (iterator.moveNext()) {
      final track = iterator.current;
      if (track.searchKey.contains(key)) matches.add(track);
      if (++visited % _tracksPerClockCheck == 0 &&
          clock.elapsed >= sliceBudget) {
        return false;
      }
    }
    return true;
  }

  void _complete(List<Track> results) {
    _results = results;
    _completedSource = _source;
    _completedKey = _key;
  }

  @override
  void dispose() {
    _generation++;
    super.dispose();
  }
}
