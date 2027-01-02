import 'package:material_ui/material_ui.dart';

/// Leaves the text field that is being edited.
///
/// Unfocusing its scope instead would return the focus to it, and reopen the
/// keyboard, once a screen opened later closes.
void closeKeyboard() {
  final focus = FocusManager.instance.primaryFocus;
  if (focus?.context?.findAncestorStateOfType<EditableTextState>() != null) {
    focus!.unfocus();
  }
}

void openScreen(BuildContext context, Widget screen, {String? name}) {
  Navigator.of(context).push<void>(
    MaterialPageRoute(
      settings: RouteSettings(name: name),
      builder: (_) => screen,
    ),
  );
}

void notice(BuildContext context, String message) {
  if (ModalRoute.of(context)?.isCurrent != true) return;
  ScaffoldMessenger.of(context)
    ..removeCurrentSnackBar()
    ..showSnackBar(_noticeBar(context, message));
}

SnackBar _noticeBar(BuildContext context, String message) => SnackBar(
  content: Text(message),
  showCloseIcon: true,
  duration: Duration(
    seconds: MediaQuery.accessibleNavigationOf(context) ? 10 : 3,
  ),
);

/// Removes the notice of a screen when another one opens or it closes.
class NoticeObserver extends NavigatorObserver {
  Route<dynamic>? _top;
  String? _result;
  bool _isShowingResult = false;

  /// Shows the result of work that continued in the background.
  ///
  /// It does not belong to a screen, so it returns until it was visible for its
  /// whole time or the Listener closed it.
  void showResult(String message) {
    _result = message;
    _showResult();
  }

  /// Shows a problem over the current screen, in place of any other notice.
  void showProblem(String message) {
    final context = navigator!.context;
    ScaffoldMessenger.of(context)
      ..removeCurrentSnackBar()
      ..showSnackBar(_noticeBar(context, message));
  }

  void _showResult() {
    final message = _result;
    final context = navigator?.context;
    // A form or dialog would cover it.
    if (message == null ||
        context == null ||
        _isShowingResult ||
        _top is PopupRoute) {
      return;
    }
    _isShowingResult = true;
    ScaffoldMessenger.of(context)
        .showSnackBar(_noticeBar(context, message))
        .closed
        .then((reason) {
          _isShowingResult = false;
          final wasRead =
              reason != SnackBarClosedReason.remove && _top is! PopupRoute;
          if (wasRead && _result == message) _result = null;
          _showResult();
        });
  }

  void _changeScreen(Route<dynamic>? top) {
    _top = top;
    final context = navigator?.context;
    if (context != null) {
      ScaffoldMessenger.maybeOf(context)?.removeCurrentSnackBar();
    }
    _showResult();
  }

  @override
  void didPush(Route<dynamic> route, Route<dynamic>? previousRoute) =>
      _changeScreen(route);
  @override
  void didPop(Route<dynamic> route, Route<dynamic>? previousRoute) =>
      _changeScreen(previousRoute);
  @override
  void didRemove(Route<dynamic> route, Route<dynamic>? previousRoute) {
    if (route == _top) _changeScreen(previousRoute);
  }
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

/// Shares the width of the page, or stacks the buttons if their text would not
/// fit.
class EqualButtons extends StatelessWidget {
  const EqualButtons({super.key, required this.first, required this.second});
  final Widget first, second;

  static const style = ButtonStyle(
    padding: WidgetStatePropertyAll(
      EdgeInsets.symmetric(horizontal: 12, vertical: 14),
    ),
  );

  @override
  Widget build(BuildContext context) => LayoutBuilder(
    builder: (context, constraints) {
      final scale = MediaQuery.textScalerOf(context).scale(14) / 14;
      return constraints.maxWidth / scale < 240
          ? Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              spacing: 12,
              children: [first, second],
            )
          : Row(
              spacing: 12,
              children: [
                Expanded(child: first),
                Expanded(child: second),
              ],
            );
    },
  );
}

class SectionTitle extends StatelessWidget {
  const SectionTitle(this.text, {super.key, this.subtitle})
    : _isCentered = false,
      onTap = null,
      tapHint = null;

  /// Names the cover above it. [tapHint] tells screen readers what [onTap]
  /// does.
  const SectionTitle.centered(
    this.text, {
    super.key,
    this.subtitle,
    this.onTap,
    this.tapHint,
  }) : _isCentered = true;

  final String text;
  final String? subtitle, tapHint;
  final VoidCallback? onTap;
  final bool _isCentered;
  @override
  Widget build(BuildContext context) {
    final title = Text(
      text,
      textAlign: _isCentered ? TextAlign.center : null,
      style: Theme.of(context).textTheme.titleLarge
          ?.copyWith(fontWeight: FontWeight.w700, letterSpacing: -.3),
    );
    return Padding(
      padding: EdgeInsets.only(top: onTap == null ? 14 : 4, bottom: 14),
      child: Column(
        crossAxisAlignment: _isCentered
            ? CrossAxisAlignment.center
            : CrossAxisAlignment.start,
        children: [
          Semantics(
            header: true,
            button: onTap == null ? null : true,
            onTapHint: tapHint,
            child: onTap == null
                ? title
                : InkWell(
                    onTap: onTap,
                    borderRadius: BorderRadius.circular(12),
                    child: Padding(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 12,
                        vertical: 10,
                      ),
                      child: title,
                    ),
                  ),
          ),
          if (subtitle != null)
            Padding(
              padding: EdgeInsets.only(top: onTap == null ? 6 : 0),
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

String formatTime(int seconds) =>
    '${seconds ~/ 60}:${(seconds % 60).toString().padLeft(2, '0')}';
