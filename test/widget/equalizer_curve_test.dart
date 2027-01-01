import 'dart:async';

import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:musixflow/core/audio/equalizer_settings.dart';
import 'package:musixflow/features/equalizer/application/equalizer_controller.dart';
import 'package:musixflow/features/equalizer/presentation/band_tuning_screen.dart';
import 'package:musixflow/features/equalizer/presentation/equalizer_screen.dart';
import 'package:musixflow/features/equalizer/presentation/response_curve.dart';
import 'package:musixflow/features/home/presentation/home_screen.dart';
import 'package:musixflow/shared/widgets/common.dart';

import '../support/interface_harness.dart';

class _EqualizedEngine extends InterfaceAudioEngine
    implements AudioEngineEqualizer {
  final rates = StreamController<int>.broadcast();
  @override
  Stream<int> get equalizerRate => rates.stream;

  @override
  Future<void> setEqualizer(EqualizerSettings? settings) async {}

  @override
  Future<void> dispose() async {
    await rates.close();
    await super.dispose();
  }
}

void main() {
  testWidgets('the curve is drawn again at the rate of a new file', (
    tester,
  ) async {
    final engine = _EqualizedEngine();
    await mountInterface(tester, engine: engine);
    openScreen(
      tester.element(find.byType(HomeScreen)),
      const EqualizerScreen(),
    );
    await tester.pumpAndSettle();
    CustomPainter painter() => tester
        .widget<CustomPaint>(
          find.descendant(
            of: find.byType(ResponseCurve),
            matching: find.byType(CustomPaint),
          ),
        )
        .painter!;

    final initial = painter();
    engine.rates.add(48000);
    await tester.pumpAndSettle();
    expect(painter().shouldRepaint(initial), isFalse);
    engine.rates.add(192000);
    await tester.pumpAndSettle();
    expect(painter().shouldRepaint(initial), isTrue);
  });

  for (final (language, frequency, label) in [
    ('en', 'Frequency', '1.45 kHz'),
    ('es', 'Frecuencia', '1,45 kHz'),
  ]) {
    testWidgets('bands are tuned from the equalizer in $language', (
      tester,
    ) async {
      final container = await mountInterface(tester, language: language);
      openScreen(
        tester.element(find.byType(HomeScreen)),
        const EqualizerScreen(),
      );
      await tester.pumpAndSettle();
      expect(find.byType(ResponseCurve), findsOneWidget);
      await tapVisible(tester, find.byType(ResponseCurve));
      expect(find.byType(BandTuningScreen), findsOneWidget);

      EqualizerBand band(int index) =>
          container.read(equalizerProvider).bands[index];
      await tapVisible(tester, find.byKey(const ValueKey('band-shelf')));
      expect(band(0).isShelf, isTrue);
      expect(band(0).q, EqualizerBand.shelfQ);

      await tapVisible(tester, find.text('1 kHz'));
      expect(find.byKey(const ValueKey('band-shelf')), findsNothing);
      for (final (key, change) in [
        ('band-frequency', const Offset(30, 0)),
        ('band-gain', const Offset(60, 0)),
        ('band-q', const Offset(40, 0)),
      ]) {
        await tester.drag(
          find.descendant(
            of: find.byKey(ValueKey(key)),
            matching: find.byType(Slider),
          ),
          change,
        );
        await tester.pumpAndSettle();
      }
      expect(band(5).frequency, isNot(1000));
      expect(band(5).gain, greaterThan(0));
      expect(band(5).q, isNot(EqualizerBand.standardQ));

      container
          .read(equalizerProvider.notifier)
          .tuneBand(5, band(5).copyWith(frequency: 1450));
      await tester.pumpAndSettle();
      expect(find.text(label), findsNWidgets(2));
      final slider = tester.widget<Slider>(
        find.descendant(
          of: find.byKey(const ValueKey('band-frequency')),
          matching: find.byType(Slider),
        ),
      );
      expect(slider.semanticFormatterCallback!(0), '$frequency: 20 Hz');

      expect(
        slider.semanticFormatterCallback!(slider.value + .001),
        '$frequency: $label',
        reason: 'the exact value, although it is between two steps',
      );

      await tapVisible(tester, find.byKey(const ValueKey('reset-band')));
      expect(band(5), const EqualizerBand(1000));
      expect(band(0).isShelf, isTrue);
      expect(tester.takeException(), isNull);
    });
  }
}
