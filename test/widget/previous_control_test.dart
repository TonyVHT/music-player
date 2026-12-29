import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:musixflow/core/audio/audio_engine_failure.dart';
import 'package:musixflow/features/playback/application/playback_progress.dart';
import 'package:musixflow/features/playback/application/playback_session_controller.dart';
import 'package:musixflow/features/playback/presentation/playback_widgets.dart';
import 'package:musixflow/l10n/generated/app_localizations.dart';

import '../support/interface_harness.dart';
import '../support/library_fixture.dart';

void main() {
  WidgetController.hitTestWarningShouldBeFatal = true;
  for (final language in ['en', 'es']) {
    for (final playing in [false, true]) {
      testWidgets(
        'Previous restarts the first song throughout its opening seconds in $language, playing=$playing',
        (tester) async {
          final engine = InterfaceAudioEngine();
          final container = await mountInterface(
            tester,
            language: language,
            engine: engine,
          );
          final playback = container.read(playbackProvider.notifier);
          playback.open(sampleTracks.take(2), sampleTracks.first);
          await tester.pumpAndSettle();
          if (!playing) {
            playback.togglePlay();
            await tester.pumpAndSettle();
          }
          await tapVisible(
            tester,
            find.descendant(
              of: find.byType(MiniPlayer),
              matching: find.byType(ListTile),
            ),
          );
          final previous = find.byKey(const ValueKey('player-previous'));
          final l = lookupAppLocalizations(Locale(language));
          final entry = container.read(playbackProvider).currentEntry!.id;
          for (final seconds in [0, 1, 3, 4]) {
            playback.seek(seconds);
            await tester.pumpAndSettle();
            expect(tester.widget<IconButton>(previous).onPressed, isNotNull);
            expect(tester.widget<IconButton>(previous).tooltip, l.previous);
            await tapVisible(tester, previous);
            expect(container.read(playbackPositionProvider), 0);
            expect(container.read(playbackProvider).currentEntry?.id, entry);
            expect(container.read(playbackProvider).playing, playing);
            expect(engine.openedSources, hasLength(1));
          }
          engine.emitFailure(AudioEngineFailure.outputUnavailable);
          await tester.pumpAndSettle();
          expect(tester.widget<IconButton>(previous).onPressed, isNull);
        },
      );
    }
  }
}
