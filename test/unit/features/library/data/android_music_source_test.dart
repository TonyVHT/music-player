import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:musixflow/features/library/data/android_music_source.dart';
import 'package:musixflow/features/library/domain/music_source.dart';

void main() {
  final messenger =
      TestWidgetsFlutterBinding.ensureInitialized().defaultBinaryMessenger;
  const access = MethodChannel('com.tonyvht.musixflow/music_access');
  const index = MethodChannel('com.tonyvht.musixflow/music_index');
  const source = AndroidMusicSource(pageSize: 2);
  late List<MethodCall> calls;
  Object? Function(MethodCall call) reply = (_) => null;

  setUp(() {
    calls = [];
    for (final channel in [access, index]) {
      messenger.setMockMethodCallHandler(channel, (call) async {
        calls.add(call);
        return reply(call);
      });
      addTearDown(() => messenger.setMockMethodCallHandler(channel, null));
    }
  });

  Map<String, Object?> row({
    int id = 7,
    String path = 'Music/Artist/Album/song.mp3',
    Object? title = 'Song',
    Object? artist = 'Artist',
    Object? album = 'Album',
    Object? trackNumber = 1002,
    int modifiedAtSeconds = 9,
    int sizeBytes = 4096,
  }) => {
    'id': id,
    'uri': 'content://media/external_primary/audio/media/$id',
    'path': path,
    'title': title,
    'artist': artist,
    'album': album,
    'albumArtist': ' ',
    'genre': null,
    'durationMilliseconds': 61999,
    'trackNumber': trackNumber,
    'addedAtSeconds': 5,
    'modifiedAtSeconds': modifiedAtSeconds,
    'sizeBytes': sizeBytes,
  };

  Future<DiscoveredTrack> decode(Map<String, Object?> row) async {
    reply = (_) => [row];
    return (await source.tracks('external_primary')).tracks.single;
  }

  test('a row becomes a track with absent tags left empty', () async {
    final track = await decode(row());

    expect(track.mediaId, 7);
    expect('${track.source}', 'content://media/external_primary/audio/media/7');
    expect(
      (track.title, track.artist, track.album),
      ('Song', 'Artist', 'Album'),
    );
    expect((track.albumArtist, track.genre), (null, ''));
    expect((track.seconds, track.trackNumber), (61, 1002));

    final untagged = await decode(
      row(
        path: 'Music/Concert.FLAC',
        title: null,
        artist: '<unknown>',
        album: 'Music',
        trackNumber: 0,
      ),
    );
    expect(
      (untagged.title, untagged.artist, untagged.album),
      ('Concert', '', ''),
    );
    expect(untagged.trackNumber, isNull);
  });

  test('the revision follows the size and date of the file', () async {
    final revisions = {
      for (final changed in [
        row(),
        row(modifiedAtSeconds: 10),
        row(sizeBytes: 4097),
      ])
        (await decode(changed)).revision,
    };
    expect(revisions, hasLength(3));
    expect(revisions, contains((await decode(row(title: 'Other'))).revision));
  });

  test('a folder name is an album only when tags support it', () async {
    Future<String> album(String path, String album, {String? artist}) async =>
        (await decode(row(path: path, album: album, artist: artist))).album;

    expect(await album('Music/Horizonte/a.mp3', 'Horizonte'), '');
    expect(
      await album('Music/Horizonte/a.mp3', 'Horizonte', artist: 'Marea'),
      'Horizonte',
    );
    expect(await album('Download/a.mp3', 'Download', artist: 'Marea'), '');
    expect(await album('a.mp3', '0', artist: 'Marea'), '');
  });

  test('pages continue after the last row, even when it is skipped', () async {
    reply = (_) => [row(id: 1), row(id: 2, path: 'Music/tune.mid')];
    final first = await source.tracks('external_primary', afterMediaId: 0);
    expect(first.tracks.map((track) => track.mediaId), [1]);
    expect(first.nextAfterMediaId, 2);

    reply = (_) => [row(id: 3)];
    final last = await source.tracks('external_primary', afterMediaId: 2);
    expect(last.nextAfterMediaId, isNull);
    expect(calls.last.arguments, {
      'volume': 'external_primary',
      'after': 2,
      'limit': 2,
    });
  });

  test('volumes and access states are decoded', () async {
    reply = (_) => [
      {'id': 'external_primary', 'version': 'v1', 'indexing': true},
    ];
    final volume = (await source.volumes()).single;
    expect(
      (volume.id, volume.indexVersion, volume.isIndexing),
      ('external_primary', 'v1', true),
    );

    for (final expected in MusicAccess.values) {
      reply = (_) => expected.name;
      expect(await source.checkAccess(), expected);
      expect(await source.requestAccess(), expected);
    }
    reply = (_) => null;
    await source.openAccessSettings();
    expect(calls.last.method, 'openSettings');
  });

  test('platform errors and malformed replies become typed failures', () async {
    reply = (_) => throw PlatformException(code: 'access_denied');
    await expectLater(
      source.tracks('external_primary'),
      throwsA(MusicSourceFailure.accessDenied),
    );
    reply = (_) => throw PlatformException(code: 'index_unavailable');
    await expectLater(
      source.volumes(),
      throwsA(MusicSourceFailure.unavailable),
    );
    reply = (_) => 'unexpected';
    await expectLater(
      source.checkAccess(),
      throwsA(MusicSourceFailure.unavailable),
    );
    reply = (_) => [
      {'id': 1},
    ];
    await expectLater(
      source.tracks('external_primary'),
      throwsA(MusicSourceFailure.unavailable),
    );
    messenger.setMockMethodCallHandler(index, null);
    await expectLater(
      source.volumes(),
      throwsA(MusicSourceFailure.unavailable),
    );
  });
}
