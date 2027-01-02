import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../features/home/presentation/home_screen.dart';
import '../features/library/application/library_controller.dart';
import '../features/library/application/library_scan_controller.dart';
import '../features/playback/presentation/player_screen.dart';
import '../l10n/generated/app_localizations.dart';
import '../shared/localization.dart';
import '../shared/widgets/common.dart';
import 'navigation.dart';
import 'now_playing.dart';
import 'persistence.dart';
import 'preferences.dart';
import 'theme.dart';

class App extends ConsumerStatefulWidget {
  const App({super.key});
  @override
  ConsumerState<App> createState() => _AppState();
}

class _AppState extends ConsumerState<App> {
  final _observer = NoticeObserver();
  late final _lightTheme = appTheme(Brightness.light);
  late final _darkTheme = appTheme(Brightness.dark);

  /// The scan continues without its screen, so its result is shown from here.
  void _showScanResult(LibraryScanState? previous, LibraryScanState scan) {
    if (previous?.status != LibraryScanStatus.scanning) return;
    final isEmpty = ref.read(libraryProvider).tracks.isEmpty;
    final isScreenOpen = ref.read(navigationProvider).isOpen(importRoute);
    final l = _observer.navigator!.context.l10n;
    final message = switch (scan.status) {
      LibraryScanStatus.finished when !isEmpty => l.libraryUpdated,
      // The scan screen explains the other results if it is open.
      _ when isScreenOpen => null,
      LibraryScanStatus.finished => l.scanFoundNothing,
      LibraryScanStatus.failed => l.scanFailed,
      // A library with songs explains it in its own notice.
      LibraryScanStatus.accessDenied ||
      LibraryScanStatus.accessBlocked when isEmpty => l.musicAccessNeeded,
      _ => null,
    };
    if (message == null) return;
    _observer.showResult(
      [
        message,
        if (scan.summary case final summary?) ...[
          if (summary.added > 0) l.scanAdded(summary.added),
          if (summary.removed > 0) l.scanRemoved(summary.removed),
          if (summary.skipped > 0) l.scanSkipped(summary.skipped),
        ],
      ].join(' · '),
    );
  }

  /// The home screen keeps its own notice, which the other ones lack.
  void _showSaveFailure(PersistenceStatus? before, PersistenceStatus status) {
    final navigator = _observer.navigator!;
    if (before == PersistenceStatus.saveFailed) {
      // Everything is stored now, so a notice would no longer be true.
      ScaffoldMessenger.of(navigator.context).removeCurrentSnackBar();
    }
    if (status != PersistenceStatus.saveFailed || !navigator.canPop()) return;
    _observer.showProblem(navigator.context.l10n.storageSaveFailed);
  }

  @override
  Widget build(BuildContext context) {
    ref
      ..watch(nowPlayingProvider)
      ..listen(libraryScanProvider, _showScanResult)
      ..listen(persistenceProvider, _showSaveFailure);
    final preferences = ref.watch(preferencesProvider);
    return MaterialApp(
      onGenerateTitle: (context) => context.l10n.appTitle,
      debugShowCheckedModeBanner: false,
      theme: _lightTheme,
      darkTheme: _darkTheme,
      themeMode: preferences.theme,
      locale: preferences.locale,
      supportedLocales: AppLocalizations.supportedLocales,
      localizationsDelegates: AppLocalizations.localizationsDelegates,
      navigatorObservers: [ref.read(navigationProvider), _observer],
      onGenerateRoute: (settings) => settings.name == playerRoute
          ? PageRouteBuilder<void>(
              settings: settings,
              opaque: false,
              transitionDuration: const Duration(milliseconds: 260),
              reverseTransitionDuration: const Duration(milliseconds: 220),
              pageBuilder: (_, _, _) => const PlayerScreen(),
              transitionsBuilder: (context, animation, _, child) {
                if (MediaQuery.disableAnimationsOf(context)) return child;
                return FadeTransition(
                  opacity: animation,
                  child: SlideTransition(
                    position: animation.drive(
                      Tween(
                        begin: const Offset(0, 1),
                        end: Offset.zero,
                      ).chain(CurveTween(curve: Curves.easeOutCubic)),
                    ),
                    child: child,
                  ),
                );
              },
            )
          : null,
      builder: (context, child) {
        final colors = Theme.of(context).colorScheme;
        final isDark = colors.brightness == Brightness.dark;
        return AnnotatedRegion<SystemUiOverlayStyle>(
          value:
              (isDark ? SystemUiOverlayStyle.light : SystemUiOverlayStyle.dark)
                  .copyWith(
                    // Before Android 15 the app does not draw behind this bar.
                    systemNavigationBarColor: colors.surfaceContainerLowest,
                    systemNavigationBarIconBrightness: isDark
                        ? Brightness.light
                        : Brightness.dark,
                  ),
          child: child!,
        );
      },
      home:
          ref.watch(
            persistenceProvider.select((s) => s == PersistenceStatus.loading),
          )
          ? const _LoadingScreen()
          : const HomeScreen(),
    );
  }
}

class _LoadingScreen extends StatelessWidget {
  const _LoadingScreen();

  @override
  Widget build(BuildContext context) => Scaffold(
    body: Center(
      // An ordinary library loads before the indicator becomes visible.
      child: TweenAnimationBuilder(
        tween: Tween<double>(begin: 0, end: 1),
        duration: const Duration(milliseconds: 600),
        curve: const Interval(.5, 1),
        builder: (context, opacity, child) =>
            Opacity(opacity: opacity, child: child),
        child: const CircularProgressIndicator(),
      ),
    ),
  );
}
