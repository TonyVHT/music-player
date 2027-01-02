import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:musixflow/app/track_sharer_provider.dart';
import 'package:musixflow/core/music/music_models.dart';
import 'package:musixflow/core/music/track_sharer.dart';

import '../support/interface_harness.dart';

class _FakeSharer implements TrackSharer {
  final shared = <Uri>[];
  bool hasFailed = false;

  @override
  Future<void> share(Uri source) async {
    if (hasFailed) throw const TrackShareFailure();
    shared.add(source);
  }
}

void main() {
  final source = Uri.parse('content://media/external/audio/media/7');
  final track = Track('7', 'Nube', 'Ana', 'Cielo', '', 60, 0, source: source);

  Future<void> openMenu(WidgetTester tester) =>
      tapVisible(tester, find.byIcon(Icons.more_horiz_rounded).first);

  testWidgets('a song is shared from its menu', (tester) async {
    final sharer = _FakeSharer();
    await mountInterface(
      tester,
      tracks: [track],
      overrides: [trackSharerProvider.overrideWithValue(sharer)],
    );
    await openMenu(tester);
    await tapVisible(tester, find.text('Compartir'));
    expect(sharer.shared, [source]);
    expect(find.byType(SnackBar), findsNothing);

    sharer.hasFailed = true;
    await openMenu(tester);
    await tapVisible(tester, find.text('Compartir'));
    expect(find.text('No se puede compartir esta canción.'), findsOneWidget);
  });

  testWidgets('sharing is hidden where the system cannot do it', (
    tester,
  ) async {
    await mountInterface(tester, tracks: [track]);
    await openMenu(tester);
    expect(find.text('Añadir a lista'), findsOneWidget);
    expect(find.text('Compartir'), findsNothing);
  });
}
