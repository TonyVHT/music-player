import 'dart:async';

import 'package:flutter_riverpod/misc.dart' show Override;
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:musixflow/app/audio_engine_provider.dart';
import 'package:musixflow/app/navigation.dart';
import 'package:musixflow/app/persistence.dart';
import 'package:musixflow/app/preferences.dart';
import 'package:musixflow/core/audio/audio_probe.dart';
import 'package:musixflow/core/music/music_models.dart';
import 'package:musixflow/features/equalizer/domain/equalizer_repository.dart';
import 'package:musixflow/features/equalizer/domain/equalizer_state.dart';
import 'package:musixflow/features/home/presentation/home_screen.dart';
import 'package:musixflow/features/library/application/library_scan_controller.dart';
import 'package:musixflow/features/library/domain/library_repository.dart';
import 'package:musixflow/features/library/domain/music_source.dart';
import 'package:musixflow/features/library/domain/track_scan_repository.dart';
import 'package:musixflow/features/library/presentation/import_screen.dart';
import 'package:musixflow/features/playback/domain/playback_session_repository.dart';
import 'package:musixflow/features/playback/presentation/player_screen.dart';
import 'package:musixflow/l10n/generated/app_localizations.dart';

import '../support/fake_audio_probe.dart';
import '../support/fake_cover_images.dart';
import '../support/fake_music_source.dart';
import '../support/interface_harness.dart';
import '../support/library_fixture.dart';

final _l = lookupAppLocalizations(const Locale('es'));

void main() {
  late FakeMusicSource source;
  late _Storage storage;
  setUp(() {
    source = FakeMusicSource(
      files: {
        'phone': [discovered(1), discovered(2)],
      },
    );
    storage = _Storage();
  });
  List<Override> overrides() => [
    musicSourceProvider.overrideWithValue(source),
    audioProbeFactoryProvider.overrideWithValue(FakeAudioProbe.new),
    repositoriesProvider.overrideWithValue((
      library: storage,
      coverImages: FakeCoverImages(),
      trackScan: storage,
      playback: storage,
      equalizer: _EqualizerStorage(),
      preferences: _PreferencesStorage(),
    )),
  ];

  Finder key(String value) => find.byKey(ValueKey(value));

  testWidgets('an empty library is filled by scanning the device', (
    tester,
  ) async {
    source
      ..access = MusicAccess.denied
      ..accessAfterRequest = MusicAccess.granted;
    final gate = Completer<void>();
    source.onPage = () => gate.future;
    storage.scannedTracks = sampleTracks.take(2).toList();
    await mountInterface(tester, overrides: overrides());

    await tapVisible(tester, find.text(_l.importMusic));
    expect(find.text(_l.scanExplanation), findsOneWidget);
    expect(source.requestCount, 0);
    await tester.tap(key('start-scan'));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 100));
    expect(find.text(_l.scanning), findsOneWidget);
    expect(find.byType(LinearProgressIndicator), findsWidgets);

    gate.complete();
    await tester.pumpAndSettle();
    expect(find.byType(ImportScreen), findsNothing);
    expect(find.text('Biblioteca actualizada · 2 nuevas'), findsOneWidget);
    expect(find.text(sampleTracks.first.title), findsOneWidget);

    // The next scan starts over instead of showing the last result.
    await tapVisible(tester, key('library-add'));
    expect(find.text(_l.scanExplanation), findsOneWidget);
  });

  for (final leaves in [false, true]) {
    testWidgets('the result is shown outside the scan screen, left: $leaves', (
      tester,
    ) async {
      final gate = Completer<void>();
      storage
        ..scannedTracks = sampleTracks.take(2).toList()
        ..skippedCount = 1;
      await mountInterface(tester, overrides: overrides());
      await tapVisible(tester, find.text(_l.importMusic));
      source.onPage = () => gate.future;
      await tester.tap(key('start-scan'));
      await tester.pump();
      final navigator = tester.state<NavigatorState>(
        find.byType(Navigator).first,
      );
      if (leaves) {
        navigator.pop();
      } else {
        unawaited(navigator.pushNamed(playerRoute));
      }
      await tester.pump();
      await tester.pump(const Duration(seconds: 1));

      gate.complete();
      await tester.pumpAndSettle();
      expect(
        find.descendant(
          of: find.byType(leaves ? HomeScreen : PlayerScreen),
          matching: find.text(
            'Biblioteca actualizada · 2 nuevas · 1 archivo no compatible',
          ),
        ),
        findsOneWidget,
      );
      expect(find.byType(ImportScreen, skipOffstage: false), findsNothing);
    });
  }

  testWidgets('an empty result is shown after leaving the scan screen', (
    tester,
  ) async {
    final gate = Completer<void>();
    source.onPage = () => gate.future;
    storage.skippedCount = 2;
    await mountInterface(tester, overrides: overrides());
    await tapVisible(tester, find.text(_l.importMusic));
    await tester.tap(key('start-scan'));
    await tester.pump();
    tester.state<NavigatorState>(find.byType(Navigator).first).pop();
    await tester.pump();

    // The screen can still be closing when the scan ends.
    gate.complete();
    await tester.pumpAndSettle();
    expect(
      find.text('${_l.scanFoundNothing} · 2 archivos no compatibles'),
      findsOneWidget,
    );
  });

  for (final (failure, message) in [
    (MusicSourceFailure.unavailable, _l.scanFailed),
    (MusicSourceFailure.accessDenied, _l.musicAccessNeeded),
  ]) {
    testWidgets('$failure is shown after leaving the scan screen', (
      tester,
    ) async {
      final gate = Completer<void>();
      source.onPage = () => gate.future;
      await mountInterface(tester, overrides: overrides());
      await tapVisible(tester, find.text(_l.importMusic));
      await tester.tap(key('start-scan'));
      await tester.pump();
      tester.state<NavigatorState>(find.byType(Navigator).first).pop();
      await tester.pump();

      gate.completeError(failure);
      await tester.pumpAndSettle();
      expect(find.text(message), findsOneWidget);
    });
  }

  testWidgets('the result waits until an open form closes', (tester) async {
    final gate = Completer<void>();
    storage.scannedTracks = sampleTracks.take(2).toList();
    await mountInterface(tester, overrides: overrides());
    await tapVisible(tester, find.text(_l.importMusic));
    source.onPage = () => gate.future;
    await tester.tap(key('start-scan'));
    await tester.pump();
    tester.state<NavigatorState>(find.byType(Navigator).first).pop();
    await tester.pump();
    await tester.pump(const Duration(seconds: 1));
    await tapVisible(tester, key('nav-1'));
    await tapVisible(tester, find.text(_l.createPlaylist));
    await tester.enterText(find.byType(TextField).last, 'Nueva');

    gate.complete();
    await tester.pumpAndSettle();
    await tester.pump(const Duration(seconds: 5));
    final result = find.text('Biblioteca actualizada · 2 nuevas');
    expect(result, findsNothing);

    await tester.testTextInput.receiveAction(TextInputAction.done);
    await tester.pumpAndSettle();
    // A notice about the form itself comes first.
    for (var i = 0; i < 5 && result.evaluate().isEmpty; i++) {
      await tester.pump(const Duration(seconds: 1));
    }
    await tester.pumpAndSettle();
    expect(result, findsOneWidget);
    await tester.pump(const Duration(seconds: 4));
    await tester.pumpAndSettle();
    expect(result, findsNothing);
  });

  testWidgets('a scan without results suggests what to do', (tester) async {
    source.files['phone']!.clear();
    await mountInterface(tester, overrides: overrides());
    await tapVisible(tester, find.text(_l.importMusic));
    await tapVisible(tester, key('start-scan'));

    expect(find.text(_l.scanFoundNothing), findsOneWidget);
    expect(key('start-scan'), findsOneWidget);
  });

  testWidgets('unsupported files are mentioned in the result', (tester) async {
    storage.skippedCount = 2;
    await mountInterface(tester, overrides: overrides());
    await tapVisible(tester, find.text(_l.importMusic));
    await tapVisible(tester, key('start-scan'));
    expect(
      find.text('2 archivos no compatibles. ${_l.scanFoundNothingBody}'),
      findsOneWidget,
    );

    storage
      ..skippedCount = 1
      ..scannedTracks = sampleTracks.take(2).toList();
    await tapVisible(tester, key('start-scan'));
    expect(
      find.text('Biblioteca actualizada · 2 nuevas · 1 archivo no compatible'),
      findsOneWidget,
    );
  });

  testWidgets('a running scan can be canceled', (tester) async {
    final gate = Completer<void>();
    source.onPage = () => gate.future;
    await mountInterface(tester, overrides: overrides());
    await tapVisible(tester, find.text(_l.importMusic));
    await tester.tap(key('start-scan'));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 100));

    await tester.tap(key('cancel-scan'));
    gate.complete();
    await tester.pumpAndSettle();

    expect(find.text(_l.scanExplanation), findsOneWidget);
    expect(storage.commitCount, 0);
  });

  testWidgets('denied, blocked, and failed scans offer a way forward', (
    tester,
  ) async {
    source.access = MusicAccess.denied;
    await mountInterface(tester, overrides: overrides());
    await tapVisible(tester, find.text(_l.importMusic));
    await tapVisible(tester, key('start-scan'));
    expect(find.text(_l.musicAccessNeededBody), findsOneWidget);
    expect(key('open-access-settings'), findsOneWidget);

    source.accessAfterRequest = MusicAccess.blocked;
    await tapVisible(tester, find.text(_l.allowAccess));
    expect(find.text(_l.musicAccessBlockedBody), findsOneWidget);
    expect(key('start-scan'), findsNothing);
    await tapVisible(tester, key('open-access-settings'));
    expect(source.settingsCount, 1);

    // Returning from the settings continues the scan by itself.
    source
      ..access = MusicAccess.granted
      ..accessAfterRequest = null
      ..failure = MusicSourceFailure.unavailable;
    tester.binding
      ..handleAppLifecycleStateChanged(AppLifecycleState.inactive)
      ..handleAppLifecycleStateChanged(AppLifecycleState.resumed);
    await tester.pumpAndSettle();
    expect(find.text(_l.scanFailedBody), findsOneWidget);
    expect(find.text(_l.retry), findsOneWidget);
  });

  testWidgets('lost access is explained above the saved library', (
    tester,
  ) async {
    source.access = MusicAccess.blocked;
    storage.scannedTracks = sampleTracks;
    storage
      ..isScanned = true
      ..useDeviceSources();
    await mountInterface(tester, overrides: overrides());
    expect(find.text(_l.musicAccessLost), findsOneWidget);
    expect(find.text(_l.unavailable), findsWidgets);

    await tapVisible(tester, key('toggle-library-layout'));
    expect(find.text(_l.libraryUnavailable), findsWidgets);

    await tapVisible(tester, key('restore-music-access'));
    expect(find.byType(ImportScreen), findsOneWidget);
    expect(find.text(_l.musicAccessBlockedBody), findsOneWidget);
  });

  testWidgets('songs without tags use localized labels', (tester) async {
    storage
      ..isScanned = true
      ..scannedTracks = const [Track('1', 'Concert', '', '', '', 60, 0)];
    await mountInterface(tester, overrides: overrides());

    expect(find.textContaining(_l.unknownArtist), findsOneWidget);
    await tapVisible(tester, find.text(_l.genres));
    await tapVisible(tester, find.text(_l.otherGenre));
    expect(find.text(_l.otherGenre), findsWidgets);
    expect(find.text('Concert'), findsOneWidget);
  });

  for (final (size, scale) in [
    (const Size(320, 640), 2.0),
    (const Size(568, 320), 1.0),
    (const Size(430, 932), 1.3),
  ]) {
    for (final access in [MusicAccess.granted, MusicAccess.denied]) {
      testWidgets('scan states fit $size at $scale with $access', (
        tester,
      ) async {
        source.access = access;
        storage.scannedTracks = sampleTracks;
        await mountAdaptiveInterface(
          tester,
          size: size,
          scale: scale,
          language: 'es',
          theme: ThemeMode.dark,
          overrides: overrides(),
        );
        await tapVisible(tester, find.text(_l.importMusic));
        await tapVisible(tester, key('start-scan'));

        expect(
          access == MusicAccess.granted
              ? find.textContaining(_l.libraryUpdated)
              : find.text(_l.musicAccessNeeded),
          findsOneWidget,
        );
        expect(tester.takeException(), isNull);
      });
    }
  }
}

/// Returns [scannedTracks] once a scan was committed.
class _Storage
    implements
        LibraryRepository,
        TrackScanRepository,
        PlaybackSessionRepository {
  List<Track> scannedTracks = const [];
  bool isScanned = false;
  int commitCount = 0, skippedCount = 0;

  void useDeviceSources() => scannedTracks = [
    for (final (index, track) in scannedTracks.indexed)
      Track(
        track.id,
        track.title,
        track.artist,
        track.album,
        track.genre,
        track.seconds,
        track.art,
        source: discovered(index).source,
      ),
  ];

  @override
  Future<List<Track>> loadTracks() async =>
      isScanned ? scannedTracks : const [];
  @override
  Future<LibraryCollections> loadCollections() async =>
      const LibraryCollections();
  @override
  Future<void> saveCollections(
    LibraryCollections next, {
    required LibraryCollections previous,
  }) async {}

  @override
  Future<void> begin() async {}
  @override
  Future<Map<String, AudioFormat>> knownFormats(
    String volumeId,
    List<DiscoveredTrack> tracks,
  ) async => const {};
  @override
  Future<void> stage(
    String volumeId,
    List<DiscoveredTrack> tracks,
    Map<String, AudioFormat> formats,
  ) async {}
  @override
  Future<TrackScanSummary> commit(List<ScannedVolume> volumes) async {
    commitCount++;
    isScanned = true;
    return TrackScanSummary(
      added: scannedTracks.length,
      removed: 0,
      skipped: skippedCount,
    );
  }

  @override
  Future<SavedPlaybackSession> load() async => const SavedPlaybackSession();
  @override
  Future<void> save(
    SavedPlaybackSession next, {
    required SavedPlaybackSession previous,
  }) async {}
}

class _EqualizerStorage implements EqualizerRepository {
  @override
  Future<EqualizerState?> load() async => null;
  @override
  Future<void> save(EqualizerState next, {EqualizerState? previous}) async {}
}

class _PreferencesStorage implements PreferencesRepository {
  @override
  Future<Preferences> load() async => const Preferences(language: 'es');
  @override
  Future<void> save(Preferences preferences) async {}
}
