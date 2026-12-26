import 'package:material_ui/material_ui.dart';

void openScreen(BuildContext context, Widget screen) {
  FocusScope.of(context).unfocus();
  Navigator.of(context).push<void>(MaterialPageRoute(builder: (_) => screen));
}

void notice(BuildContext context, String message) {
  if (ModalRoute.of(context)?.isCurrent != true) return;
  ScaffoldMessenger.of(context)
    ..removeCurrentSnackBar()
    ..showSnackBar(
      SnackBar(
        content: Text(message),
        showCloseIcon: true,
        duration: Duration(
          seconds: MediaQuery.accessibleNavigationOf(context) ? 10 : 3,
        ),
      ),
    );
}

class NoticeObserver extends NavigatorObserver {
  void _clear(Route<dynamic>? route) {
    final context = route?.navigator?.context;
    if (context != null) {
      ScaffoldMessenger.maybeOf(context)?.removeCurrentSnackBar();
    }
  }

  @override
  void didPush(Route<dynamic> route, Route<dynamic>? previousRoute) =>
      _clear(previousRoute);
  @override
  void didPop(Route<dynamic> route, Route<dynamic>? previousRoute) =>
      _clear(route);
}

class ReadingList extends StatelessWidget {
  const ReadingList({
    super.key,
    required this.children,
    this.maxWidth = 760,
    this.physics,
  });
  final List<Widget> children;
  final double maxWidth;
  final ScrollPhysics? physics;
  @override
  Widget build(BuildContext context) => Align(
    alignment: Alignment.topCenter,
    child: ConstrainedBox(
      constraints: BoxConstraints(maxWidth: maxWidth),
      child: ListView(
        physics: physics,
        padding: const EdgeInsets.fromLTRB(20, 12, 20, 32),
        keyboardDismissBehavior: ScrollViewKeyboardDismissBehavior.onDrag,
        children: children,
      ),
    ),
  );
}

class SectionTitle extends StatelessWidget {
  const SectionTitle(this.text, {super.key, this.subtitle});
  final String text;
  final String? subtitle;
  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.symmetric(vertical: 14),
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Semantics(
          header: true,
          child: Text(
            text,
            style: Theme.of(context).textTheme.headlineSmall
                ?.copyWith(fontWeight: FontWeight.w700),
          ),
        ),
        if (subtitle != null)
          Padding(
            padding: const EdgeInsets.only(top: 6),
            child: Text(
              subtitle!,
              style: TextStyle(
                color: Theme.of(context).colorScheme.onSurfaceVariant,
              ),
            ),
          ),
      ],
    ),
  );
}

class EmptyState extends StatelessWidget {
  const EmptyState({
    super.key,
    required this.title,
    this.body,
    this.action,
    this.icon = Icons.library_music_outlined,
  });
  final String title;
  final String? body;
  final Widget? action;
  final IconData icon;
  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.symmetric(vertical: 32),
    child: Column(
      children: [
        Icon(icon, size: 56, color: Theme.of(context).colorScheme.primary),
        const SizedBox(height: 20),
        Text(
          title,
          textAlign: TextAlign.center,
          style: Theme.of(context).textTheme.titleLarge,
        ),
        if (body != null)
          Padding(
            padding: const EdgeInsets.only(top: 12),
            child: Text(body!, textAlign: TextAlign.center),
          ),
        if (action != null)
          Padding(padding: const EdgeInsets.only(top: 20), child: action),
      ],
    ),
  );
}

class CoverArt extends StatelessWidget {
  const CoverArt({super.key, required this.art, this.size = 56, this.label});
  final int art;
  final double size;
  final String? label;
  static const palettes = [
    [Color(0xFFDB714F), Color(0xFF4E2440)],
    [Color(0xFF6478BD), Color(0xFF172C54)],
    [Color(0xFFBE9552), Color(0xFF38584A)],
    [Color(0xFFB66787), Color(0xFF332E62)],
    [Color(0xFF4E9596), Color(0xFF193641)],
  ];
  @override
  Widget build(BuildContext context) {
    final colors = palettes[art % palettes.length];
    return ExcludeSemantics(
      child: Container(
        width: size,
        height: size,
        clipBehavior: Clip.antiAlias,
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(size * .14),
          gradient: LinearGradient(
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
            colors: colors,
          ),
        ),
        child: Stack(
          alignment: Alignment.center,
          children: [
            Positioned(
              right: -size * .22,
              top: -size * .12,
              child: Container(
                width: size * .9,
                height: size * .9,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  color: Colors.white.withValues(alpha: .12),
                ),
              ),
            ),
            Container(
              width: size * .67,
              height: size * .67,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                color: Colors.black.withValues(alpha: .58),
                border: Border.all(
                  color: Colors.white.withValues(alpha: .18),
                  width: size * .025,
                ),
              ),
              child: Center(
                child: Container(
                  width: size * .17,
                  height: size * .17,
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    color: colors.first,
                  ),
                  child: Center(
                    child: Container(
                      width: size * .035,
                      height: size * .035,
                      decoration: const BoxDecoration(
                        color: Colors.black,
                        shape: BoxShape.circle,
                      ),
                    ),
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

String formatTime(int seconds) =>
    '${seconds ~/ 60}:${(seconds % 60).toString().padLeft(2, '0')}';
