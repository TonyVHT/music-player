import '../../../core/audio/audio_engine_failure.dart';
import '../../../core/music/music_models.dart';

class PlaybackSessionState {
  const PlaybackSessionState({
    this.entries = const [],
    this.orderedEntries = const [],
    this.previousEntryIds = const [],
    this.lookup = const {},
    this.cursor = -1,
    this.playing = false,
    this.isOpening = false,
    this.skippedCount = 0,
    this.shuffle = false,
    this.repeat = PlaybackRepeatMode.off,
    this.continueAfterAlbum = true,
    this.failure,
  });
  final List<PlaybackEntry> entries, orderedEntries;
  final List<String> previousEntryIds;
  final Map<String, Track> lookup;
  final int cursor, skippedCount;
  final bool playing, shuffle, continueAfterAlbum, isOpening;
  final PlaybackRepeatMode repeat;
  final AudioEngineFailure? failure;
  PlaybackEntry? get currentEntry =>
      cursor >= 0 && cursor < entries.length ? entries[cursor] : null;
  Track? get current => lookup[currentEntry?.trackId];
  List<String> get queue => List.unmodifiable(entries.map((e) => e.trackId));
  bool get hasPrevious => shuffle ? previousEntryIds.isNotEmpty : cursor > 0;
  bool get canNavigate => failure == null || failure!.isSourceFailure;
  bool get hasNext =>
      cursor >= 0 &&
      (cursor + 1 < entries.length || repeat == PlaybackRepeatMode.queue);

  PlaybackSessionState copyWith({
    Iterable<PlaybackEntry>? entries,
    Iterable<PlaybackEntry>? orderedEntries,
    Iterable<String>? previousEntryIds,
    Map<String, Track>? lookup,
    int? cursor,
    bool? playing,
    bool? isOpening,
    int? skippedCount,
    bool? shuffle,
    PlaybackRepeatMode? repeat,
    bool? continueAfterAlbum,
    AudioEngineFailure? Function()? failure,
  }) => PlaybackSessionState(
    entries: entries == null ? this.entries : List.unmodifiable(entries),
    orderedEntries: orderedEntries == null
        ? this.orderedEntries
        : List.unmodifiable(orderedEntries),
    previousEntryIds: previousEntryIds == null
        ? this.previousEntryIds
        : List.unmodifiable(previousEntryIds),
    lookup: lookup ?? this.lookup,
    cursor: cursor ?? this.cursor,
    playing: playing ?? this.playing,
    isOpening: isOpening ?? this.isOpening,
    skippedCount: skippedCount ?? this.skippedCount,
    shuffle: shuffle ?? this.shuffle,
    repeat: repeat ?? this.repeat,
    continueAfterAlbum: continueAfterAlbum ?? this.continueAfterAlbum,
    failure: failure == null ? this.failure : failure(),
  );
}

extension PlaybackSourceFailure on AudioEngineFailure {
  /// Whether only the current source failed, so playback can skip past it.
  bool get isSourceFailure => switch (this) {
    AudioEngineFailure.sourceUnavailable ||
    AudioEngineFailure.storageUnavailable ||
    AudioEngineFailure.unsupportedSource ||
    AudioEngineFailure.unsupportedFormat => true,
    _ => false,
  };
}
