import 'package:flutter/services.dart';

import 'storage_availability.dart';

class AndroidStorageEvents {
  const AndroidStorageEvents();
  static const _channel = EventChannel('com.tonyvht.musixflow/storage');

  Stream<StorageVolumeStatus> watch() => _channel
      .receiveBroadcastStream()
      .map(_decode)
      .handleError((Object error, StackTrace stack) {
        final failure = switch (error) {
          PlatformException() ||
          MissingPluginException() => StorageMonitoringFailure.unavailable,
          FormatException() => StorageMonitoringFailure.invalidEvent,
          _ => null,
        };
        Error.throwWithStackTrace(failure ?? error, stack);
      });

  StorageVolumeStatus _decode(Object? value) {
    if (value case {'id': final String id, 'available': final bool available}) {
      final rootValue = value['root'];
      final root = rootValue is String ? Uri.tryParse(rootValue) : null;
      if (id.isNotEmpty && (rootValue == null || root?.scheme == 'file')) {
        return StorageVolumeStatus(id: id, available: available, root: root);
      }
    }
    throw const FormatException('Invalid storage availability event');
  }
}
