import 'package:flutter/services.dart';

import '../../../core/music/audio_file_names.dart';
import '../domain/music_source.dart';

/// Reads MediaStore through the channels in `MusicAccess.kt` and
/// `MusicIndex.kt`.
class AndroidMusicSource implements MusicSource {
  const AndroidMusicSource({this.pageSize = 500});

  /// Small enough to decode within a frame.
  final int pageSize;

  static const _accessChannel = MethodChannel(
    'com.tonyvht.musixflow/music_access',
  );
  static const _indexChannel = MethodChannel(
    'com.tonyvht.musixflow/music_index',
  );

  @override
  Future<MusicAccess> checkAccess() => _access('check');

  @override
  Future<MusicAccess> requestAccess() => _access('request');

  @override
  Future<void> openAccessSettings() =>
      _invoke(() => _accessChannel.invokeMethod<void>('openSettings'));

  @override
  Future<List<MusicVolume>> volumes() async {
    final volumes = await _invoke(
      () => _indexChannel.invokeListMethod<Map<Object?, Object?>>('volumes'),
    );
    return [
      for (final volume in volumes ?? const <Map<Object?, Object?>>[])
        switch (volume) {
          {
            'id': final String id,
            'version': final String version,
            'indexing': final bool isIndexing,
          } =>
            MusicVolume(id: id, indexVersion: version, isIndexing: isIndexing),
          _ => throw MusicSourceFailure.unavailable,
        },
    ];
  }

  @override
  Future<DiscoveredPage> tracks(String volumeId, {int afterMediaId = 0}) async {
    final rows =
        await _invoke(
          () => _indexChannel.invokeListMethod<Map<Object?, Object?>>(
            'tracks',
            {'volume': volumeId, 'after': afterMediaId, 'limit': pageSize},
          ),
        ) ??
        const <Map<Object?, Object?>>[];
    return DiscoveredPage([
      for (final row in rows) ?_decode(row, volumeId),
    ], nextAfterMediaId: rows.length < pageSize ? null : _mediaId(rows.last));
  }

  /// Null for a file outside the supported formats.
  DiscoveredTrack? _decode(Map<Object?, Object?> row, String volumeId) {
    if (row case {
      'uri': final String uri,
      'path': final String filePath,
      'durationMilliseconds': final int durationMilliseconds,
      'addedAtSeconds': final int addedAtSeconds,
      'modifiedAtSeconds': final int modifiedAtSeconds,
      'sizeBytes': final int sizeBytes,
    }) {
      final folders = filePath.split('/');
      final fileName = folders.removeLast();
      if (!hasAudioExtension(fileName)) return null;
      final title = _tag(row['title']);
      final artist = _tag(row['artist']);
      final album = _tag(row['album']);
      final hasAlbum = !_isFolderFallback(
        album,
        folders: folders,
        volumeId: volumeId,
        hasArtist: artist.isNotEmpty,
      );
      final albumArtist = _tag(row['albumArtist']);
      final trackNumber = row['trackNumber'];
      return DiscoveredTrack(
        mediaId: _mediaId(row),
        source: Uri.parse(uri),
        filePath: filePath,
        title: title.isEmpty ? titleFromFileName(fileName) : title,
        artist: artist,
        album: hasAlbum ? album : '',
        albumArtist: albumArtist.isEmpty ? null : albumArtist,
        genre: _tag(row['genre']),
        seconds: durationMilliseconds ~/ Duration.millisecondsPerSecond,
        trackNumber: trackNumber is int && trackNumber > 0 ? trackNumber : null,
        art: _placeholderShade(album.isEmpty ? artist : album),
        addedAtSeconds: addedAtSeconds,
        revision: '$sizeBytes:$modifiedAtSeconds',
      );
    }
    throw MusicSourceFailure.unavailable;
  }

  static int _mediaId(Map<Object?, Object?> row) => switch (row['id']) {
    final int id => id,
    _ => throw MusicSourceFailure.unavailable,
  };

  /// MediaStore reports a missing artist with this marker.
  static String _tag(Object? tag) =>
      tag is String && tag.trim().isNotEmpty && tag != '<unknown>' ? tag : '';

  /// MediaStore replaces a missing album with the folder name and does not say
  /// so. A file in a shared folder, or without an artist either, is untagged;
  /// a tagged one often does sit in a folder named after its album.
  static bool _isFolderFallback(
    String album, {
    required List<String> folders,
    required String volumeId,
    required bool hasArtist,
  }) {
    if (folders.isEmpty) {
      return album == '0' || album.toLowerCase() == volumeId;
    }
    return album == folders.last &&
        (!hasArtist ||
            folders.length == 1 &&
                _sharedFolders.contains(album.toLowerCase()));
  }

  static const _sharedFolders = {
    'audiobooks',
    'documents',
    'download',
    'music',
    'podcasts',
    'recordings',
  };

  /// Gives the tracks of an album the same shade, stable across scans.
  static int _placeholderShade(String name) =>
      name.codeUnits.fold(0, (sum, unit) => sum + unit);

  Future<MusicAccess> _access(String method) async => switch (await _invoke(
    () => _accessChannel.invokeMethod<String>(method),
  )) {
    'granted' => MusicAccess.granted,
    'denied' => MusicAccess.denied,
    'blocked' => MusicAccess.blocked,
    _ => throw MusicSourceFailure.unavailable,
  };

  static Future<T> _invoke<T>(Future<T> Function() call) async {
    try {
      return await call();
    } on PlatformException catch (error, stack) {
      Error.throwWithStackTrace(
        error.code == 'access_denied'
            ? MusicSourceFailure.accessDenied
            : MusicSourceFailure.unavailable,
        stack,
      );
    } on MissingPluginException catch (_, stack) {
      Error.throwWithStackTrace(MusicSourceFailure.unavailable, stack);
    }
  }
}
