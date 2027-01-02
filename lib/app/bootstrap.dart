import 'dart:io';

import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:path_provider/path_provider.dart';

import '../core/artwork/android_artwork_source.dart';
import '../core/audio/android_audio_outputs.dart';
import '../core/database/app_database.dart';
import '../core/music/android_track_sharer.dart';
import '../core/storage/android_storage_events.dart';
import '../features/equalizer/data/repositories/drift_equalizer_repository.dart';
import '../features/library/application/cover_chooser.dart';
import '../features/library/application/library_scan_controller.dart';
import '../features/library/data/android_cover_picker.dart';
import '../features/library/data/android_music_source.dart';
import '../features/library/data/repositories/drift_cover_image_repository.dart';
import '../features/library/data/repositories/drift_library_repository.dart';
import '../features/library/data/repositories/drift_track_scan_repository.dart';
import '../features/playback/data/repositories/drift_playback_session_repository.dart';
import 'artwork_provider.dart';
import 'audio_engine_provider.dart';
import 'drift_preferences_repository.dart';
import 'error_reporting.dart';
import 'licenses.dart';
import 'persistence.dart';
import 'preferences.dart';
import 'storage_availability_provider.dart';
import 'track_sharer_provider.dart';

/// Covers share the memory limit of `NFR-03` with the rest of the app.
const _artworkCacheBytes = 48 * 1024 * 1024;

Future<void> bootstrap(Widget Function() createApp) async {
  WidgetsFlutterBinding.ensureInitialized();
  registerAppLicenses();
  PaintingBinding.instance.imageCache.maximumSizeBytes = _artworkCacheBytes;
  final repositories = driftRepositories(AppDatabase.open(_databaseFile));

  runApp(
    ProviderScope(
      overrides: [
        repositoriesProvider.overrideWithValue(repositories),
        savedPreferencesProvider.overrideWithValue(
          await _loadPreferences(repositories.preferences),
        ),
        if (!kIsWeb && defaultTargetPlatform == TargetPlatform.android) ...[
          storageEventsProvider.overrideWithValue(
            const AndroidStorageEvents().watch(),
          ),
          audioDisconnectionsProvider.overrideWithValue(
            const AndroidAudioOutputs().watchDisconnections(),
          ),
          musicSourceProvider.overrideWithValue(const AndroidMusicSource()),
          artworkSourceProvider.overrideWithValue(const AndroidArtworkSource()),
          coverPickerProvider.overrideWithValue(const AndroidCoverPicker()),
          trackSharerProvider.overrideWithValue(const AndroidTrackSharer()),
        ],
      ],
      child: createApp(),
    ),
  );
}

AppRepositories driftRepositories(AppDatabase database) => (
  library: DriftLibraryRepository(database),
  coverImages: DriftCoverImageRepository(database),
  trackScan: DriftTrackScanRepository(database),
  playback: DriftPlaybackSessionRepository(database),
  equalizer: DriftEqualizerRepository(database),
  preferences: DriftPreferencesRepository(database),
);

/// The support directory is private to the app and hidden from iOS Files.
Future<File> _databaseFile() async {
  final directory = await getApplicationSupportDirectory();
  return File('${directory.path}/musixflow.sqlite');
}

/// The first frame uses the defaults if this fails. [PersistenceController]
/// reads them again and, if they are unreadable, writes nothing over them.
Future<Preferences> _loadPreferences(PreferencesRepository repository) async {
  try {
    return await repository.load();
  } catch (error, stack) {
    reportError(error, stack, 'while loading preferences');
    return const Preferences();
  }
}
