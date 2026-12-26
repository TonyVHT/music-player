import 'dart:async';

import 'package:flutter/gestures.dart';
import 'package:flutter/semantics.dart';
import 'package:material_ui/material_ui.dart';

import '../../../shared/localization.dart';

typedef PlayerSurfaceBuilder = Widget Function(
  BuildContext context,
  ScrollPhysics physics,
  ValueChanged<int> navigate,
);

/// Moves the entire player while preserving native scrolling and seek gestures.
class PlayerSurface extends StatefulWidget {
  const PlayerSurface({
    super.key,
    required this.identity,
    required this.label,
    required this.builder,
    required this.previewBuilder,
    required this.onMinimize,
    required this.onLongPress,
    this.onNext,
    this.onPrevious,
  });

  final Object? identity;
  final String label;
  final PlayerSurfaceBuilder builder;
  final Widget? Function(BuildContext, int) previewBuilder;
  final VoidCallback onMinimize, onLongPress;
  final VoidCallback? onNext, onPrevious;

  @override
  State<PlayerSurface> createState() => _PlayerSurfaceState();
}

class _PlayerSurfaceState extends State<PlayerSurface>
    with SingleTickerProviderStateMixin {
  final _offset = ValueNotifier(Offset.zero);
  late final _animation = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 240),
  )..addListener(_animate);
  Tween<Offset> _trajectory = Tween(begin: Offset.zero, end: Offset.zero);
  Offset _drag = Offset.zero;
  Widget? _preview;
  int _direction = 0;
  int _operation = 0;
  int? _pointer;
  VelocityTracker? _velocity;
  bool _committing = false;
  bool _horizontal = false;
  bool get _reduceMotion => MediaQuery.disableAnimationsOf(context);
  double get _width => MediaQuery.sizeOf(context).width;

  @override
  void didUpdateWidget(PlayerSurface oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.identity != widget.identity) _reset();
  }

  void _reset() {
    _operation++;
    _animation.stop();
    _drag = Offset.zero;
    _offset.value = Offset.zero;
    _preview = null;
    _direction = 0;
    _horizontal = false;
    _committing = false;
  }

  void _animate() => _offset.value = _trajectory.transform(
    Curves.easeOutCubic.transform(_animation.value),
  );

  void _position(Offset value) {
    _drag = value;
    if (!_reduceMotion) _offset.value = value;
  }

  Future<void> _settle(Offset target, {VoidCallback? action}) async {
    final operation = ++_operation;
    _committing = action != null;
    setState(() {});
    _trajectory = Tween(begin: _offset.value, end: target);
    try {
      if (!_reduceMotion) await _animation.forward(from: 0).orCancel;
      if (!mounted || operation != _operation) return;
      action?.call();
      if (mounted) setState(_reset);
    } on TickerCanceled {
      // A new session or disposal owns the next frame.
    }
  }

  void _prepare(int direction) {
    if (_direction == direction) return;
    setState(() {
      _direction = direction;
      _preview = widget.previewBuilder(context, direction);
    });
  }

  void _navigate(int direction) {
    final action = direction > 0 ? widget.onNext : widget.onPrevious;
    if (_committing || action == null) return;
    _prepare(direction);
    unawaited(_settle(Offset(direction * _width, 0), action: action));
  }

  void _horizontalStart(DragStartDetails _) {
    if (_committing) return;
    _animation.stop();
    _horizontal = true;
    _drag = _offset.value;
  }

  void _horizontalUpdate(DragUpdateDetails details) {
    if (_committing) return;
    final distance = (_drag.dx + details.delta.dx).clamp(-_width, _width);
    final direction = distance >= 0 ? 1 : -1;
    final available = direction > 0
        ? widget.onNext != null
        : widget.onPrevious != null;
    if (available) _prepare(direction);
    _position(Offset(available ? distance : distance.clamp(-28, 28), 0));
  }

  void _horizontalEnd(DragEndDetails details) {
    if (_committing) return;
    final distance = _drag.dx;
    final velocity = details.velocity.pixelsPerSecond.dx;
    final threshold = (_width * .22).clamp(64, 140);
    if (distance.abs() >= threshold ||
        (distance.abs() > 12 &&
            velocity.abs() > 650 &&
            distance * velocity > 0)) {
      final direction = distance >= 0 ? 1 : -1;
      final action = direction > 0 ? widget.onNext : widget.onPrevious;
      if (action != null) {
        _navigate(direction);
        return;
      }
    }
    unawaited(_settle(Offset.zero));
  }

  double _pull(double delta) {
    if (_committing || _horizontal) return delta;
    _animation.stop();
    final before = _drag.dy;
    final after = (before + delta).clamp(
      0.0,
      MediaQuery.sizeOf(context).height,
    );
    _position(Offset(0, after));
    return delta - (after - before);
  }

  void _pointerDown(PointerDownEvent event) {
    if (_committing || _pointer != null) return;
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
    if (_committing || _drag.dy <= 0) return;
    if (!cancel && (_drag.dy > 80 || (_drag.dy > 12 && speed > 650))) {
      _committing = true;
      widget.onMinimize();
    } else {
      unawaited(_settle(Offset.zero));
    }
  }

  @override
  void dispose() {
    _animation.dispose();
    _offset.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final child = RepaintBoundary(
      child: widget.builder(
        context,
        _PlayerPullPhysics(
          onPull: _pull,
          isPulling: () => _drag.dy > 0,
          parent: const ClampingScrollPhysics(
            parent: AlwaysScrollableScrollPhysics(),
          ),
        ),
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
            onHorizontalDragStart: _horizontalStart,
            onHorizontalDragUpdate: _horizontalUpdate,
            onHorizontalDragEnd: _horizontalEnd,
            onHorizontalDragCancel: () => unawaited(_settle(Offset.zero)),
            onVerticalDragUpdate: (details) => _pull(details.delta.dy),
            child: ClipRect(
              child: AnimatedBuilder(
                animation: _offset,
                child: child,
                builder: (context, child) {
                  final offset = _offset.value;
                  final opacity =
                      (1 - offset.dy / MediaQuery.sizeOf(context).height).clamp(
                        0.0,
                        1.0,
                      );
                  return Transform.translate(
                    key: const ValueKey('player-surface-translation'),
                    offset: Offset(0, offset.dy),
                    child: Opacity(
                      key: const ValueKey('player-surface-opacity'),
                      opacity: opacity,
                      child: Stack(
                        fit: StackFit.expand,
                        children: [
                          if (_preview != null && offset.dx != 0)
                            Transform.translate(
                              offset: Offset(
                                offset.dx - _direction * _width,
                                0,
                              ),
                              child: ExcludeSemantics(
                                child: IgnorePointer(
                                  child: RepaintBoundary(child: _preview),
                                ),
                              ),
                            ),
                          Transform.translate(
                            key: const ValueKey('player-page-translation'),
                            offset: Offset(offset.dx, 0),
                            child: AbsorbPointer(
                              absorbing: _committing,
                              child: child,
                            ),
                          ),
                        ],
                      ),
                    ),
                  );
                },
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
