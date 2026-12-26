import 'package:flutter_test/flutter_test.dart';
import 'package:musixflow/core/music/music_models.dart';
import 'package:musixflow/core/storage/storage_availability.dart';

Track track(Uri? source, {String? volume}) => Track(
  'id',
  'Title',
  '',
  '',
  '',
  30,
  0,
  source: source,
  storageVolumeId: volume,
);

void main() {
  test('volume identity matches explicit and legacy MediaStore records', () {
    const volume = StorageVolumeStatus(id: 'TEST-SD', available: false);
    expect(
      volume.contains(
        track(Uri.parse('content://media/test-sd/audio/media/1')),
      ),
      isTrue,
    );
    expect(
      volume.contains(
        track(
          Uri.parse('content://media/external/audio/media/1'),
          volume: 'test-sd',
        ),
      ),
      isTrue,
    );
    expect(
      volume.contains(track(Uri.parse('content://other/test-sd/audio/1'))),
      isFalse,
    );
    expect(volume.contains(track(null)), isFalse);
    expect(
      track(null, volume: 'TEST-SD').withAddedOrder(1).storageVolumeId,
      'TEST-SD',
    );
  });

  test('file matching respects complete normalized path segments', () {
    final volume = StorageVolumeStatus(
      id: 'card',
      available: false,
      root: Uri.file('/storage/card/'),
    );
    expect(
      volume.contains(track(Uri.file('/storage/card/music/a.flac'))),
      isTrue,
    );
    expect(
      volume.contains(track(Uri.file('/storage/card-backup/a.flac'))),
      isFalse,
    );
    expect(
      volume.contains(track(Uri.file('/storage/card/../internal/a.flac'))),
      isFalse,
    );
    expect(
      volume.contains(track(Uri.parse('file://remote/storage/card/a.flac'))),
      isFalse,
    );
    expect(
      volume.contains(track(Uri.parse('content://provider/storage/card/a'))),
      isFalse,
    );
  });

  test(
    'remount clears a root fallback and retains unrelated volume availability',
    () {
      final source = track(Uri.file('/storage/card/music/a.flac'));
      final other = track(Uri.file('/storage/other/a.flac'));
      var state = const StorageAvailability();
      state = state.withVolume(
        StorageVolumeStatus(
          id: 'root:card',
          available: false,
          root: Uri.file('/storage/card'),
        ),
      );
      state = state.withVolume(
        StorageVolumeStatus(
          id: 'other',
          available: false,
          root: Uri.file('/storage/other'),
        ),
      );
      expect(state.isAvailable(source), isFalse);
      state = state.withVolume(
        StorageVolumeStatus(
          id: 'card',
          available: true,
          root: Uri.file('/storage/card/'),
        ),
      );
      expect(state.isAvailable(source), isTrue);
      expect(state.isAvailable(other), isFalse);
      expect(state.volumes, hasLength(2));
      expect(() => state.volumes.clear(), throwsUnsupportedError);
      state = state.failed();
      expect(state.monitoringFailed, isTrue);
      expect(state.isAvailable(source), isTrue);
      expect(state.isAvailable(other), isFalse);
    },
  );
}
