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
  });
  final String title;
  final Widget child;
  final List<Widget> actions;
  final Widget? leading;
  final bool showMiniPlayer;

  @override
  Widget build(BuildContext context) => Scaffold(
    appBar: AppBar(title: Text(title), actions: actions, leading: leading),
    body: SafeArea(top: false, bottom: false, child: child),
    bottomNavigationBar:
        showMiniPlayer && MediaQuery.viewInsetsOf(context).bottom == 0
        ? const SafeArea(top: false, child: MiniPlayer())
        : null,
  );
}
