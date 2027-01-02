import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../l10n/generated/app_localizations.dart';
import 'preferences.dart';

/// The texts in the language the app shows, also outside the widget tree.
final appLocalizationsProvider = Provider<AppLocalizations>((ref) {
  final chosen = ref.watch(preferencesProvider.select((p) => p.locale));
  return lookupAppLocalizations(
    basicLocaleListResolution(
      chosen == null ? ref.watch(_systemLocalesProvider) : [chosen],
      AppLocalizations.supportedLocales,
    ),
  );
});

final _systemLocalesProvider = NotifierProvider<_SystemLocales, List<Locale>>(
  _SystemLocales.new,
);

class _SystemLocales extends Notifier<List<Locale>>
    with WidgetsBindingObserver {
  @override
  List<Locale> build() {
    final binding = WidgetsBinding.instance..addObserver(this);
    ref.onDispose(() => binding.removeObserver(this));
    return binding.platformDispatcher.locales;
  }

  @override
  void didChangeLocales(List<Locale>? locales) =>
      state = WidgetsBinding.instance.platformDispatcher.locales;
}
