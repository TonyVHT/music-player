import 'package:material_ui/material_ui.dart';

import '../../../shared/localization.dart';
import '../../collections/presentation/collection_screens.dart';
import '../../library/presentation/library_screens.dart';
import '../../playback/presentation/playback_widgets.dart';
import '../../settings/presentation/settings_screens.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});
  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  int _tab = 0;
  final _visitedTabs = <int>{0};
  @override
  Widget build(BuildContext context) {
    final l = context.l10n;
    final destinations = [
      (label: l.library, icon: Icons.library_music_outlined),
      (label: l.playlists, icon: Icons.queue_music_rounded),
      (label: l.favorites, icon: Icons.favorite_outline),
      (label: l.recent, icon: Icons.history_rounded),
      (label: l.settings, icon: Icons.tune_rounded),
    ];
    final keyboard = MediaQuery.viewInsetsOf(context).bottom > 0;
    return Scaffold(
      appBar: AppBar(
        title: Text(_tab == 0 ? l.appTitle : destinations[_tab].label),
      ),
      body: SafeArea(
        top: false,
        bottom: false,
        child: IndexedStack(
          index: _tab,
          children: [
            for (final (index, screen) in const <Widget>[
              LibraryView(),
              PlaylistsView(),
              FavoritesView(),
              RecentView(),
              SettingsView(),
            ].indexed)
              TickerMode(
                enabled: index == _tab,
                child: _visitedTabs.contains(index)
                    ? screen
                    : const SizedBox.shrink(),
              ),
          ],
        ),
      ),
      bottomNavigationBar: keyboard
          ? null
          : SafeArea(
              top: false,
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  const MiniPlayer(),
                  NavigationBar(
                    selectedIndex: _tab,
                    labelBehavior:
                        NavigationDestinationLabelBehavior.alwaysHide,
                    onDestinationSelected: (index) {
                      FocusScope.of(context).unfocus();
                      ScaffoldMessenger.of(context).removeCurrentSnackBar();
                      setState(() {
                        _visitedTabs.add(index);
                        _tab = index;
                      });
                    },
                    destinations: [
                      for (var i = 0; i < destinations.length; i++)
                        NavigationDestination(
                          key: ValueKey('nav-$i'),
                          icon: Icon(destinations[i].icon),
                          label: destinations[i].label,
                        ),
                    ],
                  ),
                ],
              ),
            ),
    );
  }
}
