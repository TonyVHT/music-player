import 'dart:async';

import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:musixflow/core/music/music_models.dart';
import 'package:musixflow/core/storage/storage_availability.dart';
import 'package:musixflow/features/playback/application/playback_session_controller.dart';
import 'package:musixflow/features/playback/presentation/playback_widgets.dart';
import 'package:musixflow/l10n/generated/app_localizations.dart';

import '../support/interface_harness.dart';
import '../support/library_fixture.dart';

Future<void> _expandPlayer(WidgetTester tester) => tapVisible(
  tester,
  find.descendant(of: find.byType(MiniPlayer), matching: find.byType(ListTile)),
);

void main() {
  WidgetController.hitTestWarningShouldBeFatal = true;
  for (final language in ['en', 'es']) {
    testWidgets(
      'shuffled Previous button returns to the actually visited song in $language',
      (tester) async {
        final engine = InterfaceAudioEngine();
        final container = await mountInterface(
          tester,
          language: language,
          engine: engine,
        );
        final playback = container.read(playbackProvider.notifier);
        playback.open(sampleTracks, sampleTracks.first);
        await tester.pumpAndSettle();
        playback.toggleShuffle();
        playback.selectQueue(
          container.read(playbackProvider).queue.indexOf('t7'),
        );
        await tester.pumpAndSettle();
        await _expandPlayer(tester);
        await tapVisible(tester, find.byKey(const ValueKey('player-previous')));
        expect(container.read(playbackProvider).current?.id, 't1');
        expect(container.read(playbackProvider).playing, isTrue);
        expect(engine.openedSources.last, sampleTracks.first.source);
      },
    );

    testWidgets(
      'Next remains usable after active SD removal in a mixed queue in $language',
      (tester) async {
        final events = StreamController<StorageVolumeStatus>.broadcast();
        addTearDown(events.close);
        final card = Track(
          'card',
          'Card song',
          '',
          '',
          '',
          60,
          0,
          source: Uri.file('/storage/CARD/song.flac'),
          storageVolumeId: 'card',
        );
        final tracks = [card, sampleTracks.first];
        final engine = InterfaceAudioEngine();
        final container = await mountInterface(
          tester,
          language: language,
          engine: engine,
          tracks: tracks,
          storageEvents: events.stream,
        );
        final playback = container.read(playbackProvider.notifier);
        playback.open(tracks, card);
        await tester.pumpAndSettle();
        events.add(const StorageVolumeStatus(id: 'card', available: false));
        await tester.pumpAndSettle();
        await _expandPlayer(tester);
        final next = find.byKey(const ValueKey('player-next'));
        expect(tester.widget<IconButton>(next).onPressed, isNotNull);
        await tapVisible(tester, next);
        expect(container.read(playbackProvider).current?.id, tracks.last.id);
        expect(container.read(playbackProvider).playing, isFalse);
        expect(container.read(playbackProvider).failure, isNull);
        expect(engine.openedSources, [card.source, tracks.last.source]);
      },
    );

    testWidgets(
      'SD access loss shows a localized recoverable error and requires explicit retry in $language',
      (tester) async {
        final events = StreamController<StorageVolumeStatus>.broadcast();
        addTearDown(events.close);
        final card = Track(
          'card',
          'Card song',
          'Artist',
          'Album',
          '',
          30,
          0,
          source: Uri.file('/storage/CARD/a.flac'),
          storageVolumeId: 'card',
        );
        final engine = InterfaceAudioEngine();
        final container = await mountInterface(
          tester,
          language: language,
          engine: engine,
          tracks: [card],
          storageEvents: events.stream,
        );
        final playback = container.read(playbackProvider.notifier);
        final l = lookupAppLocalizations(Locale(language));
        playback.open([card], card);
        await tester.pumpAndSettle();
        events.add(
          StorageVolumeStatus(
            id: 'card',
            available: false,
            root: Uri.file('/storage/CARD'),
          ),
        );
        await tester.pumpAndSettle();
        expect(
          tester
              .widget<IconButton>(find.byKey(const ValueKey('mini-play')))
              .onPressed,
          isNull,
        );
        expect(find.byIcon(Icons.music_off_outlined), findsOneWidget);
        await _expandPlayer(tester);
        expect(find.text(l.storageUnavailable), findsOneWidget);
        events.add(
          StorageVolumeStatus(
            id: 'card',
            available: true,
            root: Uri.file('/storage/CARD'),
          ),
        );
        await tester.pumpAndSettle();
        expect(container.read(playbackProvider).playing, isFalse);
        expect(find.text(l.storageUnavailable), findsOneWidget);
        await tapVisible(tester, find.text(l.retry));
        expect(container.read(playbackProvider).playing, isTrue);
        expect(container.read(playbackProvider).queue, ['card']);
        expect(engine.openedSources, hasLength(2));
      },
    );
  }
}
