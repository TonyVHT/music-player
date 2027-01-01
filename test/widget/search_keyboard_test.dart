import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:musixflow/l10n/generated/app_localizations.dart';

import '../support/interface_harness.dart';
import '../support/library_fixture.dart';

final _l = lookupAppLocalizations(const Locale('es'));

void main() {
  final track = find.byKey(ValueKey('library-track-${sampleTracks.first.id}'));
  final destinations = <String, Finder>{
    'the player': track,
    'the song actions': find.descendant(
      of: track,
      matching: find.byTooltip(_l.more),
    ),
    'the settings': find.byKey(const ValueKey('open-settings')),
  };
  for (final MapEntry(key: name, value: button) in destinations.entries) {
    testWidgets('returning from $name keeps the keyboard closed', (
      tester,
    ) async {
      await mountInterface(tester);
      final search = find.descendant(
        of: find.byKey(const ValueKey('search-input')),
        matching: find.byType(EditableText),
      );
      await tester.enterText(search, sampleTracks.first.title);
      await tester.pumpAndSettle();
      expect(tester.testTextInput.isVisible, isTrue);

      await tapVisible(tester, button);
      await tester.pumpAndSettle();
      expect(tester.testTextInput.isVisible, isFalse);
      tester.state<NavigatorState>(find.byType(Navigator).first).pop();
      await tester.pumpAndSettle();
      expect(track, findsOneWidget);
      expect(tester.testTextInput.isVisible, isFalse);
    });
  }
}
