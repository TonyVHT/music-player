import 'dart:async';

import 'package:flutter_test/flutter_test.dart';
import 'package:musixflow/core/audio/audio_probe.dart';
import 'package:musixflow/features/library/application/library_scanner.dart';
import 'package:musixflow/features/library/domain/music_source.dart';
import 'package:musixflow/features/library/domain/track_scan_repository.dart';

import '../../../../support/fake_audio_probe.dart';
import '../../../../support/fake_music_source.dart';

void main() {
  late FakeMusicSource source;
  late _RecordingRepository repository;
  late FakeAudioProbe probe;
  setUp(() {
    source = FakeMusicSource(
      files: {
        'phone': [discovered(1), discovered(2), discovered(3)],
        'card': [discovered(4)],
      },
    );
    repository = _RecordingRepository();
    probe = FakeAudioProbe();
  });

  Future<TrackScanSummary?> scan({
    void Function(int)? onProgress,
    bool Function()? isCanceled,
  }) => LibraryScanner(source, repository, [probe]).scan(
    onProgress: onProgress ?? (_) {},
    isCanceled: isCanceled ?? () => false,
  );

  test('every page of every volume is staged before one commit', () async {
    final progress = <int>[];
    await scan(onProgress: progress.add);

    expect(repository.staged, {
      'phone': [1, 2, 3],
      'card': [4],
    });
    expect(progress.toSet(), {0, 1, 2, 3, 4});
    expect(repository.formats.keys, {
      for (var id = 1; id <= 4; id++) 'Music/$id.mp3',
    });
    expect(repository.committed.map((volume) => volume.id), ['phone', 'card']);
    expect(
      repository.committed.every((volume) => volume.confirmsRemovals),
      isTrue,
    );
  });

  test('only files without a known format are probed', () async {
    repository.known = {'Music/1.mp3': mp3Format, 'Music/3.mp3': mp3Format};
    final progress = <int>[];
    await scan(onProgress: progress.add);

    expect(probe.probed, [discovered(2).source, discovered(4).source]);
    expect(repository.formats, hasLength(4));
    expect(progress.last, 4);
  });

  test('an unreadable file is staged without a format', () async {
    probe.unreadable.add(discovered(2).source);
    final progress = <int>[];
    await scan(onProgress: progress.add);

    expect(repository.staged['phone'], [1, 2, 3]);
    expect(repository.formats.keys, isNot(contains('Music/2.mp3')));
    expect(progress.last, 3);
  });

  test('canceling stops between two files of a page', () async {
    var isCanceled = false;
    probe.onProbe = () => isCanceled = true;

    expect(await scan(isCanceled: () => isCanceled), isNull);
    expect(probe.probed, hasLength(1));
    expect(repository.commitCount, 0);
  });

  test('probes share the files and read at the same time', () async {
    final probes = [_GatedProbe(), _GatedProbe()];
    final result = LibraryScanner(
      source,
      repository,
      probes,
    ).scan(onProgress: (_) {}, isCanceled: () => false);
    await pumpEventQueue();
    expect(probes.map((probe) => probe.probed), [
      [discovered(1).source],
      [discovered(2).source],
    ]);

    for (final probe in probes) {
      probe.gate.complete();
    }
    await result;
    expect(
      [for (final probe in probes) ...probe.probed],
      unorderedEquals([for (var id = 1; id <= 4; id++) discovered(id).source]),
    );
    expect(repository.formats, hasLength(4));
  });

  test('a failed probe stops the others before the scan ends', () async {
    final failing = FakeAudioProbe()..onProbe = () => throw StateError('probe');
    final waiting = _GatedProbe();
    var hasEnded = false;
    final result = expectLater(
      LibraryScanner(source, repository, [
        failing,
        waiting,
      ]).scan(onProgress: (_) {}, isCanceled: () => false),
      throwsStateError,
    ).whenComplete(() => hasEnded = true);
    await pumpEventQueue();
    expect(hasEnded, isFalse);

    waiting.gate.complete();
    await result;
    expect(waiting.probed, [discovered(2).source]);
    expect(repository.commitCount, 0);
  });

  test('a volume ejected during the scan is not reconciled', () async {
    source.onPage = () async {
      if (source.pageCount == 3) source.files.remove('card');
    };
    await scan();

    expect(repository.committed.map((volume) => volume.id), ['phone']);
  });

  test('an index rebuilt during the scan is not reconciled', () async {
    source.onPage = () async => source.indexVersion = 'v2';
    await scan();

    expect(repository.committed, isEmpty);
  });

  test('removals are not confirmed while the system is indexing', () async {
    source.onPage = () async => source.isIndexing = true;
    await scan();

    expect(repository.committed, hasLength(2));
    expect(
      repository.committed.any((volume) => volume.confirmsRemovals),
      isFalse,
    );
  });

  test('canceling, failing, or losing access never commits', () async {
    expect(await scan(isCanceled: () => source.pageCount > 1), isNull);

    source.failure = MusicSourceFailure.unavailable;
    await expectLater(scan(), throwsA(MusicSourceFailure.unavailable));

    source
      ..failure = null
      ..onPage = () async => source.access = MusicAccess.denied;
    await expectLater(scan(), throwsA(MusicSourceFailure.accessDenied));

    expect(repository.commitCount, 0);
  });
}

class _GatedProbe extends FakeAudioProbe {
  final gate = Completer<void>();

  @override
  Future<AudioFormat?> probe(Uri source) async {
    probed.add(source);
    await gate.future;
    return mp3Format;
  }
}

class _RecordingRepository implements TrackScanRepository {
  final staged = <String, List<int>>{};
  final formats = <String, AudioFormat>{};
  Map<String, AudioFormat> known = const {};
  List<ScannedVolume> committed = const [];
  int commitCount = 0;

  @override
  Future<void> begin() async => staged.clear();

  @override
  Future<Map<String, AudioFormat>> knownFormats(
    String volumeId,
    List<DiscoveredTrack> tracks,
  ) async => {
    for (final track in tracks) track.filePath: ?known[track.filePath],
  };

  @override
  Future<void> stage(
    String volumeId,
    List<DiscoveredTrack> tracks,
    Map<String, AudioFormat> formats,
  ) async {
    (staged[volumeId] ??= []).addAll(tracks.map((track) => track.mediaId));
    this.formats.addAll(formats);
  }

  @override
  Future<TrackScanSummary> commit(List<ScannedVolume> volumes) async {
    commitCount++;
    committed = volumes;
    return const TrackScanSummary(added: 0, removed: 0);
  }
}
