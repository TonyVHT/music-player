import 'package:drift/isolate.dart' show DriftRemoteException;
import 'package:flutter/foundation.dart';
import 'package:sqlite3/common.dart' show SqliteException;

/// Reports a failure the Listener is informed about separately, if at all.
void reportError(Object error, StackTrace? stack, String context) =>
    FlutterError.reportError(
      FlutterErrorDetails(
        exception: _withoutStoredData(error),
        stack: stack,
        library: 'MusicXFlow',
        context: ErrorDescription(context),
      ),
    );

/// A database error quotes the statement's parameters, which hold song
/// metadata, file paths, and playlist names. Only its code is kept.
Object _withoutStoredData(Object error) => switch (error) {
  DriftRemoteException(:final remoteCause) => _withoutStoredData(remoteCause),
  SqliteException(:final extendedResultCode) =>
    'SqliteException($extendedResultCode)',
  _ => error,
};
