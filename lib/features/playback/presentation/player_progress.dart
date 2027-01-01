import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../../core/music/music_models.dart';
import '../../../shared/localization.dart';
import '../../../shared/widgets/common.dart';
import '../application/playback_progress.dart';
import '../application/playback_session_controller.dart';

/// Seek bar and time labels; a [preview] track shows a fixed starting position.
class PlayerProgress extends StatelessWidget {
  const PlayerProgress({super.key, this.preview});
  final Track? preview;

  @override
  Widget build(BuildContext context) {
    final track = preview;
    return Column(
      children: [
        SliderTheme(
          data: SliderTheme.of(context).copyWith(
            trackShape: const _SeekTrackShape(),
            thumbShape: const _SeekThumbShape(),
          ),
          child: track == null
              ? const _SeekBar()
              : Slider(
                  value: 0,
                  max: track.seconds.toDouble(),
                  onChanged: null,
                ),
        ),
        // The slider's touch height leaves a gap below its track. The labels
        // move into it without taking its touches.
        IgnorePointer(
          child: Transform.translate(
            offset: const Offset(0, -8),
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 20),
              child: track == null
                  ? const _PlaybackTime()
                  : _TimeLabels(position: 0, duration: track.seconds),
            ),
          ),
        ),
      ],
    );
  }
}

/// Aligns the track with the page's text margin while keeping the slider's
/// full 48 px touch height.
class _SeekTrackShape extends RoundedRectSliderTrackShape {
  const _SeekTrackShape();

  @override
  Rect getPreferredRect({
    required RenderBox parentBox,
    Offset offset = Offset.zero,
    required SliderThemeData sliderTheme,
    bool isEnabled = false,
    bool isDiscrete = false,
  }) {
    final height = sliderTheme.trackHeight!;
    return Rect.fromLTWH(
      offset.dx + 20,
      offset.dy + (parentBox.size.height - height) / 2,
      parentBox.size.width - 40,
      height,
    );
  }
}

/// Keeps the whole thumb within the ends of the track.
class _SeekThumbShape extends RoundSliderThumbShape {
  const _SeekThumbShape() : super(enabledThumbRadius: 7);

  @override
  void paint(
    PaintingContext context,
    Offset center, {
    required Animation<double> activationAnimation,
    required Animation<double> enableAnimation,
    required bool isDiscrete,
    required TextPainter labelPainter,
    required RenderBox parentBox,
    required SliderThemeData sliderTheme,
    required TextDirection textDirection,
    required double value,
    required double textScaleFactor,
    required Size sizeWithOverflow,
  }) {
    // Flutter already leaves half the track's height at each end.
    final inset = enabledThumbRadius - sliderTheme.trackHeight! / 2;
    super.paint(
      context,
      center.translate(inset * (1 - 2 * value), 0),
      activationAnimation: activationAnimation,
      enableAnimation: enableAnimation,
      isDiscrete: isDiscrete,
      labelPainter: labelPainter,
      parentBox: parentBox,
      sliderTheme: sliderTheme,
      textDirection: textDirection,
      value: value,
      textScaleFactor: textScaleFactor,
      sizeWithOverflow: sizeWithOverflow,
    );
  }
}

class _SeekBar extends ConsumerStatefulWidget {
  const _SeekBar();
  @override
  ConsumerState<_SeekBar> createState() => _SeekBarState();
}

class _SeekBarState extends ConsumerState<_SeekBar> {
  double? _draft;
  String? _entryId;
  bool _dragCancelled = false;

  @override
  Widget build(BuildContext context) {
    ref.listen(
      playbackProvider.select(
        (s) => (s.currentEntry?.id, s.isOpening, s.failure),
      ),
      (_, _) {
        if (_draft != null) {
          setState(() {
            _draft = null;
            _entryId = null;
            _dragCancelled = true;
          });
        }
      },
    );
    final duration = ref.watch(playbackDurationProvider);
    final seconds = duration > 0 ? duration : 1;
    final selected = ref.watch(
      playbackProvider.select(
        (s) =>
            (id: s.currentEntry?.id, blocked: s.failure != null || s.isOpening),
      ),
    );
    final position = ref.watch(playbackPositionProvider);
    final value = (_draft ?? position.toDouble())
        .clamp(0, seconds.toDouble())
        .toDouble();
    return Slider(
      key: const ValueKey('playback-slider'),
      value: value,
      max: seconds.toDouble(),
      divisions: seconds,
      label: formatTime(value.round()),
      semanticFormatterCallback: (value) =>
          '${context.l10n.progress}: ${formatTime(value.round())}',
      onChangeStart: selected.blocked
          ? null
          : (value) => setState(() {
              _entryId = selected.id;
              _draft = value;
              _dragCancelled = false;
            }),
      onChanged: selected.blocked
          ? null
          : (value) {
              if (_dragCancelled) return;
              if (_draft == null) {
                // Keyboard and semantic adjustments are discrete seek actions.
                ref.read(playbackProvider.notifier).seek(value.round());
              } else {
                setState(() => _draft = value);
              }
            },
      onChangeEnd: selected.blocked
          ? null
          : (value) {
              final sameEntry =
                  _entryId == ref.read(playbackProvider).currentEntry?.id;
              setState(() {
                _draft = null;
                _entryId = null;
                _dragCancelled = false;
              });
              if (sameEntry) {
                ref.read(playbackProvider.notifier).seek(value.round());
              }
            },
    );
  }
}

class _PlaybackTime extends ConsumerWidget {
  const _PlaybackTime();
  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final seconds = ref.watch(playbackDurationProvider);
    final position = ref.watch(playbackPositionProvider);
    return _TimeLabels(position: position, duration: seconds);
  }
}

class _TimeLabels extends StatelessWidget {
  const _TimeLabels({required this.position, required this.duration});
  final int position, duration;

  @override
  Widget build(BuildContext context) {
    final style = TextStyle(
      color: Theme.of(context).colorScheme.onSurfaceVariant,
      // Equal-width digits keep the label still while time advances.
      fontFeatures: const [FontFeature.tabularFigures()],
    );
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Text(formatTime(position), style: style),
        Text(formatTime(duration), style: style),
      ],
    );
  }
}
