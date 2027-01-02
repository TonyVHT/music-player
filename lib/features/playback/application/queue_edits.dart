import 'dart:math';

import '../../../core/music/music_models.dart';
import 'playback_session_state.dart';

/// Queue changes that need neither the audio engine nor the library.
///
/// Each edit keeps the playing order, the order without shuffle, the cursor,
/// and the visit history consistent with one another.
extension QueueEdits on PlaybackSessionState {
  /// Inserts [entry] after the current occurrence, or at the end of the queue.
  PlaybackSessionState withEntry(PlaybackEntry entry, {required bool next}) {
    final current = currentEntry;
    final orderedIndex = next && current != null
        ? orderedEntries.indexWhere((ordered) => ordered.id == current.id)
        : -1;
    final wasEmpty = entries.isEmpty;
    return copyWith(
      entries: [...entries]
        ..insert(next && current != null ? cursor + 1 : entries.length, entry),
      orderedEntries: [...orderedEntries]
        ..insert(
          orderedIndex >= 0 ? orderedIndex + 1 : orderedEntries.length,
          entry,
        ),
      cursor: wasEmpty ? 0 : null,
      playing: wasEmpty ? false : null,
    );
  }

  /// Removes [removedIds], selecting the occurrence that followed the current
  /// one when it is among them.
  PlaybackSessionState withoutEntries(Set<String> removedIds) {
    bool isRetained(PlaybackEntry entry) => !removedIds.contains(entry.id);
    final retained = entries.where(isRetained).toList();
    final stopsCurrent =
        retained.isEmpty || removedIds.contains(currentEntry?.id);
    return copyWith(
      entries: retained,
      orderedEntries: orderedEntries.where(isRetained),
      previousEntryIds: previousEntryIds.where(
        (entryId) => !removedIds.contains(entryId),
      ),
      cursor: min(
        entries.take(max(cursor, 0)).where(isRetained).length,
        retained.length - 1,
      ),
      playing: stopsCurrent ? false : null,
      isOpening: stopsCurrent ? false : null,
      failure: stopsCurrent ? () => null : null,
      shuffle: retained.isEmpty ? false : null,
      skippedCount: retained.isEmpty ? 0 : null,
      restoredPosition: retained.isEmpty ? () => null : null,
      opened: retained.isEmpty ? () => null : null,
    );
  }

  /// Moves an occurrence, placing it next to the same neighbor in both orders.
  PlaybackSessionState withMovedEntry(int from, int to) {
    final current = currentEntry?.id;
    final target = entries[to].id;
    final reordered = [...entries];
    final moved = reordered.removeAt(from);
    reordered.insert(to, moved);
    final ordered = [...orderedEntries]
      ..removeWhere((entry) => entry.id == moved.id);
    final targetIndex = ordered.indexWhere((entry) => entry.id == target);
    ordered.insert(targetIndex + (to > from ? 1 : 0), moved);
    return copyWith(
      entries: reordered,
      orderedEntries: ordered,
      cursor: reordered.indexWhere((entry) => entry.id == current),
    );
  }

  /// Randomizes what follows the current occurrence.
  PlaybackSessionState shuffled(Random random) => copyWith(
    entries: [
      ...entries.take(cursor + 1),
      ...entries.sublist(cursor + 1)..shuffle(random),
    ],
    shuffle: true,
  );

  /// Restores the order without shuffle, keeping the current occurrence.
  PlaybackSessionState unshuffled() {
    final current = currentEntry?.id;
    return copyWith(
      entries: orderedEntries,
      shuffle: false,
      cursor: orderedEntries.indexWhere((entry) => entry.id == current),
    );
  }
}
