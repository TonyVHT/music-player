import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../app/artwork_provider.dart';
import '../../../app/persistence.dart';
import '../../../core/music/cover.dart';
import '../domain/cover_images.dart';

/// Supplied by bootstrap on platforms with an image picker.
final coverPickerProvider = Provider<CoverPicker?>((ref) => null);

/// Null where the Listener's own images cannot be used.
final coverChooserProvider = Provider<CoverChooser?>((ref) {
  final picker = ref.watch(coverPickerProvider);
  final images = ref.watch(coverImagesProvider);
  // Nothing is written over stored data that could not be read.
  final isReadable = ref.watch(
    persistenceProvider.select((s) => s != PersistenceStatus.loadFailed),
  );
  return picker == null || images == null || !isReadable
      ? null
      : CoverChooser(picker, images);
});

class CoverChooser {
  const CoverChooser(this._picker, this._images);
  final CoverPicker _picker;
  final CoverImageRepository _images;

  /// Null when nothing was picked. Throws [CoverImageFailure].
  Future<ImageCover?> chooseImage() async {
    final jpeg = await _picker.pick();
    return jpeg == null ? null : ImageCover(await _images.add(jpeg));
  }
}
