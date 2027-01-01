import 'package:flutter_test/flutter_test.dart';
import 'package:musixflow/features/library/application/library_scanner.dart';
import 'package:musixflow/features/library/domain/music_source.dart';
import 'package:musixflow/features/library/domain/track_scan_repository.dart';

import '../../../../support/fake_music_source.dart';

void main() {
  late FakeMusicSource source;
  late _RecordingRepository repository;
  setUp(() {
    source = FakeMusicSource(
      files: {
        'phone': [discovered(1), discovered(2), discovered(3)],
        'card': [discovered(4)],
      },
    );
    repository = _RecordingRepository();
  });

  Future<TrackScanSummary?> scan({
    void Function(int)? onProgress,
    bool Function()? isCanceled,
  }) => LibraryScanner(source, repository).scan(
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
    expect(progress, [2, 3, 4]);
    expect(repository.committed.map((volume) => volume.id), ['phone', 'card']);
    expect(
      repository.committed.every((volume) => volume.confirmsRemovals),
      isTrue,
    );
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

class _RecordingRepository implements TrackScanRepository {
  final staged = <String, List<int>>{};
  List<ScannedVolume> committed = const [];
  int commitCount = 0;

  @override
  Future<void> begin() async => staged.clear();

  @override
  Future<void> stage(String volumeId, List<DiscoveredTrack> tracks) async =>
      (staged[volumeId] ??= []).addAll(tracks.map((track) => track.mediaId));

  @override
  Future<TrackScanSummary> commit(List<ScannedVolume> volumes) async {
    commitCount++;
    committed = volumes;
    return const TrackScanSummary(added: 0, removed: 0);
  }
}
