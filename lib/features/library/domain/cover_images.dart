import 'dart:typed_data';

/// The image could not be opened or is not one the system can read.
class CoverImageFailure implements Exception {
  const CoverImageFailure();
}

/// Lets the Listener pick one of their images without a storage permission.
abstract interface class CoverPicker {
  /// A square, reduced copy as JPEG, or null when nothing was picked.
  /// Throws [CoverImageFailure].
  Future<Uint8List?> pick();
}

/// Images kept by the app for `ImageCover`. They never change once stored.
abstract interface class CoverImageRepository {
  /// Stores [jpeg] and returns its ID.
  Future<int> add(Uint8List jpeg);
  Future<Uint8List?> load(int id);
}
