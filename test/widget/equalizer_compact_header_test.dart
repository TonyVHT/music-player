import 'dart:io';

import 'package:flutter/foundation.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:musixflow/features/equalizer/application/equalizer_controller.dart';
import 'package:musixflow/features/equalizer/presentation/equalizer_screen.dart';
import 'package:musixflow/features/equalizer/presentation/presets_screen.dart';
import 'package:musixflow/features/home/presentation/home_screen.dart';
import 'package:musixflow/features/playback/application/playback_session_controller.dart';
import 'package:musixflow/features/playback/presentation/playback_widgets.dart';
import 'package:musixflow/l10n/generated/app_localizations.dart';
import 'package:musixflow/shared/widgets/common.dart';

import '../support/equalizer_fixture.dart';
import '../support/interface_harness.dart';
import '../support/library_fixture.dart';

Future<void> _loadRoboto() async {
  // Use the pinned Flutter SDK's font metrics, rather than Ahem's square glyphs,
  // to check whether the real Android toolbar title is ellipsized.
  final artifacts = File(Platform.resolvedExecutable).parent.parent.parent;
  final font = FontLoader('Roboto');
  for (final weight in ['Regular', 'Medium', 'Bold']) {
    final bytes = await File.fromUri(
      artifacts.uri.resolve('material_fonts/Roboto-$weight.ttf'),
    ).readAsBytes();
    font.addFont(Future.value(ByteData.sublistView(bytes)));
  }
  await font.load();
}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  WidgetController.hitTestWarningShouldBeFatal = true;
  setUpAll(_loadRoboto);
  for (final language in ['en', 'es']) {
    for (final configuration in [
      (size: const Size(360, 400), inset: 0.0, toolbar: false),
      (size: const Size(320, 480), inset: 0.0, toolbar: false),
      (size: const Size(499, 400), inset: 0.0, toolbar: false),
      (size: const Size(500, 400), inset: 0.0, toolbar: true),
      (size: const Size(568, 320), inset: 44.0, toolbar: false),
    ]) {
      testWidgets(
        'compact EQ keeps its full title at $configuration in $language',
        (tester) async {
          debugDefaultTargetPlatformOverride = TargetPlatform.android;
          addTearDown(() => debugDefaultTargetPlatformOverride = null);
          final container = await mountAdaptiveInterface(
            tester,
            size: configuration.size,
            scale: 1,
            language: language,
            theme: ThemeMode.dark,
            tracks: sampleTracks,
          );
          tester.view.padding = FakeViewPadding(
            top: 24,
            bottom: 24,
            left: configuration.inset,
            right: configuration.inset,
          );
          container
              .read(playbackProvider.notifier)
              .open(sampleTracks, sampleTracks.first);
          container.read(equalizerProvider.notifier).selectPreset('Rock');
          await tester.pumpAndSettle();
          openScreen(
            tester.element(find.byType(HomeScreen)),
            const EqualizerScreen(),
          );
          await tester.pumpAndSettle();
          final l = lookupAppLocalizations(Locale(language));
          final title = find.descendant(
            of: find.byType(AppBar),
            matching: find.text(l.equalizer),
          );
          final paragraph = tester.renderObject<RenderParagraph>(title);
          expect(paragraph.didExceedMaxLines, isFalse);
          expect(find.text(l.eqCaption), findsNothing);
          final toolbarPreset = find.descendant(
            of: find.byType(AppBar),
            matching: find.byKey(const ValueKey('eq-presets-compact')),
          );
          expect(
            toolbarPreset,
            configuration.toolbar ? findsOneWidget : findsNothing,
          );
          if (configuration.toolbar) {
            expect(
              find.byKey(const ValueKey('eq-switch-compact')),
              findsOneWidget,
            );
            await tapVisible(tester, toolbarPreset);
          } else {
            final scroll = find
                .descendant(
                  of: find.byType(EqualizerScreen),
                  matching: find.byType(Scrollable),
                )
                .first;
            expect(tester.getRect(scroll).height, greaterThanOrEqualTo(80));
            await tester.scrollUntilVisible(
              find.text(l.presets),
              120,
              scrollable: scroll,
            );
            expect(find.text('Rock'), findsOneWidget);
            expect(
              tester
                  .widget<SwitchListTile>(
                    find.byKey(const ValueKey('eq-switch')),
                  )
                  .onChanged,
              isNotNull,
            );
            await tapVisible(tester, find.text(l.presets));
          }
          expect(find.byType(PresetsScreen), findsOneWidget);
          await back(tester);
          final row = find.byKey(const ValueKey('eq-band-row-0'));
          final scroll = find
              .descendant(
                of: find.byType(EqualizerScreen),
                matching: find.byType(Scrollable),
              )
              .first;
          if (row.evaluate().isEmpty) {
            await tester.scrollUntilVisible(row, 120, scrollable: scroll);
          }
          await tester.ensureVisible(row);
          await tester.pumpAndSettle();
          final beforeGain = container
              .read(equalizerProvider)
              .bands
              .gains
              .first;
          final slider = tester.getRect(
            find.byKey(const ValueKey('eq-band-0')),
          );
          await tester.tapAt(Offset(slider.right - 24, slider.center.dy));
          await tester.pumpAndSettle();
          expect(
            container.read(equalizerProvider).bands.gains.first,
            isNot(beforeGain),
          );
          expect(container.read(playbackProvider).playing, isTrue);
          expect(
            tester.getRect(find.byType(MiniPlayer)).height,
            greaterThanOrEqualTo(48),
          );
          await tapVisible(
            tester,
            find.byKey(const ValueKey('save-equalizer')),
          );
          expect(find.byKey(const ValueKey('name-input')), findsOneWidget);
          expect(tester.takeException(), isNull);
        },
      );
    }
  }
}
