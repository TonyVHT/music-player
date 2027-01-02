import 'package:flutter/gestures.dart';
import 'package:flutter/semantics.dart';
import 'package:material_ui/material_ui.dart';

import '../../../core/music/music_models.dart';
import '../../../shared/localization.dart';
import 'track_strip.dart';

typedef PlayerSurfaceBuilder = Widget Function(
  BuildContext context,
  ScrollPhysics physics,
  TrackStrip strip,
  ValueChanged<int> navigate,
);

/// Recognizes the gestures of the player while preserving native scrolling and
/// seeking. A pull down moves the entire player; changing the song slides only
/// the parts that show it, so the controls stay under the finger.
class PlayerSurface extends StatefulWidget {
  const PlayerSurface({
    super.key,
    required this.identity,
    required this.track,
    required this.label,
    required this.builder,
    required this.adjacent,
    required this.onMinimize,
    required this.onLongPress,
    this.onNext,
    this.onPrevious,
  });

  /// Tells apart two occurrences of the same [track].
  final Object? identity;
  final Track? track;
  final String label;
  final PlayerSurfaceBuilder builder;
  final Track? Function(int direction) adjacent;
  final VoidCallback onMinimize, onLongPress;
  final VoidCallback? onNext, onPrevious;

  @override
  State<PlayerSurface> createState() => _PlayerSurfaceState();
}

class _PlayerSurfaceState extends State<PlayerSurface>
    with TickerProviderStateMixin {
  late final _strip = TrackStrip(this, widget.track);
  late final _pull = AnimationController.unbounded(vsync: this);

  /// The side the next change of song comes from; null if it is not ours.
  int? _pending;

  /// How far the finger moved, which is not shown with reduced motion.
  double _swiped = 0, _pulled = 0;
  double _swipeStart = 0;
  int? _pointer;
  VelocityTracker? _velocity;
  bool _isSwiping = false;
  bool _isMinimizing = false;
  bool get _reduceMotion => MediaQuery.disableAnimationsOf(context);
  double get _width => MediaQuery.sizeOf(context).width;

  @override
  void didUpdateWidget(PlayerSurface oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.identity == widget.identity) {
      if (oldWidget.track != widget.track) _strip.replace(widget.track);
      return;
    }
    _isSwiping = false;
    if (_pending case final direction? when !_reduceMotion) {
      _strip.advance(widget.track, direction);
    } else {
      _strip.jumpTo(widget.track);
    }
    _pending = null;
  }

  VoidCallback? _action(int direction) =>
      direction > 0 ? widget.onNext : widget.onPrevious;

  /// Changes the song at once; the slide follows it and never delays it.
  void _navigate(int direction) {
    final action = _action(direction);
    if (action == null) return;
    _pending = direction;
    action();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      // A queue that repeats its only song has nothing else to show.
      if (!mounted || _pending == null) return;
      _pending = null;
      _strip.settle();
    });
    WidgetsBinding.instance.ensureVisualUpdate();
  }

  void _swipeStarted(DragStartDetails _) {
    _strip.hold();
    _isSwiping = true;
    _swiped = 0;
    _swipeStart = _strip.offset;
  }

  void _swipe(DragUpdateDetails details) {
    if (!_isSwiping) return;
    _swiped = (_swiped + details.delta.dx).clamp(-_width, _width);
    final direction = _swiped < 0 ? 1 : -1;
    final isAvailable = _action(direction) != null;
    if (isAvailable) {
      _strip.showNeighbor(widget.adjacent(direction), direction);
    }
    if (_reduceMotion) return;
    final distance = isAvailable ? _swiped : _swiped.clamp(-28, 28);
    _strip.dragTo((_swipeStart - distance / _width).clamp(-1, 1));
  }

  void _swipeEnded(DragEndDetails details) {
    if (!_isSwiping) return;
    _isSwiping = false;
    final velocity = details.velocity.pixelsPerSecond.dx;
    final threshold = (_width * .22).clamp(64, 140);
    final direction = _swiped < 0 ? 1 : -1;
    if (_action(direction) != null &&
        (_swiped.abs() >= threshold ||
            (_swiped.abs() > 12 &&
                velocity.abs() > 650 &&
                _swiped * velocity > 0))) {
      _navigate(direction);
    } else {
      _strip.settle(velocity: _reduceMotion ? 0 : -velocity / _width);
    }
  }

  void _swipeCancelled() {
    if (!_isSwiping) return;
    _isSwiping = false;
    _strip.settle();
  }

  double _pullBy(double delta) {
    if (_isMinimizing || _isSwiping) return delta;
    final before = _pulled;
    _pulled = (before + delta).clamp(0.0, MediaQuery.sizeOf(context).height);
    if (!_reduceMotion) _pull.value = _pulled;
    return delta - (_pulled - before);
  }

  void _pointerDown(PointerDownEvent event) {
    if (_isMinimizing || _pointer != null) return;
    _pointer = event.pointer;
    _velocity = VelocityTracker.withKind(event.kind)
      ..addPosition(event.timeStamp, event.position);
  }

  void _pointerEnd(PointerEvent event, {bool cancel = false}) {
    if (event.pointer != _pointer) return;
    _velocity?.addPosition(event.timeStamp, event.position);
    final speed = _velocity?.getVelocity().pixelsPerSecond.dy ?? 0;
    _pointer = null;
    _velocity = null;
    if (_isMinimizing || _pulled <= 0) return;
    if (!cancel && (_pulled > 80 || (_pulled > 12 && speed > 650))) {
      _isMinimizing = true;
      widget.onMinimize();
    } else {
      _pulled = 0;
      _pull.animateTo(
        0,
        duration: _reduceMotion
            ? Duration.zero
            : const Duration(milliseconds: 240),
        curve: Curves.easeOutCubic,
      );
    }
  }

  @override
  void dispose() {
    _strip.dispose();
    _pull.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final child = RepaintBoundary(
      child: widget.builder(
        context,
        _PlayerPullPhysics(
          onPull: _pullBy,
          isPulling: () => _pulled > 0,
          parent: const ClampingScrollPhysics(
            parent: AlwaysScrollableScrollPhysics(),
          ),
        ),
        _strip,
        _navigate,
      ),
    );
    return BlockSemantics(
      child: Semantics(
        key: const ValueKey('player-gestures'),
        container: true,
        explicitChildNodes: true,
        label: widget.label,
        onLongPress: widget.onLongPress,
        hint: context.l10n.playerGestureHint,
        customSemanticsActions: {
          if (widget.onNext != null)
            CustomSemanticsAction(label: context.l10n.next): () => _navigate(1),
          if (widget.onPrevious != null)
            CustomSemanticsAction(label: context.l10n.previous): () =>
                _navigate(-1),
          CustomSemanticsAction(label: context.l10n.minimizePlayer):
              widget.onMinimize,
        },
        child: Listener(
          onPointerDown: _pointerDown,
          onPointerMove: (event) {
            if (event.pointer == _pointer) {
              _velocity?.addPosition(event.timeStamp, event.position);
            }
          },
          onPointerUp: _pointerEnd,
          onPointerCancel: (event) => _pointerEnd(event, cancel: true),
          child: GestureDetector(
            excludeFromSemantics: true,
            behavior: HitTestBehavior.opaque,
            onLongPress: widget.onLongPress,
            onHorizontalDragStart: _swipeStarted,
            onHorizontalDragUpdate: _swipe,
            onHorizontalDragEnd: _swipeEnded,
            onHorizontalDragCancel: _swipeCancelled,
            onVerticalDragUpdate: (details) => _pullBy(details.delta.dy),
            child: ClipRect(
              child: AnimatedBuilder(
                animation: _pull,
                child: child,
                builder: (context, child) => Transform.translate(
                  key: const ValueKey('player-surface-translation'),
                  offset: Offset(0, _pull.value),
                  child: Opacity(
                    key: const ValueKey('player-surface-opacity'),
                    opacity:
                        (1 - _pull.value / MediaQuery.sizeOf(context).height)
                            .clamp(0.0, 1.0),
                    child: child,
                  ),
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

/// Lets the scrollable consume its scroll range before lending a pull to the
/// player. Returning the unused delta keeps reverse drags and flings native.
class _PlayerPullPhysics extends ScrollPhysics {
  const _PlayerPullPhysics({
    required this.onPull,
    required this.isPulling,
    super.parent,
  });

  final double Function(double) onPull;
  final bool Function() isPulling;

  @override
  _PlayerPullPhysics applyTo(ScrollPhysics? ancestor) => _PlayerPullPhysics(
    onPull: onPull,
    isPulling: isPulling,
    parent: buildParent(ancestor),
  );

  @override
  double applyPhysicsToUserOffset(ScrollMetrics position, double offset) =>
      isPulling() || position.pixels <= position.minScrollExtent
      ? onPull(offset)
      : super.applyPhysicsToUserOffset(position, offset);

  @override
  Simulation? createBallisticSimulation(
    ScrollMetrics position,
    double velocity,
  ) => isPulling() ? null : super.createBallisticSimulation(position, velocity);
}
