import 'package:material_ui/material_ui.dart';

import '../../app/theme.dart';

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
    required List<Widget> children,
    this.maxWidth = 760,
    this.physics,
  }) : header = children,
       itemCount = 0,
       itemBuilder = null;

  /// Builds the items after [header] on demand, for lists of library size.
  const ReadingList.builder({
    super.key,
    required this.header,
    required this.itemCount,
    required NullableIndexedWidgetBuilder this.itemBuilder,
    this.maxWidth = 760,
    this.physics,
  });
  final List<Widget> header;
  final int itemCount;
  final NullableIndexedWidgetBuilder? itemBuilder;
  final double maxWidth;
  final ScrollPhysics? physics;
  @override
  Widget build(BuildContext context) => Align(
    alignment: Alignment.topCenter,
    child: ConstrainedBox(
      constraints: BoxConstraints(maxWidth: maxWidth),
      child: ListView.builder(
        physics: physics,
        padding: const EdgeInsets.fromLTRB(20, 12, 20, 32),
        keyboardDismissBehavior: ScrollViewKeyboardDismissBehavior.onDrag,
        itemCount: header.length + itemCount,
        itemBuilder: (context, index) => index < header.length
            ? header[index]
            : itemBuilder!(context, index - header.length),
      ),
    ),
  );
}

/// Aligns the actions docked below a page with its content.
class DockedActions extends StatelessWidget {
  const DockedActions({super.key, required this.child});
  final Widget child;

  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 12),
    child: Center(
      heightFactor: 1,
      child: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: 760),
        child: child,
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
            style: Theme.of(context).textTheme.titleLarge
                ?.copyWith(fontWeight: FontWeight.w700, letterSpacing: -.3),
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

/// Centers an empty state in the remaining viewport and scrolls when it grows.
class EmptyStatePage extends StatelessWidget {
  const EmptyStatePage({
    super.key,
    required this.title,
    this.body,
    this.action,
    this.icon = Icons.music_note_outlined,
  });
  final String title;
  final String? body;
  final Widget? action;
  final IconData icon;

  @override
  Widget build(BuildContext context) => LayoutBuilder(
    builder: (context, constraints) {
      final horizontal =
          constraints.maxWidth >= 440 &&
          constraints.maxHeight < 400 &&
          MediaQuery.textScalerOf(context).scale(14) <= 21;
      return Align(
        alignment: Alignment.topCenter,
        child: ConstrainedBox(
          constraints: BoxConstraints(maxWidth: horizontal ? 760 : 368),
          child: CustomScrollView(
            slivers: [
              SliverFillRemaining(
                hasScrollBody: false,
                child: Padding(
                  padding: EdgeInsets.symmetric(
                    horizontal: 24,
                    vertical: horizontal ? 12 : 24,
                  ),
                  child: Align(
                    alignment: const Alignment(0, -.12),
                    child: EmptyState(
                      title: title,
                      body: body,
                      action: action,
                      icon: icon,
                      horizontal: horizontal,
                    ),
                  ),
                ),
              ),
            ],
          ),
        ),
      );
    },
  );
}

class EmptyState extends StatelessWidget {
  const EmptyState({
    super.key,
    required this.title,
    this.body,
    this.action,
    this.icon = Icons.music_note_outlined,
    this.horizontal = false,
  });
  final String title;
  final String? body;
  final Widget? action;
  final IconData icon;
  final bool horizontal;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final artwork = ExcludeSemantics(
      child: Container(
        width: 76,
        height: 76,
        decoration: BoxDecoration(
          color: theme.colorScheme.surfaceContainerLow,
          borderRadius: BorderRadius.circular(22),
          border: Border.all(color: theme.colorScheme.outlineVariant),
        ),
        child: Icon(icon, size: 32, color: theme.colorScheme.onSurface),
      ),
    );
    final textAlign = horizontal ? TextAlign.start : TextAlign.center;
    final actionStyle = ButtonStyle(
      minimumSize: const WidgetStatePropertyAll(Size(48, 48)),
      padding: const WidgetStatePropertyAll(
        EdgeInsets.symmetric(horizontal: 24, vertical: 10),
      ),
      textStyle: WidgetStatePropertyAll(
        theme.textTheme.labelLarge?.copyWith(
          fontSize: 14,
          fontWeight: FontWeight.w600,
        ),
      ),
      iconSize: const WidgetStatePropertyAll(20),
    );
    final descriptionWidth =
        (horizontal ? 320 : 260) *
        MediaQuery.textScalerOf(context).scale(14) /
        14;
    final copy = Column(
      crossAxisAlignment: horizontal
          ? CrossAxisAlignment.start
          : CrossAxisAlignment.center,
      mainAxisSize: MainAxisSize.min,
      children: [
        Semantics(
          header: true,
          child: Text(
            title,
            textAlign: textAlign,
            style: theme.textTheme.titleLarge?.copyWith(
              fontSize: 22,
              fontWeight: FontWeight.w600,
              letterSpacing: -.3,
            ),
          ),
        ),
        if (body != null)
          Padding(
            padding: const EdgeInsets.only(top: 12),
            // Intrinsic sizing must use the wrapped width too, so the empty
            // state's sliver reserves the full paragraph height at large text.
            child: ConstraintsTransformBox(
              alignment: horizontal
                  ? AlignmentDirectional.centerStart
                  : Alignment.center,
              constraintsTransform: (constraints) => constraints.enforce(
                BoxConstraints(maxWidth: descriptionWidth),
              ),
              child: Text(
                body!,
                textAlign: textAlign,
                style: theme.textTheme.bodyMedium?.copyWith(
                  color: theme.colorScheme.onSurfaceVariant,
                  height: 1.5,
                ),
              ),
            ),
          ),
        if (action != null)
          Padding(
            padding: const EdgeInsets.only(top: 24),
            child: Theme(
              data: theme.copyWith(
                filledButtonTheme: FilledButtonThemeData(
                  style:
                      theme.filledButtonTheme.style?.merge(actionStyle) ??
                      actionStyle,
                ),
                outlinedButtonTheme: OutlinedButtonThemeData(
                  style:
                      theme.outlinedButtonTheme.style?.merge(actionStyle) ??
                      actionStyle,
                ),
              ),
              child: action!,
            ),
          ),
      ],
    );
    return Padding(
      padding: EdgeInsets.symmetric(vertical: horizontal ? 8 : 24),
      child: horizontal
          ? Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                artwork,
                const SizedBox(width: 24),
                Flexible(child: copy),
              ],
            )
          : Column(
              mainAxisSize: MainAxisSize.min,
              children: [artwork, const SizedBox(height: 24), copy],
            ),
    );
  }
}

class CoverArt extends StatelessWidget {
  const CoverArt({super.key, required this.art, this.size = 56, this.label});
  final int art;
  final double size;
  final String? label;

  /// Neutral placeholder shades, so real artwork is the only color on screen.
  static const palettes = [
    [Color(0xFF5A5A61), Color(0xFF1C1C20)],
    [Color(0xFF3E3E44), Color(0xFF141416)],
    [Color(0xFF75757C), Color(0xFF2A2A2F)],
    [Color(0xFF4B4B52), Color(0xFF202024)],
    [Color(0xFF67676E), Color(0xFF18181B)],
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
          borderRadius: BorderRadius.circular(size < 96 ? 12 : surfaceRadius),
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
