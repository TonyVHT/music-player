import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../features/home/presentation/home_screen.dart';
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

  @override
  Widget build(BuildContext context) {
    ref.watch(nowPlayingProvider);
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
      builder: (context, child) => AnnotatedRegion<SystemUiOverlayStyle>(
        value:
            (Theme.of(context).brightness == Brightness.dark
                    ? SystemUiOverlayStyle.light
                    : SystemUiOverlayStyle.dark)
                .copyWith(systemNavigationBarColor: const Color(0x00000000)),
        child: child!,
      ),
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
