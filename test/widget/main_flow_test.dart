import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:musixflow/features/equalizer/application/equalizer_controller.dart';
import 'package:musixflow/features/library/application/library_controller.dart';
import 'package:musixflow/features/playback/application/playback_session_controller.dart';
import 'package:musixflow/l10n/generated/app_localizations.dart';

import '../support/interface_harness.dart';

void main() {
  WidgetController.hitTestWarningShouldBeFatal = true;

  for (final language in ['en', 'es']) {
    testWidgets(
      'search, playback, queue, presets and playlists share a session in $language',
      (tester) async {
        final container = await mountInterface(tester, language: language);
        final l = lookupAppLocalizations(Locale(language));
        final search = find.byKey(const ValueKey('search-input'));
        await tapVisible(tester, search);
        await tester.enterText(search, 'orbita');
        await tester.testTextInput.receiveAction(TextInputAction.search);
        await tester.pumpAndSettle();
        expect(find.text('Órbita'), findsOneWidget);
        await tapVisible(tester, find.text('Órbita'));
        expect(container.read(playbackProvider).current?.id, 't4');
        expect(container.read(playbackProvider).playing, isTrue);
        await tapVisible(tester, find.byKey(const ValueKey('player-play')));
        expect(container.read(playbackProvider).playing, isFalse);
        await tapVisible(tester, find.byTooltip(l.addFavorite));
        expect(container.read(libraryProvider).favorites, contains('t4'));
        await tapVisible(tester, find.byKey(const ValueKey('open-queue')));
        expect(container.read(playbackProvider).queue, ['t4']);
        await back(tester);
        await tapVisible(tester, find.byKey(const ValueKey('player-more')));
        await tapVisible(
          tester,
          find.byKey(const ValueKey('option-equalizer')),
        );
        expect(
          tester
              .widget<SwitchListTile>(find.byKey(const ValueKey('eq-switch')))
              .onChanged,
          isNull,
        );
        expect(find.text(l.equalizerIntegrationPending), findsOneWidget);
        await tapVisible(tester, find.text(l.presets));
        await tapVisible(tester, find.text(l.electronicPreset));
        expect(container.read(equalizerProvider).preset, 'Electronic');
        await tapVisible(tester, find.text(l.flat));
        await back(tester);
        await tapVisible(
          tester,
          find.byTooltip(
            l.bandGainAdjustment('31 Hz', l.signedGainInDecibels('+', .5)),
          ),
        );
        expect(container.read(equalizerProvider).gains.first, .5);
        await tapVisible(tester, find.text(l.savePreset));
        await tester.enterText(
          find.byKey(const ValueKey('name-input')),
          'My sound',
        );
        await tester.testTextInput.receiveAction(TextInputAction.done);
        await tester.pumpAndSettle();
        expect(
          container.read(equalizerProvider).presets.single.name,
          'My sound',
        );
        await back(tester);
        await back(tester);
        await tapVisible(tester, find.byKey(const ValueKey('nav-1')));
        await tapVisible(tester, find.byKey(const ValueKey('create-playlist')));
        await tester.enterText(
          find.byKey(const ValueKey('name-input')),
          'Trip',
        );
        await tapVisible(tester, find.byKey(const ValueKey('save-name')));
        await tapVisible(tester, find.byKey(const ValueKey('add-songs')));
        await tapVisible(tester, find.byKey(const ValueKey('select-t1')));
        await tapVisible(
          tester,
          find.byKey(const ValueKey('confirm-add-songs')),
        );
        expect(container.read(libraryProvider).playlists.single.trackIds, [
          't1',
        ]);
        await back(tester);
        await tapVisible(tester, find.byKey(const ValueKey('nav-2')));
        expect(find.text('Órbita'), findsNWidgets(2));
        expect(container.read(playbackProvider).current?.id, 't4');
        expect(container.read(playbackProvider).playing, isFalse);
        expect(tester.takeException(), isNull);
      },
    );
  }
}
