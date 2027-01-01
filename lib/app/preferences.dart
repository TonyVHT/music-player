import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart' show ThemeMode;

enum LibraryLayout { list, grid }

class Preferences {
  const Preferences({
    this.language = 'system',
    this.theme = ThemeMode.dark,
    this.libraryLayout = LibraryLayout.list,
  });
  final String language;
  final ThemeMode theme;
  final LibraryLayout libraryLayout;
  Preferences copyWith({
    String? language,
    ThemeMode? theme,
    LibraryLayout? libraryLayout,
  }) => Preferences(
    language: language ?? this.language,
    theme: theme ?? this.theme,
    libraryLayout: libraryLayout ?? this.libraryLayout,
  );

  Locale? get locale => language == 'system' ? null : Locale(language);
}

abstract interface class PreferencesRepository {
  /// The saved preferences, or the defaults on first launch.
  Future<Preferences> load();
  Future<void> save(Preferences preferences);
}

/// Loaded by bootstrap before the first frame, which needs theme and language.
final savedPreferencesProvider = Provider<Preferences>(
  (ref) => const Preferences(),
);
final preferencesProvider =
    NotifierProvider<PreferencesController, Preferences>(
      PreferencesController.new,
    );

class PreferencesController extends Notifier<Preferences> {
  @override
  Preferences build() => ref.watch(savedPreferencesProvider);

  void restore(Preferences saved) => state = saved;

  void setLanguage(String language) =>
      state = state.copyWith(language: language);
  void setTheme(ThemeMode theme) => state = state.copyWith(theme: theme);
  void setLibraryLayout(LibraryLayout layout) =>
      state = state.copyWith(libraryLayout: layout);
}
