import 'dart:math';

import 'package:flutter_test/flutter_test.dart';
import 'package:musixflow/core/audio/audio_engine_failure.dart';
import 'package:musixflow/core/music/music_models.dart';
import 'package:musixflow/features/library/application/library_controller.dart';
import 'package:musixflow/features/playback/application/playback_session_controller.dart';

import '../../../../support/interface_harness.dart';
import '../../../../support/library_fixture.dart';

void main() {
  testWidgets(
    'a continuation that opens but fails during play leaves no queue or visit residue',
    (tester) async {
      final engine = InterfaceAudioEngine();
      final originalOpen = engine.onOpen!;
      final originalPlay = engine.onPlay!;
      engine.onOpen = (source) async {
        if (source == sampleTracks.first.source) {
          throw AudioEngineFailure.unsupportedFormat;
        }
        await originalOpen(source);
      };
      engine.onPlay = () async {
        if (engine.openedSources.last == sampleTracks[1].source) {
          engine.emitFailure(AudioEngineFailure.unsupportedFormat);
        } else {
          await originalPlay();
        }
      };
      final container = interfaceContainer(
        engine: engine,
        tracks: sampleTracks.take(3).toList(),
      );
      addTearDown(container.dispose);
      container
          .read(playbackProvider.notifier)
          .open(sampleTracks.take(1), sampleTracks.first);
      await tester.pump();
      final state = container.read(playbackProvider);
      expect(state.queue, ['t1', 't3']);
      expect(state.orderedEntries.map((entry) => entry.trackId), ['t1', 't3']);
      expect(state.current?.id, 't3');
      expect(state.playing, isTrue);
      expect(state.previousEntryIds, isEmpty);
      expect(container.read(libraryProvider).lastPlayedId, 't3');
    },
  );

  testWidgets(
    '2000 unavailable library sources never accumulate in the queue',
    (tester) async {
      final tracks = [
        for (var i = 0; i < 2000; i++)
          Track(
            't$i',
            'Track $i',
            'Artist',
            'Album',
            '',
            30,
            0,
            source: Uri.file('/storage/TEST-SD/music/$i.flac'),
          ),
      ];
      final engine = InterfaceAudioEngine();
      engine.onOpen = (_) async => throw AudioEngineFailure.sourceUnavailable;
      final container = interfaceContainer(engine: engine, tracks: tracks);
      addTearDown(container.dispose);
      var maximumQueueLength = 0;
      final subscription = container.listen(playbackProvider, (_, next) {
        maximumQueueLength = max(maximumQueueLength, next.entries.length);
      });
      addTearDown(subscription.close);
      final playback = container.read(playbackProvider.notifier);
      playback.open(tracks.take(1), tracks.first);
      final originalEntry = container.read(playbackProvider).currentEntry!.id;
      await tester.pump();
      final state = container.read(playbackProvider);
      expect(state.queue, [tracks.first.id]);
      expect(state.orderedEntries.single.id, originalEntry);
      expect(state.currentEntry?.id, originalEntry);
      expect(maximumQueueLength, lessThanOrEqualTo(2));
      expect(engine.openedSources, hasLength(2000));
      expect(state.failure, AudioEngineFailure.sourceUnavailable);
      expect(state.playing, isFalse);
      expect(container.read(libraryProvider).tracks, hasLength(2000));
    },
  );
}
