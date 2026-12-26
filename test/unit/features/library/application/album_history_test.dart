import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:musixflow/core/music/music_models.dart';
import 'package:musixflow/core/text/name_policy.dart';
import 'package:musixflow/features/equalizer/application/equalizer_controller.dart';
import 'package:musixflow/features/library/application/library_controller.dart';

Track track(
  String id,
  String album, {
  String artist = 'Artist',
  String? albumArtist,
}) => Track(id, id, artist, album, '', 30, 0, albumArtist: albumArtist);

void main() {
  test('BR-08 grouping and album favorites use the complete identity', () {
    final tracks = [
      track('a', 'Greatest Hits', artist: 'First'),
      track('b', 'Greatest Hits', artist: 'Second'),
    ];
    final container = ProviderContainer(
      overrides: [libraryTracksProvider.overrideWithValue(tracks)],
    );
    addTearDown(container.dispose);
    final library = container.read(libraryProvider.notifier);
    expect(container.read(libraryProvider).albums, hasLength(2));
    library.toggleAlbumFavorite(tracks.first.albumId);
    expect(container.read(libraryProvider).favoriteAlbums, {
      tracks.first.albumId,
    });
    expect(
      container.read(libraryProvider).favoriteAlbums,
      isNot(contains(tracks.last.albumId)),
    );
    library.recordHistory('a');
    library.recordHistory('b');
    expect(container.read(libraryProvider).albumHistory, [
      tracks.last.albumId,
      tracks.first.albumId,
    ]);
  });

  test(
    'BR-06 fifty tracks from one album do not evict earlier album history',
    () {
      final tracks = [
        track('old', 'Older'),
        for (var i = 0; i < 51; i++) track('new$i', 'Large album'),
      ];
      final container = ProviderContainer(
        overrides: [libraryTracksProvider.overrideWithValue(tracks)],
      );
      addTearDown(container.dispose);
      final library = container.read(libraryProvider.notifier);
      for (final track in tracks) {
        library.recordHistory(track.id);
      }
      final state = container.read(libraryProvider);
      expect(state.history, hasLength(50));
      expect(state.history, isNot(contains('old')));
      expect(state.albumHistory, [tracks.last.albumId, tracks.first.albumId]);
      expect(() => state.albumHistory.clear(), throwsUnsupportedError);
      expect(() => state.albums.clear(), throwsUnsupportedError);
      expect(
        () => state.albums.values.first.tracks.clear(),
        throwsUnsupportedError,
      );
    },
  );

  test('BR-06 keeps twenty distinct albums and moves a replay to the top', () {
    final tracks = [for (var i = 0; i < 22; i++) track('t$i', 'Album $i')];
    final container = ProviderContainer(
      overrides: [libraryTracksProvider.overrideWithValue(tracks)],
    );
    addTearDown(container.dispose);
    final library = container.read(libraryProvider.notifier);
    for (final track in tracks) {
      library.recordHistory(track.id);
    }
    library.recordHistory('t5');
    final state = container.read(libraryProvider);
    expect(state.albumHistory, hasLength(20));
    expect(state.albumHistory.toSet(), hasLength(20));
    expect(state.albumHistory.first, tracks[5].albumId);
    expect(state.albumHistory, isNot(contains(tracks.first.albumId)));
  });

  test('controllers enforce normalized uniqueness and allow renaming to their own key', () {
    final container = ProviderContainer();
    addTearDown(container.dispose);
    final library = container.read(libraryProvider.notifier);
    final equalizer = container.read(equalizerProvider.notifier);
    final id = library.createPlaylist(' Cafe\u0301 ');
    expect(container.read(libraryProvider).playlists.single.name, 'Café');
    expect(
      () => library.createPlaylist('CAFÉ'),
      throwsA(NameFailure.duplicate),
    );
    library.renamePlaylist(id, 'CAFÉ');
    final other = library.createPlaylist('Other');
    expect(
      () => library.renamePlaylist(other, 'Cafe\u0301'),
      throwsA(NameFailure.duplicate),
    );
    expect(equalizer.savePreset(' Straße '), isTrue);
    final preset = container.read(equalizerProvider).presets.single;
    expect(preset.name, 'Straße');
    expect(
      () => equalizer.savePreset('STRASSE'),
      throwsA(NameFailure.duplicate),
    );
    equalizer.renamePreset(preset.id, 'STRASSE');
    equalizer.savePreset('Other');
    final otherPreset = container.read(equalizerProvider).presets.last.id;
    expect(
      () => equalizer.renamePreset(otherPreset, 'straße'),
      throwsA(NameFailure.duplicate),
    );
    expect(() => library.createPlaylist(''), throwsA(NameFailure.empty));
    expect(() => equalizer.savePreset('x' * 26), throwsA(NameFailure.invalid));
  });
}
