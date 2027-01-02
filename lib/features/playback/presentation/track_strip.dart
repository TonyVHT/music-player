import 'package:flutter/physics.dart';
import 'package:material_ui/material_ui.dart';

import '../../../core/music/music_models.dart';

typedef _Pages = ({int center, Map<int, Track> tracks});

/// Songs side by side, each at its own index, that slide past the center of
/// the player. The next song is always on the right.
class TrackStrip {
  TrackStrip(TickerProvider vsync, Track? track)
    : _position = AnimationController.unbounded(vsync: vsync),
      _pages = ValueNotifier(_only(track)) {
    _position.addStatusListener((status) {
      if (status.isCompleted) {
        _pages.value = _only(_track, _pages.value.center);
      }
    });
  }

  /// Starts and stops gently, and keeps its speed if the target moves.
  static final _spring = SpringDescription.withDampingRatio(
    mass: 1,
    stiffness: 400,
  );

  static _Pages _only(Track? track, [int center = 0]) =>
      (center: center, tracks: {center: ?track});

  /// The index in the middle of the player.
  final AnimationController _position;
  final ValueNotifier<_Pages> _pages;

  Track? get _track => _pages.value.tracks[_pages.value.center];

  /// How many pages away from the current song, to the right if positive.
  double get offset => _position.value - _pages.value.center;

  /// Shows [track] at once.
  void jumpTo(Track? track) {
    _position.value = 0;
    _pages.value = _only(track);
  }

  /// Updates the current song, for example after a rescan.
  void replace(Track? track) => _show(track, _pages.value.center);

  /// Makes [track] the current song and slides to it from wherever the strip is.
  void advance(Track? track, int direction) {
    _show(track, _pages.value.center + direction);
    settle();
  }

  void showNeighbor(Track? track, int direction) {
    final (:center, :tracks) = _pages.value;
    final index = center + direction;
    if (tracks[index] == track) return;
    _pages.value = (
      center: center,
      tracks: {...tracks..remove(index), index: ?track},
    );
  }

  void _show(Track? track, int center) => _pages.value = (
    center: center,
    tracks: {
      for (final MapEntry(:key, :value) in _pages.value.tracks.entries)
        // Songs further away left the player already.
        if (key != center && (key - _position.value).abs() < 1.5) key: value,
      center: ?track,
    },
  );

  void hold() => _position.stop();

  void dragTo(double offset) => _position.value = _pages.value.center + offset;

  /// Slides to the current song. [velocity] is in pages per second.
  void settle({double? velocity}) {
    final target = _pages.value.center.toDouble();
    _position.animateWith(
      SpringSimulation(
        _spring,
        _position.value,
        target,
        velocity ?? (_position.isAnimating ? _position.velocity : 0),
        tolerance: const Tolerance(distance: .002, velocity: .02),
        snapToEnd: true,
      ),
    );
  }

  void dispose() {
    _position.dispose();
    _pages.dispose();
  }
}

/// A part of the player that slides with the songs of [strip].
class TrackStripSlot extends StatelessWidget {
  const TrackStripSlot({super.key, required this.strip, required this.builder});
  final TrackStrip strip;
  final Widget Function(Track track, {required bool isCurrent}) builder;

  @override
  Widget build(BuildContext context) => ClipRect(
    child: ValueListenableBuilder(
      valueListenable: strip._pages,
      builder: (context, pages, _) => Stack(
        children: [
          for (final MapEntry(key: index, value: track) in pages.tracks.entries)
            if (index == pages.center)
              _page(index, builder(track, isCurrent: true))
            else
              Positioned(
                top: 0,
                left: 0,
                right: 0,
                child: ExcludeSemantics(
                  child: IgnorePointer(
                    child: _page(index, builder(track, isCurrent: false)),
                  ),
                ),
              ),
        ],
      ),
    ),
  );

  Widget _page(int index, Widget child) => AnimatedBuilder(
    animation: strip._position,
    builder: (context, child) => FractionalTranslation(
      translation: Offset(index - strip._position.value, 0),
      child: child,
    ),
    child: RepaintBoundary(
      child: SizedBox(width: double.infinity, child: child),
    ),
  );
}
