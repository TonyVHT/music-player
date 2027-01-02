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
    this.willPlay = false,
    this.isOpening = false,
    this.skippedCount = 0,
    this.shuffle = false,
    this.repeat = PlaybackRepeatMode.off,
    this.continueAfterAlbum = true,
    this.failure,
    this.restoredPosition,
    this.opened,
  });
  final List<PlaybackEntry> entries, orderedEntries;
  final List<String> previousEntryIds;
  final Map<String, Track> lookup;
  final int cursor, skippedCount;
  final bool playing, shuffle, continueAfterAlbum, isOpening;

  /// Whether the current entry was asked to play and the engine has not yet
  /// started it.
  final bool willPlay;
  final PlaybackRepeatMode repeat;
  final AudioEngineFailure? failure;

  /// Where the current entry resumes; null once the engine tracks its position.
  final Duration? restoredPosition;

  /// The occurrence the engine opened last, and the address it used. Null once
  /// it leaves the queue without another one opening in its place.
  final ({String entryId, Uri source})? opened;

  /// Whether the current entry plays, or will once it opens.
  bool get isPlayIntended => playing || willPlay;
  PlaybackEntry? get currentEntry =>
      cursor >= 0 && cursor < entries.length ? entries[cursor] : null;
  Track? get current => lookup[currentEntry?.trackId];

  /// The address to compare with the engine's. A rescan may give the current
  /// track a new one in the library while the engine still plays the old one.
  Uri? get currentSource =>
      opened != null && opened!.entryId == currentEntry?.id
      ? opened!.source
      : current?.source;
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
    bool? willPlay,
    bool? isOpening,
    int? skippedCount,
    bool? shuffle,
    PlaybackRepeatMode? repeat,
    bool? continueAfterAlbum,
    AudioEngineFailure? Function()? failure,
    Duration? Function()? restoredPosition,
    ({String entryId, Uri source})? Function()? opened,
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
    willPlay: willPlay ?? this.willPlay,
    isOpening: isOpening ?? this.isOpening,
    skippedCount: skippedCount ?? this.skippedCount,
    shuffle: shuffle ?? this.shuffle,
    repeat: repeat ?? this.repeat,
    continueAfterAlbum: continueAfterAlbum ?? this.continueAfterAlbum,
    failure: failure == null ? this.failure : failure(),
    restoredPosition: restoredPosition == null
        ? this.restoredPosition
        : restoredPosition(),
    opened: opened == null ? this.opened : opened(),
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
