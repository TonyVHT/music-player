import 'dart:async';
import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:mpv_audio_kit/mpv_audio_kit.dart' as mpv;
import 'package:musixflow/core/audio/audio_engine_failure.dart';
import 'package:musixflow/core/audio/mpv_audio_probe.dart';

import '../../../support/file_references.dart';

/// These tests run the bundled engine of the development computer.
void main() {
  late MpvAudioProbe probe;
  late Directory directory;
  var playerCount = 0;
  mpv.Player createPlayer() {
    playerCount++;
    return mpv.Player();
  }

  setUpAll(mpv.MpvAudioKit.ensureInitialized);
  setUp(() {
    playerCount = 0;
    probe = MpvAudioProbe(createPlayer);
    directory = Directory.systemTemp.createTempSync('musixflow_probe');
  });
  tearDown(() async {
    await probe.dispose();
    directory.deleteSync(recursive: true);
  });

  File fixture(String name) => File('test/fixtures/audio/$name');
  File written(String name, List<int> bytes) =>
      File('${directory.path}/$name')..writeAsBytesSync(bytes);
  Future<String?> codecOf(File file) async =>
      (await probe.probe(file.absolute.uri))?.codec;

  test('the contents tell the formats of the matrix apart', () async {
    final found = <String, (String, String)>{};
    for (final name in _formats.keys) {
      final format = (await probe.probe(fixture(name).absolute.uri))!;
      found[name] = (format.codec, format.container);
    }
    expect(found, _formats);
    expect(playerCount, 1);
  });

  test('files read in quick succession keep their own format', () async {
    final names = ['flac.flac', 'mp3.mp3', 'vorbis.ogg', 'video.m4a'];
    final expected = ['flac', 'mp3', 'vorbis', null];
    for (var round = 0; round < 60; round++) {
      final found = [for (final name in names) await codecOf(fixture(name))];
      expect(found, expected, reason: 'round $round');
    }
    expect(playerCount, 1);
  });

  test('a misleading extension does not change the result', () async {
    final renamed = written('song.flac', fixture('mp3.mp3').readAsBytesSync());
    expect(await codecOf(renamed), 'mp3');
  });

  test('files without playable audio are told apart from the rest', () async {
    final flac = fixture('flac.flac').readAsBytesSync();
    for (final file in [
      written('empty.mp3', const []),
      written('text.mp3', 'This is not music.'.codeUnits),
      written('header.flac', flac.sublist(0, 40)),
      written(
        'damaged.flac',
        [...flac]..fillRange(_flacAudioStart, flac.length, 0),
      ),
      fixture('video.m4a'),
      File('${directory.path}/missing.mp3'),
    ]) {
      // The previous file must not answer for the next one.
      expect(await codecOf(fixture('alac.m4a')), 'alac');
      expect(await codecOf(file), isNull, reason: file.path);
    }
    expect(await codecOf(fixture('vorbis.ogg')), 'vorbis');
    // None of them had to wait for the timeout, which replaces the player.
    expect(playerCount, 1);
  });

  test('files that refer to others are not followed', () async {
    final references = await FileReferences.start();
    for (final file in references.files) {
      expect(await probe.probe(file), isNull, reason: '$file');
    }
    expect(references.requestCount, 0);
  });

  test('the file keeps its bytes', () async {
    final bytes = fixture('aac.m4a').readAsBytesSync();
    final file = written('song.m4a', bytes);
    final modified = file.lastModifiedSync();
    await probe.probe(file.uri);
    expect(file.readAsBytesSync(), bytes);
    expect(file.lastModifiedSync(), modified);
    expect(directory.listSync(), hasLength(1));
  });

  test('a file that blocks the engine is unreadable and releases it', () async {
    final blocked = _BlockedPlayer(() async {});
    final players = [blocked, createPlayer()];
    probe = MpvAudioProbe(
      () => players.removeAt(0),
      timeout: const Duration(milliseconds: 500),
    );
    expect(await codecOf(fixture('mp3.mp3')), isNull);
    expect(blocked.disposeCount, 1);
    expect(await codecOf(fixture('mp3.mp3')), 'mp3');
  });

  for (final (name, configure) in [
    ('blocks', () => Completer<void>().future),
    ('fails', () async => throw const mpv.PlayerDisposedException()),
  ]) {
    test('an engine that $name while starting is released', () async {
      final player = _BlockedPlayer(configure);
      probe = MpvAudioProbe(
        () => player,
        timeout: const Duration(milliseconds: 10),
      );
      await expectLater(
        codecOf(fixture('mp3.mp3')),
        throwsA(AudioEngineFailure.operationFailed),
      );
      expect(player.disposeCount, 1);
    });
  }

  test('an engine that cannot start is a typed failure', () async {
    probe = MpvAudioProbe(
      () => throw const mpv.PlayerInitException('no library'),
    );
    await expectLater(
      codecOf(fixture('mp3.mp3')),
      throwsA(AudioEngineFailure.operationFailed),
    );
  });
}

const _flacAudioStart = 8256;

class _BlockedPlayer extends Fake implements mpv.PlayerApi {
  _BlockedPlayer(this._configure);
  final Future<void> Function() _configure;
  int disposeCount = 0;

  @override
  Future<void> setRawProperty(String name, String value) async {}
  @override
  Future<void> setAudioDriver(String driver) => _configure();

  @override
  Future<void> stop({bool keepPlaylist = false}) => Completer<void>().future;

  // A blocked engine may not finish closing either.
  @override
  Future<void> dispose() {
    disposeCount++;
    return Completer<void>().future;
  }
}

const _mp4 = 'mov,mp4,m4a,3gp,3g2,mj2';
const _formats = {
  'mp3.mp3': ('mp3', 'mp3'),
  'flac.flac': ('flac', 'flac'),
  'alac.m4a': ('alac', _mp4),
  'aac.m4a': ('aac', _mp4),
  'adts.aac': ('aac', 'aac'),
  'opus.ogg': ('opus', 'ogg'),
  'vorbis.ogg': ('vorbis', 'ogg'),
  'wav.wav': ('pcm_s16le', 'wav'),
};
