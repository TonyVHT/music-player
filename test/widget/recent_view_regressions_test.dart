import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:musixflow/app/app.dart';
import 'package:musixflow/app/preferences.dart';
import 'package:musixflow/core/music/music_models.dart';
import 'package:musixflow/features/library/application/library_controller.dart';
import 'package:musixflow/features/library/presentation/group_detail_screen.dart';
import 'package:musixflow/features/playback/presentation/playback_widgets.dart';
import 'package:musixflow/l10n/generated/app_localizations.dart';

import '../support/interface_harness.dart';
import '../support/library_fixture.dart';

class _SeededLibrary extends LibraryController {
  _SeededLibrary(this.initial);
  final LibraryState initial;
  @override
  LibraryState build() => initial;
}

Future<void> _mountRecent(
  WidgetTester tester,
  String language,
  LibraryState initial,
) async {
  tester.view.physicalSize = const Size(430, 932);
  tester.view.devicePixelRatio = 1;
  addTearDown(tester.view.reset);
  final container = ProviderContainer(
    overrides: [libraryProvider.overrideWith(() => _SeededLibrary(initial))],
  );
  addTearDown(container.dispose);
  container.read(preferencesProvider.notifier).setLanguage(language);
  await tester.pumpWidget(
    UncontrolledProviderScope(container: container, child: const App()),
  );
  await tester.pumpAndSettle();
  await tapVisible(tester, find.byKey(const ValueKey('nav-3')));
}

List<String> _visibleTrackIds(WidgetTester tester) => tester
    .widgetList<TrackTile>(find.byType(TrackTile))
    .map((tile) => tile.track.id)
    .toList();

void main() {
  WidgetController.hitTestWarningShouldBeFatal = true;
  for (final language in ['en', 'es']) {
    testWidgets(
      'recent songs render in history order and survive tab switching in $language',
      (tester) async {
        final l = lookupAppLocalizations(Locale(language));
        await _mountRecent(
          tester,
          language,
          LibraryState(
            tracks: [sampleTracks.first, sampleTracks[2]],
            history: ['t3', 't1'],
            albumHistory: [sampleTracks[2].albumId, sampleTracks.first.albumId],
          ),
        );
        expect(_visibleTrackIds(tester), ['t3', 't1']);
        expect(find.text(l.emptyRecent), findsNothing);
        await tapVisible(tester, find.text(l.albums));
        expect(find.byType(AlbumTile), findsNWidgets(2));
        expect(find.byType(TrackTile), findsNothing);
        await tapVisible(tester, find.text(l.songs));
        expect(_visibleTrackIds(tester), ['t3', 't1']);
      },
    );

    testWidgets(
      'missing recent albums never fall back to song rows in $language',
      (tester) async {
        final l = lookupAppLocalizations(Locale(language));
        await _mountRecent(
          tester,
          language,
          LibraryState(
            tracks: [sampleTracks.first, sampleTracks[2]],
            history: ['t3', 't1'],
            albumHistory: const <AlbumId>[(name: 'missing', artist: 'missing')],
          ),
        );
        await tapVisible(tester, find.text(l.albums));
        expect(find.byType(AlbumTile), findsNothing);
        expect(find.byType(TrackTile), findsNothing);
        expect(find.text(l.emptyRecent), findsOneWidget);
        await tapVisible(tester, find.text(l.songs));
        expect(_visibleTrackIds(tester), ['t3', 't1']);
      },
    );

    testWidgets(
      'empty recent songs and albums show their empty state in $language',
      (tester) async {
        final l = lookupAppLocalizations(Locale(language));
        await _mountRecent(
          tester,
          language,
          LibraryState(tracks: sampleTracks),
        );
        expect(find.text(l.emptyRecent), findsOneWidget);
        expect(find.byType(TrackTile), findsNothing);
        await tapVisible(tester, find.text(l.albums));
        expect(find.text(l.emptyRecent), findsOneWidget);
        expect(find.byType(AlbumTile), findsNothing);
      },
    );
  }
}
