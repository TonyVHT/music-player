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

final preferencesProvider =
    NotifierProvider<PreferencesController, Preferences>(
      PreferencesController.new,
    );

class PreferencesController extends Notifier<Preferences> {
  @override
  Preferences build() => const Preferences();
  void language(String language) => state = state.copyWith(language: language);
  void theme(ThemeMode theme) => state = state.copyWith(theme: theme);
  void libraryLayout(LibraryLayout value) =>
      state = state.copyWith(libraryLayout: value);
}
