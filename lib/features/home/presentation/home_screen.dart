import 'package:material_ui/material_ui.dart';

import '../../../shared/localization.dart';
import '../../../shared/widgets/common.dart';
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
      (
        title: l.appTitle,
        label: l.library,
        icon: Icons.library_music_outlined,
        selectedIcon: Icons.library_music_rounded,
      ),
      (
        title: l.playlists,
        label: l.playlists,
        icon: Icons.queue_music_rounded,
        selectedIcon: Icons.queue_music_rounded,
      ),
      (
        title: l.favorites,
        label: l.favorites,
        icon: Icons.favorite_outline_rounded,
        selectedIcon: Icons.favorite_rounded,
      ),
      (
        title: l.recent,
        label: l.recentTab,
        icon: Icons.watch_later_outlined,
        selectedIcon: Icons.watch_later_rounded,
      ),
    ];
    final keyboard = MediaQuery.viewInsetsOf(context).bottom > 0;
    return Scaffold(
      appBar: AppBar(
        titleSpacing: 20,
        title: Text(destinations[_tab].title),
        actionsPadding: const EdgeInsets.only(right: 8),
        actions: [
          if (_tab == 0)
            IconButton(
              key: const ValueKey('library-add'),
              tooltip: l.importMusic,
              onPressed: () => openScreen(context, const ImportScreen()),
              icon: const Icon(Icons.add_rounded),
            ),
          IconButton(
            key: const ValueKey('open-settings'),
            tooltip: l.settings,
            onPressed: () => openScreen(context, const SettingsScreen()),
            icon: const Icon(Icons.tune_rounded),
          ),
        ],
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
          : BottomDock(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  const MiniPlayer(),
                  NavigationBar(
                    selectedIndex: _tab,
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
                          selectedIcon: Icon(destinations[i].selectedIcon),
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
