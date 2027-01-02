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
    this.hasHeading = false,
    this.footer,
  });
  final String title;
  final Widget child;
  final List<Widget> actions;
  final Widget? leading;
  final bool showMiniPlayer;
  final Widget? footer;

  /// Centers a smaller title on screens whose content is the main heading.
  final bool compactTitle;

  /// Whether the content starts with a cover and the title as a heading. The
  /// bar then shows the title only once the heading scrolls away.
  final bool hasHeading;

  @override
  Widget build(BuildContext context) =>
      hasHeading ? _HeadingScrollListener(builder: _build) : _build(context, 1);

  Widget _build(BuildContext context, double titleOpacity) => Scaffold(
    appBar: AppBar(
      title: AnimatedOpacity(
        opacity: titleOpacity,
        duration: MediaQuery.disableAnimationsOf(context)
            ? Duration.zero
            : const Duration(milliseconds: 150),
        // Screen readers announce it as the name of the screen.
        alwaysIncludeSemantics: true,
        child: Text(title),
      ),
      centerTitle: compactTitle ? true : null,
      titleTextStyle: compactTitle
          ? Theme.of(context).textTheme.titleSmall
                ?.copyWith(fontWeight: FontWeight.w600)
          : null,
      actions: actions,
      leading: leading,
    ),
    body: SafeArea(top: false, bottom: false, child: child),
    bottomNavigationBar: MediaQuery.viewInsetsOf(context).bottom > 0
        ? null
        : footer != null
        ? BottomDock(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [footer!, if (showMiniPlayer) const MiniPlayer()],
            ),
          )
        : showMiniPlayer
        ? const MiniPlayerDock()
        : null,
  );
}

class _HeadingScrollListener extends StatefulWidget {
  const _HeadingScrollListener({required this.builder});
  final Widget Function(BuildContext context, double titleOpacity) builder;

  @override
  State<_HeadingScrollListener> createState() => _HeadingScrollListenerState();
}

class _HeadingScrollListenerState extends State<_HeadingScrollListener> {
  /// About the height of the cover and the heading.
  static const _headingEnd = 220.0;
  bool _isScrolledAway = false;

  bool _update(ScrollMetrics metrics) {
    final isScrolledAway = metrics.pixels > _headingEnd;
    if (metrics.axis == Axis.vertical && isScrolledAway != _isScrolledAway) {
      setState(() => _isScrolledAway = isScrolledAway);
    }
    return false;
  }

  @override
  Widget build(BuildContext context) =>
      NotificationListener<ScrollMetricsNotification>(
        onNotification: (notification) => _update(notification.metrics),
        child: NotificationListener<ScrollUpdateNotification>(
          onNotification: (notification) => _update(notification.metrics),
          child: widget.builder(context, _isScrolledAway ? 1 : 0),
        ),
      );
}
