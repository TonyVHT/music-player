import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:musixflow/core/music/music_models.dart';
import 'package:musixflow/features/playback/application/playback_session_controller.dart';
import 'package:musixflow/features/playback/presentation/playback_widgets.dart';

import '../support/interface_harness.dart';

Rect rect(WidgetTester tester, String key) =>
    tester.getRect(find.byKey(ValueKey(key)));

// Short names: the test font is about twice as wide as a real one, and this
// suite measures the layout rather than text wrapping.
final _tracks = [
  for (var i = 0; i < 3; i++)
    Track('s$i', 'Sol', 'Ana', 'Mar', 'Pop', 200, i, source: Uri.file('/$i')),
];

void main() {
  for (final size in const [
    Size(320, 568),
    Size(360, 640),
    Size(360, 800),
    Size(412, 1004),
    Size(430, 932),
    Size(568, 320),
    Size(640, 360),
    Size(800, 360),
    Size(1004, 412),
    Size(673, 841),
    Size(841, 673),
    Size(768, 1024),
    Size(1024, 768),
    Size(1024, 1366),
  ]) {
    testWidgets('player fits and stays balanced at $size', (tester) async {
      final container = await mountInterface(tester, tracks: _tracks);
      tester.view.physicalSize = size;
      tester.view.padding = const FakeViewPadding(top: 24, bottom: 24);
      container.read(playbackProvider.notifier).open(_tracks, _tracks[1]);
      await tester.pumpAndSettle();
      await tapVisible(
        tester,
        find.descendant(
          of: find.byType(MiniPlayer),
          matching: find.byType(ListTile),
        ),
      );
      expect(tester.takeException(), isNull);

      final screen = Offset.zero & size;
      for (final key in [
        'player-artwork',
        'player-track-title',
        'player-favorite',
        'playback-slider',
        'player-play',
        'player-next',
        'open-queue',
      ]) {
        if (size.height <= 320) {
          // Too short for every control at once; each must be reachable.
          await tester.ensureVisible(find.byKey(ValueKey(key)));
          await tester.pumpAndSettle();
        }
        final bounds = rect(tester, key);
        expect(screen.contains(bounds.topLeft), isTrue, reason: key);
        expect(bounds.right, lessThanOrEqualTo(size.width), reason: key);
        expect(bounds.bottom, lessThanOrEqualTo(size.height), reason: key);
      }

      final play = rect(tester, 'player-play').center.dx;
      expect(rect(tester, 'playback-slider').center.dx, closeTo(play, .5));
      expect(
        play - rect(tester, 'player-previous').center.dx,
        closeTo(rect(tester, 'player-next').center.dx - play, .5),
      );
      final artwork = rect(tester, 'player-artwork');
      if (size.width > size.height) {
        expect(artwork.right, lessThan(rect(tester, 'player-previous').left));
      } else {
        expect(artwork.center.dx, closeTo(size.width / 2, .5));
        expect(play, closeTo(size.width / 2, .5));
      }
    });
  }
}
