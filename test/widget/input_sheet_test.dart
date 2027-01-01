import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:musixflow/app/app.dart';
import 'package:musixflow/app/preferences.dart';

import 'package:musixflow/features/library/application/library_controller.dart';

import '../support/interface_harness.dart';

void main() {
  WidgetController.hitTestWarningShouldBeFatal = true;
  for (final size in [
    const Size(360, 760),
    const Size(800, 360),
    const Size(640, 320),
  ]) {
    for (final language in ['es', 'en']) {
      testWidgets(
        'name sheet preserves draft and reaches save with keyboard: $size $language',
        (tester) async {
          tester.view.physicalSize = size;
          tester.view.devicePixelRatio = 1;
          addTearDown(tester.view.reset);
          final container = ProviderContainer();
          addTearDown(container.dispose);
          container.read(preferencesProvider.notifier).setLanguage(language);
          await tester.pumpWidget(
            UncontrolledProviderScope(
              container: container,
              child: MediaQuery.fromView(
                view: tester.view,
                child: Builder(
                  builder: (context) => MediaQuery(
                    data: MediaQuery.of(context)
                        .copyWith(textScaler: const TextScaler.linear(1.3)),
                    child: const App(),
                  ),
                ),
              ),
            ),
          );
          await tester.pumpAndSettle();
          await tester.tap(find.byKey(const ValueKey('nav-1')));
          await tester.pumpAndSettle();
          await tapVisible(
            tester,
            find.byKey(const ValueKey('create-playlist')),
          );
          tester.view.viewInsets = FakeViewPadding(
            bottom: size.height > 400 ? 300 : 200,
          );
          await tester.pumpAndSettle();
          final input = find.byKey(const ValueKey('name-input'));
          await tester.enterText(input, '   ');
          await tester.testTextInput.receiveAction(TextInputAction.done);
          await tester.pumpAndSettle();
          expect(
            find.text(
              language == 'es' ? 'Escribe un nombre.' : 'Enter a name.',
            ),
            findsOneWidget,
          );
          await tester.enterText(input, 'Borrador');
          await tester.binding.handlePopRoute();
          await tester.pumpAndSettle();
          expect(input, findsOneWidget);
          expect(find.text('Borrador'), findsOneWidget);
          tester.view.resetViewInsets();
          await tester.pumpAndSettle();
          tester.view.viewInsets = FakeViewPadding(
            bottom: size.height > 400 ? 300 : 200,
          );
          await tester.pumpAndSettle();
          final save = find.byKey(const ValueKey('save-name'));
          await tester.ensureVisible(save);
          await tester.pumpAndSettle();
          expect(
            tester.getRect(save).bottom,
            lessThanOrEqualTo(
              size.height - (size.height > 400 ? 300 : 200) + .5,
            ),
          );
          await tester.tap(save);
          tester.view.resetViewInsets();
          await tester.pumpAndSettle();
          expect(
            container.read(libraryProvider).playlists.last.name,
            'Borrador',
          );
          expect(tester.takeException(), isNull);
        },
      );
    }
  }
}
