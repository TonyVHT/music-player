import 'package:flutter_test/flutter_test.dart';
import 'package:musixflow/core/music/music_models.dart';

Track track(String album, String artist, {String? albumArtist}) =>
    Track('track', 'Title', artist, album, '', 30, 0, albumArtist: albumArtist);

void main() {
  test('BR-08 same-title albums from different artists remain distinct', () {
    expect(
      track('Greatest Hits', 'First').albumId,
      isNot(track('Greatest Hits', 'Second').albumId),
    );
  });

  test(
    'album artist groups compilation tracks and falls back only when absent',
    () {
      final first = track(
        'Compilation',
        'Singer A',
        albumArtist: 'Various Artists',
      );
      final second = track(
        'Compilation',
        'Singer B',
        albumArtist: 'Various Artists',
      );
      expect(first.albumId, second.albumId);
      expect(
        track('Compilation', 'Singer A', albumArtist: '  ').albumId,
        track('Compilation', 'Singer A').albumId,
      );
    },
  );

  test('identity normalizes case and NFC while retaining accents and missing sentinels', () {
    expect(
      track('Cafe\u0301', ' STRASSE ').albumId,
      track('CAFÉ', 'Straße').albumId,
    );
    expect(
      track('Cafe', 'Artist').albumId,
      isNot(track('Café', 'Artist').albumId),
    );
    expect(track(' ', ' ').albumId, (name: null, artist: null));
    expect(track('', 'First').albumId, isNot(track('', 'Second').albumId));
  });

  test('album tracks follow their numbers, then library order', () {
    Track numbered(String id, int? number) =>
        Track(id, id, 'Artist', 'Album', '', 60, 0, trackNumber: number);
    final album = groupAlbums([
      numbered('bonus', null),
      numbered('disc 2', 2001),
      numbered('second', 1002),
      numbered('first', 1001),
      numbered('hidden', null),
    ]).values.single;

    expect(album.tracks.map((track) => track.id), [
      'first',
      'second',
      'disc 2',
      'bonus',
      'hidden',
    ]);
  });
}
