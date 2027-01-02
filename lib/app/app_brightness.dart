import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart' show ThemeMode;

import 'preferences.dart';

/// The brightness of the app's theme, also outside the widget tree.
final appBrightnessProvider = Provider<Brightness>(
  (ref) => switch (ref.watch(preferencesProvider.select((p) => p.theme))) {
    ThemeMode.light => Brightness.light,
    ThemeMode.dark => Brightness.dark,
    ThemeMode.system => ref.watch(_systemBrightnessProvider),
  },
);

final _systemBrightnessProvider =
    NotifierProvider<_SystemBrightness, Brightness>(_SystemBrightness.new);

class _SystemBrightness extends Notifier<Brightness>
    with WidgetsBindingObserver {
  @override
  Brightness build() {
    final binding = WidgetsBinding.instance..addObserver(this);
    ref.onDispose(() => binding.removeObserver(this));
    return binding.platformDispatcher.platformBrightness;
  }

  @override
  void didChangePlatformBrightness() =>
      state = WidgetsBinding.instance.platformDispatcher.platformBrightness;
}
