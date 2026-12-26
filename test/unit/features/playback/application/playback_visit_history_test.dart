import 'package:flutter_test/flutter_test.dart';
import 'package:musixflow/features/playback/application/playback_session_controller.dart';

import '../../../../support/interface_harness.dart';
import '../../../../support/library_fixture.dart';

void main() {
  testWidgets('ordered Previous follows the queue after an explicit jump', (
    tester,
  ) async {
    final container = interfaceContainer();
    addTearDown(container.dispose);
    final playback = container.read(playbackProvider.notifier);
    playback.open(sampleTracks, sampleTracks.first);
    await tester.pump();
    playback.selectQueue(5);
    await tester.pump();
    expect(playback.previewAdjacent(-1)?.id, 't5');
    playback.skip(-1);
    await tester.pump();
    expect(container.read(playbackProvider).current?.id, 't5');
    expect(container.read(playbackProvider).playing, isTrue);
  });

  testWidgets(
    'shuffled Previous follows accepted selections instead of queue neighbors',
    (tester) async {
      final container = interfaceContainer();
      addTearDown(container.dispose);
      final playback = container.read(playbackProvider.notifier);
      playback.open(sampleTracks, sampleTracks.first);
      await tester.pump();
      playback.toggleShuffle();
      playback.selectQueue(
        container.read(playbackProvider).queue.indexOf('t7'),
      );
      await tester.pump();
      playback.selectQueue(
        container.read(playbackProvider).queue.indexOf('t4'),
      );
      await tester.pump();
      expect(playback.previewAdjacent(-1)?.id, 't7');
      playback.skip(-1, restartCurrent: false);
      await tester.pump();
      expect(container.read(playbackProvider).current?.id, 't7');
      expect(playback.previewAdjacent(-1)?.id, 't1');
      playback.skip(-1, restartCurrent: false);
      await tester.pump();
      expect(container.read(playbackProvider).current?.id, 't1');
      expect(container.read(playbackProvider).hasPrevious, isFalse);
    },
  );

  testWidgets(
    'shuffled Previous preserves duplicate occurrence identity across reorder',
    (tester) async {
      final container = interfaceContainer();
      addTearDown(container.dispose);
      final playback = container.read(playbackProvider.notifier);
      playback.open([
        sampleTracks.first,
        sampleTracks.first,
        sampleTracks[1],
      ], sampleTracks.first);
      await tester.pump();
      final first = container.read(playbackProvider).currentEntry!.id;
      playback.selectQueue(1);
      await tester.pump();
      final second = container.read(playbackProvider).currentEntry!.id;
      playback.toggleShuffle();
      playback.moveQueue(0, 2);
      playback.skip(-1, restartCurrent: false);
      await tester.pump();
      expect(container.read(playbackProvider).currentEntry?.id, first);
      expect(container.read(playbackProvider).currentEntry?.id, isNot(second));
    },
  );

  testWidgets('removing a visited occurrence prunes that history target', (
    tester,
  ) async {
    final container = interfaceContainer();
    addTearDown(container.dispose);
    final playback = container.read(playbackProvider.notifier);
    playback.open(sampleTracks, sampleTracks.first);
    await tester.pump();
    playback.selectQueue(2);
    await tester.pump();
    playback.selectQueue(6);
    await tester.pump();
    playback.toggleShuffle();
    playback.removeQueue(container.read(playbackProvider).queue.indexOf('t3'));
    await tester.pump();
    expect(playback.previewAdjacent(-1)?.id, 't1');
    playback.skip(-1, restartCurrent: false);
    await tester.pump();
    expect(container.read(playbackProvider).current?.id, 't1');
  });
}
