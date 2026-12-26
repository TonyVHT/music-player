import 'package:flutter/semantics.dart';
import 'package:material_ui/material_ui.dart';

import '../localization.dart';

/// Gesture recognition is scoped away from sliders and text fields.
class PlaybackGestures extends StatefulWidget {
  const PlaybackGestures({
    super.key,
    required this.child,
    required this.label,
    required this.hint,
    this.onNext,
    this.onPrevious,
    this.onDown,
    this.onUp,
    this.onLongPress,
    this.translateChild = true,
  });

  final Widget child;
  final String label, hint;
  final VoidCallback? onNext, onPrevious, onDown, onUp, onLongPress;
  final bool translateChild;

  @override
  State<PlaybackGestures> createState() => _PlaybackGesturesState();
}

class _PlaybackGesturesState extends State<PlaybackGestures> {
  final _offset = ValueNotifier(Offset.zero);
  bool _dragging = false;

  @override
  void dispose() {
    _offset.dispose();
    super.dispose();
  }

  void _start(DragStartDetails _) => setState(() => _dragging = true);
  void _reset() {
    _offset.value = Offset.zero;
    setState(() => _dragging = false);
  }

  void _horizontalEnd(DragEndDetails details) {
    final distance = _offset.value.dx;
    final velocity = details.velocity.pixelsPerSecond.dx;
    final action = distance > 64 || (distance > 12 && velocity > 650)
        ? widget.onNext
        : distance < -64 || (distance < -12 && velocity < -650)
        ? widget.onPrevious
        : null;
    _reset();
    action?.call();
  }

  void _verticalEnd(DragEndDetails details) {
    final distance = _offset.value.dy;
    final velocity = details.velocity.pixelsPerSecond.dy;
    final action = distance > 80 || (distance > 12 && velocity > 650)
        ? widget.onDown
        : distance < -64 || (distance < -12 && velocity < -650)
        ? widget.onUp
        : null;
    _reset();
    action?.call();
  }

  @override
  Widget build(BuildContext context) {
    final reduceMotion = MediaQuery.disableAnimationsOf(context);
    return Semantics(
      label: widget.label,
      hint: widget.hint,
      container: true,
      explicitChildNodes: true,
      onLongPress: widget.onLongPress,
      customSemanticsActions: {
        if (widget.onNext != null)
          CustomSemanticsAction(label: context.l10n.next): widget.onNext!,
        if (widget.onPrevious != null)
          CustomSemanticsAction(label: context.l10n.previous):
              widget.onPrevious!,
        if (widget.onDown != null)
          CustomSemanticsAction(label: context.l10n.minimizePlayer):
              widget.onDown!,
        if (widget.onUp != null)
          CustomSemanticsAction(label: context.l10n.expandPlayer): widget.onUp!,
      },
      child: GestureDetector(
        excludeFromSemantics: true,
        behavior: HitTestBehavior.opaque,
        onLongPress: widget.onLongPress,
        onHorizontalDragStart: _start,
        onHorizontalDragUpdate: (details) => _offset.value = Offset(
          (_offset.value.dx + details.delta.dx).clamp(-200, 200),
          0,
        ),
        onHorizontalDragEnd: _horizontalEnd,
        onHorizontalDragCancel: _reset,
        onVerticalDragStart: _start,
        onVerticalDragUpdate: (details) => _offset.value = Offset(
          0,
          (_offset.value.dy + details.delta.dy).clamp(-200, 200),
        ),
        onVerticalDragEnd: _verticalEnd,
        onVerticalDragCancel: _reset,
        child: ValueListenableBuilder<Offset>(
          valueListenable: _offset,
          child: widget.child,
          builder: (context, offset, child) => TweenAnimationBuilder<Offset>(
            tween: Tween(
              end: widget.translateChild && !reduceMotion
                  ? offset
                  : Offset.zero,
            ),
            duration: _dragging || reduceMotion
                ? Duration.zero
                : const Duration(milliseconds: 180),
            builder: (context, position, _) =>
                Transform.translate(offset: position, child: child),
          ),
        ),
      ),
    );
  }
}
