import 'dart:async';

import 'package:flutter_test/flutter_test.dart';
import 'package:musixflow/core/music/music_models.dart';
import 'package:musixflow/features/library/application/track_search.dart';

List<Track> _tracks(int count) => [
  for (var i = 0; i < count; i++)
    Track('t$i', i.isEven ? 'Canción $i' : 'Song $i', 'A', 'B', 'G', 60, 0),
];

void main() {
  test('an empty query returns the source itself', () {
    final tracks = _tracks(3);
    final search = TrackSearch()..update(tracks, '  ');
    addTearDown(search.dispose);

    expect(search.results, same(tracks));
  });

  test('a long search yields, keeps old results, then notifies once', () async {
    final tracks = _tracks(1000);
    final search = TrackSearch(sliceBudget: Duration.zero)..update(tracks, '');
    addTearDown(search.dispose);
    var notifications = 0;
    final done = Completer<void>();
    search.addListener(() {
      notifications++;
      done.complete();
    });

    search.update(tracks, 'cancion');
    expect(search.results, same(tracks));
    expect(search.isSearching, isTrue);
    await done.future;

    expect(search.isSearching, isFalse);
    expect(search.results, hasLength(500));
    expect(search.results.first.id, 't0');
    expect(notifications, 1);
  });

  test('a newer query cancels the running search', () async {
    final tracks = _tracks(1000);
    final search = TrackSearch(sliceBudget: Duration.zero);
    addTearDown(search.dispose);
    final completed = <int>[];
    final done = Completer<void>();
    search.addListener(() {
      completed.add(search.results.length);
      done.complete();
    });

    search
      ..update(tracks, 'cancion')
      ..update(tracks, 'song 999');
    await done.future;
    await Future<void>.delayed(const Duration(milliseconds: 20));

    expect(completed, [1]);
    expect(search.results.single.id, 't999');
  });

  test('disposal stops a running search', () async {
    final search = TrackSearch(sliceBudget: Duration.zero)
      ..update(_tracks(1000), 'song')
      ..dispose();

    await Future<void>.delayed(const Duration(milliseconds: 20));

    expect(search.results, isEmpty);
  });

  test('extending, shortening and replacing a query stay exact', () {
    final tracks = _tracks(40);
    final search = TrackSearch();
    addTearDown(search.dispose);
    int hits(String query) => (search..update(tracks, query)).results.length;

    expect(hits('song'), 20);
    expect(hits('song 1'), 6);
    expect(hits('song'), 20);
    expect(hits('cancion'), 20);
  });
}
