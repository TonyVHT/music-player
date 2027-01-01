import 'package:musixflow/features/library/domain/music_source.dart';

/// A device with editable volumes, returned in pages of [pageSize].
class FakeMusicSource implements MusicSource {
  FakeMusicSource({
    Map<String, List<DiscoveredTrack>>? files,
    this.pageSize = 2,
  }) : files = files ?? {};

  final Map<String, List<DiscoveredTrack>> files;
  final int pageSize;
  MusicAccess access = MusicAccess.granted;
  MusicAccess? accessAfterRequest;
  String indexVersion = 'v1';
  bool isIndexing = false;
  MusicSourceFailure? failure;
  int requestCount = 0, settingsCount = 0, pageCount = 0;

  /// Runs before each page is returned.
  Future<void> Function()? onPage;

  @override
  Future<MusicAccess> checkAccess() async => access;

  @override
  Future<MusicAccess> requestAccess() async {
    requestCount++;
    return access = accessAfterRequest ?? access;
  }

  @override
  Future<void> openAccessSettings() async => settingsCount++;

  @override
  Future<List<MusicVolume>> volumes() async => [
    for (final id in files.keys)
      MusicVolume(id: id, indexVersion: indexVersion, isIndexing: isIndexing),
  ];

  @override
  Future<DiscoveredPage> tracks(String volumeId, {int afterMediaId = 0}) async {
    pageCount++;
    await onPage?.call();
    if (failure case final failure?) throw failure;
    final remaining = [
      for (final track in files[volumeId] ?? const <DiscoveredTrack>[])
        if (track.mediaId > afterMediaId) track,
    ]..sort((first, second) => first.mediaId.compareTo(second.mediaId));
    final page = remaining.take(pageSize).toList();
    return DiscoveredPage(
      page,
      nextAfterMediaId: page.length < pageSize ? null : page.last.mediaId,
    );
  }
}

DiscoveredTrack discovered(
  int mediaId, {
  String? title,
  String? path,
  String artist = 'Artist',
  String album = 'Album',
  int? trackNumber,
  int addedAtSeconds = 0,
  String revision = '1',
}) => DiscoveredTrack(
  mediaId: mediaId,
  source: Uri.parse('content://media/external_primary/audio/media/$mediaId'),
  filePath: path ?? 'Music/$mediaId.mp3',
  title: title ?? 'Song $mediaId',
  artist: artist,
  album: album,
  genre: '',
  seconds: 60,
  art: 0,
  trackNumber: trackNumber,
  addedAtSeconds: addedAtSeconds,
  revision: revision,
);
