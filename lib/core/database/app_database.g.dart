// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'app_database.dart';

// ignore_for_file: type=lint
class Tracks extends Table with TableInfo<Tracks, TrackRow> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  Tracks(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  late final GeneratedColumn<int> id = GeneratedColumn<int>(
    'id',
    aliasedName,
    false,
    hasAutoIncrement: true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    $customConstraints: 'NOT NULL PRIMARY KEY AUTOINCREMENT',
  );
  static const VerificationMeta _sourceMeta = const VerificationMeta('source');
  late final GeneratedColumn<String> source = GeneratedColumn<String>(
    'source',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    $customConstraints: '',
  );
  static const VerificationMeta _titleMeta = const VerificationMeta('title');
  late final GeneratedColumn<String> title = GeneratedColumn<String>(
    'title',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
    $customConstraints: 'NOT NULL',
  );
  static const VerificationMeta _artistMeta = const VerificationMeta('artist');
  late final GeneratedColumn<String> artist = GeneratedColumn<String>(
    'artist',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
    $customConstraints: 'NOT NULL',
  );
  static const VerificationMeta _albumMeta = const VerificationMeta('album');
  late final GeneratedColumn<String> album = GeneratedColumn<String>(
    'album',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
    $customConstraints: 'NOT NULL',
  );
  static const VerificationMeta _albumArtistMeta = const VerificationMeta(
    'albumArtist',
  );
  late final GeneratedColumn<String> albumArtist = GeneratedColumn<String>(
    'album_artist',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    $customConstraints: '',
  );
  static const VerificationMeta _genreMeta = const VerificationMeta('genre');
  late final GeneratedColumn<String> genre = GeneratedColumn<String>(
    'genre',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
    $customConstraints: 'NOT NULL',
  );
  static const VerificationMeta _durationSecondsMeta = const VerificationMeta(
    'durationSeconds',
  );
  late final GeneratedColumn<int> durationSeconds = GeneratedColumn<int>(
    'duration_seconds',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
    $customConstraints: 'NOT NULL CHECK (duration_seconds >= 0)',
  );
  static const VerificationMeta _trackNumberMeta = const VerificationMeta(
    'trackNumber',
  );
  late final GeneratedColumn<int> trackNumber = GeneratedColumn<int>(
    'track_number',
    aliasedName,
    true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    $customConstraints: '',
  );
  static const VerificationMeta _artMeta = const VerificationMeta('art');
  late final GeneratedColumn<int> art = GeneratedColumn<int>(
    'art',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    $customConstraints: 'NOT NULL DEFAULT 0',
    defaultValue: const CustomExpression('0'),
  );
  static const VerificationMeta _storageVolumeIdMeta = const VerificationMeta(
    'storageVolumeId',
  );
  late final GeneratedColumn<String> storageVolumeId = GeneratedColumn<String>(
    'storage_volume_id',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    $customConstraints: '',
  );
  static const VerificationMeta _mediaIdMeta = const VerificationMeta(
    'mediaId',
  );
  late final GeneratedColumn<int> mediaId = GeneratedColumn<int>(
    'media_id',
    aliasedName,
    true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    $customConstraints: '',
  );
  static const VerificationMeta _filePathMeta = const VerificationMeta(
    'filePath',
  );
  late final GeneratedColumn<String> filePath = GeneratedColumn<String>(
    'file_path',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    $customConstraints: '',
  );
  static const VerificationMeta _importedMeta = const VerificationMeta(
    'imported',
  );
  late final GeneratedColumn<bool> imported = GeneratedColumn<bool>(
    'imported',
    aliasedName,
    false,
    type: DriftSqlType.bool,
    requiredDuringInsert: false,
    $customConstraints: 'NOT NULL DEFAULT FALSE',
    defaultValue: const CustomExpression('FALSE'),
  );
  static const VerificationMeta _revisionMeta = const VerificationMeta(
    'revision',
  );
  late final GeneratedColumn<String> revision = GeneratedColumn<String>(
    'revision',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    $customConstraints: '',
  );
  static const VerificationMeta _codecMeta = const VerificationMeta('codec');
  late final GeneratedColumn<String> codec = GeneratedColumn<String>(
    'codec',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    $customConstraints: '',
  );
  static const VerificationMeta _containerMeta = const VerificationMeta(
    'container',
  );
  late final GeneratedColumn<String> container = GeneratedColumn<String>(
    'container',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    $customConstraints: '',
  );
  @override
  List<GeneratedColumn> get $columns => [
    id,
    source,
    title,
    artist,
    album,
    albumArtist,
    genre,
    durationSeconds,
    trackNumber,
    art,
    storageVolumeId,
    mediaId,
    filePath,
    imported,
    revision,
    codec,
    container,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'tracks';
  @override
  VerificationContext validateIntegrity(
    Insertable<TrackRow> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    }
    if (data.containsKey('source')) {
      context.handle(
        _sourceMeta,
        source.isAcceptableOrUnknown(data['source']!, _sourceMeta),
      );
    }
    if (data.containsKey('title')) {
      context.handle(
        _titleMeta,
        title.isAcceptableOrUnknown(data['title']!, _titleMeta),
      );
    } else if (isInserting) {
      context.missing(_titleMeta);
    }
    if (data.containsKey('artist')) {
      context.handle(
        _artistMeta,
        artist.isAcceptableOrUnknown(data['artist']!, _artistMeta),
      );
    } else if (isInserting) {
      context.missing(_artistMeta);
    }
    if (data.containsKey('album')) {
      context.handle(
        _albumMeta,
        album.isAcceptableOrUnknown(data['album']!, _albumMeta),
      );
    } else if (isInserting) {
      context.missing(_albumMeta);
    }
    if (data.containsKey('album_artist')) {
      context.handle(
        _albumArtistMeta,
        albumArtist.isAcceptableOrUnknown(
          data['album_artist']!,
          _albumArtistMeta,
        ),
      );
    }
    if (data.containsKey('genre')) {
      context.handle(
        _genreMeta,
        genre.isAcceptableOrUnknown(data['genre']!, _genreMeta),
      );
    } else if (isInserting) {
      context.missing(_genreMeta);
    }
    if (data.containsKey('duration_seconds')) {
      context.handle(
        _durationSecondsMeta,
        durationSeconds.isAcceptableOrUnknown(
          data['duration_seconds']!,
          _durationSecondsMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_durationSecondsMeta);
    }
    if (data.containsKey('track_number')) {
      context.handle(
        _trackNumberMeta,
        trackNumber.isAcceptableOrUnknown(
          data['track_number']!,
          _trackNumberMeta,
        ),
      );
    }
    if (data.containsKey('art')) {
      context.handle(
        _artMeta,
        art.isAcceptableOrUnknown(data['art']!, _artMeta),
      );
    }
    if (data.containsKey('storage_volume_id')) {
      context.handle(
        _storageVolumeIdMeta,
        storageVolumeId.isAcceptableOrUnknown(
          data['storage_volume_id']!,
          _storageVolumeIdMeta,
        ),
      );
    }
    if (data.containsKey('media_id')) {
      context.handle(
        _mediaIdMeta,
        mediaId.isAcceptableOrUnknown(data['media_id']!, _mediaIdMeta),
      );
    }
    if (data.containsKey('file_path')) {
      context.handle(
        _filePathMeta,
        filePath.isAcceptableOrUnknown(data['file_path']!, _filePathMeta),
      );
    }
    if (data.containsKey('imported')) {
      context.handle(
        _importedMeta,
        imported.isAcceptableOrUnknown(data['imported']!, _importedMeta),
      );
    }
    if (data.containsKey('revision')) {
      context.handle(
        _revisionMeta,
        revision.isAcceptableOrUnknown(data['revision']!, _revisionMeta),
      );
    }
    if (data.containsKey('codec')) {
      context.handle(
        _codecMeta,
        codec.isAcceptableOrUnknown(data['codec']!, _codecMeta),
      );
    }
    if (data.containsKey('container')) {
      context.handle(
        _containerMeta,
        container.isAcceptableOrUnknown(data['container']!, _containerMeta),
      );
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  List<Set<GeneratedColumn>> get uniqueKeys => [
    {storageVolumeId, mediaId},
  ];
  @override
  TrackRow map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return TrackRow(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}id'],
      )!,
      source: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}source'],
      ),
      title: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}title'],
      )!,
      artist: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}artist'],
      )!,
      album: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}album'],
      )!,
      albumArtist: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}album_artist'],
      ),
      genre: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}genre'],
      )!,
      durationSeconds: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}duration_seconds'],
      )!,
      trackNumber: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}track_number'],
      ),
      art: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}art'],
      )!,
      storageVolumeId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}storage_volume_id'],
      ),
      mediaId: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}media_id'],
      ),
      filePath: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}file_path'],
      ),
      imported: attachedDatabase.typeMapping.read(
        DriftSqlType.bool,
        data['${effectivePrefix}imported'],
      )!,
      revision: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}revision'],
      ),
      codec: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}codec'],
      ),
      container: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}container'],
      ),
    );
  }

  @override
  Tracks createAlias(String alias) {
    return Tracks(attachedDatabase, alias);
  }

  @override
  List<String> get customConstraints => const [
    'UNIQUE (storage_volume_id, media_id)',
  ];
  @override
  bool get dontWriteConstraints => true;
}

class TrackRow extends DataClass implements Insertable<TrackRow> {
  final int id;
  final String? source;
  final String title;
  final String artist;
  final String album;
  final String? albumArtist;
  final String genre;
  final int durationSeconds;
  final int? trackNumber;
  final int art;
  final String? storageVolumeId;

  /// Identity of a discovered file in the index named by media_volumes.
  final int? mediaId;

  /// Relative to the volume. Identifies the file once that index is rebuilt.
  final String? filePath;
  final bool imported;

  /// What the engine found in the file when it had this revision. A null codec
  /// means that it has not been checked or could not be read.
  final String? revision;
  final String? codec;
  final String? container;
  const TrackRow({
    required this.id,
    this.source,
    required this.title,
    required this.artist,
    required this.album,
    this.albumArtist,
    required this.genre,
    required this.durationSeconds,
    this.trackNumber,
    required this.art,
    this.storageVolumeId,
    this.mediaId,
    this.filePath,
    required this.imported,
    this.revision,
    this.codec,
    this.container,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<int>(id);
    if (!nullToAbsent || source != null) {
      map['source'] = Variable<String>(source);
    }
    map['title'] = Variable<String>(title);
    map['artist'] = Variable<String>(artist);
    map['album'] = Variable<String>(album);
    if (!nullToAbsent || albumArtist != null) {
      map['album_artist'] = Variable<String>(albumArtist);
    }
    map['genre'] = Variable<String>(genre);
    map['duration_seconds'] = Variable<int>(durationSeconds);
    if (!nullToAbsent || trackNumber != null) {
      map['track_number'] = Variable<int>(trackNumber);
    }
    map['art'] = Variable<int>(art);
    if (!nullToAbsent || storageVolumeId != null) {
      map['storage_volume_id'] = Variable<String>(storageVolumeId);
    }
    if (!nullToAbsent || mediaId != null) {
      map['media_id'] = Variable<int>(mediaId);
    }
    if (!nullToAbsent || filePath != null) {
      map['file_path'] = Variable<String>(filePath);
    }
    map['imported'] = Variable<bool>(imported);
    if (!nullToAbsent || revision != null) {
      map['revision'] = Variable<String>(revision);
    }
    if (!nullToAbsent || codec != null) {
      map['codec'] = Variable<String>(codec);
    }
    if (!nullToAbsent || container != null) {
      map['container'] = Variable<String>(container);
    }
    return map;
  }

  TracksCompanion toCompanion(bool nullToAbsent) {
    return TracksCompanion(
      id: Value(id),
      source: source == null && nullToAbsent
          ? const Value.absent()
          : Value(source),
      title: Value(title),
      artist: Value(artist),
      album: Value(album),
      albumArtist: albumArtist == null && nullToAbsent
          ? const Value.absent()
          : Value(albumArtist),
      genre: Value(genre),
      durationSeconds: Value(durationSeconds),
      trackNumber: trackNumber == null && nullToAbsent
          ? const Value.absent()
          : Value(trackNumber),
      art: Value(art),
      storageVolumeId: storageVolumeId == null && nullToAbsent
          ? const Value.absent()
          : Value(storageVolumeId),
      mediaId: mediaId == null && nullToAbsent
          ? const Value.absent()
          : Value(mediaId),
      filePath: filePath == null && nullToAbsent
          ? const Value.absent()
          : Value(filePath),
      imported: Value(imported),
      revision: revision == null && nullToAbsent
          ? const Value.absent()
          : Value(revision),
      codec: codec == null && nullToAbsent
          ? const Value.absent()
          : Value(codec),
      container: container == null && nullToAbsent
          ? const Value.absent()
          : Value(container),
    );
  }

  factory TrackRow.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return TrackRow(
      id: serializer.fromJson<int>(json['id']),
      source: serializer.fromJson<String?>(json['source']),
      title: serializer.fromJson<String>(json['title']),
      artist: serializer.fromJson<String>(json['artist']),
      album: serializer.fromJson<String>(json['album']),
      albumArtist: serializer.fromJson<String?>(json['album_artist']),
      genre: serializer.fromJson<String>(json['genre']),
      durationSeconds: serializer.fromJson<int>(json['duration_seconds']),
      trackNumber: serializer.fromJson<int?>(json['track_number']),
      art: serializer.fromJson<int>(json['art']),
      storageVolumeId: serializer.fromJson<String?>(json['storage_volume_id']),
      mediaId: serializer.fromJson<int?>(json['media_id']),
      filePath: serializer.fromJson<String?>(json['file_path']),
      imported: serializer.fromJson<bool>(json['imported']),
      revision: serializer.fromJson<String?>(json['revision']),
      codec: serializer.fromJson<String?>(json['codec']),
      container: serializer.fromJson<String?>(json['container']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<int>(id),
      'source': serializer.toJson<String?>(source),
      'title': serializer.toJson<String>(title),
      'artist': serializer.toJson<String>(artist),
      'album': serializer.toJson<String>(album),
      'album_artist': serializer.toJson<String?>(albumArtist),
      'genre': serializer.toJson<String>(genre),
      'duration_seconds': serializer.toJson<int>(durationSeconds),
      'track_number': serializer.toJson<int?>(trackNumber),
      'art': serializer.toJson<int>(art),
      'storage_volume_id': serializer.toJson<String?>(storageVolumeId),
      'media_id': serializer.toJson<int?>(mediaId),
      'file_path': serializer.toJson<String?>(filePath),
      'imported': serializer.toJson<bool>(imported),
      'revision': serializer.toJson<String?>(revision),
      'codec': serializer.toJson<String?>(codec),
      'container': serializer.toJson<String?>(container),
    };
  }

  TrackRow copyWith({
    int? id,
    Value<String?> source = const Value.absent(),
    String? title,
    String? artist,
    String? album,
    Value<String?> albumArtist = const Value.absent(),
    String? genre,
    int? durationSeconds,
    Value<int?> trackNumber = const Value.absent(),
    int? art,
    Value<String?> storageVolumeId = const Value.absent(),
    Value<int?> mediaId = const Value.absent(),
    Value<String?> filePath = const Value.absent(),
    bool? imported,
    Value<String?> revision = const Value.absent(),
    Value<String?> codec = const Value.absent(),
    Value<String?> container = const Value.absent(),
  }) => TrackRow(
    id: id ?? this.id,
    source: source.present ? source.value : this.source,
    title: title ?? this.title,
    artist: artist ?? this.artist,
    album: album ?? this.album,
    albumArtist: albumArtist.present ? albumArtist.value : this.albumArtist,
    genre: genre ?? this.genre,
    durationSeconds: durationSeconds ?? this.durationSeconds,
    trackNumber: trackNumber.present ? trackNumber.value : this.trackNumber,
    art: art ?? this.art,
    storageVolumeId: storageVolumeId.present
        ? storageVolumeId.value
        : this.storageVolumeId,
    mediaId: mediaId.present ? mediaId.value : this.mediaId,
    filePath: filePath.present ? filePath.value : this.filePath,
    imported: imported ?? this.imported,
    revision: revision.present ? revision.value : this.revision,
    codec: codec.present ? codec.value : this.codec,
    container: container.present ? container.value : this.container,
  );
  TrackRow copyWithCompanion(TracksCompanion data) {
    return TrackRow(
      id: data.id.present ? data.id.value : this.id,
      source: data.source.present ? data.source.value : this.source,
      title: data.title.present ? data.title.value : this.title,
      artist: data.artist.present ? data.artist.value : this.artist,
      album: data.album.present ? data.album.value : this.album,
      albumArtist: data.albumArtist.present
          ? data.albumArtist.value
          : this.albumArtist,
      genre: data.genre.present ? data.genre.value : this.genre,
      durationSeconds: data.durationSeconds.present
          ? data.durationSeconds.value
          : this.durationSeconds,
      trackNumber: data.trackNumber.present
          ? data.trackNumber.value
          : this.trackNumber,
      art: data.art.present ? data.art.value : this.art,
      storageVolumeId: data.storageVolumeId.present
          ? data.storageVolumeId.value
          : this.storageVolumeId,
      mediaId: data.mediaId.present ? data.mediaId.value : this.mediaId,
      filePath: data.filePath.present ? data.filePath.value : this.filePath,
      imported: data.imported.present ? data.imported.value : this.imported,
      revision: data.revision.present ? data.revision.value : this.revision,
      codec: data.codec.present ? data.codec.value : this.codec,
      container: data.container.present ? data.container.value : this.container,
    );
  }

  @override
  String toString() {
    return (StringBuffer('TrackRow(')
          ..write('id: $id, ')
          ..write('source: $source, ')
          ..write('title: $title, ')
          ..write('artist: $artist, ')
          ..write('album: $album, ')
          ..write('albumArtist: $albumArtist, ')
          ..write('genre: $genre, ')
          ..write('durationSeconds: $durationSeconds, ')
          ..write('trackNumber: $trackNumber, ')
          ..write('art: $art, ')
          ..write('storageVolumeId: $storageVolumeId, ')
          ..write('mediaId: $mediaId, ')
          ..write('filePath: $filePath, ')
          ..write('imported: $imported, ')
          ..write('revision: $revision, ')
          ..write('codec: $codec, ')
          ..write('container: $container')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(
    id,
    source,
    title,
    artist,
    album,
    albumArtist,
    genre,
    durationSeconds,
    trackNumber,
    art,
    storageVolumeId,
    mediaId,
    filePath,
    imported,
    revision,
    codec,
    container,
  );
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is TrackRow &&
          other.id == this.id &&
          other.source == this.source &&
          other.title == this.title &&
          other.artist == this.artist &&
          other.album == this.album &&
          other.albumArtist == this.albumArtist &&
          other.genre == this.genre &&
          other.durationSeconds == this.durationSeconds &&
          other.trackNumber == this.trackNumber &&
          other.art == this.art &&
          other.storageVolumeId == this.storageVolumeId &&
          other.mediaId == this.mediaId &&
          other.filePath == this.filePath &&
          other.imported == this.imported &&
          other.revision == this.revision &&
          other.codec == this.codec &&
          other.container == this.container);
}

class TracksCompanion extends UpdateCompanion<TrackRow> {
  final Value<int> id;
  final Value<String?> source;
  final Value<String> title;
  final Value<String> artist;
  final Value<String> album;
  final Value<String?> albumArtist;
  final Value<String> genre;
  final Value<int> durationSeconds;
  final Value<int?> trackNumber;
  final Value<int> art;
  final Value<String?> storageVolumeId;
  final Value<int?> mediaId;
  final Value<String?> filePath;
  final Value<bool> imported;
  final Value<String?> revision;
  final Value<String?> codec;
  final Value<String?> container;
  const TracksCompanion({
    this.id = const Value.absent(),
    this.source = const Value.absent(),
    this.title = const Value.absent(),
    this.artist = const Value.absent(),
    this.album = const Value.absent(),
    this.albumArtist = const Value.absent(),
    this.genre = const Value.absent(),
    this.durationSeconds = const Value.absent(),
    this.trackNumber = const Value.absent(),
    this.art = const Value.absent(),
    this.storageVolumeId = const Value.absent(),
    this.mediaId = const Value.absent(),
    this.filePath = const Value.absent(),
    this.imported = const Value.absent(),
    this.revision = const Value.absent(),
    this.codec = const Value.absent(),
    this.container = const Value.absent(),
  });
  TracksCompanion.insert({
    this.id = const Value.absent(),
    this.source = const Value.absent(),
    required String title,
    required String artist,
    required String album,
    this.albumArtist = const Value.absent(),
    required String genre,
    required int durationSeconds,
    this.trackNumber = const Value.absent(),
    this.art = const Value.absent(),
    this.storageVolumeId = const Value.absent(),
    this.mediaId = const Value.absent(),
    this.filePath = const Value.absent(),
    this.imported = const Value.absent(),
    this.revision = const Value.absent(),
    this.codec = const Value.absent(),
    this.container = const Value.absent(),
  }) : title = Value(title),
       artist = Value(artist),
       album = Value(album),
       genre = Value(genre),
       durationSeconds = Value(durationSeconds);
  static Insertable<TrackRow> custom({
    Expression<int>? id,
    Expression<String>? source,
    Expression<String>? title,
    Expression<String>? artist,
    Expression<String>? album,
    Expression<String>? albumArtist,
    Expression<String>? genre,
    Expression<int>? durationSeconds,
    Expression<int>? trackNumber,
    Expression<int>? art,
    Expression<String>? storageVolumeId,
    Expression<int>? mediaId,
    Expression<String>? filePath,
    Expression<bool>? imported,
    Expression<String>? revision,
    Expression<String>? codec,
    Expression<String>? container,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (source != null) 'source': source,
      if (title != null) 'title': title,
      if (artist != null) 'artist': artist,
      if (album != null) 'album': album,
      if (albumArtist != null) 'album_artist': albumArtist,
      if (genre != null) 'genre': genre,
      if (durationSeconds != null) 'duration_seconds': durationSeconds,
      if (trackNumber != null) 'track_number': trackNumber,
      if (art != null) 'art': art,
      if (storageVolumeId != null) 'storage_volume_id': storageVolumeId,
      if (mediaId != null) 'media_id': mediaId,
      if (filePath != null) 'file_path': filePath,
      if (imported != null) 'imported': imported,
      if (revision != null) 'revision': revision,
      if (codec != null) 'codec': codec,
      if (container != null) 'container': container,
    });
  }

  TracksCompanion copyWith({
    Value<int>? id,
    Value<String?>? source,
    Value<String>? title,
    Value<String>? artist,
    Value<String>? album,
    Value<String?>? albumArtist,
    Value<String>? genre,
    Value<int>? durationSeconds,
    Value<int?>? trackNumber,
    Value<int>? art,
    Value<String?>? storageVolumeId,
    Value<int?>? mediaId,
    Value<String?>? filePath,
    Value<bool>? imported,
    Value<String?>? revision,
    Value<String?>? codec,
    Value<String?>? container,
  }) {
    return TracksCompanion(
      id: id ?? this.id,
      source: source ?? this.source,
      title: title ?? this.title,
      artist: artist ?? this.artist,
      album: album ?? this.album,
      albumArtist: albumArtist ?? this.albumArtist,
      genre: genre ?? this.genre,
      durationSeconds: durationSeconds ?? this.durationSeconds,
      trackNumber: trackNumber ?? this.trackNumber,
      art: art ?? this.art,
      storageVolumeId: storageVolumeId ?? this.storageVolumeId,
      mediaId: mediaId ?? this.mediaId,
      filePath: filePath ?? this.filePath,
      imported: imported ?? this.imported,
      revision: revision ?? this.revision,
      codec: codec ?? this.codec,
      container: container ?? this.container,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<int>(id.value);
    }
    if (source.present) {
      map['source'] = Variable<String>(source.value);
    }
    if (title.present) {
      map['title'] = Variable<String>(title.value);
    }
    if (artist.present) {
      map['artist'] = Variable<String>(artist.value);
    }
    if (album.present) {
      map['album'] = Variable<String>(album.value);
    }
    if (albumArtist.present) {
      map['album_artist'] = Variable<String>(albumArtist.value);
    }
    if (genre.present) {
      map['genre'] = Variable<String>(genre.value);
    }
    if (durationSeconds.present) {
      map['duration_seconds'] = Variable<int>(durationSeconds.value);
    }
    if (trackNumber.present) {
      map['track_number'] = Variable<int>(trackNumber.value);
    }
    if (art.present) {
      map['art'] = Variable<int>(art.value);
    }
    if (storageVolumeId.present) {
      map['storage_volume_id'] = Variable<String>(storageVolumeId.value);
    }
    if (mediaId.present) {
      map['media_id'] = Variable<int>(mediaId.value);
    }
    if (filePath.present) {
      map['file_path'] = Variable<String>(filePath.value);
    }
    if (imported.present) {
      map['imported'] = Variable<bool>(imported.value);
    }
    if (revision.present) {
      map['revision'] = Variable<String>(revision.value);
    }
    if (codec.present) {
      map['codec'] = Variable<String>(codec.value);
    }
    if (container.present) {
      map['container'] = Variable<String>(container.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('TracksCompanion(')
          ..write('id: $id, ')
          ..write('source: $source, ')
          ..write('title: $title, ')
          ..write('artist: $artist, ')
          ..write('album: $album, ')
          ..write('albumArtist: $albumArtist, ')
          ..write('genre: $genre, ')
          ..write('durationSeconds: $durationSeconds, ')
          ..write('trackNumber: $trackNumber, ')
          ..write('art: $art, ')
          ..write('storageVolumeId: $storageVolumeId, ')
          ..write('mediaId: $mediaId, ')
          ..write('filePath: $filePath, ')
          ..write('imported: $imported, ')
          ..write('revision: $revision, ')
          ..write('codec: $codec, ')
          ..write('container: $container')
          ..write(')'))
        .toString();
  }
}

class CoverImages extends Table with TableInfo<CoverImages, CoverImageRow> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  CoverImages(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  late final GeneratedColumn<int> id = GeneratedColumn<int>(
    'id',
    aliasedName,
    false,
    hasAutoIncrement: true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    $customConstraints: 'NOT NULL PRIMARY KEY AUTOINCREMENT',
  );
  static const VerificationMeta _jpegMeta = const VerificationMeta('jpeg');
  late final GeneratedColumn<Uint8List> jpeg = GeneratedColumn<Uint8List>(
    'jpeg',
    aliasedName,
    false,
    type: DriftSqlType.blob,
    requiredDuringInsert: true,
    $customConstraints: 'NOT NULL',
  );
  @override
  List<GeneratedColumn> get $columns => [id, jpeg];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'cover_images';
  @override
  VerificationContext validateIntegrity(
    Insertable<CoverImageRow> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    }
    if (data.containsKey('jpeg')) {
      context.handle(
        _jpegMeta,
        jpeg.isAcceptableOrUnknown(data['jpeg']!, _jpegMeta),
      );
    } else if (isInserting) {
      context.missing(_jpegMeta);
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  CoverImageRow map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return CoverImageRow(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}id'],
      )!,
      jpeg: attachedDatabase.typeMapping.read(
        DriftSqlType.blob,
        data['${effectivePrefix}jpeg'],
      )!,
    );
  }

  @override
  CoverImages createAlias(String alias) {
    return CoverImages(attachedDatabase, alias);
  }

  @override
  bool get dontWriteConstraints => true;
}

class CoverImageRow extends DataClass implements Insertable<CoverImageRow> {
  final int id;
  final Uint8List jpeg;
  const CoverImageRow({required this.id, required this.jpeg});
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<int>(id);
    map['jpeg'] = Variable<Uint8List>(jpeg);
    return map;
  }

  CoverImagesCompanion toCompanion(bool nullToAbsent) {
    return CoverImagesCompanion(id: Value(id), jpeg: Value(jpeg));
  }

  factory CoverImageRow.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return CoverImageRow(
      id: serializer.fromJson<int>(json['id']),
      jpeg: serializer.fromJson<Uint8List>(json['jpeg']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<int>(id),
      'jpeg': serializer.toJson<Uint8List>(jpeg),
    };
  }

  CoverImageRow copyWith({int? id, Uint8List? jpeg}) =>
      CoverImageRow(id: id ?? this.id, jpeg: jpeg ?? this.jpeg);
  CoverImageRow copyWithCompanion(CoverImagesCompanion data) {
    return CoverImageRow(
      id: data.id.present ? data.id.value : this.id,
      jpeg: data.jpeg.present ? data.jpeg.value : this.jpeg,
    );
  }

  @override
  String toString() {
    return (StringBuffer('CoverImageRow(')
          ..write('id: $id, ')
          ..write('jpeg: $jpeg')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(id, $driftBlobEquality.hash(jpeg));
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is CoverImageRow &&
          other.id == this.id &&
          $driftBlobEquality.equals(other.jpeg, this.jpeg));
}

class CoverImagesCompanion extends UpdateCompanion<CoverImageRow> {
  final Value<int> id;
  final Value<Uint8List> jpeg;
  const CoverImagesCompanion({
    this.id = const Value.absent(),
    this.jpeg = const Value.absent(),
  });
  CoverImagesCompanion.insert({
    this.id = const Value.absent(),
    required Uint8List jpeg,
  }) : jpeg = Value(jpeg);
  static Insertable<CoverImageRow> custom({
    Expression<int>? id,
    Expression<Uint8List>? jpeg,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (jpeg != null) 'jpeg': jpeg,
    });
  }

  CoverImagesCompanion copyWith({Value<int>? id, Value<Uint8List>? jpeg}) {
    return CoverImagesCompanion(id: id ?? this.id, jpeg: jpeg ?? this.jpeg);
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<int>(id.value);
    }
    if (jpeg.present) {
      map['jpeg'] = Variable<Uint8List>(jpeg.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('CoverImagesCompanion(')
          ..write('id: $id, ')
          ..write('jpeg: $jpeg')
          ..write(')'))
        .toString();
  }
}

class Playlists extends Table with TableInfo<Playlists, PlaylistRow> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  Playlists(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  late final GeneratedColumn<String> id = GeneratedColumn<String>(
    'id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
    $customConstraints: 'NOT NULL PRIMARY KEY',
  );
  static const VerificationMeta _positionMeta = const VerificationMeta(
    'position',
  );
  late final GeneratedColumn<int> position = GeneratedColumn<int>(
    'position',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
    $customConstraints: 'NOT NULL',
  );
  static const VerificationMeta _nameMeta = const VerificationMeta('name');
  late final GeneratedColumn<String> name = GeneratedColumn<String>(
    'name',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
    $customConstraints: 'NOT NULL',
  );
  static const VerificationMeta _nameKeyMeta = const VerificationMeta(
    'nameKey',
  );
  late final GeneratedColumn<String> nameKey = GeneratedColumn<String>(
    'name_key',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
    $customConstraints: 'NOT NULL UNIQUE',
  );
  static const VerificationMeta _coverImageIdMeta = const VerificationMeta(
    'coverImageId',
  );
  late final GeneratedColumn<int> coverImageId = GeneratedColumn<int>(
    'cover_image_id',
    aliasedName,
    true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    $customConstraints: 'REFERENCES cover_images(id)',
  );
  static const VerificationMeta _coverDesignMeta = const VerificationMeta(
    'coverDesign',
  );
  late final GeneratedColumn<String> coverDesign = GeneratedColumn<String>(
    'cover_design',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    $customConstraints: '',
  );
  static const VerificationMeta _coverColorMeta = const VerificationMeta(
    'coverColor',
  );
  late final GeneratedColumn<String> coverColor = GeneratedColumn<String>(
    'cover_color',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    $customConstraints: '',
  );
  static const VerificationMeta _isFavoriteMeta = const VerificationMeta(
    'isFavorite',
  );
  late final GeneratedColumn<bool> isFavorite = GeneratedColumn<bool>(
    'is_favorite',
    aliasedName,
    false,
    type: DriftSqlType.bool,
    requiredDuringInsert: false,
    $customConstraints: 'NOT NULL DEFAULT FALSE',
    defaultValue: const CustomExpression('FALSE'),
  );
  @override
  List<GeneratedColumn> get $columns => [
    id,
    position,
    name,
    nameKey,
    coverImageId,
    coverDesign,
    coverColor,
    isFavorite,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'playlists';
  @override
  VerificationContext validateIntegrity(
    Insertable<PlaylistRow> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    } else if (isInserting) {
      context.missing(_idMeta);
    }
    if (data.containsKey('position')) {
      context.handle(
        _positionMeta,
        position.isAcceptableOrUnknown(data['position']!, _positionMeta),
      );
    } else if (isInserting) {
      context.missing(_positionMeta);
    }
    if (data.containsKey('name')) {
      context.handle(
        _nameMeta,
        name.isAcceptableOrUnknown(data['name']!, _nameMeta),
      );
    } else if (isInserting) {
      context.missing(_nameMeta);
    }
    if (data.containsKey('name_key')) {
      context.handle(
        _nameKeyMeta,
        nameKey.isAcceptableOrUnknown(data['name_key']!, _nameKeyMeta),
      );
    } else if (isInserting) {
      context.missing(_nameKeyMeta);
    }
    if (data.containsKey('cover_image_id')) {
      context.handle(
        _coverImageIdMeta,
        coverImageId.isAcceptableOrUnknown(
          data['cover_image_id']!,
          _coverImageIdMeta,
        ),
      );
    }
    if (data.containsKey('cover_design')) {
      context.handle(
        _coverDesignMeta,
        coverDesign.isAcceptableOrUnknown(
          data['cover_design']!,
          _coverDesignMeta,
        ),
      );
    }
    if (data.containsKey('cover_color')) {
      context.handle(
        _coverColorMeta,
        coverColor.isAcceptableOrUnknown(data['cover_color']!, _coverColorMeta),
      );
    }
    if (data.containsKey('is_favorite')) {
      context.handle(
        _isFavoriteMeta,
        isFavorite.isAcceptableOrUnknown(data['is_favorite']!, _isFavoriteMeta),
      );
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  PlaylistRow map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return PlaylistRow(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}id'],
      )!,
      position: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}position'],
      )!,
      name: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}name'],
      )!,
      nameKey: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}name_key'],
      )!,
      coverImageId: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}cover_image_id'],
      ),
      coverDesign: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}cover_design'],
      ),
      coverColor: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}cover_color'],
      ),
      isFavorite: attachedDatabase.typeMapping.read(
        DriftSqlType.bool,
        data['${effectivePrefix}is_favorite'],
      )!,
    );
  }

  @override
  Playlists createAlias(String alias) {
    return Playlists(attachedDatabase, alias);
  }

  @override
  bool get dontWriteConstraints => true;
}

class PlaylistRow extends DataClass implements Insertable<PlaylistRow> {
  final String id;
  final int position;
  final String name;

  /// Accent-preserving identity key (BR-03).
  final String nameKey;
  final int? coverImageId;
  final String? coverDesign;
  final String? coverColor;
  final bool isFavorite;
  const PlaylistRow({
    required this.id,
    required this.position,
    required this.name,
    required this.nameKey,
    this.coverImageId,
    this.coverDesign,
    this.coverColor,
    required this.isFavorite,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<String>(id);
    map['position'] = Variable<int>(position);
    map['name'] = Variable<String>(name);
    map['name_key'] = Variable<String>(nameKey);
    if (!nullToAbsent || coverImageId != null) {
      map['cover_image_id'] = Variable<int>(coverImageId);
    }
    if (!nullToAbsent || coverDesign != null) {
      map['cover_design'] = Variable<String>(coverDesign);
    }
    if (!nullToAbsent || coverColor != null) {
      map['cover_color'] = Variable<String>(coverColor);
    }
    map['is_favorite'] = Variable<bool>(isFavorite);
    return map;
  }

  PlaylistsCompanion toCompanion(bool nullToAbsent) {
    return PlaylistsCompanion(
      id: Value(id),
      position: Value(position),
      name: Value(name),
      nameKey: Value(nameKey),
      coverImageId: coverImageId == null && nullToAbsent
          ? const Value.absent()
          : Value(coverImageId),
      coverDesign: coverDesign == null && nullToAbsent
          ? const Value.absent()
          : Value(coverDesign),
      coverColor: coverColor == null && nullToAbsent
          ? const Value.absent()
          : Value(coverColor),
      isFavorite: Value(isFavorite),
    );
  }

  factory PlaylistRow.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return PlaylistRow(
      id: serializer.fromJson<String>(json['id']),
      position: serializer.fromJson<int>(json['position']),
      name: serializer.fromJson<String>(json['name']),
      nameKey: serializer.fromJson<String>(json['name_key']),
      coverImageId: serializer.fromJson<int?>(json['cover_image_id']),
      coverDesign: serializer.fromJson<String?>(json['cover_design']),
      coverColor: serializer.fromJson<String?>(json['cover_color']),
      isFavorite: serializer.fromJson<bool>(json['is_favorite']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<String>(id),
      'position': serializer.toJson<int>(position),
      'name': serializer.toJson<String>(name),
      'name_key': serializer.toJson<String>(nameKey),
      'cover_image_id': serializer.toJson<int?>(coverImageId),
      'cover_design': serializer.toJson<String?>(coverDesign),
      'cover_color': serializer.toJson<String?>(coverColor),
      'is_favorite': serializer.toJson<bool>(isFavorite),
    };
  }

  PlaylistRow copyWith({
    String? id,
    int? position,
    String? name,
    String? nameKey,
    Value<int?> coverImageId = const Value.absent(),
    Value<String?> coverDesign = const Value.absent(),
    Value<String?> coverColor = const Value.absent(),
    bool? isFavorite,
  }) => PlaylistRow(
    id: id ?? this.id,
    position: position ?? this.position,
    name: name ?? this.name,
    nameKey: nameKey ?? this.nameKey,
    coverImageId: coverImageId.present ? coverImageId.value : this.coverImageId,
    coverDesign: coverDesign.present ? coverDesign.value : this.coverDesign,
    coverColor: coverColor.present ? coverColor.value : this.coverColor,
    isFavorite: isFavorite ?? this.isFavorite,
  );
  PlaylistRow copyWithCompanion(PlaylistsCompanion data) {
    return PlaylistRow(
      id: data.id.present ? data.id.value : this.id,
      position: data.position.present ? data.position.value : this.position,
      name: data.name.present ? data.name.value : this.name,
      nameKey: data.nameKey.present ? data.nameKey.value : this.nameKey,
      coverImageId: data.coverImageId.present
          ? data.coverImageId.value
          : this.coverImageId,
      coverDesign: data.coverDesign.present
          ? data.coverDesign.value
          : this.coverDesign,
      coverColor: data.coverColor.present
          ? data.coverColor.value
          : this.coverColor,
      isFavorite: data.isFavorite.present
          ? data.isFavorite.value
          : this.isFavorite,
    );
  }

  @override
  String toString() {
    return (StringBuffer('PlaylistRow(')
          ..write('id: $id, ')
          ..write('position: $position, ')
          ..write('name: $name, ')
          ..write('nameKey: $nameKey, ')
          ..write('coverImageId: $coverImageId, ')
          ..write('coverDesign: $coverDesign, ')
          ..write('coverColor: $coverColor, ')
          ..write('isFavorite: $isFavorite')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(
    id,
    position,
    name,
    nameKey,
    coverImageId,
    coverDesign,
    coverColor,
    isFavorite,
  );
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is PlaylistRow &&
          other.id == this.id &&
          other.position == this.position &&
          other.name == this.name &&
          other.nameKey == this.nameKey &&
          other.coverImageId == this.coverImageId &&
          other.coverDesign == this.coverDesign &&
          other.coverColor == this.coverColor &&
          other.isFavorite == this.isFavorite);
}

class PlaylistsCompanion extends UpdateCompanion<PlaylistRow> {
  final Value<String> id;
  final Value<int> position;
  final Value<String> name;
  final Value<String> nameKey;
  final Value<int?> coverImageId;
  final Value<String?> coverDesign;
  final Value<String?> coverColor;
  final Value<bool> isFavorite;
  final Value<int> rowid;
  const PlaylistsCompanion({
    this.id = const Value.absent(),
    this.position = const Value.absent(),
    this.name = const Value.absent(),
    this.nameKey = const Value.absent(),
    this.coverImageId = const Value.absent(),
    this.coverDesign = const Value.absent(),
    this.coverColor = const Value.absent(),
    this.isFavorite = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  PlaylistsCompanion.insert({
    required String id,
    required int position,
    required String name,
    required String nameKey,
    this.coverImageId = const Value.absent(),
    this.coverDesign = const Value.absent(),
    this.coverColor = const Value.absent(),
    this.isFavorite = const Value.absent(),
    this.rowid = const Value.absent(),
  }) : id = Value(id),
       position = Value(position),
       name = Value(name),
       nameKey = Value(nameKey);
  static Insertable<PlaylistRow> custom({
    Expression<String>? id,
    Expression<int>? position,
    Expression<String>? name,
    Expression<String>? nameKey,
    Expression<int>? coverImageId,
    Expression<String>? coverDesign,
    Expression<String>? coverColor,
    Expression<bool>? isFavorite,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (position != null) 'position': position,
      if (name != null) 'name': name,
      if (nameKey != null) 'name_key': nameKey,
      if (coverImageId != null) 'cover_image_id': coverImageId,
      if (coverDesign != null) 'cover_design': coverDesign,
      if (coverColor != null) 'cover_color': coverColor,
      if (isFavorite != null) 'is_favorite': isFavorite,
      if (rowid != null) 'rowid': rowid,
    });
  }

  PlaylistsCompanion copyWith({
    Value<String>? id,
    Value<int>? position,
    Value<String>? name,
    Value<String>? nameKey,
    Value<int?>? coverImageId,
    Value<String?>? coverDesign,
    Value<String?>? coverColor,
    Value<bool>? isFavorite,
    Value<int>? rowid,
  }) {
    return PlaylistsCompanion(
      id: id ?? this.id,
      position: position ?? this.position,
      name: name ?? this.name,
      nameKey: nameKey ?? this.nameKey,
      coverImageId: coverImageId ?? this.coverImageId,
      coverDesign: coverDesign ?? this.coverDesign,
      coverColor: coverColor ?? this.coverColor,
      isFavorite: isFavorite ?? this.isFavorite,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<String>(id.value);
    }
    if (position.present) {
      map['position'] = Variable<int>(position.value);
    }
    if (name.present) {
      map['name'] = Variable<String>(name.value);
    }
    if (nameKey.present) {
      map['name_key'] = Variable<String>(nameKey.value);
    }
    if (coverImageId.present) {
      map['cover_image_id'] = Variable<int>(coverImageId.value);
    }
    if (coverDesign.present) {
      map['cover_design'] = Variable<String>(coverDesign.value);
    }
    if (coverColor.present) {
      map['cover_color'] = Variable<String>(coverColor.value);
    }
    if (isFavorite.present) {
      map['is_favorite'] = Variable<bool>(isFavorite.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('PlaylistsCompanion(')
          ..write('id: $id, ')
          ..write('position: $position, ')
          ..write('name: $name, ')
          ..write('nameKey: $nameKey, ')
          ..write('coverImageId: $coverImageId, ')
          ..write('coverDesign: $coverDesign, ')
          ..write('coverColor: $coverColor, ')
          ..write('isFavorite: $isFavorite, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class PlaylistTracks extends Table
    with TableInfo<PlaylistTracks, PlaylistTrackRow> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  PlaylistTracks(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _playlistIdMeta = const VerificationMeta(
    'playlistId',
  );
  late final GeneratedColumn<String> playlistId = GeneratedColumn<String>(
    'playlist_id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
    $customConstraints: 'NOT NULL REFERENCES playlists(id) ON DELETE CASCADE',
  );
  static const VerificationMeta _positionMeta = const VerificationMeta(
    'position',
  );
  late final GeneratedColumn<int> position = GeneratedColumn<int>(
    'position',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
    $customConstraints: 'NOT NULL',
  );
  static const VerificationMeta _trackIdMeta = const VerificationMeta(
    'trackId',
  );
  late final GeneratedColumn<int> trackId = GeneratedColumn<int>(
    'track_id',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
    $customConstraints: 'NOT NULL REFERENCES tracks(id) ON DELETE CASCADE',
  );
  @override
  List<GeneratedColumn> get $columns => [playlistId, position, trackId];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'playlist_tracks';
  @override
  VerificationContext validateIntegrity(
    Insertable<PlaylistTrackRow> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('playlist_id')) {
      context.handle(
        _playlistIdMeta,
        playlistId.isAcceptableOrUnknown(data['playlist_id']!, _playlistIdMeta),
      );
    } else if (isInserting) {
      context.missing(_playlistIdMeta);
    }
    if (data.containsKey('position')) {
      context.handle(
        _positionMeta,
        position.isAcceptableOrUnknown(data['position']!, _positionMeta),
      );
    } else if (isInserting) {
      context.missing(_positionMeta);
    }
    if (data.containsKey('track_id')) {
      context.handle(
        _trackIdMeta,
        trackId.isAcceptableOrUnknown(data['track_id']!, _trackIdMeta),
      );
    } else if (isInserting) {
      context.missing(_trackIdMeta);
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {playlistId, position};
  @override
  PlaylistTrackRow map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return PlaylistTrackRow(
      playlistId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}playlist_id'],
      )!,
      position: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}position'],
      )!,
      trackId: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}track_id'],
      )!,
    );
  }

  @override
  PlaylistTracks createAlias(String alias) {
    return PlaylistTracks(attachedDatabase, alias);
  }

  @override
  bool get withoutRowId => true;
  @override
  List<String> get customConstraints => const [
    'PRIMARY KEY (playlist_id, position)',
  ];
  @override
  bool get dontWriteConstraints => true;
}

class PlaylistTrackRow extends DataClass
    implements Insertable<PlaylistTrackRow> {
  final String playlistId;
  final int position;
  final int trackId;
  const PlaylistTrackRow({
    required this.playlistId,
    required this.position,
    required this.trackId,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['playlist_id'] = Variable<String>(playlistId);
    map['position'] = Variable<int>(position);
    map['track_id'] = Variable<int>(trackId);
    return map;
  }

  PlaylistTracksCompanion toCompanion(bool nullToAbsent) {
    return PlaylistTracksCompanion(
      playlistId: Value(playlistId),
      position: Value(position),
      trackId: Value(trackId),
    );
  }

  factory PlaylistTrackRow.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return PlaylistTrackRow(
      playlistId: serializer.fromJson<String>(json['playlist_id']),
      position: serializer.fromJson<int>(json['position']),
      trackId: serializer.fromJson<int>(json['track_id']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'playlist_id': serializer.toJson<String>(playlistId),
      'position': serializer.toJson<int>(position),
      'track_id': serializer.toJson<int>(trackId),
    };
  }

  PlaylistTrackRow copyWith({
    String? playlistId,
    int? position,
    int? trackId,
  }) => PlaylistTrackRow(
    playlistId: playlistId ?? this.playlistId,
    position: position ?? this.position,
    trackId: trackId ?? this.trackId,
  );
  PlaylistTrackRow copyWithCompanion(PlaylistTracksCompanion data) {
    return PlaylistTrackRow(
      playlistId: data.playlistId.present
          ? data.playlistId.value
          : this.playlistId,
      position: data.position.present ? data.position.value : this.position,
      trackId: data.trackId.present ? data.trackId.value : this.trackId,
    );
  }

  @override
  String toString() {
    return (StringBuffer('PlaylistTrackRow(')
          ..write('playlistId: $playlistId, ')
          ..write('position: $position, ')
          ..write('trackId: $trackId')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(playlistId, position, trackId);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is PlaylistTrackRow &&
          other.playlistId == this.playlistId &&
          other.position == this.position &&
          other.trackId == this.trackId);
}

class PlaylistTracksCompanion extends UpdateCompanion<PlaylistTrackRow> {
  final Value<String> playlistId;
  final Value<int> position;
  final Value<int> trackId;
  const PlaylistTracksCompanion({
    this.playlistId = const Value.absent(),
    this.position = const Value.absent(),
    this.trackId = const Value.absent(),
  });
  PlaylistTracksCompanion.insert({
    required String playlistId,
    required int position,
    required int trackId,
  }) : playlistId = Value(playlistId),
       position = Value(position),
       trackId = Value(trackId);
  static Insertable<PlaylistTrackRow> custom({
    Expression<String>? playlistId,
    Expression<int>? position,
    Expression<int>? trackId,
  }) {
    return RawValuesInsertable({
      if (playlistId != null) 'playlist_id': playlistId,
      if (position != null) 'position': position,
      if (trackId != null) 'track_id': trackId,
    });
  }

  PlaylistTracksCompanion copyWith({
    Value<String>? playlistId,
    Value<int>? position,
    Value<int>? trackId,
  }) {
    return PlaylistTracksCompanion(
      playlistId: playlistId ?? this.playlistId,
      position: position ?? this.position,
      trackId: trackId ?? this.trackId,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (playlistId.present) {
      map['playlist_id'] = Variable<String>(playlistId.value);
    }
    if (position.present) {
      map['position'] = Variable<int>(position.value);
    }
    if (trackId.present) {
      map['track_id'] = Variable<int>(trackId.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('PlaylistTracksCompanion(')
          ..write('playlistId: $playlistId, ')
          ..write('position: $position, ')
          ..write('trackId: $trackId')
          ..write(')'))
        .toString();
  }
}

class AlbumCovers extends Table with TableInfo<AlbumCovers, AlbumCoverRow> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  AlbumCovers(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _albumKeyMeta = const VerificationMeta(
    'albumKey',
  );
  late final GeneratedColumn<String> albumKey = GeneratedColumn<String>(
    'album_key',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
    $customConstraints: 'NOT NULL',
  );
  static const VerificationMeta _artistKeyMeta = const VerificationMeta(
    'artistKey',
  );
  late final GeneratedColumn<String> artistKey = GeneratedColumn<String>(
    'artist_key',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
    $customConstraints: 'NOT NULL',
  );
  static const VerificationMeta _coverImageIdMeta = const VerificationMeta(
    'coverImageId',
  );
  late final GeneratedColumn<int> coverImageId = GeneratedColumn<int>(
    'cover_image_id',
    aliasedName,
    true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    $customConstraints: 'REFERENCES cover_images(id)',
  );
  static const VerificationMeta _coverDesignMeta = const VerificationMeta(
    'coverDesign',
  );
  late final GeneratedColumn<String> coverDesign = GeneratedColumn<String>(
    'cover_design',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    $customConstraints: '',
  );
  static const VerificationMeta _coverColorMeta = const VerificationMeta(
    'coverColor',
  );
  late final GeneratedColumn<String> coverColor = GeneratedColumn<String>(
    'cover_color',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    $customConstraints: '',
  );
  @override
  List<GeneratedColumn> get $columns => [
    albumKey,
    artistKey,
    coverImageId,
    coverDesign,
    coverColor,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'album_covers';
  @override
  VerificationContext validateIntegrity(
    Insertable<AlbumCoverRow> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('album_key')) {
      context.handle(
        _albumKeyMeta,
        albumKey.isAcceptableOrUnknown(data['album_key']!, _albumKeyMeta),
      );
    } else if (isInserting) {
      context.missing(_albumKeyMeta);
    }
    if (data.containsKey('artist_key')) {
      context.handle(
        _artistKeyMeta,
        artistKey.isAcceptableOrUnknown(data['artist_key']!, _artistKeyMeta),
      );
    } else if (isInserting) {
      context.missing(_artistKeyMeta);
    }
    if (data.containsKey('cover_image_id')) {
      context.handle(
        _coverImageIdMeta,
        coverImageId.isAcceptableOrUnknown(
          data['cover_image_id']!,
          _coverImageIdMeta,
        ),
      );
    }
    if (data.containsKey('cover_design')) {
      context.handle(
        _coverDesignMeta,
        coverDesign.isAcceptableOrUnknown(
          data['cover_design']!,
          _coverDesignMeta,
        ),
      );
    }
    if (data.containsKey('cover_color')) {
      context.handle(
        _coverColorMeta,
        coverColor.isAcceptableOrUnknown(data['cover_color']!, _coverColorMeta),
      );
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {albumKey, artistKey};
  @override
  AlbumCoverRow map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return AlbumCoverRow(
      albumKey: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}album_key'],
      )!,
      artistKey: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}artist_key'],
      )!,
      coverImageId: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}cover_image_id'],
      ),
      coverDesign: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}cover_design'],
      ),
      coverColor: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}cover_color'],
      ),
    );
  }

  @override
  AlbumCovers createAlias(String alias) {
    return AlbumCovers(attachedDatabase, alias);
  }

  @override
  bool get withoutRowId => true;
  @override
  List<String> get customConstraints => const [
    'PRIMARY KEY (album_key, artist_key)',
  ];
  @override
  bool get dontWriteConstraints => true;
}

class AlbumCoverRow extends DataClass implements Insertable<AlbumCoverRow> {
  final String albumKey;
  final String artistKey;
  final int? coverImageId;
  final String? coverDesign;
  final String? coverColor;
  const AlbumCoverRow({
    required this.albumKey,
    required this.artistKey,
    this.coverImageId,
    this.coverDesign,
    this.coverColor,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['album_key'] = Variable<String>(albumKey);
    map['artist_key'] = Variable<String>(artistKey);
    if (!nullToAbsent || coverImageId != null) {
      map['cover_image_id'] = Variable<int>(coverImageId);
    }
    if (!nullToAbsent || coverDesign != null) {
      map['cover_design'] = Variable<String>(coverDesign);
    }
    if (!nullToAbsent || coverColor != null) {
      map['cover_color'] = Variable<String>(coverColor);
    }
    return map;
  }

  AlbumCoversCompanion toCompanion(bool nullToAbsent) {
    return AlbumCoversCompanion(
      albumKey: Value(albumKey),
      artistKey: Value(artistKey),
      coverImageId: coverImageId == null && nullToAbsent
          ? const Value.absent()
          : Value(coverImageId),
      coverDesign: coverDesign == null && nullToAbsent
          ? const Value.absent()
          : Value(coverDesign),
      coverColor: coverColor == null && nullToAbsent
          ? const Value.absent()
          : Value(coverColor),
    );
  }

  factory AlbumCoverRow.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return AlbumCoverRow(
      albumKey: serializer.fromJson<String>(json['album_key']),
      artistKey: serializer.fromJson<String>(json['artist_key']),
      coverImageId: serializer.fromJson<int?>(json['cover_image_id']),
      coverDesign: serializer.fromJson<String?>(json['cover_design']),
      coverColor: serializer.fromJson<String?>(json['cover_color']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'album_key': serializer.toJson<String>(albumKey),
      'artist_key': serializer.toJson<String>(artistKey),
      'cover_image_id': serializer.toJson<int?>(coverImageId),
      'cover_design': serializer.toJson<String?>(coverDesign),
      'cover_color': serializer.toJson<String?>(coverColor),
    };
  }

  AlbumCoverRow copyWith({
    String? albumKey,
    String? artistKey,
    Value<int?> coverImageId = const Value.absent(),
    Value<String?> coverDesign = const Value.absent(),
    Value<String?> coverColor = const Value.absent(),
  }) => AlbumCoverRow(
    albumKey: albumKey ?? this.albumKey,
    artistKey: artistKey ?? this.artistKey,
    coverImageId: coverImageId.present ? coverImageId.value : this.coverImageId,
    coverDesign: coverDesign.present ? coverDesign.value : this.coverDesign,
    coverColor: coverColor.present ? coverColor.value : this.coverColor,
  );
  AlbumCoverRow copyWithCompanion(AlbumCoversCompanion data) {
    return AlbumCoverRow(
      albumKey: data.albumKey.present ? data.albumKey.value : this.albumKey,
      artistKey: data.artistKey.present ? data.artistKey.value : this.artistKey,
      coverImageId: data.coverImageId.present
          ? data.coverImageId.value
          : this.coverImageId,
      coverDesign: data.coverDesign.present
          ? data.coverDesign.value
          : this.coverDesign,
      coverColor: data.coverColor.present
          ? data.coverColor.value
          : this.coverColor,
    );
  }

  @override
  String toString() {
    return (StringBuffer('AlbumCoverRow(')
          ..write('albumKey: $albumKey, ')
          ..write('artistKey: $artistKey, ')
          ..write('coverImageId: $coverImageId, ')
          ..write('coverDesign: $coverDesign, ')
          ..write('coverColor: $coverColor')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode =>
      Object.hash(albumKey, artistKey, coverImageId, coverDesign, coverColor);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is AlbumCoverRow &&
          other.albumKey == this.albumKey &&
          other.artistKey == this.artistKey &&
          other.coverImageId == this.coverImageId &&
          other.coverDesign == this.coverDesign &&
          other.coverColor == this.coverColor);
}

class AlbumCoversCompanion extends UpdateCompanion<AlbumCoverRow> {
  final Value<String> albumKey;
  final Value<String> artistKey;
  final Value<int?> coverImageId;
  final Value<String?> coverDesign;
  final Value<String?> coverColor;
  const AlbumCoversCompanion({
    this.albumKey = const Value.absent(),
    this.artistKey = const Value.absent(),
    this.coverImageId = const Value.absent(),
    this.coverDesign = const Value.absent(),
    this.coverColor = const Value.absent(),
  });
  AlbumCoversCompanion.insert({
    required String albumKey,
    required String artistKey,
    this.coverImageId = const Value.absent(),
    this.coverDesign = const Value.absent(),
    this.coverColor = const Value.absent(),
  }) : albumKey = Value(albumKey),
       artistKey = Value(artistKey);
  static Insertable<AlbumCoverRow> custom({
    Expression<String>? albumKey,
    Expression<String>? artistKey,
    Expression<int>? coverImageId,
    Expression<String>? coverDesign,
    Expression<String>? coverColor,
  }) {
    return RawValuesInsertable({
      if (albumKey != null) 'album_key': albumKey,
      if (artistKey != null) 'artist_key': artistKey,
      if (coverImageId != null) 'cover_image_id': coverImageId,
      if (coverDesign != null) 'cover_design': coverDesign,
      if (coverColor != null) 'cover_color': coverColor,
    });
  }

  AlbumCoversCompanion copyWith({
    Value<String>? albumKey,
    Value<String>? artistKey,
    Value<int?>? coverImageId,
    Value<String?>? coverDesign,
    Value<String?>? coverColor,
  }) {
    return AlbumCoversCompanion(
      albumKey: albumKey ?? this.albumKey,
      artistKey: artistKey ?? this.artistKey,
      coverImageId: coverImageId ?? this.coverImageId,
      coverDesign: coverDesign ?? this.coverDesign,
      coverColor: coverColor ?? this.coverColor,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (albumKey.present) {
      map['album_key'] = Variable<String>(albumKey.value);
    }
    if (artistKey.present) {
      map['artist_key'] = Variable<String>(artistKey.value);
    }
    if (coverImageId.present) {
      map['cover_image_id'] = Variable<int>(coverImageId.value);
    }
    if (coverDesign.present) {
      map['cover_design'] = Variable<String>(coverDesign.value);
    }
    if (coverColor.present) {
      map['cover_color'] = Variable<String>(coverColor.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('AlbumCoversCompanion(')
          ..write('albumKey: $albumKey, ')
          ..write('artistKey: $artistKey, ')
          ..write('coverImageId: $coverImageId, ')
          ..write('coverDesign: $coverDesign, ')
          ..write('coverColor: $coverColor')
          ..write(')'))
        .toString();
  }
}

class FavoriteTracks extends Table
    with TableInfo<FavoriteTracks, FavoriteTrackRow> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  FavoriteTracks(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _trackIdMeta = const VerificationMeta(
    'trackId',
  );
  late final GeneratedColumn<int> trackId = GeneratedColumn<int>(
    'track_id',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    $customConstraints:
        'NOT NULL PRIMARY KEY REFERENCES tracks(id) ON DELETE CASCADE',
  );
  @override
  List<GeneratedColumn> get $columns => [trackId];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'favorite_tracks';
  @override
  VerificationContext validateIntegrity(
    Insertable<FavoriteTrackRow> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('track_id')) {
      context.handle(
        _trackIdMeta,
        trackId.isAcceptableOrUnknown(data['track_id']!, _trackIdMeta),
      );
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {trackId};
  @override
  FavoriteTrackRow map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return FavoriteTrackRow(
      trackId: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}track_id'],
      )!,
    );
  }

  @override
  FavoriteTracks createAlias(String alias) {
    return FavoriteTracks(attachedDatabase, alias);
  }

  @override
  bool get dontWriteConstraints => true;
}

class FavoriteTrackRow extends DataClass
    implements Insertable<FavoriteTrackRow> {
  final int trackId;
  const FavoriteTrackRow({required this.trackId});
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['track_id'] = Variable<int>(trackId);
    return map;
  }

  FavoriteTracksCompanion toCompanion(bool nullToAbsent) {
    return FavoriteTracksCompanion(trackId: Value(trackId));
  }

  factory FavoriteTrackRow.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return FavoriteTrackRow(
      trackId: serializer.fromJson<int>(json['track_id']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{'track_id': serializer.toJson<int>(trackId)};
  }

  FavoriteTrackRow copyWith({int? trackId}) =>
      FavoriteTrackRow(trackId: trackId ?? this.trackId);
  FavoriteTrackRow copyWithCompanion(FavoriteTracksCompanion data) {
    return FavoriteTrackRow(
      trackId: data.trackId.present ? data.trackId.value : this.trackId,
    );
  }

  @override
  String toString() {
    return (StringBuffer('FavoriteTrackRow(')
          ..write('trackId: $trackId')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => trackId.hashCode;
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is FavoriteTrackRow && other.trackId == this.trackId);
}

class FavoriteTracksCompanion extends UpdateCompanion<FavoriteTrackRow> {
  final Value<int> trackId;
  const FavoriteTracksCompanion({this.trackId = const Value.absent()});
  FavoriteTracksCompanion.insert({this.trackId = const Value.absent()});
  static Insertable<FavoriteTrackRow> custom({Expression<int>? trackId}) {
    return RawValuesInsertable({if (trackId != null) 'track_id': trackId});
  }

  FavoriteTracksCompanion copyWith({Value<int>? trackId}) {
    return FavoriteTracksCompanion(trackId: trackId ?? this.trackId);
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (trackId.present) {
      map['track_id'] = Variable<int>(trackId.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('FavoriteTracksCompanion(')
          ..write('trackId: $trackId')
          ..write(')'))
        .toString();
  }
}

class RecentTracks extends Table with TableInfo<RecentTracks, RecentTrackRow> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  RecentTracks(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _positionMeta = const VerificationMeta(
    'position',
  );
  late final GeneratedColumn<int> position = GeneratedColumn<int>(
    'position',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    $customConstraints: 'NOT NULL PRIMARY KEY',
  );
  static const VerificationMeta _trackIdMeta = const VerificationMeta(
    'trackId',
  );
  late final GeneratedColumn<int> trackId = GeneratedColumn<int>(
    'track_id',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
    $customConstraints:
        'NOT NULL UNIQUE REFERENCES tracks(id) ON DELETE CASCADE',
  );
  @override
  List<GeneratedColumn> get $columns => [position, trackId];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'recent_tracks';
  @override
  VerificationContext validateIntegrity(
    Insertable<RecentTrackRow> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('position')) {
      context.handle(
        _positionMeta,
        position.isAcceptableOrUnknown(data['position']!, _positionMeta),
      );
    }
    if (data.containsKey('track_id')) {
      context.handle(
        _trackIdMeta,
        trackId.isAcceptableOrUnknown(data['track_id']!, _trackIdMeta),
      );
    } else if (isInserting) {
      context.missing(_trackIdMeta);
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {position};
  @override
  RecentTrackRow map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return RecentTrackRow(
      position: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}position'],
      )!,
      trackId: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}track_id'],
      )!,
    );
  }

  @override
  RecentTracks createAlias(String alias) {
    return RecentTracks(attachedDatabase, alias);
  }

  @override
  bool get dontWriteConstraints => true;
}

class RecentTrackRow extends DataClass implements Insertable<RecentTrackRow> {
  final int position;
  final int trackId;
  const RecentTrackRow({required this.position, required this.trackId});
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['position'] = Variable<int>(position);
    map['track_id'] = Variable<int>(trackId);
    return map;
  }

  RecentTracksCompanion toCompanion(bool nullToAbsent) {
    return RecentTracksCompanion(
      position: Value(position),
      trackId: Value(trackId),
    );
  }

  factory RecentTrackRow.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return RecentTrackRow(
      position: serializer.fromJson<int>(json['position']),
      trackId: serializer.fromJson<int>(json['track_id']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'position': serializer.toJson<int>(position),
      'track_id': serializer.toJson<int>(trackId),
    };
  }

  RecentTrackRow copyWith({int? position, int? trackId}) => RecentTrackRow(
    position: position ?? this.position,
    trackId: trackId ?? this.trackId,
  );
  RecentTrackRow copyWithCompanion(RecentTracksCompanion data) {
    return RecentTrackRow(
      position: data.position.present ? data.position.value : this.position,
      trackId: data.trackId.present ? data.trackId.value : this.trackId,
    );
  }

  @override
  String toString() {
    return (StringBuffer('RecentTrackRow(')
          ..write('position: $position, ')
          ..write('trackId: $trackId')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(position, trackId);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is RecentTrackRow &&
          other.position == this.position &&
          other.trackId == this.trackId);
}

class RecentTracksCompanion extends UpdateCompanion<RecentTrackRow> {
  final Value<int> position;
  final Value<int> trackId;
  const RecentTracksCompanion({
    this.position = const Value.absent(),
    this.trackId = const Value.absent(),
  });
  RecentTracksCompanion.insert({
    this.position = const Value.absent(),
    required int trackId,
  }) : trackId = Value(trackId);
  static Insertable<RecentTrackRow> custom({
    Expression<int>? position,
    Expression<int>? trackId,
  }) {
    return RawValuesInsertable({
      if (position != null) 'position': position,
      if (trackId != null) 'track_id': trackId,
    });
  }

  RecentTracksCompanion copyWith({Value<int>? position, Value<int>? trackId}) {
    return RecentTracksCompanion(
      position: position ?? this.position,
      trackId: trackId ?? this.trackId,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (position.present) {
      map['position'] = Variable<int>(position.value);
    }
    if (trackId.present) {
      map['track_id'] = Variable<int>(trackId.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('RecentTracksCompanion(')
          ..write('position: $position, ')
          ..write('trackId: $trackId')
          ..write(')'))
        .toString();
  }
}

class QueueEntries extends Table with TableInfo<QueueEntries, QueueEntryRow> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  QueueEntries(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _positionMeta = const VerificationMeta(
    'position',
  );
  late final GeneratedColumn<int> position = GeneratedColumn<int>(
    'position',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    $customConstraints: 'NOT NULL PRIMARY KEY',
  );
  static const VerificationMeta _canonicalPositionMeta = const VerificationMeta(
    'canonicalPosition',
  );
  late final GeneratedColumn<int> canonicalPosition = GeneratedColumn<int>(
    'canonical_position',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
    $customConstraints: 'NOT NULL',
  );
  static const VerificationMeta _trackIdMeta = const VerificationMeta(
    'trackId',
  );
  late final GeneratedColumn<int> trackId = GeneratedColumn<int>(
    'track_id',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
    $customConstraints: 'NOT NULL REFERENCES tracks(id) ON DELETE CASCADE',
  );
  @override
  List<GeneratedColumn> get $columns => [position, canonicalPosition, trackId];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'queue_entries';
  @override
  VerificationContext validateIntegrity(
    Insertable<QueueEntryRow> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('position')) {
      context.handle(
        _positionMeta,
        position.isAcceptableOrUnknown(data['position']!, _positionMeta),
      );
    }
    if (data.containsKey('canonical_position')) {
      context.handle(
        _canonicalPositionMeta,
        canonicalPosition.isAcceptableOrUnknown(
          data['canonical_position']!,
          _canonicalPositionMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_canonicalPositionMeta);
    }
    if (data.containsKey('track_id')) {
      context.handle(
        _trackIdMeta,
        trackId.isAcceptableOrUnknown(data['track_id']!, _trackIdMeta),
      );
    } else if (isInserting) {
      context.missing(_trackIdMeta);
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {position};
  @override
  QueueEntryRow map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return QueueEntryRow(
      position: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}position'],
      )!,
      canonicalPosition: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}canonical_position'],
      )!,
      trackId: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}track_id'],
      )!,
    );
  }

  @override
  QueueEntries createAlias(String alias) {
    return QueueEntries(attachedDatabase, alias);
  }

  @override
  bool get dontWriteConstraints => true;
}

class QueueEntryRow extends DataClass implements Insertable<QueueEntryRow> {
  final int position;
  final int canonicalPosition;
  final int trackId;
  const QueueEntryRow({
    required this.position,
    required this.canonicalPosition,
    required this.trackId,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['position'] = Variable<int>(position);
    map['canonical_position'] = Variable<int>(canonicalPosition);
    map['track_id'] = Variable<int>(trackId);
    return map;
  }

  QueueEntriesCompanion toCompanion(bool nullToAbsent) {
    return QueueEntriesCompanion(
      position: Value(position),
      canonicalPosition: Value(canonicalPosition),
      trackId: Value(trackId),
    );
  }

  factory QueueEntryRow.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return QueueEntryRow(
      position: serializer.fromJson<int>(json['position']),
      canonicalPosition: serializer.fromJson<int>(json['canonical_position']),
      trackId: serializer.fromJson<int>(json['track_id']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'position': serializer.toJson<int>(position),
      'canonical_position': serializer.toJson<int>(canonicalPosition),
      'track_id': serializer.toJson<int>(trackId),
    };
  }

  QueueEntryRow copyWith({
    int? position,
    int? canonicalPosition,
    int? trackId,
  }) => QueueEntryRow(
    position: position ?? this.position,
    canonicalPosition: canonicalPosition ?? this.canonicalPosition,
    trackId: trackId ?? this.trackId,
  );
  QueueEntryRow copyWithCompanion(QueueEntriesCompanion data) {
    return QueueEntryRow(
      position: data.position.present ? data.position.value : this.position,
      canonicalPosition: data.canonicalPosition.present
          ? data.canonicalPosition.value
          : this.canonicalPosition,
      trackId: data.trackId.present ? data.trackId.value : this.trackId,
    );
  }

  @override
  String toString() {
    return (StringBuffer('QueueEntryRow(')
          ..write('position: $position, ')
          ..write('canonicalPosition: $canonicalPosition, ')
          ..write('trackId: $trackId')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(position, canonicalPosition, trackId);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is QueueEntryRow &&
          other.position == this.position &&
          other.canonicalPosition == this.canonicalPosition &&
          other.trackId == this.trackId);
}

class QueueEntriesCompanion extends UpdateCompanion<QueueEntryRow> {
  final Value<int> position;
  final Value<int> canonicalPosition;
  final Value<int> trackId;
  const QueueEntriesCompanion({
    this.position = const Value.absent(),
    this.canonicalPosition = const Value.absent(),
    this.trackId = const Value.absent(),
  });
  QueueEntriesCompanion.insert({
    this.position = const Value.absent(),
    required int canonicalPosition,
    required int trackId,
  }) : canonicalPosition = Value(canonicalPosition),
       trackId = Value(trackId);
  static Insertable<QueueEntryRow> custom({
    Expression<int>? position,
    Expression<int>? canonicalPosition,
    Expression<int>? trackId,
  }) {
    return RawValuesInsertable({
      if (position != null) 'position': position,
      if (canonicalPosition != null) 'canonical_position': canonicalPosition,
      if (trackId != null) 'track_id': trackId,
    });
  }

  QueueEntriesCompanion copyWith({
    Value<int>? position,
    Value<int>? canonicalPosition,
    Value<int>? trackId,
  }) {
    return QueueEntriesCompanion(
      position: position ?? this.position,
      canonicalPosition: canonicalPosition ?? this.canonicalPosition,
      trackId: trackId ?? this.trackId,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (position.present) {
      map['position'] = Variable<int>(position.value);
    }
    if (canonicalPosition.present) {
      map['canonical_position'] = Variable<int>(canonicalPosition.value);
    }
    if (trackId.present) {
      map['track_id'] = Variable<int>(trackId.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('QueueEntriesCompanion(')
          ..write('position: $position, ')
          ..write('canonicalPosition: $canonicalPosition, ')
          ..write('trackId: $trackId')
          ..write(')'))
        .toString();
  }
}

class QueueVisits extends Table with TableInfo<QueueVisits, QueueVisitRow> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  QueueVisits(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _visitOrderMeta = const VerificationMeta(
    'visitOrder',
  );
  late final GeneratedColumn<int> visitOrder = GeneratedColumn<int>(
    'visit_order',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    $customConstraints: 'NOT NULL PRIMARY KEY',
  );
  static const VerificationMeta _queuePositionMeta = const VerificationMeta(
    'queuePosition',
  );
  late final GeneratedColumn<int> queuePosition = GeneratedColumn<int>(
    'queue_position',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
    $customConstraints:
        'NOT NULL REFERENCES queue_entries(position) ON DELETE CASCADE',
  );
  @override
  List<GeneratedColumn> get $columns => [visitOrder, queuePosition];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'queue_visits';
  @override
  VerificationContext validateIntegrity(
    Insertable<QueueVisitRow> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('visit_order')) {
      context.handle(
        _visitOrderMeta,
        visitOrder.isAcceptableOrUnknown(data['visit_order']!, _visitOrderMeta),
      );
    }
    if (data.containsKey('queue_position')) {
      context.handle(
        _queuePositionMeta,
        queuePosition.isAcceptableOrUnknown(
          data['queue_position']!,
          _queuePositionMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_queuePositionMeta);
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {visitOrder};
  @override
  QueueVisitRow map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return QueueVisitRow(
      visitOrder: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}visit_order'],
      )!,
      queuePosition: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}queue_position'],
      )!,
    );
  }

  @override
  QueueVisits createAlias(String alias) {
    return QueueVisits(attachedDatabase, alias);
  }

  @override
  bool get dontWriteConstraints => true;
}

class QueueVisitRow extends DataClass implements Insertable<QueueVisitRow> {
  final int visitOrder;
  final int queuePosition;
  const QueueVisitRow({required this.visitOrder, required this.queuePosition});
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['visit_order'] = Variable<int>(visitOrder);
    map['queue_position'] = Variable<int>(queuePosition);
    return map;
  }

  QueueVisitsCompanion toCompanion(bool nullToAbsent) {
    return QueueVisitsCompanion(
      visitOrder: Value(visitOrder),
      queuePosition: Value(queuePosition),
    );
  }

  factory QueueVisitRow.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return QueueVisitRow(
      visitOrder: serializer.fromJson<int>(json['visit_order']),
      queuePosition: serializer.fromJson<int>(json['queue_position']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'visit_order': serializer.toJson<int>(visitOrder),
      'queue_position': serializer.toJson<int>(queuePosition),
    };
  }

  QueueVisitRow copyWith({int? visitOrder, int? queuePosition}) =>
      QueueVisitRow(
        visitOrder: visitOrder ?? this.visitOrder,
        queuePosition: queuePosition ?? this.queuePosition,
      );
  QueueVisitRow copyWithCompanion(QueueVisitsCompanion data) {
    return QueueVisitRow(
      visitOrder: data.visitOrder.present
          ? data.visitOrder.value
          : this.visitOrder,
      queuePosition: data.queuePosition.present
          ? data.queuePosition.value
          : this.queuePosition,
    );
  }

  @override
  String toString() {
    return (StringBuffer('QueueVisitRow(')
          ..write('visitOrder: $visitOrder, ')
          ..write('queuePosition: $queuePosition')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(visitOrder, queuePosition);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is QueueVisitRow &&
          other.visitOrder == this.visitOrder &&
          other.queuePosition == this.queuePosition);
}

class QueueVisitsCompanion extends UpdateCompanion<QueueVisitRow> {
  final Value<int> visitOrder;
  final Value<int> queuePosition;
  const QueueVisitsCompanion({
    this.visitOrder = const Value.absent(),
    this.queuePosition = const Value.absent(),
  });
  QueueVisitsCompanion.insert({
    this.visitOrder = const Value.absent(),
    required int queuePosition,
  }) : queuePosition = Value(queuePosition);
  static Insertable<QueueVisitRow> custom({
    Expression<int>? visitOrder,
    Expression<int>? queuePosition,
  }) {
    return RawValuesInsertable({
      if (visitOrder != null) 'visit_order': visitOrder,
      if (queuePosition != null) 'queue_position': queuePosition,
    });
  }

  QueueVisitsCompanion copyWith({
    Value<int>? visitOrder,
    Value<int>? queuePosition,
  }) {
    return QueueVisitsCompanion(
      visitOrder: visitOrder ?? this.visitOrder,
      queuePosition: queuePosition ?? this.queuePosition,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (visitOrder.present) {
      map['visit_order'] = Variable<int>(visitOrder.value);
    }
    if (queuePosition.present) {
      map['queue_position'] = Variable<int>(queuePosition.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('QueueVisitsCompanion(')
          ..write('visitOrder: $visitOrder, ')
          ..write('queuePosition: $queuePosition')
          ..write(')'))
        .toString();
  }
}

class ScannedTracks extends Table
    with TableInfo<ScannedTracks, ScannedTrackRow> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  ScannedTracks(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _storageVolumeIdMeta = const VerificationMeta(
    'storageVolumeId',
  );
  late final GeneratedColumn<String> storageVolumeId = GeneratedColumn<String>(
    'storage_volume_id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
    $customConstraints: 'NOT NULL',
  );
  static const VerificationMeta _mediaIdMeta = const VerificationMeta(
    'mediaId',
  );
  late final GeneratedColumn<int> mediaId = GeneratedColumn<int>(
    'media_id',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
    $customConstraints: 'NOT NULL',
  );
  static const VerificationMeta _trackIdMeta = const VerificationMeta(
    'trackId',
  );
  late final GeneratedColumn<int> trackId = GeneratedColumn<int>(
    'track_id',
    aliasedName,
    true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    $customConstraints: '',
  );
  static const VerificationMeta _sourceMeta = const VerificationMeta('source');
  late final GeneratedColumn<String> source = GeneratedColumn<String>(
    'source',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
    $customConstraints: 'NOT NULL',
  );
  static const VerificationMeta _filePathMeta = const VerificationMeta(
    'filePath',
  );
  late final GeneratedColumn<String> filePath = GeneratedColumn<String>(
    'file_path',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
    $customConstraints: 'NOT NULL',
  );
  static const VerificationMeta _titleMeta = const VerificationMeta('title');
  late final GeneratedColumn<String> title = GeneratedColumn<String>(
    'title',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
    $customConstraints: 'NOT NULL',
  );
  static const VerificationMeta _artistMeta = const VerificationMeta('artist');
  late final GeneratedColumn<String> artist = GeneratedColumn<String>(
    'artist',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
    $customConstraints: 'NOT NULL',
  );
  static const VerificationMeta _albumMeta = const VerificationMeta('album');
  late final GeneratedColumn<String> album = GeneratedColumn<String>(
    'album',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
    $customConstraints: 'NOT NULL',
  );
  static const VerificationMeta _albumArtistMeta = const VerificationMeta(
    'albumArtist',
  );
  late final GeneratedColumn<String> albumArtist = GeneratedColumn<String>(
    'album_artist',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    $customConstraints: '',
  );
  static const VerificationMeta _genreMeta = const VerificationMeta('genre');
  late final GeneratedColumn<String> genre = GeneratedColumn<String>(
    'genre',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
    $customConstraints: 'NOT NULL',
  );
  static const VerificationMeta _durationSecondsMeta = const VerificationMeta(
    'durationSeconds',
  );
  late final GeneratedColumn<int> durationSeconds = GeneratedColumn<int>(
    'duration_seconds',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
    $customConstraints: 'NOT NULL',
  );
  static const VerificationMeta _trackNumberMeta = const VerificationMeta(
    'trackNumber',
  );
  late final GeneratedColumn<int> trackNumber = GeneratedColumn<int>(
    'track_number',
    aliasedName,
    true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    $customConstraints: '',
  );
  static const VerificationMeta _artMeta = const VerificationMeta('art');
  late final GeneratedColumn<int> art = GeneratedColumn<int>(
    'art',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
    $customConstraints: 'NOT NULL',
  );
  static const VerificationMeta _addedAtSecondsMeta = const VerificationMeta(
    'addedAtSeconds',
  );
  late final GeneratedColumn<int> addedAtSeconds = GeneratedColumn<int>(
    'added_at_seconds',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
    $customConstraints: 'NOT NULL',
  );
  static const VerificationMeta _revisionMeta = const VerificationMeta(
    'revision',
  );
  late final GeneratedColumn<String> revision = GeneratedColumn<String>(
    'revision',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    $customConstraints: '',
  );
  static const VerificationMeta _codecMeta = const VerificationMeta('codec');
  late final GeneratedColumn<String> codec = GeneratedColumn<String>(
    'codec',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    $customConstraints: '',
  );
  static const VerificationMeta _containerMeta = const VerificationMeta(
    'container',
  );
  late final GeneratedColumn<String> container = GeneratedColumn<String>(
    'container',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    $customConstraints: '',
  );
  @override
  List<GeneratedColumn> get $columns => [
    storageVolumeId,
    mediaId,
    trackId,
    source,
    filePath,
    title,
    artist,
    album,
    albumArtist,
    genre,
    durationSeconds,
    trackNumber,
    art,
    addedAtSeconds,
    revision,
    codec,
    container,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'scanned_tracks';
  @override
  VerificationContext validateIntegrity(
    Insertable<ScannedTrackRow> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('storage_volume_id')) {
      context.handle(
        _storageVolumeIdMeta,
        storageVolumeId.isAcceptableOrUnknown(
          data['storage_volume_id']!,
          _storageVolumeIdMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_storageVolumeIdMeta);
    }
    if (data.containsKey('media_id')) {
      context.handle(
        _mediaIdMeta,
        mediaId.isAcceptableOrUnknown(data['media_id']!, _mediaIdMeta),
      );
    } else if (isInserting) {
      context.missing(_mediaIdMeta);
    }
    if (data.containsKey('track_id')) {
      context.handle(
        _trackIdMeta,
        trackId.isAcceptableOrUnknown(data['track_id']!, _trackIdMeta),
      );
    }
    if (data.containsKey('source')) {
      context.handle(
        _sourceMeta,
        source.isAcceptableOrUnknown(data['source']!, _sourceMeta),
      );
    } else if (isInserting) {
      context.missing(_sourceMeta);
    }
    if (data.containsKey('file_path')) {
      context.handle(
        _filePathMeta,
        filePath.isAcceptableOrUnknown(data['file_path']!, _filePathMeta),
      );
    } else if (isInserting) {
      context.missing(_filePathMeta);
    }
    if (data.containsKey('title')) {
      context.handle(
        _titleMeta,
        title.isAcceptableOrUnknown(data['title']!, _titleMeta),
      );
    } else if (isInserting) {
      context.missing(_titleMeta);
    }
    if (data.containsKey('artist')) {
      context.handle(
        _artistMeta,
        artist.isAcceptableOrUnknown(data['artist']!, _artistMeta),
      );
    } else if (isInserting) {
      context.missing(_artistMeta);
    }
    if (data.containsKey('album')) {
      context.handle(
        _albumMeta,
        album.isAcceptableOrUnknown(data['album']!, _albumMeta),
      );
    } else if (isInserting) {
      context.missing(_albumMeta);
    }
    if (data.containsKey('album_artist')) {
      context.handle(
        _albumArtistMeta,
        albumArtist.isAcceptableOrUnknown(
          data['album_artist']!,
          _albumArtistMeta,
        ),
      );
    }
    if (data.containsKey('genre')) {
      context.handle(
        _genreMeta,
        genre.isAcceptableOrUnknown(data['genre']!, _genreMeta),
      );
    } else if (isInserting) {
      context.missing(_genreMeta);
    }
    if (data.containsKey('duration_seconds')) {
      context.handle(
        _durationSecondsMeta,
        durationSeconds.isAcceptableOrUnknown(
          data['duration_seconds']!,
          _durationSecondsMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_durationSecondsMeta);
    }
    if (data.containsKey('track_number')) {
      context.handle(
        _trackNumberMeta,
        trackNumber.isAcceptableOrUnknown(
          data['track_number']!,
          _trackNumberMeta,
        ),
      );
    }
    if (data.containsKey('art')) {
      context.handle(
        _artMeta,
        art.isAcceptableOrUnknown(data['art']!, _artMeta),
      );
    } else if (isInserting) {
      context.missing(_artMeta);
    }
    if (data.containsKey('added_at_seconds')) {
      context.handle(
        _addedAtSecondsMeta,
        addedAtSeconds.isAcceptableOrUnknown(
          data['added_at_seconds']!,
          _addedAtSecondsMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_addedAtSecondsMeta);
    }
    if (data.containsKey('revision')) {
      context.handle(
        _revisionMeta,
        revision.isAcceptableOrUnknown(data['revision']!, _revisionMeta),
      );
    }
    if (data.containsKey('codec')) {
      context.handle(
        _codecMeta,
        codec.isAcceptableOrUnknown(data['codec']!, _codecMeta),
      );
    }
    if (data.containsKey('container')) {
      context.handle(
        _containerMeta,
        container.isAcceptableOrUnknown(data['container']!, _containerMeta),
      );
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {storageVolumeId, mediaId};
  @override
  ScannedTrackRow map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return ScannedTrackRow(
      storageVolumeId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}storage_volume_id'],
      )!,
      mediaId: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}media_id'],
      )!,
      trackId: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}track_id'],
      ),
      source: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}source'],
      )!,
      filePath: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}file_path'],
      )!,
      title: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}title'],
      )!,
      artist: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}artist'],
      )!,
      album: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}album'],
      )!,
      albumArtist: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}album_artist'],
      ),
      genre: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}genre'],
      )!,
      durationSeconds: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}duration_seconds'],
      )!,
      trackNumber: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}track_number'],
      ),
      art: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}art'],
      )!,
      addedAtSeconds: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}added_at_seconds'],
      )!,
      revision: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}revision'],
      ),
      codec: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}codec'],
      ),
      container: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}container'],
      ),
    );
  }

  @override
  ScannedTracks createAlias(String alias) {
    return ScannedTracks(attachedDatabase, alias);
  }

  @override
  bool get withoutRowId => true;
  @override
  List<String> get customConstraints => const [
    'PRIMARY KEY (storage_volume_id, media_id)',
  ];
  @override
  bool get dontWriteConstraints => true;
}

class ScannedTrackRow extends DataClass implements Insertable<ScannedTrackRow> {
  final String storageVolumeId;
  final int mediaId;

  /// The stored track this file was matched with; null for a new one.
  final int? trackId;
  final String source;
  final String filePath;
  final String title;
  final String artist;
  final String album;
  final String? albumArtist;
  final String genre;
  final int durationSeconds;
  final int? trackNumber;
  final int art;
  final int addedAtSeconds;
  final String? revision;
  final String? codec;
  final String? container;
  const ScannedTrackRow({
    required this.storageVolumeId,
    required this.mediaId,
    this.trackId,
    required this.source,
    required this.filePath,
    required this.title,
    required this.artist,
    required this.album,
    this.albumArtist,
    required this.genre,
    required this.durationSeconds,
    this.trackNumber,
    required this.art,
    required this.addedAtSeconds,
    this.revision,
    this.codec,
    this.container,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['storage_volume_id'] = Variable<String>(storageVolumeId);
    map['media_id'] = Variable<int>(mediaId);
    if (!nullToAbsent || trackId != null) {
      map['track_id'] = Variable<int>(trackId);
    }
    map['source'] = Variable<String>(source);
    map['file_path'] = Variable<String>(filePath);
    map['title'] = Variable<String>(title);
    map['artist'] = Variable<String>(artist);
    map['album'] = Variable<String>(album);
    if (!nullToAbsent || albumArtist != null) {
      map['album_artist'] = Variable<String>(albumArtist);
    }
    map['genre'] = Variable<String>(genre);
    map['duration_seconds'] = Variable<int>(durationSeconds);
    if (!nullToAbsent || trackNumber != null) {
      map['track_number'] = Variable<int>(trackNumber);
    }
    map['art'] = Variable<int>(art);
    map['added_at_seconds'] = Variable<int>(addedAtSeconds);
    if (!nullToAbsent || revision != null) {
      map['revision'] = Variable<String>(revision);
    }
    if (!nullToAbsent || codec != null) {
      map['codec'] = Variable<String>(codec);
    }
    if (!nullToAbsent || container != null) {
      map['container'] = Variable<String>(container);
    }
    return map;
  }

  ScannedTracksCompanion toCompanion(bool nullToAbsent) {
    return ScannedTracksCompanion(
      storageVolumeId: Value(storageVolumeId),
      mediaId: Value(mediaId),
      trackId: trackId == null && nullToAbsent
          ? const Value.absent()
          : Value(trackId),
      source: Value(source),
      filePath: Value(filePath),
      title: Value(title),
      artist: Value(artist),
      album: Value(album),
      albumArtist: albumArtist == null && nullToAbsent
          ? const Value.absent()
          : Value(albumArtist),
      genre: Value(genre),
      durationSeconds: Value(durationSeconds),
      trackNumber: trackNumber == null && nullToAbsent
          ? const Value.absent()
          : Value(trackNumber),
      art: Value(art),
      addedAtSeconds: Value(addedAtSeconds),
      revision: revision == null && nullToAbsent
          ? const Value.absent()
          : Value(revision),
      codec: codec == null && nullToAbsent
          ? const Value.absent()
          : Value(codec),
      container: container == null && nullToAbsent
          ? const Value.absent()
          : Value(container),
    );
  }

  factory ScannedTrackRow.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return ScannedTrackRow(
      storageVolumeId: serializer.fromJson<String>(json['storage_volume_id']),
      mediaId: serializer.fromJson<int>(json['media_id']),
      trackId: serializer.fromJson<int?>(json['track_id']),
      source: serializer.fromJson<String>(json['source']),
      filePath: serializer.fromJson<String>(json['file_path']),
      title: serializer.fromJson<String>(json['title']),
      artist: serializer.fromJson<String>(json['artist']),
      album: serializer.fromJson<String>(json['album']),
      albumArtist: serializer.fromJson<String?>(json['album_artist']),
      genre: serializer.fromJson<String>(json['genre']),
      durationSeconds: serializer.fromJson<int>(json['duration_seconds']),
      trackNumber: serializer.fromJson<int?>(json['track_number']),
      art: serializer.fromJson<int>(json['art']),
      addedAtSeconds: serializer.fromJson<int>(json['added_at_seconds']),
      revision: serializer.fromJson<String?>(json['revision']),
      codec: serializer.fromJson<String?>(json['codec']),
      container: serializer.fromJson<String?>(json['container']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'storage_volume_id': serializer.toJson<String>(storageVolumeId),
      'media_id': serializer.toJson<int>(mediaId),
      'track_id': serializer.toJson<int?>(trackId),
      'source': serializer.toJson<String>(source),
      'file_path': serializer.toJson<String>(filePath),
      'title': serializer.toJson<String>(title),
      'artist': serializer.toJson<String>(artist),
      'album': serializer.toJson<String>(album),
      'album_artist': serializer.toJson<String?>(albumArtist),
      'genre': serializer.toJson<String>(genre),
      'duration_seconds': serializer.toJson<int>(durationSeconds),
      'track_number': serializer.toJson<int?>(trackNumber),
      'art': serializer.toJson<int>(art),
      'added_at_seconds': serializer.toJson<int>(addedAtSeconds),
      'revision': serializer.toJson<String?>(revision),
      'codec': serializer.toJson<String?>(codec),
      'container': serializer.toJson<String?>(container),
    };
  }

  ScannedTrackRow copyWith({
    String? storageVolumeId,
    int? mediaId,
    Value<int?> trackId = const Value.absent(),
    String? source,
    String? filePath,
    String? title,
    String? artist,
    String? album,
    Value<String?> albumArtist = const Value.absent(),
    String? genre,
    int? durationSeconds,
    Value<int?> trackNumber = const Value.absent(),
    int? art,
    int? addedAtSeconds,
    Value<String?> revision = const Value.absent(),
    Value<String?> codec = const Value.absent(),
    Value<String?> container = const Value.absent(),
  }) => ScannedTrackRow(
    storageVolumeId: storageVolumeId ?? this.storageVolumeId,
    mediaId: mediaId ?? this.mediaId,
    trackId: trackId.present ? trackId.value : this.trackId,
    source: source ?? this.source,
    filePath: filePath ?? this.filePath,
    title: title ?? this.title,
    artist: artist ?? this.artist,
    album: album ?? this.album,
    albumArtist: albumArtist.present ? albumArtist.value : this.albumArtist,
    genre: genre ?? this.genre,
    durationSeconds: durationSeconds ?? this.durationSeconds,
    trackNumber: trackNumber.present ? trackNumber.value : this.trackNumber,
    art: art ?? this.art,
    addedAtSeconds: addedAtSeconds ?? this.addedAtSeconds,
    revision: revision.present ? revision.value : this.revision,
    codec: codec.present ? codec.value : this.codec,
    container: container.present ? container.value : this.container,
  );
  ScannedTrackRow copyWithCompanion(ScannedTracksCompanion data) {
    return ScannedTrackRow(
      storageVolumeId: data.storageVolumeId.present
          ? data.storageVolumeId.value
          : this.storageVolumeId,
      mediaId: data.mediaId.present ? data.mediaId.value : this.mediaId,
      trackId: data.trackId.present ? data.trackId.value : this.trackId,
      source: data.source.present ? data.source.value : this.source,
      filePath: data.filePath.present ? data.filePath.value : this.filePath,
      title: data.title.present ? data.title.value : this.title,
      artist: data.artist.present ? data.artist.value : this.artist,
      album: data.album.present ? data.album.value : this.album,
      albumArtist: data.albumArtist.present
          ? data.albumArtist.value
          : this.albumArtist,
      genre: data.genre.present ? data.genre.value : this.genre,
      durationSeconds: data.durationSeconds.present
          ? data.durationSeconds.value
          : this.durationSeconds,
      trackNumber: data.trackNumber.present
          ? data.trackNumber.value
          : this.trackNumber,
      art: data.art.present ? data.art.value : this.art,
      addedAtSeconds: data.addedAtSeconds.present
          ? data.addedAtSeconds.value
          : this.addedAtSeconds,
      revision: data.revision.present ? data.revision.value : this.revision,
      codec: data.codec.present ? data.codec.value : this.codec,
      container: data.container.present ? data.container.value : this.container,
    );
  }

  @override
  String toString() {
    return (StringBuffer('ScannedTrackRow(')
          ..write('storageVolumeId: $storageVolumeId, ')
          ..write('mediaId: $mediaId, ')
          ..write('trackId: $trackId, ')
          ..write('source: $source, ')
          ..write('filePath: $filePath, ')
          ..write('title: $title, ')
          ..write('artist: $artist, ')
          ..write('album: $album, ')
          ..write('albumArtist: $albumArtist, ')
          ..write('genre: $genre, ')
          ..write('durationSeconds: $durationSeconds, ')
          ..write('trackNumber: $trackNumber, ')
          ..write('art: $art, ')
          ..write('addedAtSeconds: $addedAtSeconds, ')
          ..write('revision: $revision, ')
          ..write('codec: $codec, ')
          ..write('container: $container')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(
    storageVolumeId,
    mediaId,
    trackId,
    source,
    filePath,
    title,
    artist,
    album,
    albumArtist,
    genre,
    durationSeconds,
    trackNumber,
    art,
    addedAtSeconds,
    revision,
    codec,
    container,
  );
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is ScannedTrackRow &&
          other.storageVolumeId == this.storageVolumeId &&
          other.mediaId == this.mediaId &&
          other.trackId == this.trackId &&
          other.source == this.source &&
          other.filePath == this.filePath &&
          other.title == this.title &&
          other.artist == this.artist &&
          other.album == this.album &&
          other.albumArtist == this.albumArtist &&
          other.genre == this.genre &&
          other.durationSeconds == this.durationSeconds &&
          other.trackNumber == this.trackNumber &&
          other.art == this.art &&
          other.addedAtSeconds == this.addedAtSeconds &&
          other.revision == this.revision &&
          other.codec == this.codec &&
          other.container == this.container);
}

class ScannedTracksCompanion extends UpdateCompanion<ScannedTrackRow> {
  final Value<String> storageVolumeId;
  final Value<int> mediaId;
  final Value<int?> trackId;
  final Value<String> source;
  final Value<String> filePath;
  final Value<String> title;
  final Value<String> artist;
  final Value<String> album;
  final Value<String?> albumArtist;
  final Value<String> genre;
  final Value<int> durationSeconds;
  final Value<int?> trackNumber;
  final Value<int> art;
  final Value<int> addedAtSeconds;
  final Value<String?> revision;
  final Value<String?> codec;
  final Value<String?> container;
  const ScannedTracksCompanion({
    this.storageVolumeId = const Value.absent(),
    this.mediaId = const Value.absent(),
    this.trackId = const Value.absent(),
    this.source = const Value.absent(),
    this.filePath = const Value.absent(),
    this.title = const Value.absent(),
    this.artist = const Value.absent(),
    this.album = const Value.absent(),
    this.albumArtist = const Value.absent(),
    this.genre = const Value.absent(),
    this.durationSeconds = const Value.absent(),
    this.trackNumber = const Value.absent(),
    this.art = const Value.absent(),
    this.addedAtSeconds = const Value.absent(),
    this.revision = const Value.absent(),
    this.codec = const Value.absent(),
    this.container = const Value.absent(),
  });
  ScannedTracksCompanion.insert({
    required String storageVolumeId,
    required int mediaId,
    this.trackId = const Value.absent(),
    required String source,
    required String filePath,
    required String title,
    required String artist,
    required String album,
    this.albumArtist = const Value.absent(),
    required String genre,
    required int durationSeconds,
    this.trackNumber = const Value.absent(),
    required int art,
    required int addedAtSeconds,
    this.revision = const Value.absent(),
    this.codec = const Value.absent(),
    this.container = const Value.absent(),
  }) : storageVolumeId = Value(storageVolumeId),
       mediaId = Value(mediaId),
       source = Value(source),
       filePath = Value(filePath),
       title = Value(title),
       artist = Value(artist),
       album = Value(album),
       genre = Value(genre),
       durationSeconds = Value(durationSeconds),
       art = Value(art),
       addedAtSeconds = Value(addedAtSeconds);
  static Insertable<ScannedTrackRow> custom({
    Expression<String>? storageVolumeId,
    Expression<int>? mediaId,
    Expression<int>? trackId,
    Expression<String>? source,
    Expression<String>? filePath,
    Expression<String>? title,
    Expression<String>? artist,
    Expression<String>? album,
    Expression<String>? albumArtist,
    Expression<String>? genre,
    Expression<int>? durationSeconds,
    Expression<int>? trackNumber,
    Expression<int>? art,
    Expression<int>? addedAtSeconds,
    Expression<String>? revision,
    Expression<String>? codec,
    Expression<String>? container,
  }) {
    return RawValuesInsertable({
      if (storageVolumeId != null) 'storage_volume_id': storageVolumeId,
      if (mediaId != null) 'media_id': mediaId,
      if (trackId != null) 'track_id': trackId,
      if (source != null) 'source': source,
      if (filePath != null) 'file_path': filePath,
      if (title != null) 'title': title,
      if (artist != null) 'artist': artist,
      if (album != null) 'album': album,
      if (albumArtist != null) 'album_artist': albumArtist,
      if (genre != null) 'genre': genre,
      if (durationSeconds != null) 'duration_seconds': durationSeconds,
      if (trackNumber != null) 'track_number': trackNumber,
      if (art != null) 'art': art,
      if (addedAtSeconds != null) 'added_at_seconds': addedAtSeconds,
      if (revision != null) 'revision': revision,
      if (codec != null) 'codec': codec,
      if (container != null) 'container': container,
    });
  }

  ScannedTracksCompanion copyWith({
    Value<String>? storageVolumeId,
    Value<int>? mediaId,
    Value<int?>? trackId,
    Value<String>? source,
    Value<String>? filePath,
    Value<String>? title,
    Value<String>? artist,
    Value<String>? album,
    Value<String?>? albumArtist,
    Value<String>? genre,
    Value<int>? durationSeconds,
    Value<int?>? trackNumber,
    Value<int>? art,
    Value<int>? addedAtSeconds,
    Value<String?>? revision,
    Value<String?>? codec,
    Value<String?>? container,
  }) {
    return ScannedTracksCompanion(
      storageVolumeId: storageVolumeId ?? this.storageVolumeId,
      mediaId: mediaId ?? this.mediaId,
      trackId: trackId ?? this.trackId,
      source: source ?? this.source,
      filePath: filePath ?? this.filePath,
      title: title ?? this.title,
      artist: artist ?? this.artist,
      album: album ?? this.album,
      albumArtist: albumArtist ?? this.albumArtist,
      genre: genre ?? this.genre,
      durationSeconds: durationSeconds ?? this.durationSeconds,
      trackNumber: trackNumber ?? this.trackNumber,
      art: art ?? this.art,
      addedAtSeconds: addedAtSeconds ?? this.addedAtSeconds,
      revision: revision ?? this.revision,
      codec: codec ?? this.codec,
      container: container ?? this.container,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (storageVolumeId.present) {
      map['storage_volume_id'] = Variable<String>(storageVolumeId.value);
    }
    if (mediaId.present) {
      map['media_id'] = Variable<int>(mediaId.value);
    }
    if (trackId.present) {
      map['track_id'] = Variable<int>(trackId.value);
    }
    if (source.present) {
      map['source'] = Variable<String>(source.value);
    }
    if (filePath.present) {
      map['file_path'] = Variable<String>(filePath.value);
    }
    if (title.present) {
      map['title'] = Variable<String>(title.value);
    }
    if (artist.present) {
      map['artist'] = Variable<String>(artist.value);
    }
    if (album.present) {
      map['album'] = Variable<String>(album.value);
    }
    if (albumArtist.present) {
      map['album_artist'] = Variable<String>(albumArtist.value);
    }
    if (genre.present) {
      map['genre'] = Variable<String>(genre.value);
    }
    if (durationSeconds.present) {
      map['duration_seconds'] = Variable<int>(durationSeconds.value);
    }
    if (trackNumber.present) {
      map['track_number'] = Variable<int>(trackNumber.value);
    }
    if (art.present) {
      map['art'] = Variable<int>(art.value);
    }
    if (addedAtSeconds.present) {
      map['added_at_seconds'] = Variable<int>(addedAtSeconds.value);
    }
    if (revision.present) {
      map['revision'] = Variable<String>(revision.value);
    }
    if (codec.present) {
      map['codec'] = Variable<String>(codec.value);
    }
    if (container.present) {
      map['container'] = Variable<String>(container.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('ScannedTracksCompanion(')
          ..write('storageVolumeId: $storageVolumeId, ')
          ..write('mediaId: $mediaId, ')
          ..write('trackId: $trackId, ')
          ..write('source: $source, ')
          ..write('filePath: $filePath, ')
          ..write('title: $title, ')
          ..write('artist: $artist, ')
          ..write('album: $album, ')
          ..write('albumArtist: $albumArtist, ')
          ..write('genre: $genre, ')
          ..write('durationSeconds: $durationSeconds, ')
          ..write('trackNumber: $trackNumber, ')
          ..write('art: $art, ')
          ..write('addedAtSeconds: $addedAtSeconds, ')
          ..write('revision: $revision, ')
          ..write('codec: $codec, ')
          ..write('container: $container')
          ..write(')'))
        .toString();
  }
}

class MediaVolumes extends Table with TableInfo<MediaVolumes, MediaVolumeRow> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  MediaVolumes(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  late final GeneratedColumn<String> id = GeneratedColumn<String>(
    'id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
    $customConstraints: 'NOT NULL PRIMARY KEY',
  );
  static const VerificationMeta _indexVersionMeta = const VerificationMeta(
    'indexVersion',
  );
  late final GeneratedColumn<String> indexVersion = GeneratedColumn<String>(
    'index_version',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
    $customConstraints: 'NOT NULL',
  );
  @override
  List<GeneratedColumn> get $columns => [id, indexVersion];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'media_volumes';
  @override
  VerificationContext validateIntegrity(
    Insertable<MediaVolumeRow> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    } else if (isInserting) {
      context.missing(_idMeta);
    }
    if (data.containsKey('index_version')) {
      context.handle(
        _indexVersionMeta,
        indexVersion.isAcceptableOrUnknown(
          data['index_version']!,
          _indexVersionMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_indexVersionMeta);
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  MediaVolumeRow map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return MediaVolumeRow(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}id'],
      )!,
      indexVersion: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}index_version'],
      )!,
    );
  }

  @override
  MediaVolumes createAlias(String alias) {
    return MediaVolumes(attachedDatabase, alias);
  }

  @override
  bool get withoutRowId => true;
  @override
  bool get dontWriteConstraints => true;
}

class MediaVolumeRow extends DataClass implements Insertable<MediaVolumeRow> {
  final String id;
  final String indexVersion;
  const MediaVolumeRow({required this.id, required this.indexVersion});
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<String>(id);
    map['index_version'] = Variable<String>(indexVersion);
    return map;
  }

  MediaVolumesCompanion toCompanion(bool nullToAbsent) {
    return MediaVolumesCompanion(
      id: Value(id),
      indexVersion: Value(indexVersion),
    );
  }

  factory MediaVolumeRow.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return MediaVolumeRow(
      id: serializer.fromJson<String>(json['id']),
      indexVersion: serializer.fromJson<String>(json['index_version']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<String>(id),
      'index_version': serializer.toJson<String>(indexVersion),
    };
  }

  MediaVolumeRow copyWith({String? id, String? indexVersion}) => MediaVolumeRow(
    id: id ?? this.id,
    indexVersion: indexVersion ?? this.indexVersion,
  );
  MediaVolumeRow copyWithCompanion(MediaVolumesCompanion data) {
    return MediaVolumeRow(
      id: data.id.present ? data.id.value : this.id,
      indexVersion: data.indexVersion.present
          ? data.indexVersion.value
          : this.indexVersion,
    );
  }

  @override
  String toString() {
    return (StringBuffer('MediaVolumeRow(')
          ..write('id: $id, ')
          ..write('indexVersion: $indexVersion')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(id, indexVersion);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is MediaVolumeRow &&
          other.id == this.id &&
          other.indexVersion == this.indexVersion);
}

class MediaVolumesCompanion extends UpdateCompanion<MediaVolumeRow> {
  final Value<String> id;
  final Value<String> indexVersion;
  const MediaVolumesCompanion({
    this.id = const Value.absent(),
    this.indexVersion = const Value.absent(),
  });
  MediaVolumesCompanion.insert({
    required String id,
    required String indexVersion,
  }) : id = Value(id),
       indexVersion = Value(indexVersion);
  static Insertable<MediaVolumeRow> custom({
    Expression<String>? id,
    Expression<String>? indexVersion,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (indexVersion != null) 'index_version': indexVersion,
    });
  }

  MediaVolumesCompanion copyWith({
    Value<String>? id,
    Value<String>? indexVersion,
  }) {
    return MediaVolumesCompanion(
      id: id ?? this.id,
      indexVersion: indexVersion ?? this.indexVersion,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<String>(id.value);
    }
    if (indexVersion.present) {
      map['index_version'] = Variable<String>(indexVersion.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('MediaVolumesCompanion(')
          ..write('id: $id, ')
          ..write('indexVersion: $indexVersion')
          ..write(')'))
        .toString();
  }
}

class FavoriteAlbums extends Table
    with TableInfo<FavoriteAlbums, FavoriteAlbumRow> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  FavoriteAlbums(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _albumKeyMeta = const VerificationMeta(
    'albumKey',
  );
  late final GeneratedColumn<String> albumKey = GeneratedColumn<String>(
    'album_key',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
    $customConstraints: 'NOT NULL',
  );
  static const VerificationMeta _artistKeyMeta = const VerificationMeta(
    'artistKey',
  );
  late final GeneratedColumn<String> artistKey = GeneratedColumn<String>(
    'artist_key',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
    $customConstraints: 'NOT NULL',
  );
  @override
  List<GeneratedColumn> get $columns => [albumKey, artistKey];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'favorite_albums';
  @override
  VerificationContext validateIntegrity(
    Insertable<FavoriteAlbumRow> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('album_key')) {
      context.handle(
        _albumKeyMeta,
        albumKey.isAcceptableOrUnknown(data['album_key']!, _albumKeyMeta),
      );
    } else if (isInserting) {
      context.missing(_albumKeyMeta);
    }
    if (data.containsKey('artist_key')) {
      context.handle(
        _artistKeyMeta,
        artistKey.isAcceptableOrUnknown(data['artist_key']!, _artistKeyMeta),
      );
    } else if (isInserting) {
      context.missing(_artistKeyMeta);
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {albumKey, artistKey};
  @override
  FavoriteAlbumRow map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return FavoriteAlbumRow(
      albumKey: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}album_key'],
      )!,
      artistKey: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}artist_key'],
      )!,
    );
  }

  @override
  FavoriteAlbums createAlias(String alias) {
    return FavoriteAlbums(attachedDatabase, alias);
  }

  @override
  bool get withoutRowId => true;
  @override
  List<String> get customConstraints => const [
    'PRIMARY KEY (album_key, artist_key)',
  ];
  @override
  bool get dontWriteConstraints => true;
}

class FavoriteAlbumRow extends DataClass
    implements Insertable<FavoriteAlbumRow> {
  final String albumKey;
  final String artistKey;
  const FavoriteAlbumRow({required this.albumKey, required this.artistKey});
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['album_key'] = Variable<String>(albumKey);
    map['artist_key'] = Variable<String>(artistKey);
    return map;
  }

  FavoriteAlbumsCompanion toCompanion(bool nullToAbsent) {
    return FavoriteAlbumsCompanion(
      albumKey: Value(albumKey),
      artistKey: Value(artistKey),
    );
  }

  factory FavoriteAlbumRow.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return FavoriteAlbumRow(
      albumKey: serializer.fromJson<String>(json['album_key']),
      artistKey: serializer.fromJson<String>(json['artist_key']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'album_key': serializer.toJson<String>(albumKey),
      'artist_key': serializer.toJson<String>(artistKey),
    };
  }

  FavoriteAlbumRow copyWith({String? albumKey, String? artistKey}) =>
      FavoriteAlbumRow(
        albumKey: albumKey ?? this.albumKey,
        artistKey: artistKey ?? this.artistKey,
      );
  FavoriteAlbumRow copyWithCompanion(FavoriteAlbumsCompanion data) {
    return FavoriteAlbumRow(
      albumKey: data.albumKey.present ? data.albumKey.value : this.albumKey,
      artistKey: data.artistKey.present ? data.artistKey.value : this.artistKey,
    );
  }

  @override
  String toString() {
    return (StringBuffer('FavoriteAlbumRow(')
          ..write('albumKey: $albumKey, ')
          ..write('artistKey: $artistKey')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(albumKey, artistKey);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is FavoriteAlbumRow &&
          other.albumKey == this.albumKey &&
          other.artistKey == this.artistKey);
}

class FavoriteAlbumsCompanion extends UpdateCompanion<FavoriteAlbumRow> {
  final Value<String> albumKey;
  final Value<String> artistKey;
  const FavoriteAlbumsCompanion({
    this.albumKey = const Value.absent(),
    this.artistKey = const Value.absent(),
  });
  FavoriteAlbumsCompanion.insert({
    required String albumKey,
    required String artistKey,
  }) : albumKey = Value(albumKey),
       artistKey = Value(artistKey);
  static Insertable<FavoriteAlbumRow> custom({
    Expression<String>? albumKey,
    Expression<String>? artistKey,
  }) {
    return RawValuesInsertable({
      if (albumKey != null) 'album_key': albumKey,
      if (artistKey != null) 'artist_key': artistKey,
    });
  }

  FavoriteAlbumsCompanion copyWith({
    Value<String>? albumKey,
    Value<String>? artistKey,
  }) {
    return FavoriteAlbumsCompanion(
      albumKey: albumKey ?? this.albumKey,
      artistKey: artistKey ?? this.artistKey,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (albumKey.present) {
      map['album_key'] = Variable<String>(albumKey.value);
    }
    if (artistKey.present) {
      map['artist_key'] = Variable<String>(artistKey.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('FavoriteAlbumsCompanion(')
          ..write('albumKey: $albumKey, ')
          ..write('artistKey: $artistKey')
          ..write(')'))
        .toString();
  }
}

class RecentAlbums extends Table with TableInfo<RecentAlbums, RecentAlbumRow> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  RecentAlbums(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _positionMeta = const VerificationMeta(
    'position',
  );
  late final GeneratedColumn<int> position = GeneratedColumn<int>(
    'position',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    $customConstraints: 'NOT NULL PRIMARY KEY',
  );
  static const VerificationMeta _albumKeyMeta = const VerificationMeta(
    'albumKey',
  );
  late final GeneratedColumn<String> albumKey = GeneratedColumn<String>(
    'album_key',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
    $customConstraints: 'NOT NULL',
  );
  static const VerificationMeta _artistKeyMeta = const VerificationMeta(
    'artistKey',
  );
  late final GeneratedColumn<String> artistKey = GeneratedColumn<String>(
    'artist_key',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
    $customConstraints: 'NOT NULL',
  );
  @override
  List<GeneratedColumn> get $columns => [position, albumKey, artistKey];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'recent_albums';
  @override
  VerificationContext validateIntegrity(
    Insertable<RecentAlbumRow> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('position')) {
      context.handle(
        _positionMeta,
        position.isAcceptableOrUnknown(data['position']!, _positionMeta),
      );
    }
    if (data.containsKey('album_key')) {
      context.handle(
        _albumKeyMeta,
        albumKey.isAcceptableOrUnknown(data['album_key']!, _albumKeyMeta),
      );
    } else if (isInserting) {
      context.missing(_albumKeyMeta);
    }
    if (data.containsKey('artist_key')) {
      context.handle(
        _artistKeyMeta,
        artistKey.isAcceptableOrUnknown(data['artist_key']!, _artistKeyMeta),
      );
    } else if (isInserting) {
      context.missing(_artistKeyMeta);
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {position};
  @override
  List<Set<GeneratedColumn>> get uniqueKeys => [
    {albumKey, artistKey},
  ];
  @override
  RecentAlbumRow map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return RecentAlbumRow(
      position: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}position'],
      )!,
      albumKey: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}album_key'],
      )!,
      artistKey: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}artist_key'],
      )!,
    );
  }

  @override
  RecentAlbums createAlias(String alias) {
    return RecentAlbums(attachedDatabase, alias);
  }

  @override
  List<String> get customConstraints => const [
    'UNIQUE (album_key, artist_key)',
  ];
  @override
  bool get dontWriteConstraints => true;
}

class RecentAlbumRow extends DataClass implements Insertable<RecentAlbumRow> {
  final int position;
  final String albumKey;
  final String artistKey;
  const RecentAlbumRow({
    required this.position,
    required this.albumKey,
    required this.artistKey,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['position'] = Variable<int>(position);
    map['album_key'] = Variable<String>(albumKey);
    map['artist_key'] = Variable<String>(artistKey);
    return map;
  }

  RecentAlbumsCompanion toCompanion(bool nullToAbsent) {
    return RecentAlbumsCompanion(
      position: Value(position),
      albumKey: Value(albumKey),
      artistKey: Value(artistKey),
    );
  }

  factory RecentAlbumRow.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return RecentAlbumRow(
      position: serializer.fromJson<int>(json['position']),
      albumKey: serializer.fromJson<String>(json['album_key']),
      artistKey: serializer.fromJson<String>(json['artist_key']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'position': serializer.toJson<int>(position),
      'album_key': serializer.toJson<String>(albumKey),
      'artist_key': serializer.toJson<String>(artistKey),
    };
  }

  RecentAlbumRow copyWith({
    int? position,
    String? albumKey,
    String? artistKey,
  }) => RecentAlbumRow(
    position: position ?? this.position,
    albumKey: albumKey ?? this.albumKey,
    artistKey: artistKey ?? this.artistKey,
  );
  RecentAlbumRow copyWithCompanion(RecentAlbumsCompanion data) {
    return RecentAlbumRow(
      position: data.position.present ? data.position.value : this.position,
      albumKey: data.albumKey.present ? data.albumKey.value : this.albumKey,
      artistKey: data.artistKey.present ? data.artistKey.value : this.artistKey,
    );
  }

  @override
  String toString() {
    return (StringBuffer('RecentAlbumRow(')
          ..write('position: $position, ')
          ..write('albumKey: $albumKey, ')
          ..write('artistKey: $artistKey')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(position, albumKey, artistKey);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is RecentAlbumRow &&
          other.position == this.position &&
          other.albumKey == this.albumKey &&
          other.artistKey == this.artistKey);
}

class RecentAlbumsCompanion extends UpdateCompanion<RecentAlbumRow> {
  final Value<int> position;
  final Value<String> albumKey;
  final Value<String> artistKey;
  const RecentAlbumsCompanion({
    this.position = const Value.absent(),
    this.albumKey = const Value.absent(),
    this.artistKey = const Value.absent(),
  });
  RecentAlbumsCompanion.insert({
    this.position = const Value.absent(),
    required String albumKey,
    required String artistKey,
  }) : albumKey = Value(albumKey),
       artistKey = Value(artistKey);
  static Insertable<RecentAlbumRow> custom({
    Expression<int>? position,
    Expression<String>? albumKey,
    Expression<String>? artistKey,
  }) {
    return RawValuesInsertable({
      if (position != null) 'position': position,
      if (albumKey != null) 'album_key': albumKey,
      if (artistKey != null) 'artist_key': artistKey,
    });
  }

  RecentAlbumsCompanion copyWith({
    Value<int>? position,
    Value<String>? albumKey,
    Value<String>? artistKey,
  }) {
    return RecentAlbumsCompanion(
      position: position ?? this.position,
      albumKey: albumKey ?? this.albumKey,
      artistKey: artistKey ?? this.artistKey,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (position.present) {
      map['position'] = Variable<int>(position.value);
    }
    if (albumKey.present) {
      map['album_key'] = Variable<String>(albumKey.value);
    }
    if (artistKey.present) {
      map['artist_key'] = Variable<String>(artistKey.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('RecentAlbumsCompanion(')
          ..write('position: $position, ')
          ..write('albumKey: $albumKey, ')
          ..write('artistKey: $artistKey')
          ..write(')'))
        .toString();
  }
}

class PlaybackSession extends Table
    with TableInfo<PlaybackSession, PlaybackSessionRow> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  PlaybackSession(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  late final GeneratedColumn<int> id = GeneratedColumn<int>(
    'id',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    $customConstraints: 'NOT NULL PRIMARY KEY CHECK (id = 1)',
  );
  static const VerificationMeta _queuePositionMeta = const VerificationMeta(
    'queuePosition',
  );
  late final GeneratedColumn<int> queuePosition = GeneratedColumn<int>(
    'queue_position',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
    $customConstraints: 'NOT NULL',
  );
  static const VerificationMeta _elapsedMillisecondsMeta =
      const VerificationMeta('elapsedMilliseconds');
  late final GeneratedColumn<int> elapsedMilliseconds = GeneratedColumn<int>(
    'elapsed_milliseconds',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
    $customConstraints: 'NOT NULL CHECK (elapsed_milliseconds >= 0)',
  );
  static const VerificationMeta _shuffleMeta = const VerificationMeta(
    'shuffle',
  );
  late final GeneratedColumn<bool> shuffle = GeneratedColumn<bool>(
    'shuffle',
    aliasedName,
    false,
    type: DriftSqlType.bool,
    requiredDuringInsert: true,
    $customConstraints: 'NOT NULL',
  );
  static const VerificationMeta _repeatModeMeta = const VerificationMeta(
    'repeatMode',
  );
  late final GeneratedColumn<String> repeatMode = GeneratedColumn<String>(
    'repeat_mode',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
    $customConstraints:
        'NOT NULL CHECK (repeat_mode IN (\'off\', \'queue\', \'one\'))',
  );
  static const VerificationMeta _continueAfterAlbumMeta =
      const VerificationMeta('continueAfterAlbum');
  late final GeneratedColumn<bool> continueAfterAlbum = GeneratedColumn<bool>(
    'continue_after_album',
    aliasedName,
    false,
    type: DriftSqlType.bool,
    requiredDuringInsert: true,
    $customConstraints: 'NOT NULL',
  );
  static const VerificationMeta _lastPlayedTrackIdMeta = const VerificationMeta(
    'lastPlayedTrackId',
  );
  late final GeneratedColumn<int> lastPlayedTrackId = GeneratedColumn<int>(
    'last_played_track_id',
    aliasedName,
    true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    $customConstraints: 'REFERENCES tracks(id) ON DELETE SET NULL',
  );
  @override
  List<GeneratedColumn> get $columns => [
    id,
    queuePosition,
    elapsedMilliseconds,
    shuffle,
    repeatMode,
    continueAfterAlbum,
    lastPlayedTrackId,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'playback_session';
  @override
  VerificationContext validateIntegrity(
    Insertable<PlaybackSessionRow> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    }
    if (data.containsKey('queue_position')) {
      context.handle(
        _queuePositionMeta,
        queuePosition.isAcceptableOrUnknown(
          data['queue_position']!,
          _queuePositionMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_queuePositionMeta);
    }
    if (data.containsKey('elapsed_milliseconds')) {
      context.handle(
        _elapsedMillisecondsMeta,
        elapsedMilliseconds.isAcceptableOrUnknown(
          data['elapsed_milliseconds']!,
          _elapsedMillisecondsMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_elapsedMillisecondsMeta);
    }
    if (data.containsKey('shuffle')) {
      context.handle(
        _shuffleMeta,
        shuffle.isAcceptableOrUnknown(data['shuffle']!, _shuffleMeta),
      );
    } else if (isInserting) {
      context.missing(_shuffleMeta);
    }
    if (data.containsKey('repeat_mode')) {
      context.handle(
        _repeatModeMeta,
        repeatMode.isAcceptableOrUnknown(data['repeat_mode']!, _repeatModeMeta),
      );
    } else if (isInserting) {
      context.missing(_repeatModeMeta);
    }
    if (data.containsKey('continue_after_album')) {
      context.handle(
        _continueAfterAlbumMeta,
        continueAfterAlbum.isAcceptableOrUnknown(
          data['continue_after_album']!,
          _continueAfterAlbumMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_continueAfterAlbumMeta);
    }
    if (data.containsKey('last_played_track_id')) {
      context.handle(
        _lastPlayedTrackIdMeta,
        lastPlayedTrackId.isAcceptableOrUnknown(
          data['last_played_track_id']!,
          _lastPlayedTrackIdMeta,
        ),
      );
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  PlaybackSessionRow map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return PlaybackSessionRow(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}id'],
      )!,
      queuePosition: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}queue_position'],
      )!,
      elapsedMilliseconds: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}elapsed_milliseconds'],
      )!,
      shuffle: attachedDatabase.typeMapping.read(
        DriftSqlType.bool,
        data['${effectivePrefix}shuffle'],
      )!,
      repeatMode: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}repeat_mode'],
      )!,
      continueAfterAlbum: attachedDatabase.typeMapping.read(
        DriftSqlType.bool,
        data['${effectivePrefix}continue_after_album'],
      )!,
      lastPlayedTrackId: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}last_played_track_id'],
      ),
    );
  }

  @override
  PlaybackSession createAlias(String alias) {
    return PlaybackSession(attachedDatabase, alias);
  }

  @override
  bool get dontWriteConstraints => true;
}

class PlaybackSessionRow extends DataClass
    implements Insertable<PlaybackSessionRow> {
  final int id;

  /// Not a foreign key: when its entry is removed, the next one is selected.
  final int queuePosition;
  final int elapsedMilliseconds;
  final bool shuffle;
  final String repeatMode;
  final bool continueAfterAlbum;
  final int? lastPlayedTrackId;
  const PlaybackSessionRow({
    required this.id,
    required this.queuePosition,
    required this.elapsedMilliseconds,
    required this.shuffle,
    required this.repeatMode,
    required this.continueAfterAlbum,
    this.lastPlayedTrackId,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<int>(id);
    map['queue_position'] = Variable<int>(queuePosition);
    map['elapsed_milliseconds'] = Variable<int>(elapsedMilliseconds);
    map['shuffle'] = Variable<bool>(shuffle);
    map['repeat_mode'] = Variable<String>(repeatMode);
    map['continue_after_album'] = Variable<bool>(continueAfterAlbum);
    if (!nullToAbsent || lastPlayedTrackId != null) {
      map['last_played_track_id'] = Variable<int>(lastPlayedTrackId);
    }
    return map;
  }

  PlaybackSessionCompanion toCompanion(bool nullToAbsent) {
    return PlaybackSessionCompanion(
      id: Value(id),
      queuePosition: Value(queuePosition),
      elapsedMilliseconds: Value(elapsedMilliseconds),
      shuffle: Value(shuffle),
      repeatMode: Value(repeatMode),
      continueAfterAlbum: Value(continueAfterAlbum),
      lastPlayedTrackId: lastPlayedTrackId == null && nullToAbsent
          ? const Value.absent()
          : Value(lastPlayedTrackId),
    );
  }

  factory PlaybackSessionRow.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return PlaybackSessionRow(
      id: serializer.fromJson<int>(json['id']),
      queuePosition: serializer.fromJson<int>(json['queue_position']),
      elapsedMilliseconds: serializer.fromJson<int>(
        json['elapsed_milliseconds'],
      ),
      shuffle: serializer.fromJson<bool>(json['shuffle']),
      repeatMode: serializer.fromJson<String>(json['repeat_mode']),
      continueAfterAlbum: serializer.fromJson<bool>(
        json['continue_after_album'],
      ),
      lastPlayedTrackId: serializer.fromJson<int?>(
        json['last_played_track_id'],
      ),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<int>(id),
      'queue_position': serializer.toJson<int>(queuePosition),
      'elapsed_milliseconds': serializer.toJson<int>(elapsedMilliseconds),
      'shuffle': serializer.toJson<bool>(shuffle),
      'repeat_mode': serializer.toJson<String>(repeatMode),
      'continue_after_album': serializer.toJson<bool>(continueAfterAlbum),
      'last_played_track_id': serializer.toJson<int?>(lastPlayedTrackId),
    };
  }

  PlaybackSessionRow copyWith({
    int? id,
    int? queuePosition,
    int? elapsedMilliseconds,
    bool? shuffle,
    String? repeatMode,
    bool? continueAfterAlbum,
    Value<int?> lastPlayedTrackId = const Value.absent(),
  }) => PlaybackSessionRow(
    id: id ?? this.id,
    queuePosition: queuePosition ?? this.queuePosition,
    elapsedMilliseconds: elapsedMilliseconds ?? this.elapsedMilliseconds,
    shuffle: shuffle ?? this.shuffle,
    repeatMode: repeatMode ?? this.repeatMode,
    continueAfterAlbum: continueAfterAlbum ?? this.continueAfterAlbum,
    lastPlayedTrackId: lastPlayedTrackId.present
        ? lastPlayedTrackId.value
        : this.lastPlayedTrackId,
  );
  PlaybackSessionRow copyWithCompanion(PlaybackSessionCompanion data) {
    return PlaybackSessionRow(
      id: data.id.present ? data.id.value : this.id,
      queuePosition: data.queuePosition.present
          ? data.queuePosition.value
          : this.queuePosition,
      elapsedMilliseconds: data.elapsedMilliseconds.present
          ? data.elapsedMilliseconds.value
          : this.elapsedMilliseconds,
      shuffle: data.shuffle.present ? data.shuffle.value : this.shuffle,
      repeatMode: data.repeatMode.present
          ? data.repeatMode.value
          : this.repeatMode,
      continueAfterAlbum: data.continueAfterAlbum.present
          ? data.continueAfterAlbum.value
          : this.continueAfterAlbum,
      lastPlayedTrackId: data.lastPlayedTrackId.present
          ? data.lastPlayedTrackId.value
          : this.lastPlayedTrackId,
    );
  }

  @override
  String toString() {
    return (StringBuffer('PlaybackSessionRow(')
          ..write('id: $id, ')
          ..write('queuePosition: $queuePosition, ')
          ..write('elapsedMilliseconds: $elapsedMilliseconds, ')
          ..write('shuffle: $shuffle, ')
          ..write('repeatMode: $repeatMode, ')
          ..write('continueAfterAlbum: $continueAfterAlbum, ')
          ..write('lastPlayedTrackId: $lastPlayedTrackId')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(
    id,
    queuePosition,
    elapsedMilliseconds,
    shuffle,
    repeatMode,
    continueAfterAlbum,
    lastPlayedTrackId,
  );
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is PlaybackSessionRow &&
          other.id == this.id &&
          other.queuePosition == this.queuePosition &&
          other.elapsedMilliseconds == this.elapsedMilliseconds &&
          other.shuffle == this.shuffle &&
          other.repeatMode == this.repeatMode &&
          other.continueAfterAlbum == this.continueAfterAlbum &&
          other.lastPlayedTrackId == this.lastPlayedTrackId);
}

class PlaybackSessionCompanion extends UpdateCompanion<PlaybackSessionRow> {
  final Value<int> id;
  final Value<int> queuePosition;
  final Value<int> elapsedMilliseconds;
  final Value<bool> shuffle;
  final Value<String> repeatMode;
  final Value<bool> continueAfterAlbum;
  final Value<int?> lastPlayedTrackId;
  const PlaybackSessionCompanion({
    this.id = const Value.absent(),
    this.queuePosition = const Value.absent(),
    this.elapsedMilliseconds = const Value.absent(),
    this.shuffle = const Value.absent(),
    this.repeatMode = const Value.absent(),
    this.continueAfterAlbum = const Value.absent(),
    this.lastPlayedTrackId = const Value.absent(),
  });
  PlaybackSessionCompanion.insert({
    this.id = const Value.absent(),
    required int queuePosition,
    required int elapsedMilliseconds,
    required bool shuffle,
    required String repeatMode,
    required bool continueAfterAlbum,
    this.lastPlayedTrackId = const Value.absent(),
  }) : queuePosition = Value(queuePosition),
       elapsedMilliseconds = Value(elapsedMilliseconds),
       shuffle = Value(shuffle),
       repeatMode = Value(repeatMode),
       continueAfterAlbum = Value(continueAfterAlbum);
  static Insertable<PlaybackSessionRow> custom({
    Expression<int>? id,
    Expression<int>? queuePosition,
    Expression<int>? elapsedMilliseconds,
    Expression<bool>? shuffle,
    Expression<String>? repeatMode,
    Expression<bool>? continueAfterAlbum,
    Expression<int>? lastPlayedTrackId,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (queuePosition != null) 'queue_position': queuePosition,
      if (elapsedMilliseconds != null)
        'elapsed_milliseconds': elapsedMilliseconds,
      if (shuffle != null) 'shuffle': shuffle,
      if (repeatMode != null) 'repeat_mode': repeatMode,
      if (continueAfterAlbum != null)
        'continue_after_album': continueAfterAlbum,
      if (lastPlayedTrackId != null) 'last_played_track_id': lastPlayedTrackId,
    });
  }

  PlaybackSessionCompanion copyWith({
    Value<int>? id,
    Value<int>? queuePosition,
    Value<int>? elapsedMilliseconds,
    Value<bool>? shuffle,
    Value<String>? repeatMode,
    Value<bool>? continueAfterAlbum,
    Value<int?>? lastPlayedTrackId,
  }) {
    return PlaybackSessionCompanion(
      id: id ?? this.id,
      queuePosition: queuePosition ?? this.queuePosition,
      elapsedMilliseconds: elapsedMilliseconds ?? this.elapsedMilliseconds,
      shuffle: shuffle ?? this.shuffle,
      repeatMode: repeatMode ?? this.repeatMode,
      continueAfterAlbum: continueAfterAlbum ?? this.continueAfterAlbum,
      lastPlayedTrackId: lastPlayedTrackId ?? this.lastPlayedTrackId,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<int>(id.value);
    }
    if (queuePosition.present) {
      map['queue_position'] = Variable<int>(queuePosition.value);
    }
    if (elapsedMilliseconds.present) {
      map['elapsed_milliseconds'] = Variable<int>(elapsedMilliseconds.value);
    }
    if (shuffle.present) {
      map['shuffle'] = Variable<bool>(shuffle.value);
    }
    if (repeatMode.present) {
      map['repeat_mode'] = Variable<String>(repeatMode.value);
    }
    if (continueAfterAlbum.present) {
      map['continue_after_album'] = Variable<bool>(continueAfterAlbum.value);
    }
    if (lastPlayedTrackId.present) {
      map['last_played_track_id'] = Variable<int>(lastPlayedTrackId.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('PlaybackSessionCompanion(')
          ..write('id: $id, ')
          ..write('queuePosition: $queuePosition, ')
          ..write('elapsedMilliseconds: $elapsedMilliseconds, ')
          ..write('shuffle: $shuffle, ')
          ..write('repeatMode: $repeatMode, ')
          ..write('continueAfterAlbum: $continueAfterAlbum, ')
          ..write('lastPlayedTrackId: $lastPlayedTrackId')
          ..write(')'))
        .toString();
  }
}

class Equalizer extends Table with TableInfo<Equalizer, EqualizerRow> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  Equalizer(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  late final GeneratedColumn<int> id = GeneratedColumn<int>(
    'id',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    $customConstraints: 'NOT NULL PRIMARY KEY CHECK (id = 1)',
  );
  static const VerificationMeta _enabledMeta = const VerificationMeta(
    'enabled',
  );
  late final GeneratedColumn<bool> enabled = GeneratedColumn<bool>(
    'enabled',
    aliasedName,
    false,
    type: DriftSqlType.bool,
    requiredDuringInsert: true,
    $customConstraints: 'NOT NULL',
  );
  static const VerificationMeta _gainsMeta = const VerificationMeta('gains');
  late final GeneratedColumn<String> gains = GeneratedColumn<String>(
    'gains',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
    $customConstraints: 'NOT NULL CHECK (json_array_length(gains) = 10)',
  );
  static const VerificationMeta _automaticPreampMeta = const VerificationMeta(
    'automaticPreamp',
  );
  late final GeneratedColumn<bool> automaticPreamp = GeneratedColumn<bool>(
    'automatic_preamp',
    aliasedName,
    false,
    type: DriftSqlType.bool,
    requiredDuringInsert: true,
    $customConstraints: 'NOT NULL',
  );
  static const VerificationMeta _manualPreampMeta = const VerificationMeta(
    'manualPreamp',
  );
  late final GeneratedColumn<double> manualPreamp = GeneratedColumn<double>(
    'manual_preamp',
    aliasedName,
    false,
    type: DriftSqlType.double,
    requiredDuringInsert: true,
    $customConstraints: 'NOT NULL',
  );
  static const VerificationMeta _presetMeta = const VerificationMeta('preset');
  late final GeneratedColumn<String> preset = GeneratedColumn<String>(
    'preset',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
    $customConstraints: 'NOT NULL',
  );
  static const VerificationMeta _tuningMeta = const VerificationMeta('tuning');
  late final GeneratedColumn<String> tuning = GeneratedColumn<String>(
    'tuning',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    $customConstraints: 'CHECK (json_array_length(tuning) = 10)',
  );
  @override
  List<GeneratedColumn> get $columns => [
    id,
    enabled,
    gains,
    automaticPreamp,
    manualPreamp,
    preset,
    tuning,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'equalizer';
  @override
  VerificationContext validateIntegrity(
    Insertable<EqualizerRow> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    }
    if (data.containsKey('enabled')) {
      context.handle(
        _enabledMeta,
        enabled.isAcceptableOrUnknown(data['enabled']!, _enabledMeta),
      );
    } else if (isInserting) {
      context.missing(_enabledMeta);
    }
    if (data.containsKey('gains')) {
      context.handle(
        _gainsMeta,
        gains.isAcceptableOrUnknown(data['gains']!, _gainsMeta),
      );
    } else if (isInserting) {
      context.missing(_gainsMeta);
    }
    if (data.containsKey('automatic_preamp')) {
      context.handle(
        _automaticPreampMeta,
        automaticPreamp.isAcceptableOrUnknown(
          data['automatic_preamp']!,
          _automaticPreampMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_automaticPreampMeta);
    }
    if (data.containsKey('manual_preamp')) {
      context.handle(
        _manualPreampMeta,
        manualPreamp.isAcceptableOrUnknown(
          data['manual_preamp']!,
          _manualPreampMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_manualPreampMeta);
    }
    if (data.containsKey('preset')) {
      context.handle(
        _presetMeta,
        preset.isAcceptableOrUnknown(data['preset']!, _presetMeta),
      );
    } else if (isInserting) {
      context.missing(_presetMeta);
    }
    if (data.containsKey('tuning')) {
      context.handle(
        _tuningMeta,
        tuning.isAcceptableOrUnknown(data['tuning']!, _tuningMeta),
      );
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  EqualizerRow map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return EqualizerRow(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}id'],
      )!,
      enabled: attachedDatabase.typeMapping.read(
        DriftSqlType.bool,
        data['${effectivePrefix}enabled'],
      )!,
      gains: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}gains'],
      )!,
      automaticPreamp: attachedDatabase.typeMapping.read(
        DriftSqlType.bool,
        data['${effectivePrefix}automatic_preamp'],
      )!,
      manualPreamp: attachedDatabase.typeMapping.read(
        DriftSqlType.double,
        data['${effectivePrefix}manual_preamp'],
      )!,
      preset: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}preset'],
      )!,
      tuning: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}tuning'],
      ),
    );
  }

  @override
  Equalizer createAlias(String alias) {
    return Equalizer(attachedDatabase, alias);
  }

  @override
  bool get dontWriteConstraints => true;
}

class EqualizerRow extends DataClass implements Insertable<EqualizerRow> {
  final int id;
  final bool enabled;
  final String gains;
  final bool automaticPreamp;
  final double manualPreamp;
  final String preset;

  /// Frequency, Q, and shelf of each band; null for the standard ones.
  final String? tuning;
  const EqualizerRow({
    required this.id,
    required this.enabled,
    required this.gains,
    required this.automaticPreamp,
    required this.manualPreamp,
    required this.preset,
    this.tuning,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<int>(id);
    map['enabled'] = Variable<bool>(enabled);
    map['gains'] = Variable<String>(gains);
    map['automatic_preamp'] = Variable<bool>(automaticPreamp);
    map['manual_preamp'] = Variable<double>(manualPreamp);
    map['preset'] = Variable<String>(preset);
    if (!nullToAbsent || tuning != null) {
      map['tuning'] = Variable<String>(tuning);
    }
    return map;
  }

  EqualizerCompanion toCompanion(bool nullToAbsent) {
    return EqualizerCompanion(
      id: Value(id),
      enabled: Value(enabled),
      gains: Value(gains),
      automaticPreamp: Value(automaticPreamp),
      manualPreamp: Value(manualPreamp),
      preset: Value(preset),
      tuning: tuning == null && nullToAbsent
          ? const Value.absent()
          : Value(tuning),
    );
  }

  factory EqualizerRow.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return EqualizerRow(
      id: serializer.fromJson<int>(json['id']),
      enabled: serializer.fromJson<bool>(json['enabled']),
      gains: serializer.fromJson<String>(json['gains']),
      automaticPreamp: serializer.fromJson<bool>(json['automatic_preamp']),
      manualPreamp: serializer.fromJson<double>(json['manual_preamp']),
      preset: serializer.fromJson<String>(json['preset']),
      tuning: serializer.fromJson<String?>(json['tuning']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<int>(id),
      'enabled': serializer.toJson<bool>(enabled),
      'gains': serializer.toJson<String>(gains),
      'automatic_preamp': serializer.toJson<bool>(automaticPreamp),
      'manual_preamp': serializer.toJson<double>(manualPreamp),
      'preset': serializer.toJson<String>(preset),
      'tuning': serializer.toJson<String?>(tuning),
    };
  }

  EqualizerRow copyWith({
    int? id,
    bool? enabled,
    String? gains,
    bool? automaticPreamp,
    double? manualPreamp,
    String? preset,
    Value<String?> tuning = const Value.absent(),
  }) => EqualizerRow(
    id: id ?? this.id,
    enabled: enabled ?? this.enabled,
    gains: gains ?? this.gains,
    automaticPreamp: automaticPreamp ?? this.automaticPreamp,
    manualPreamp: manualPreamp ?? this.manualPreamp,
    preset: preset ?? this.preset,
    tuning: tuning.present ? tuning.value : this.tuning,
  );
  EqualizerRow copyWithCompanion(EqualizerCompanion data) {
    return EqualizerRow(
      id: data.id.present ? data.id.value : this.id,
      enabled: data.enabled.present ? data.enabled.value : this.enabled,
      gains: data.gains.present ? data.gains.value : this.gains,
      automaticPreamp: data.automaticPreamp.present
          ? data.automaticPreamp.value
          : this.automaticPreamp,
      manualPreamp: data.manualPreamp.present
          ? data.manualPreamp.value
          : this.manualPreamp,
      preset: data.preset.present ? data.preset.value : this.preset,
      tuning: data.tuning.present ? data.tuning.value : this.tuning,
    );
  }

  @override
  String toString() {
    return (StringBuffer('EqualizerRow(')
          ..write('id: $id, ')
          ..write('enabled: $enabled, ')
          ..write('gains: $gains, ')
          ..write('automaticPreamp: $automaticPreamp, ')
          ..write('manualPreamp: $manualPreamp, ')
          ..write('preset: $preset, ')
          ..write('tuning: $tuning')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(
    id,
    enabled,
    gains,
    automaticPreamp,
    manualPreamp,
    preset,
    tuning,
  );
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is EqualizerRow &&
          other.id == this.id &&
          other.enabled == this.enabled &&
          other.gains == this.gains &&
          other.automaticPreamp == this.automaticPreamp &&
          other.manualPreamp == this.manualPreamp &&
          other.preset == this.preset &&
          other.tuning == this.tuning);
}

class EqualizerCompanion extends UpdateCompanion<EqualizerRow> {
  final Value<int> id;
  final Value<bool> enabled;
  final Value<String> gains;
  final Value<bool> automaticPreamp;
  final Value<double> manualPreamp;
  final Value<String> preset;
  final Value<String?> tuning;
  const EqualizerCompanion({
    this.id = const Value.absent(),
    this.enabled = const Value.absent(),
    this.gains = const Value.absent(),
    this.automaticPreamp = const Value.absent(),
    this.manualPreamp = const Value.absent(),
    this.preset = const Value.absent(),
    this.tuning = const Value.absent(),
  });
  EqualizerCompanion.insert({
    this.id = const Value.absent(),
    required bool enabled,
    required String gains,
    required bool automaticPreamp,
    required double manualPreamp,
    required String preset,
    this.tuning = const Value.absent(),
  }) : enabled = Value(enabled),
       gains = Value(gains),
       automaticPreamp = Value(automaticPreamp),
       manualPreamp = Value(manualPreamp),
       preset = Value(preset);
  static Insertable<EqualizerRow> custom({
    Expression<int>? id,
    Expression<bool>? enabled,
    Expression<String>? gains,
    Expression<bool>? automaticPreamp,
    Expression<double>? manualPreamp,
    Expression<String>? preset,
    Expression<String>? tuning,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (enabled != null) 'enabled': enabled,
      if (gains != null) 'gains': gains,
      if (automaticPreamp != null) 'automatic_preamp': automaticPreamp,
      if (manualPreamp != null) 'manual_preamp': manualPreamp,
      if (preset != null) 'preset': preset,
      if (tuning != null) 'tuning': tuning,
    });
  }

  EqualizerCompanion copyWith({
    Value<int>? id,
    Value<bool>? enabled,
    Value<String>? gains,
    Value<bool>? automaticPreamp,
    Value<double>? manualPreamp,
    Value<String>? preset,
    Value<String?>? tuning,
  }) {
    return EqualizerCompanion(
      id: id ?? this.id,
      enabled: enabled ?? this.enabled,
      gains: gains ?? this.gains,
      automaticPreamp: automaticPreamp ?? this.automaticPreamp,
      manualPreamp: manualPreamp ?? this.manualPreamp,
      preset: preset ?? this.preset,
      tuning: tuning ?? this.tuning,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<int>(id.value);
    }
    if (enabled.present) {
      map['enabled'] = Variable<bool>(enabled.value);
    }
    if (gains.present) {
      map['gains'] = Variable<String>(gains.value);
    }
    if (automaticPreamp.present) {
      map['automatic_preamp'] = Variable<bool>(automaticPreamp.value);
    }
    if (manualPreamp.present) {
      map['manual_preamp'] = Variable<double>(manualPreamp.value);
    }
    if (preset.present) {
      map['preset'] = Variable<String>(preset.value);
    }
    if (tuning.present) {
      map['tuning'] = Variable<String>(tuning.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('EqualizerCompanion(')
          ..write('id: $id, ')
          ..write('enabled: $enabled, ')
          ..write('gains: $gains, ')
          ..write('automaticPreamp: $automaticPreamp, ')
          ..write('manualPreamp: $manualPreamp, ')
          ..write('preset: $preset, ')
          ..write('tuning: $tuning')
          ..write(')'))
        .toString();
  }
}

class EqualizerPresets extends Table
    with TableInfo<EqualizerPresets, EqualizerPresetRow> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  EqualizerPresets(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  late final GeneratedColumn<String> id = GeneratedColumn<String>(
    'id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
    $customConstraints: 'NOT NULL PRIMARY KEY',
  );
  static const VerificationMeta _positionMeta = const VerificationMeta(
    'position',
  );
  late final GeneratedColumn<int> position = GeneratedColumn<int>(
    'position',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
    $customConstraints: 'NOT NULL',
  );
  static const VerificationMeta _nameMeta = const VerificationMeta('name');
  late final GeneratedColumn<String> name = GeneratedColumn<String>(
    'name',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
    $customConstraints: 'NOT NULL',
  );
  static const VerificationMeta _nameKeyMeta = const VerificationMeta(
    'nameKey',
  );
  late final GeneratedColumn<String> nameKey = GeneratedColumn<String>(
    'name_key',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
    $customConstraints: 'NOT NULL UNIQUE',
  );
  static const VerificationMeta _gainsMeta = const VerificationMeta('gains');
  late final GeneratedColumn<String> gains = GeneratedColumn<String>(
    'gains',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
    $customConstraints: 'NOT NULL CHECK (json_array_length(gains) = 10)',
  );
  static const VerificationMeta _automaticPreampMeta = const VerificationMeta(
    'automaticPreamp',
  );
  late final GeneratedColumn<bool> automaticPreamp = GeneratedColumn<bool>(
    'automatic_preamp',
    aliasedName,
    false,
    type: DriftSqlType.bool,
    requiredDuringInsert: true,
    $customConstraints: 'NOT NULL',
  );
  static const VerificationMeta _manualPreampMeta = const VerificationMeta(
    'manualPreamp',
  );
  late final GeneratedColumn<double> manualPreamp = GeneratedColumn<double>(
    'manual_preamp',
    aliasedName,
    false,
    type: DriftSqlType.double,
    requiredDuringInsert: true,
    $customConstraints: 'NOT NULL',
  );
  static const VerificationMeta _tuningMeta = const VerificationMeta('tuning');
  late final GeneratedColumn<String> tuning = GeneratedColumn<String>(
    'tuning',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    $customConstraints: 'CHECK (json_array_length(tuning) = 10)',
  );
  @override
  List<GeneratedColumn> get $columns => [
    id,
    position,
    name,
    nameKey,
    gains,
    automaticPreamp,
    manualPreamp,
    tuning,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'equalizer_presets';
  @override
  VerificationContext validateIntegrity(
    Insertable<EqualizerPresetRow> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    } else if (isInserting) {
      context.missing(_idMeta);
    }
    if (data.containsKey('position')) {
      context.handle(
        _positionMeta,
        position.isAcceptableOrUnknown(data['position']!, _positionMeta),
      );
    } else if (isInserting) {
      context.missing(_positionMeta);
    }
    if (data.containsKey('name')) {
      context.handle(
        _nameMeta,
        name.isAcceptableOrUnknown(data['name']!, _nameMeta),
      );
    } else if (isInserting) {
      context.missing(_nameMeta);
    }
    if (data.containsKey('name_key')) {
      context.handle(
        _nameKeyMeta,
        nameKey.isAcceptableOrUnknown(data['name_key']!, _nameKeyMeta),
      );
    } else if (isInserting) {
      context.missing(_nameKeyMeta);
    }
    if (data.containsKey('gains')) {
      context.handle(
        _gainsMeta,
        gains.isAcceptableOrUnknown(data['gains']!, _gainsMeta),
      );
    } else if (isInserting) {
      context.missing(_gainsMeta);
    }
    if (data.containsKey('automatic_preamp')) {
      context.handle(
        _automaticPreampMeta,
        automaticPreamp.isAcceptableOrUnknown(
          data['automatic_preamp']!,
          _automaticPreampMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_automaticPreampMeta);
    }
    if (data.containsKey('manual_preamp')) {
      context.handle(
        _manualPreampMeta,
        manualPreamp.isAcceptableOrUnknown(
          data['manual_preamp']!,
          _manualPreampMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_manualPreampMeta);
    }
    if (data.containsKey('tuning')) {
      context.handle(
        _tuningMeta,
        tuning.isAcceptableOrUnknown(data['tuning']!, _tuningMeta),
      );
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  EqualizerPresetRow map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return EqualizerPresetRow(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}id'],
      )!,
      position: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}position'],
      )!,
      name: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}name'],
      )!,
      nameKey: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}name_key'],
      )!,
      gains: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}gains'],
      )!,
      automaticPreamp: attachedDatabase.typeMapping.read(
        DriftSqlType.bool,
        data['${effectivePrefix}automatic_preamp'],
      )!,
      manualPreamp: attachedDatabase.typeMapping.read(
        DriftSqlType.double,
        data['${effectivePrefix}manual_preamp'],
      )!,
      tuning: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}tuning'],
      ),
    );
  }

  @override
  EqualizerPresets createAlias(String alias) {
    return EqualizerPresets(attachedDatabase, alias);
  }

  @override
  bool get dontWriteConstraints => true;
}

class EqualizerPresetRow extends DataClass
    implements Insertable<EqualizerPresetRow> {
  final String id;
  final int position;
  final String name;
  final String nameKey;
  final String gains;
  final bool automaticPreamp;
  final double manualPreamp;
  final String? tuning;
  const EqualizerPresetRow({
    required this.id,
    required this.position,
    required this.name,
    required this.nameKey,
    required this.gains,
    required this.automaticPreamp,
    required this.manualPreamp,
    this.tuning,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<String>(id);
    map['position'] = Variable<int>(position);
    map['name'] = Variable<String>(name);
    map['name_key'] = Variable<String>(nameKey);
    map['gains'] = Variable<String>(gains);
    map['automatic_preamp'] = Variable<bool>(automaticPreamp);
    map['manual_preamp'] = Variable<double>(manualPreamp);
    if (!nullToAbsent || tuning != null) {
      map['tuning'] = Variable<String>(tuning);
    }
    return map;
  }

  EqualizerPresetsCompanion toCompanion(bool nullToAbsent) {
    return EqualizerPresetsCompanion(
      id: Value(id),
      position: Value(position),
      name: Value(name),
      nameKey: Value(nameKey),
      gains: Value(gains),
      automaticPreamp: Value(automaticPreamp),
      manualPreamp: Value(manualPreamp),
      tuning: tuning == null && nullToAbsent
          ? const Value.absent()
          : Value(tuning),
    );
  }

  factory EqualizerPresetRow.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return EqualizerPresetRow(
      id: serializer.fromJson<String>(json['id']),
      position: serializer.fromJson<int>(json['position']),
      name: serializer.fromJson<String>(json['name']),
      nameKey: serializer.fromJson<String>(json['name_key']),
      gains: serializer.fromJson<String>(json['gains']),
      automaticPreamp: serializer.fromJson<bool>(json['automatic_preamp']),
      manualPreamp: serializer.fromJson<double>(json['manual_preamp']),
      tuning: serializer.fromJson<String?>(json['tuning']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<String>(id),
      'position': serializer.toJson<int>(position),
      'name': serializer.toJson<String>(name),
      'name_key': serializer.toJson<String>(nameKey),
      'gains': serializer.toJson<String>(gains),
      'automatic_preamp': serializer.toJson<bool>(automaticPreamp),
      'manual_preamp': serializer.toJson<double>(manualPreamp),
      'tuning': serializer.toJson<String?>(tuning),
    };
  }

  EqualizerPresetRow copyWith({
    String? id,
    int? position,
    String? name,
    String? nameKey,
    String? gains,
    bool? automaticPreamp,
    double? manualPreamp,
    Value<String?> tuning = const Value.absent(),
  }) => EqualizerPresetRow(
    id: id ?? this.id,
    position: position ?? this.position,
    name: name ?? this.name,
    nameKey: nameKey ?? this.nameKey,
    gains: gains ?? this.gains,
    automaticPreamp: automaticPreamp ?? this.automaticPreamp,
    manualPreamp: manualPreamp ?? this.manualPreamp,
    tuning: tuning.present ? tuning.value : this.tuning,
  );
  EqualizerPresetRow copyWithCompanion(EqualizerPresetsCompanion data) {
    return EqualizerPresetRow(
      id: data.id.present ? data.id.value : this.id,
      position: data.position.present ? data.position.value : this.position,
      name: data.name.present ? data.name.value : this.name,
      nameKey: data.nameKey.present ? data.nameKey.value : this.nameKey,
      gains: data.gains.present ? data.gains.value : this.gains,
      automaticPreamp: data.automaticPreamp.present
          ? data.automaticPreamp.value
          : this.automaticPreamp,
      manualPreamp: data.manualPreamp.present
          ? data.manualPreamp.value
          : this.manualPreamp,
      tuning: data.tuning.present ? data.tuning.value : this.tuning,
    );
  }

  @override
  String toString() {
    return (StringBuffer('EqualizerPresetRow(')
          ..write('id: $id, ')
          ..write('position: $position, ')
          ..write('name: $name, ')
          ..write('nameKey: $nameKey, ')
          ..write('gains: $gains, ')
          ..write('automaticPreamp: $automaticPreamp, ')
          ..write('manualPreamp: $manualPreamp, ')
          ..write('tuning: $tuning')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(
    id,
    position,
    name,
    nameKey,
    gains,
    automaticPreamp,
    manualPreamp,
    tuning,
  );
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is EqualizerPresetRow &&
          other.id == this.id &&
          other.position == this.position &&
          other.name == this.name &&
          other.nameKey == this.nameKey &&
          other.gains == this.gains &&
          other.automaticPreamp == this.automaticPreamp &&
          other.manualPreamp == this.manualPreamp &&
          other.tuning == this.tuning);
}

class EqualizerPresetsCompanion extends UpdateCompanion<EqualizerPresetRow> {
  final Value<String> id;
  final Value<int> position;
  final Value<String> name;
  final Value<String> nameKey;
  final Value<String> gains;
  final Value<bool> automaticPreamp;
  final Value<double> manualPreamp;
  final Value<String?> tuning;
  final Value<int> rowid;
  const EqualizerPresetsCompanion({
    this.id = const Value.absent(),
    this.position = const Value.absent(),
    this.name = const Value.absent(),
    this.nameKey = const Value.absent(),
    this.gains = const Value.absent(),
    this.automaticPreamp = const Value.absent(),
    this.manualPreamp = const Value.absent(),
    this.tuning = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  EqualizerPresetsCompanion.insert({
    required String id,
    required int position,
    required String name,
    required String nameKey,
    required String gains,
    required bool automaticPreamp,
    required double manualPreamp,
    this.tuning = const Value.absent(),
    this.rowid = const Value.absent(),
  }) : id = Value(id),
       position = Value(position),
       name = Value(name),
       nameKey = Value(nameKey),
       gains = Value(gains),
       automaticPreamp = Value(automaticPreamp),
       manualPreamp = Value(manualPreamp);
  static Insertable<EqualizerPresetRow> custom({
    Expression<String>? id,
    Expression<int>? position,
    Expression<String>? name,
    Expression<String>? nameKey,
    Expression<String>? gains,
    Expression<bool>? automaticPreamp,
    Expression<double>? manualPreamp,
    Expression<String>? tuning,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (position != null) 'position': position,
      if (name != null) 'name': name,
      if (nameKey != null) 'name_key': nameKey,
      if (gains != null) 'gains': gains,
      if (automaticPreamp != null) 'automatic_preamp': automaticPreamp,
      if (manualPreamp != null) 'manual_preamp': manualPreamp,
      if (tuning != null) 'tuning': tuning,
      if (rowid != null) 'rowid': rowid,
    });
  }

  EqualizerPresetsCompanion copyWith({
    Value<String>? id,
    Value<int>? position,
    Value<String>? name,
    Value<String>? nameKey,
    Value<String>? gains,
    Value<bool>? automaticPreamp,
    Value<double>? manualPreamp,
    Value<String?>? tuning,
    Value<int>? rowid,
  }) {
    return EqualizerPresetsCompanion(
      id: id ?? this.id,
      position: position ?? this.position,
      name: name ?? this.name,
      nameKey: nameKey ?? this.nameKey,
      gains: gains ?? this.gains,
      automaticPreamp: automaticPreamp ?? this.automaticPreamp,
      manualPreamp: manualPreamp ?? this.manualPreamp,
      tuning: tuning ?? this.tuning,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<String>(id.value);
    }
    if (position.present) {
      map['position'] = Variable<int>(position.value);
    }
    if (name.present) {
      map['name'] = Variable<String>(name.value);
    }
    if (nameKey.present) {
      map['name_key'] = Variable<String>(nameKey.value);
    }
    if (gains.present) {
      map['gains'] = Variable<String>(gains.value);
    }
    if (automaticPreamp.present) {
      map['automatic_preamp'] = Variable<bool>(automaticPreamp.value);
    }
    if (manualPreamp.present) {
      map['manual_preamp'] = Variable<double>(manualPreamp.value);
    }
    if (tuning.present) {
      map['tuning'] = Variable<String>(tuning.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('EqualizerPresetsCompanion(')
          ..write('id: $id, ')
          ..write('position: $position, ')
          ..write('name: $name, ')
          ..write('nameKey: $nameKey, ')
          ..write('gains: $gains, ')
          ..write('automaticPreamp: $automaticPreamp, ')
          ..write('manualPreamp: $manualPreamp, ')
          ..write('tuning: $tuning, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class InterfacePreferences extends Table
    with TableInfo<InterfacePreferences, InterfacePreferencesRow> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  InterfacePreferences(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  late final GeneratedColumn<int> id = GeneratedColumn<int>(
    'id',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    $customConstraints: 'NOT NULL PRIMARY KEY CHECK (id = 1)',
  );
  static const VerificationMeta _languageMeta = const VerificationMeta(
    'language',
  );
  late final GeneratedColumn<String> language = GeneratedColumn<String>(
    'language',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
    $customConstraints: 'NOT NULL',
  );
  static const VerificationMeta _themeMeta = const VerificationMeta('theme');
  late final GeneratedColumn<String> theme = GeneratedColumn<String>(
    'theme',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
    $customConstraints: 'NOT NULL',
  );
  static const VerificationMeta _libraryLayoutMeta = const VerificationMeta(
    'libraryLayout',
  );
  late final GeneratedColumn<String> libraryLayout = GeneratedColumn<String>(
    'library_layout',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
    $customConstraints: 'NOT NULL',
  );
  @override
  List<GeneratedColumn> get $columns => [id, language, theme, libraryLayout];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'interface_preferences';
  @override
  VerificationContext validateIntegrity(
    Insertable<InterfacePreferencesRow> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    }
    if (data.containsKey('language')) {
      context.handle(
        _languageMeta,
        language.isAcceptableOrUnknown(data['language']!, _languageMeta),
      );
    } else if (isInserting) {
      context.missing(_languageMeta);
    }
    if (data.containsKey('theme')) {
      context.handle(
        _themeMeta,
        theme.isAcceptableOrUnknown(data['theme']!, _themeMeta),
      );
    } else if (isInserting) {
      context.missing(_themeMeta);
    }
    if (data.containsKey('library_layout')) {
      context.handle(
        _libraryLayoutMeta,
        libraryLayout.isAcceptableOrUnknown(
          data['library_layout']!,
          _libraryLayoutMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_libraryLayoutMeta);
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  InterfacePreferencesRow map(
    Map<String, dynamic> data, {
    String? tablePrefix,
  }) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return InterfacePreferencesRow(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}id'],
      )!,
      language: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}language'],
      )!,
      theme: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}theme'],
      )!,
      libraryLayout: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}library_layout'],
      )!,
    );
  }

  @override
  InterfacePreferences createAlias(String alias) {
    return InterfacePreferences(attachedDatabase, alias);
  }

  @override
  bool get dontWriteConstraints => true;
}

class InterfacePreferencesRow extends DataClass
    implements Insertable<InterfacePreferencesRow> {
  final int id;
  final String language;
  final String theme;
  final String libraryLayout;
  const InterfacePreferencesRow({
    required this.id,
    required this.language,
    required this.theme,
    required this.libraryLayout,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<int>(id);
    map['language'] = Variable<String>(language);
    map['theme'] = Variable<String>(theme);
    map['library_layout'] = Variable<String>(libraryLayout);
    return map;
  }

  InterfacePreferencesCompanion toCompanion(bool nullToAbsent) {
    return InterfacePreferencesCompanion(
      id: Value(id),
      language: Value(language),
      theme: Value(theme),
      libraryLayout: Value(libraryLayout),
    );
  }

  factory InterfacePreferencesRow.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return InterfacePreferencesRow(
      id: serializer.fromJson<int>(json['id']),
      language: serializer.fromJson<String>(json['language']),
      theme: serializer.fromJson<String>(json['theme']),
      libraryLayout: serializer.fromJson<String>(json['library_layout']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<int>(id),
      'language': serializer.toJson<String>(language),
      'theme': serializer.toJson<String>(theme),
      'library_layout': serializer.toJson<String>(libraryLayout),
    };
  }

  InterfacePreferencesRow copyWith({
    int? id,
    String? language,
    String? theme,
    String? libraryLayout,
  }) => InterfacePreferencesRow(
    id: id ?? this.id,
    language: language ?? this.language,
    theme: theme ?? this.theme,
    libraryLayout: libraryLayout ?? this.libraryLayout,
  );
  InterfacePreferencesRow copyWithCompanion(
    InterfacePreferencesCompanion data,
  ) {
    return InterfacePreferencesRow(
      id: data.id.present ? data.id.value : this.id,
      language: data.language.present ? data.language.value : this.language,
      theme: data.theme.present ? data.theme.value : this.theme,
      libraryLayout: data.libraryLayout.present
          ? data.libraryLayout.value
          : this.libraryLayout,
    );
  }

  @override
  String toString() {
    return (StringBuffer('InterfacePreferencesRow(')
          ..write('id: $id, ')
          ..write('language: $language, ')
          ..write('theme: $theme, ')
          ..write('libraryLayout: $libraryLayout')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(id, language, theme, libraryLayout);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is InterfacePreferencesRow &&
          other.id == this.id &&
          other.language == this.language &&
          other.theme == this.theme &&
          other.libraryLayout == this.libraryLayout);
}

class InterfacePreferencesCompanion
    extends UpdateCompanion<InterfacePreferencesRow> {
  final Value<int> id;
  final Value<String> language;
  final Value<String> theme;
  final Value<String> libraryLayout;
  const InterfacePreferencesCompanion({
    this.id = const Value.absent(),
    this.language = const Value.absent(),
    this.theme = const Value.absent(),
    this.libraryLayout = const Value.absent(),
  });
  InterfacePreferencesCompanion.insert({
    this.id = const Value.absent(),
    required String language,
    required String theme,
    required String libraryLayout,
  }) : language = Value(language),
       theme = Value(theme),
       libraryLayout = Value(libraryLayout);
  static Insertable<InterfacePreferencesRow> custom({
    Expression<int>? id,
    Expression<String>? language,
    Expression<String>? theme,
    Expression<String>? libraryLayout,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (language != null) 'language': language,
      if (theme != null) 'theme': theme,
      if (libraryLayout != null) 'library_layout': libraryLayout,
    });
  }

  InterfacePreferencesCompanion copyWith({
    Value<int>? id,
    Value<String>? language,
    Value<String>? theme,
    Value<String>? libraryLayout,
  }) {
    return InterfacePreferencesCompanion(
      id: id ?? this.id,
      language: language ?? this.language,
      theme: theme ?? this.theme,
      libraryLayout: libraryLayout ?? this.libraryLayout,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<int>(id.value);
    }
    if (language.present) {
      map['language'] = Variable<String>(language.value);
    }
    if (theme.present) {
      map['theme'] = Variable<String>(theme.value);
    }
    if (libraryLayout.present) {
      map['library_layout'] = Variable<String>(libraryLayout.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('InterfacePreferencesCompanion(')
          ..write('id: $id, ')
          ..write('language: $language, ')
          ..write('theme: $theme, ')
          ..write('libraryLayout: $libraryLayout')
          ..write(')'))
        .toString();
  }
}

abstract class _$AppDatabase extends GeneratedDatabase {
  _$AppDatabase(QueryExecutor e) : super(e);
  late final Tracks tracks = Tracks(this);
  late final CoverImages coverImages = CoverImages(this);
  late final Playlists playlists = Playlists(this);
  late final PlaylistTracks playlistTracks = PlaylistTracks(this);
  late final AlbumCovers albumCovers = AlbumCovers(this);
  late final FavoriteTracks favoriteTracks = FavoriteTracks(this);
  late final RecentTracks recentTracks = RecentTracks(this);
  late final QueueEntries queueEntries = QueueEntries(this);
  late final QueueVisits queueVisits = QueueVisits(this);
  late final ScannedTracks scannedTracks = ScannedTracks(this);
  late final MediaVolumes mediaVolumes = MediaVolumes(this);
  late final Index tracksFilePath = Index(
    'tracks_file_path',
    'CREATE INDEX tracks_file_path ON tracks (storage_volume_id, file_path)',
  );
  late final Index scannedTracksTrack = Index(
    'scanned_tracks_track',
    'CREATE INDEX scanned_tracks_track ON scanned_tracks (track_id)',
  );
  late final Index playlistTracksTrack = Index(
    'playlist_tracks_track',
    'CREATE INDEX playlist_tracks_track ON playlist_tracks (track_id)',
  );
  late final FavoriteAlbums favoriteAlbums = FavoriteAlbums(this);
  late final RecentAlbums recentAlbums = RecentAlbums(this);
  late final Index queueEntriesTrack = Index(
    'queue_entries_track',
    'CREATE INDEX queue_entries_track ON queue_entries (track_id)',
  );
  late final PlaybackSession playbackSession = PlaybackSession(this);
  late final Index playbackSessionLastPlayed = Index(
    'playback_session_last_played',
    'CREATE INDEX playback_session_last_played ON playback_session (last_played_track_id)',
  );
  late final Equalizer equalizer = Equalizer(this);
  late final EqualizerPresets equalizerPresets = EqualizerPresets(this);
  late final InterfacePreferences interfacePreferences = InterfacePreferences(
    this,
  );
  Selectable<TrackRow> allTracks() {
    return customSelect(
      'SELECT * FROM tracks ORDER BY id',
      variables: [],
      readsFrom: {this.tracks},
    ).asyncMap(this.tracks.mapFromRow);
  }

  Selectable<PlaylistRow> allPlaylists() {
    return customSelect(
      'SELECT * FROM playlists ORDER BY position',
      variables: [],
      readsFrom: {this.playlists},
    ).asyncMap(this.playlists.mapFromRow);
  }

  Selectable<AllPlaylistTracksResult> allPlaylistTracks() {
    return customSelect(
      'SELECT playlist_id, track_id FROM playlist_tracks ORDER BY playlist_id, position',
      variables: [],
      readsFrom: {this.playlistTracks},
    ).map(
      (QueryRow row) => AllPlaylistTracksResult(
        playlistId: row.read<String>('playlist_id'),
        trackId: row.read<int>('track_id'),
      ),
    );
  }

  Future<int> deletePlaylist(String id) {
    return customUpdate(
      'DELETE FROM playlists WHERE id = ?1',
      variables: [Variable<String>(id)],
      updates: {this.playlists},
      updateKind: UpdateKind.delete,
    );
  }

  Future<int> releasePlaylistName(String id) {
    return customUpdate(
      'UPDATE playlists SET name_key = char(10) || id WHERE id = ?1',
      variables: [Variable<String>(id)],
      updates: {this.playlists},
      updateKind: UpdateKind.update,
    );
  }

  Future<int> upsertPlaylist(
    String id,
    int position,
    String name,
    String nameKey,
    int? coverImageId,
    String? coverDesign,
    String? coverColor,
    bool isFavorite,
  ) {
    return customInsert(
      'INSERT INTO playlists (id, position, name, name_key, cover_image_id, cover_design, cover_color, is_favorite) VALUES (?1, ?2, ?3, ?4, ?5, ?6, ?7, ?8) ON CONFLICT (id) DO UPDATE SET position = excluded.position, name = excluded.name, name_key = excluded.name_key, cover_image_id = excluded.cover_image_id, cover_design = excluded.cover_design, cover_color = excluded.cover_color, is_favorite = excluded.is_favorite',
      variables: [
        Variable<String>(id),
        Variable<int>(position),
        Variable<String>(name),
        Variable<String>(nameKey),
        Variable<int>(coverImageId),
        Variable<String>(coverDesign),
        Variable<String>(coverColor),
        Variable<bool>(isFavorite),
      ],
      updates: {this.playlists},
    );
  }

  Future<int> clearPlaylistTracks(String id) {
    return customUpdate(
      'DELETE FROM playlist_tracks WHERE playlist_id = ?1',
      variables: [Variable<String>(id)],
      updates: {this.playlistTracks},
      updateKind: UpdateKind.delete,
    );
  }

  Future<int> insertPlaylistTracks(String id, String trackIds) {
    return customInsert(
      'INSERT INTO playlist_tracks (playlist_id, position, track_id) SELECT ?1, item."key", item.value FROM json_each(?2) AS item',
      variables: [Variable<String>(id), Variable<String>(trackIds)],
      updates: {this.playlistTracks},
    );
  }

  Selectable<Uint8List> coverImage(int id) {
    return customSelect(
      'SELECT jpeg FROM cover_images WHERE id = ?1',
      variables: [Variable<int>(id)],
      readsFrom: {this.coverImages},
    ).map((QueryRow row) => row.read<Uint8List>('jpeg'));
  }

  Future<int> deleteUnusedCoverImages() {
    return customUpdate(
      'DELETE FROM cover_images WHERE id NOT IN (SELECT cover_image_id FROM playlists WHERE cover_image_id IS NOT NULL UNION SELECT cover_image_id FROM album_covers WHERE cover_image_id IS NOT NULL)',
      variables: [],
      updates: {this.coverImages},
      updateKind: UpdateKind.delete,
    );
  }

  Selectable<FavoriteTrackRow> favoriteTrackIds() {
    return customSelect(
      'SELECT track_id FROM favorite_tracks',
      variables: [],
      readsFrom: {this.favoriteTracks},
    ).asyncMap(this.favoriteTracks.mapFromRow);
  }

  Future<int> addFavoriteTracks(String trackIds) {
    return customInsert(
      'INSERT OR IGNORE INTO favorite_tracks (track_id) SELECT item.value FROM json_each(?1) AS item',
      variables: [Variable<String>(trackIds)],
      updates: {this.favoriteTracks},
    );
  }

  Future<int> removeFavoriteTracks(String trackIds) {
    return customUpdate(
      'DELETE FROM favorite_tracks WHERE track_id IN (SELECT item.value FROM json_each(?1) AS item)',
      variables: [Variable<String>(trackIds)],
      updates: {this.favoriteTracks},
      updateKind: UpdateKind.delete,
    );
  }

  Selectable<int> recentTrackIds() {
    return customSelect(
      'SELECT track_id FROM recent_tracks ORDER BY position',
      variables: [],
      readsFrom: {this.recentTracks},
    ).map((QueryRow row) => row.read<int>('track_id'));
  }

  Future<int> insertRecentTracks(String trackIds) {
    return customInsert(
      'INSERT INTO recent_tracks (position, track_id) SELECT item."key", item.value FROM json_each(?1) AS item',
      variables: [Variable<String>(trackIds)],
      updates: {this.recentTracks},
    );
  }

  Selectable<QueueEntryRow> allQueueEntries() {
    return customSelect(
      'SELECT * FROM queue_entries ORDER BY position',
      variables: [],
      readsFrom: {this.queueEntries},
    ).asyncMap(this.queueEntries.mapFromRow);
  }

  Selectable<QueueVisitRow> allQueueVisits() {
    return customSelect(
      'SELECT * FROM queue_visits ORDER BY visit_order',
      variables: [],
      readsFrom: {this.queueVisits},
    ).asyncMap(this.queueVisits.mapFromRow);
  }

  Future<int> insertQueueEntries(String rows) {
    return customInsert(
      'INSERT INTO queue_entries (position, track_id, canonical_position) SELECT item."key", CAST(item.value ->> 0 AS INTEGER), CAST(item.value ->> 1 AS INTEGER) FROM json_each(?1) AS item',
      variables: [Variable<String>(rows)],
      updates: {this.queueEntries},
    );
  }

  Future<int> insertQueueVisits(String positions) {
    return customInsert(
      'INSERT INTO queue_visits (visit_order, queue_position) SELECT item."key", item.value FROM json_each(?1) AS item',
      variables: [Variable<String>(positions)],
      updates: {this.queueVisits},
    );
  }

  Future<int> clearScannedTracks() {
    return customUpdate(
      'DELETE FROM scanned_tracks',
      variables: [],
      updates: {this.scannedTracks},
      updateKind: UpdateKind.delete,
    );
  }

  Selectable<KnownFormatsResult> knownFormats(String files, String? volumeId) {
    return customSelect(
      'SELECT tracks.file_path, tracks.codec, tracks.container FROM json_each(?1) AS item JOIN tracks ON tracks.file_path = CAST(item.value ->> 0 AS TEXT) AND tracks.revision = CAST(item.value ->> 1 AS TEXT) WHERE tracks.storage_volume_id = ?2 AND tracks.codec IS NOT NULL AND tracks.container IS NOT NULL',
      variables: [Variable<String>(files), Variable<String>(volumeId)],
      readsFrom: {this.tracks},
    ).map(
      (QueryRow row) => KnownFormatsResult(
        filePath: row.readNullable<String>('file_path'),
        codec: row.readNullable<String>('codec'),
        container: row.readNullable<String>('container'),
      ),
    );
  }

  Future<int> insertScannedTracks(String volumeId, String rows) {
    return customInsert(
      'INSERT INTO scanned_tracks (storage_volume_id, media_id, source, file_path, title, artist, album, album_artist, genre, duration_seconds, track_number, art, added_at_seconds, revision, codec, container) SELECT ?1, CAST(item.value ->> 0 AS INTEGER), CAST(item.value ->> 1 AS TEXT), CAST(item.value ->> 2 AS TEXT), CAST(item.value ->> 3 AS TEXT), CAST(item.value ->> 4 AS TEXT), CAST(item.value ->> 5 AS TEXT), CAST(item.value ->> 6 AS TEXT), CAST(item.value ->> 7 AS TEXT), CAST(item.value ->> 8 AS INTEGER), CAST(item.value ->> 9 AS INTEGER), CAST(item.value ->> 10 AS INTEGER), CAST(item.value ->> 11 AS INTEGER), CAST(item.value ->> 12 AS TEXT), CAST(item.value ->> 13 AS TEXT), CAST(item.value ->> 14 AS TEXT) FROM json_each(?2) AS item',
      variables: [Variable<String>(volumeId), Variable<String>(rows)],
      updates: {this.scannedTracks},
    );
  }

  Future<int> matchScannedTracksByMediaId(String volumeId) {
    return customUpdate(
      'UPDATE scanned_tracks SET track_id = (SELECT tracks.id FROM tracks WHERE tracks.storage_volume_id = scanned_tracks.storage_volume_id AND tracks.media_id = scanned_tracks.media_id) WHERE storage_volume_id = ?1',
      variables: [Variable<String>(volumeId)],
      updates: {this.scannedTracks},
      updateKind: UpdateKind.update,
    );
  }

  Future<int> matchScannedTracksByFilePath(String volumeId) {
    return customUpdate(
      'UPDATE scanned_tracks SET track_id = (SELECT MIN(tracks.id) FROM tracks WHERE tracks.storage_volume_id = scanned_tracks.storage_volume_id AND tracks.file_path = scanned_tracks.file_path) WHERE storage_volume_id = ?1',
      variables: [Variable<String>(volumeId)],
      updates: {this.scannedTracks},
      updateKind: UpdateKind.update,
    );
  }

  Future<int> deleteUnmatchedTracks(String? volumeId) {
    return customUpdate(
      'DELETE FROM tracks WHERE storage_volume_id = ?1 AND media_id IS NOT NULL AND id NOT IN (SELECT track_id FROM scanned_tracks WHERE track_id IS NOT NULL)',
      variables: [Variable<String>(volumeId)],
      updates: {this.tracks},
      updateKind: UpdateKind.delete,
    );
  }

  Future<int> releaseMediaIds(String? volumeId) {
    return customUpdate(
      'UPDATE tracks SET media_id = -id WHERE storage_volume_id = ?1 AND media_id IS NOT NULL',
      variables: [Variable<String>(volumeId)],
      updates: {this.tracks},
      updateKind: UpdateKind.update,
    );
  }

  Future<int> updateMatchedTracks(String volumeId) {
    return customUpdate(
      'UPDATE tracks SET source = scanned.source, title = scanned.title, artist = scanned.artist, album = scanned.album, album_artist = scanned.album_artist, genre = scanned.genre, duration_seconds = scanned.duration_seconds, track_number = scanned.track_number, art = scanned.art, media_id = scanned.media_id, file_path = scanned.file_path, revision = scanned.revision, codec = scanned.codec, container = scanned.container FROM scanned_tracks AS scanned WHERE scanned.track_id = tracks.id AND scanned.storage_volume_id = ?1 AND (tracks.source, tracks.title, tracks.artist, tracks.album, tracks.album_artist, tracks.genre, tracks.duration_seconds, tracks.track_number, tracks.art, tracks.media_id, tracks.file_path, tracks.revision, tracks.codec, tracks.container) IS NOT (scanned.source, scanned.title, scanned.artist, scanned.album, scanned.album_artist, scanned.genre, scanned.duration_seconds, scanned.track_number, scanned.art, scanned.media_id, scanned.file_path, scanned.revision, scanned.codec, scanned.container)',
      variables: [Variable<String>(volumeId)],
      updates: {this.tracks},
      updateKind: UpdateKind.update,
    );
  }

  Selectable<int> newTrackCount(String volumeIds) {
    return customSelect(
      'SELECT COUNT(*) AS _c0 FROM scanned_tracks WHERE track_id IS NULL AND codec IS NOT NULL AND storage_volume_id IN (SELECT item.value FROM json_each(?1) AS item)',
      variables: [Variable<String>(volumeIds)],
      readsFrom: {this.scannedTracks},
    ).map((QueryRow row) => row.read<int>('_c0'));
  }

  Selectable<int> skippedTrackCount(String volumeIds) {
    return customSelect(
      'SELECT COUNT(*) AS _c0 FROM scanned_tracks WHERE track_id IS NULL AND codec IS NULL AND storage_volume_id IN (SELECT item.value FROM json_each(?1) AS item)',
      variables: [Variable<String>(volumeIds)],
      readsFrom: {this.scannedTracks},
    ).map((QueryRow row) => row.read<int>('_c0'));
  }

  Future<int> insertNewTracks(String volumeIds) {
    return customInsert(
      'INSERT INTO tracks (storage_volume_id, media_id, source, file_path, title, artist, album, album_artist, genre, duration_seconds, track_number, art, revision, codec, container) SELECT storage_volume_id, media_id, source, file_path, title, artist, album, album_artist, genre, duration_seconds, track_number, art, revision, codec, container FROM scanned_tracks WHERE track_id IS NULL AND codec IS NOT NULL AND storage_volume_id IN (SELECT item.value FROM json_each(?1) AS item) ORDER BY added_at_seconds, media_id',
      variables: [Variable<String>(volumeIds)],
      updates: {this.tracks},
    );
  }

  Selectable<String> mediaVolumeVersion(String id) {
    return customSelect(
      'SELECT index_version FROM media_volumes WHERE id = ?1',
      variables: [Variable<String>(id)],
      readsFrom: {this.mediaVolumes},
    ).map((QueryRow row) => row.read<String>('index_version'));
  }

  Future<int> upsertMediaVolume(String id, String indexVersion) {
    return customInsert(
      'INSERT INTO media_volumes (id, index_version) VALUES (?1, ?2) ON CONFLICT (id) DO UPDATE SET index_version = excluded.index_version',
      variables: [Variable<String>(id), Variable<String>(indexVersion)],
      updates: {this.mediaVolumes},
    );
  }

  @override
  Iterable<TableInfo<Table, Object?>> get allTables =>
      allSchemaEntities.whereType<TableInfo<Table, Object?>>();
  @override
  List<DatabaseSchemaEntity> get allSchemaEntities => [
    tracks,
    coverImages,
    playlists,
    playlistTracks,
    albumCovers,
    favoriteTracks,
    recentTracks,
    queueEntries,
    queueVisits,
    scannedTracks,
    mediaVolumes,
    tracksFilePath,
    scannedTracksTrack,
    playlistTracksTrack,
    favoriteAlbums,
    recentAlbums,
    queueEntriesTrack,
    playbackSession,
    playbackSessionLastPlayed,
    equalizer,
    equalizerPresets,
    interfacePreferences,
  ];
  @override
  StreamQueryUpdateRules get streamUpdateRules => const StreamQueryUpdateRules([
    WritePropagation(
      on: TableUpdateQuery.onTableName(
        'playlists',
        limitUpdateKind: UpdateKind.delete,
      ),
      result: [TableUpdate('playlist_tracks', kind: UpdateKind.delete)],
    ),
    WritePropagation(
      on: TableUpdateQuery.onTableName(
        'tracks',
        limitUpdateKind: UpdateKind.delete,
      ),
      result: [TableUpdate('playlist_tracks', kind: UpdateKind.delete)],
    ),
    WritePropagation(
      on: TableUpdateQuery.onTableName(
        'tracks',
        limitUpdateKind: UpdateKind.delete,
      ),
      result: [TableUpdate('favorite_tracks', kind: UpdateKind.delete)],
    ),
    WritePropagation(
      on: TableUpdateQuery.onTableName(
        'tracks',
        limitUpdateKind: UpdateKind.delete,
      ),
      result: [TableUpdate('recent_tracks', kind: UpdateKind.delete)],
    ),
    WritePropagation(
      on: TableUpdateQuery.onTableName(
        'tracks',
        limitUpdateKind: UpdateKind.delete,
      ),
      result: [TableUpdate('queue_entries', kind: UpdateKind.delete)],
    ),
    WritePropagation(
      on: TableUpdateQuery.onTableName(
        'queue_entries',
        limitUpdateKind: UpdateKind.delete,
      ),
      result: [TableUpdate('queue_visits', kind: UpdateKind.delete)],
    ),
    WritePropagation(
      on: TableUpdateQuery.onTableName(
        'tracks',
        limitUpdateKind: UpdateKind.delete,
      ),
      result: [TableUpdate('playback_session', kind: UpdateKind.update)],
    ),
  ]);
}

class AllPlaylistTracksResult {
  final String playlistId;
  final int trackId;
  AllPlaylistTracksResult({required this.playlistId, required this.trackId});
}

class KnownFormatsResult {
  final String? filePath;
  final String? codec;
  final String? container;
  KnownFormatsResult({this.filePath, this.codec, this.container});
}
