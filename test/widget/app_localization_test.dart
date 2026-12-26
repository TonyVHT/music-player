import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:musixflow/app/app.dart';
import 'package:musixflow/features/home/presentation/home_screen.dart';

void main() {
  testWidgets('uses English for an English device locale', (tester) async {
    await pumpLocalizedApp(tester, const [Locale('en', 'US')]);

    expect(find.text('Your library is empty'), findsOneWidget);
    expect(find.text('MusicXFlow'), findsOneWidget);
    expect(tester.takeException(), isNull);
  });

  testWidgets('uses Spanish for a regional Spanish device locale', (
    tester,
  ) async {
    await pumpLocalizedApp(tester, const [Locale('es', 'MX')]);

    expect(find.text('Tu biblioteca está vacía'), findsOneWidget);
    expect(find.text('MusicXFlow'), findsOneWidget);
    expect(tester.takeException(), isNull);
  });

  testWidgets('falls back to English for unsupported device locales', (
    tester,
  ) async {
    await pumpLocalizedApp(tester, const [Locale('fr', 'FR')]);

    final homeContext = tester.element(find.byType(HomeScreen));

    expect(Localizations.localeOf(homeContext), const Locale('en'));
    expect(find.text('Your library is empty'), findsOneWidget);
    expect(tester.takeException(), isNull);
  });

  testWidgets('updates visible messages when the device language changes', (
    tester,
  ) async {
    await pumpLocalizedApp(tester, const [Locale('en')]);

    tester.binding.platformDispatcher.localesTestValue = const [Locale('es')];
    await tester.pumpAndSettle();

    expect(find.text('Tu biblioteca está vacía'), findsOneWidget);
    expect(find.text('Your library is empty'), findsNothing);
    expect(find.text('MusicXFlow'), findsOneWidget);
    expect(tester.takeException(), isNull);
  });
}

Future<void> pumpLocalizedApp(WidgetTester tester, List<Locale> locales) async {
  tester.binding.platformDispatcher.localesTestValue = locales;
  addTearDown(tester.binding.platformDispatcher.clearLocalesTestValue);

  await tester.pumpWidget(const ProviderScope(child: App()));
  await tester.pumpAndSettle();
}
