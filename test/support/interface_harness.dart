import 'dart:async';
import 'dart:math';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_riverpod/misc.dart' show Override;
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:musixflow/app/app.dart';
import 'package:musixflow/app/audio_engine_provider.dart';
import 'package:musixflow/app/persistence.dart';
import 'package:musixflow/app/preferences.dart';
import 'package:musixflow/app/storage_availability_provider.dart';
import 'package:musixflow/core/audio/audio_engine.dart';
import 'package:musixflow/core/audio/system_controls.dart';
import 'package:musixflow/core/music/music_models.dart';
import 'package:musixflow/core/storage/storage_availability.dart';
import 'package:musixflow/features/library/application/library_controller.dart';
import 'package:musixflow/features/playback/application/playback_controller.dart';
import 'package:musixflow/features/playback/application/playback_session_controller.dart';

import 'fake_audio_engine.dart';
import 'library_fixture.dart';

class InterfaceAudioEngine extends FakeAudioEngine
    implements AudioEngineCompletionEvents, AudioEngineSystemControls {
  InterfaceAudioEngine() {
    onOpen = (source) async {
      intent.update(false);
      positionState.update(Duration.zero);
      final track = sampleTracks
          .where((track) => track.source == source)
          .firstOrNull;
      durationState.update(Duration(seconds: track?.seconds ?? 30));
    };
    onPlay = () async => intent.update(true);
    onPause = () async => intent.update(false);
    onSeek = (position) async => positionState.update(position);
  }

  final _completed = StreamController<void>.broadcast();
  @override
  Stream<void> get completed => _completed.stream;
  void completeTrack() {
    intent.update(false);
    _completed.add(null);
  }

  final _systemCommands = StreamController<SystemCommand>.broadcast();
  @override
  Stream<SystemCommand> get systemCommands => _systemCommands.stream;

  /// What the system was asked to show, oldest first.
  final shown = <NowPlaying?>[];
  @override
  Future<void> showNowPlaying(NowPlaying? nowPlaying) async =>
      shown.add(nowPlaying);

  /// Applies play, pause, and toggle first, as the real engine does.
  void sendSystemCommand(SystemCommand command) {
    if (command == SystemCommand.play) intent.update(true);
    if (command == SystemCommand.pause) intent.update(false);
    if (command == SystemCommand.togglePlay) intent.update(!intent.value);
    _systemCommands.add(command);
  }

  @override
  Future<void> dispose() async {
    await _completed.close();
    await _systemCommands.close();
    await super.dispose();
  }
}

ProviderContainer interfaceContainer({
  InterfaceAudioEngine? engine,
  List<Track>? tracks,
  Stream<StorageVolumeStatus>? storageEvents,
  List<Override> overrides = const [],
}) => ProviderContainer(
  overrides: [
    ...overrides,
    if (storageEvents != null)
      storageEventsProvider.overrideWithValue(storageEvents),
    libraryTracksProvider.overrideWithValue(tracks ?? sampleTracks),
    shuffleRandomProvider.overrideWithValue(Random(7)),
    audioEngineFactoryProvider.overrideWithValue(
      () => engine ?? InterfaceAudioEngine(),
    ),
  ],
);

/// Reports a fixed [status] instead of storing anything.
class FixedPersistence extends PersistenceController {
  FixedPersistence(this._initial);
  final PersistenceStatus _initial;

  set status(PersistenceStatus status) => state = status;

  @override
  PersistenceStatus build() => _initial;
}

Future<ProviderContainer> mountInterface(
  WidgetTester tester, {
  String language = 'es',
  List<Track>? tracks,
  InterfaceAudioEngine? engine,
  Stream<StorageVolumeStatus>? storageEvents,
  List<Override> overrides = const [],
  LibraryLayout layout = LibraryLayout.list,
}) async {
  tester.view.physicalSize = const Size(430, 932);
  tester.view.devicePixelRatio = 1;
  addTearDown(tester.view.reset);
  final container = interfaceContainer(
    tracks: tracks,
    engine: engine,
    storageEvents: storageEvents,
    overrides: overrides,
  );
  container.read(preferencesProvider.notifier)
    ..setLanguage(language)
    ..setLibraryLayout(layout);
  addTearDown(container.dispose);
  await tester.pumpWidget(
    UncontrolledProviderScope(container: container, child: const App()),
  );
  await tester.pumpAndSettle();
  return container;
}

Future<ProviderContainer> mountAdaptiveInterface(
  WidgetTester tester, {
  required Size size,
  required double scale,
  required String language,
  required ThemeMode theme,
  List<Track> tracks = const [],
  List<Override> overrides = const [],
}) async {
  tester.view.physicalSize = size;
  tester.view.devicePixelRatio = 1;
  tester.view.padding = const FakeViewPadding(top: 24, bottom: 24);
  addTearDown(tester.view.reset);
  final container = interfaceContainer(tracks: tracks, overrides: overrides);
  addTearDown(container.dispose);
  container.read(preferencesProvider.notifier)
    ..setLanguage(language)
    ..setTheme(theme)
    ..setLibraryLayout(LibraryLayout.list);
  await tester.pumpWidget(
    UncontrolledProviderScope(
      container: container,
      child: MediaQuery.fromView(
        view: tester.view,
        child: Builder(
          builder: (context) => MediaQuery(
            data: MediaQuery.of(context)
                .copyWith(textScaler: TextScaler.linear(scale)),
            child: const App(),
          ),
        ),
      ),
    ),
  );
  await tester.pumpAndSettle();
  return container;
}

Future<void> tapVisible(WidgetTester tester, Finder finder) async {
  if (finder.evaluate().isEmpty) {
    await tester.scrollUntilVisible(
      finder,
      200,
      scrollable: find
          .byElementPredicate(
            (element) =>
                element.widget is Scrollable &&
                (element.widget as Scrollable).axisDirection ==
                    AxisDirection.down &&
                element.findAncestorWidgetOfExactType<NavigationRail>() == null,
          )
          .first,
      maxScrolls: 40,
    );
  }
  await tester.ensureVisible(finder);
  await tester.pumpAndSettle();
  await tester.tap(finder);
  await tester.pumpAndSettle();
}

Future<void> back(WidgetTester tester) async {
  final minimize = find.byKey(const ValueKey('minimize-player'));
  await tester.tap(
    minimize.evaluate().isEmpty ? find.byType(BackButton) : minimize,
  );
  await tester.pumpAndSettle();
}

Future<void> waitForSource(ProviderContainer container, Uri? source) async {
  final done = Completer<void>();
  final subscription = container.listen(playbackControllerProvider, (_, next) {
    if (next.source == source && !next.isOpening && !done.isCompleted) {
      done.complete();
    }
  }, fireImmediately: true);
  try {
    await done.future;
    await container.pump();
  } finally {
    subscription.close();
  }
}
