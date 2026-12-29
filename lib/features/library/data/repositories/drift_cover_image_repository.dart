import 'dart:typed_data';

import '../../../../core/database/app_database.dart';
import '../../domain/cover_images.dart';

class DriftCoverImageRepository implements CoverImageRepository {
  const DriftCoverImageRepository(this._database);
  final AppDatabase _database;

  @override
  Future<int> add(Uint8List jpeg) => _database
      .into(_database.coverImages)
      .insert(CoverImagesCompanion.insert(jpeg: jpeg));

  @override
  Future<Uint8List?> load(int id) => _database.coverImage(id).getSingleOrNull();
}
