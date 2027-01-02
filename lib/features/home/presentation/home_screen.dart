import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../../app/persistence_notice.dart';
import '../../../shared/localization.dart';
import '../../../shared/widgets/common.dart';
import '../../collections/presentation/collection_screens.dart';
import '../../collections/presentation/playlists_view.dart';
import '../../library/application/library_controller.dart';
import '../../library/presentation/import_screen.dart';
import '../../library/presentation/library_view.dart';
import '../../library/presentation/music_access_notice.dart';
import '../../playback/presentation/playback_widgets.dart';
import '../../settings/presentation/settings_screens.dart';

typedef _Destination = ({
  String title,
  String label,
  IconData icon,
  IconData selectedIcon,
});

class HomeScreen extends ConsumerStatefulWidget {
  const HomeScreen({super.key});
  @override
  ConsumerState<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends ConsumerState<HomeScreen> {
  int _tab = 0;
  final _visitedTabs = <int>{0};

  // Stable instances, so keyboard and rotation frames do not rebuild each tab.
  late final _screens = <Widget>[
    const LibraryView(),
    const PlaylistsView(),
    FavoritesView(onExplore: () => _selectTab(0)),
    RecentView(onExplore: () => _selectTab(0)),
  ];
  void _selectTab(int index) {
    closeKeyboard();
    ScaffoldMessenger.of(context).removeCurrentSnackBar();
    setState(() {
      _visitedTabs.add(index);
      _tab = index;
    });
  }

  @override
  Widget build(BuildContext context) {
    final l = context.l10n;
    final hasTracks = ref.watch(
      visibleTracksProvider.select((tracks) => tracks.isNotEmpty),
    );
    final hasPlaylists = ref.watch(
      visibleLibraryProvider.select((s) => s.playlists.isNotEmpty),
    );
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
    final media = MediaQuery.of(context);
    final keyboard = media.viewInsets.bottom > 0;
    final rail =
        media.size.width >= 600 ||
        (media.size.width > media.size.height && media.size.height < 480);
    final textScale = media.textScaler.scale(22) / 22;
    final content = Scaffold(
      appBar: AppBar(
        titleSpacing: 24,
        toolbarHeight: 56 * textScale.clamp(1, 1.8),
        title: Text(destinations[_tab].title, maxLines: 2),
        actionsPadding: const EdgeInsets.only(right: 8),
        actions: [
          if (_tab == 0 && hasTracks)
            IconButton(
              key: const ValueKey('library-add'),
              tooltip: l.importMusic,
              onPressed: () => openImport(context),
              icon: const Icon(Icons.add_rounded),
            ),
          // Without playlists, the page itself offers to create the first.
          if (_tab == 1 && hasPlaylists)
            IconButton(
              key: const ValueKey('create-playlist'),
              tooltip: l.createPlaylist,
              onPressed: () => createPlaylist(context, ref),
              icon: const Icon(Icons.add_rounded),
            ),
          IconButton(
            key: const ValueKey('open-settings'),
            tooltip: l.settings,
            onPressed: () => openScreen(context, const SettingsScreen()),
            icon: const Icon(Icons.settings_outlined),
          ),
        ],
      ),
      body: SafeArea(
        top: false,
        bottom: false,
        child: Column(
          children: [
            const PersistenceNotice(),
            const MusicAccessNotice(),
            Expanded(
              child: IndexedStack(
                index: _tab,
                children: [
                  for (final (index, screen) in _screens.indexed)
                    TickerMode(
                      enabled: index == _tab,
                      child: _visitedTabs.contains(index)
                          ? screen
                          : const SizedBox.shrink(),
                    ),
                ],
              ),
            ),
          ],
        ),
      ),
      bottomNavigationBar: keyboard
          ? null
          : rail
          ? const MiniPlayerDock()
          : BottomDock(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  const MiniPlayer(),
                  NavigationBar(
                    selectedIndex: _tab,
                    onDestinationSelected: _selectTab,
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
    return ColoredBox(
      color: Theme.of(context).colorScheme.surface,
      child: SafeArea(
        top: rail,
        bottom: false,
        left: rail,
        right: rail,
        child: Row(
          children: [
            if (rail)
              _HomeRail(
                destinations: destinations,
                selectedIndex: _tab,
                onSelected: _selectTab,
              ),
            Expanded(key: const ValueKey('home-content'), child: content),
          ],
        ),
      ),
    );
  }
}

class _HomeRail extends StatelessWidget {
  const _HomeRail({
    required this.destinations,
    required this.selectedIndex,
    required this.onSelected,
  });
  final List<_Destination> destinations;
  final int selectedIndex;
  final ValueChanged<int> onSelected;

  @override
  Widget build(BuildContext context) {
    final railLabelStyle = Theme.of(context).textTheme.labelSmall!
        .copyWith(fontWeight: FontWeight.w700);
    final labelMeasurement = TextPainter(
      textDirection: Directionality.of(context),
      textScaler: MediaQuery.textScalerOf(context),
    );
    var railWidth = 96.0;
    var railLabelHeight = 0.0;
    for (final destination in destinations) {
      labelMeasurement.text = TextSpan(
        text: destination.label,
        style: railLabelStyle,
      );
      labelMeasurement.layout();
      if (labelMeasurement.height > railLabelHeight) {
        railLabelHeight = labelMeasurement.height;
      }
      if (labelMeasurement.width + 24 > railWidth) {
        railWidth = labelMeasurement.width + 24;
      }
    }
    labelMeasurement.dispose();
    return LayoutBuilder(
      builder: (context, constraints) {
        // material_ui's labeled M3 rail reserves 8 dp at the top and,
        // per item, a 24 dp icon, 4 dp gap, and 12 dp bottom spacing.
        final availableHeight =
            (constraints.maxHeight - MediaQuery.paddingOf(context).vertical - 8)
                .clamp(0.0, double.infinity);
        final itemHeight = 24 + 4 + railLabelHeight + 12;
        final destinationPadding =
            ((availableHeight / destinations.length - itemHeight) / 2).clamp(
              4.0,
              double.infinity,
            );
        return NavigationRail(
          scrollable: true,
          useIndicator: false,
          minWidth: railWidth,
          labelType: NavigationRailLabelType.all,
          selectedIconTheme: IconThemeData(
            size: 24,
            color: Theme.of(context).colorScheme.onSurface,
          ),
          unselectedIconTheme: IconThemeData(
            size: 24,
            color: Theme.of(context).colorScheme.onSurfaceVariant,
          ),
          selectedLabelTextStyle: railLabelStyle.copyWith(
            color: Theme.of(context).colorScheme.onSurface,
          ),
          unselectedLabelTextStyle: railLabelStyle.copyWith(
            color: Theme.of(context).colorScheme.onSurfaceVariant,
            fontWeight: FontWeight.w500,
          ),
          backgroundColor: Theme.of(context).colorScheme.surfaceContainerLowest,
          selectedIndex: selectedIndex,
          onDestinationSelected: onSelected,
          destinations: [
            for (var i = 0; i < destinations.length; i++)
              NavigationRailDestination(
                padding: EdgeInsets.symmetric(
                  vertical: destinationPadding,
                  horizontal: 8,
                ),
                icon: Tooltip(
                  message: destinations[i].label,
                  child: Icon(destinations[i].icon, key: ValueKey('nav-$i')),
                ),
                selectedIcon: Tooltip(
                  message: destinations[i].label,
                  child: Icon(
                    destinations[i].selectedIcon,
                    key: ValueKey('nav-$i'),
                  ),
                ),
                label: Text(destinations[i].label),
              ),
          ],
        );
      },
    );
  }
}
