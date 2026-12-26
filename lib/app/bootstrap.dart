import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../core/storage/android_storage_events.dart';
import 'licenses.dart';
import 'storage_availability_provider.dart';

void bootstrap(Widget Function() createApp) {
  WidgetsFlutterBinding.ensureInitialized();
  registerAppLicenses();

  runApp(
    ProviderScope(
      overrides: [
        if (!kIsWeb && defaultTargetPlatform == TargetPlatform.android)
          storageEventsProvider.overrideWithValue(
            const AndroidStorageEvents().watch(),
          ),
      ],
      child: createApp(),
    ),
  );
}
