import 'package:material_ui/material_ui.dart';

import '../features/playback/presentation/playback_widgets.dart';

class SessionPage extends StatelessWidget {
  const SessionPage({
    super.key,
    required this.title,
    required this.child,
    this.actions = const [],
    this.showMiniPlayer = true,
    this.leading,
    this.compactTitle = false,
  });
  final String title;
  final Widget child;
  final List<Widget> actions;
  final Widget? leading;
  final bool showMiniPlayer;

  /// Centers a smaller title on screens whose content is the main heading.
  final bool compactTitle;

  @override
  Widget build(BuildContext context) => Scaffold(
    appBar: AppBar(
      title: Text(title),
      centerTitle: compactTitle ? true : null,
      titleTextStyle: compactTitle
          ? Theme.of(context).textTheme.titleSmall
                ?.copyWith(fontWeight: FontWeight.w600)
          : null,
      actions: actions,
      leading: leading,
    ),
    body: SafeArea(top: false, bottom: false, child: child),
    bottomNavigationBar:
        showMiniPlayer && MediaQuery.viewInsetsOf(context).bottom == 0
        ? const MiniPlayerDock()
        : null,
  );
}
