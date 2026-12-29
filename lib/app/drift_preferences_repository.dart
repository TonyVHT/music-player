import 'package:material_ui/material_ui.dart' show ThemeMode;

import '../core/database/app_database.dart';
import 'preferences.dart';

class DriftPreferencesRepository implements PreferencesRepository {
  const DriftPreferencesRepository(this._database);
  final AppDatabase _database;

  @override
  Future<Preferences> load() async {
    final row = await _database
        .select(_database.interfacePreferences)
        .getSingleOrNull();
    if (row == null) return const Preferences();
    return Preferences(
      language: row.language,
      theme: ThemeMode.values.byName(row.theme),
      libraryLayout: LibraryLayout.values.byName(row.libraryLayout),
    );
  }

  @override
  Future<void> save(Preferences preferences) => _database
      .into(_database.interfacePreferences)
      .insertOnConflictUpdate(
        InterfacePreferencesRow(
          id: 1,
          language: preferences.language,
          theme: preferences.theme.name,
          libraryLayout: preferences.libraryLayout.name,
        ),
      );
}
