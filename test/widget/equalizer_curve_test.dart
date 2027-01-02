import 'dart:async';
import 'dart:math';

import 'package:flutter_riverpod/flutter_riverpod.dart';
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
      await tapVisible(tester, find.text('31 Hz'));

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

  /// Where the point of a flat band is on screen.
  Offset pointOf(WidgetTester tester, double frequency) {
    final chart = tester.getRect(find.byType(ResponseCurve));
    return chart.topLeft +
        Offset(chart.width * log(frequency / 20) / log(1000), 90);
  }

  Future<ProviderContainer> open(WidgetTester tester, Widget screen) async {
    final container = await mountInterface(tester);
    openScreen(tester.element(find.byType(HomeScreen)), screen);
    await tester.pumpAndSettle();
    return container;
  }

  testWidgets('a point of the curve is dragged to change its gain', (
    tester,
  ) async {
    final container = await open(tester, const EqualizerScreen());
    List<EqualizerBand> bands() => container.read(equalizerProvider).bands;

    final gesture = await tester.startGesture(pointOf(tester, 1000));
    await gesture.moveBy(const Offset(4, -12));
    await gesture.moveBy(const Offset(20, -36));
    await tester.pump();
    expect(bands()[5].frequency, 1000);
    expect(bands()[5].gain, closeTo(6, .5));
    expect(bands()[5].gain % .5, 0);
    await gesture.moveBy(const Offset(0, -500));
    await tester.pump();
    expect(bands()[5].gain, maxBandGain);
    await gesture.up();
    await tester.pumpAndSettle();
    expect(bands().where((band) => band.gain != 0), hasLength(1));
    expect(find.byType(BandTuningScreen), findsNothing);
  });

  testWidgets('a drag away from the points scrolls the page', (tester) async {
    final container = await open(tester, const EqualizerScreen());
    final chart = find.byType(ResponseCurve);
    final before = tester.getTopLeft(chart).dy;
    await tester.dragFrom(
      tester.getTopLeft(chart) + const Offset(120, 30),
      const Offset(0, -120),
    );
    await tester.pumpAndSettle();
    expect(tester.getTopLeft(chart).dy, lessThan(before));
    expect(container.read(equalizerProvider).bands, standardBands);
  });

  testWidgets('a touched point opens the tuning of its band', (tester) async {
    await open(tester, const EqualizerScreen());
    await tester.tapAt(pointOf(tester, 8000));
    await tester.pumpAndSettle();
    final chip = find.widgetWithText(ChoiceChip, '8 kHz');
    expect(tester.widget<ChoiceChip>(chip).selected, isTrue);
    expect(chip.hitTestable(), findsOneWidget);
  });

  testWidgets('tuning moves a point in both directions', (tester) async {
    final container = await open(tester, const BandTuningScreen());
    EqualizerBand band() => container.read(equalizerProvider).bands[5];

    var gesture = await tester.startGesture(pointOf(tester, 1000));
    await gesture.moveBy(const Offset(0, 12));
    await gesture.moveBy(const Offset(8, 30));
    await gesture.up();
    await tester.pumpAndSettle();
    expect(band().frequency, 1000, reason: 'a finger is never quite vertical');
    expect(band().gain, closeTo(-5, .3));
    expect(
      tester
          .widget<ChoiceChip>(find.widgetWithText(ChoiceChip, '1 kHz'))
          .selected,
      isTrue,
    );

    container.read(equalizerProvider.notifier).resetEq();
    await tester.pumpAndSettle();
    gesture = await tester.startGesture(pointOf(tester, 1000));
    await gesture.moveBy(const Offset(12, 0));
    await gesture.moveBy(const Offset(50, 0));
    await gesture.up();
    await tester.pumpAndSettle();
    expect(band().frequency, greaterThan(1500));
    expect(band().gain, 0);
  });

  for (final (name, screen) in const [
    ('the equalizer', EqualizerScreen()),
    ('tuning', BandTuningScreen()),
  ]) {
    testWidgets('a point returned to its place restores the band in $name', (
      tester,
    ) async {
      final container = await open(tester, screen);
      // Between two steps of either screen.
      const original = EqualizerBand(1003.4, gain: .33);
      container.read(equalizerProvider.notifier).tuneBand(5, original);
      await tester.pumpAndSettle();
      EqualizerBand band() => container.read(equalizerProvider).bands[5];

      final gesture = await tester.startGesture(pointOf(tester, 1003.4));
      await gesture.moveBy(const Offset(12, 0));
      await gesture.moveBy(const Offset(40, -30));
      await tester.pump();
      expect(band(), isNot(original));
      await gesture.moveBy(const Offset(-40, 30));
      await tester.pump();
      expect(band(), original);
      await gesture.up();
      await tester.pumpAndSettle();
    });
  }

  testWidgets('a change of scale does not alter the way back', (tester) async {
    final container = await open(tester, const BandTuningScreen());
    final equalizer = container.read(equalizerProvider.notifier);
    for (final index in [3, 4, 6, 7]) {
      equalizer.setBand(index, 12);
    }
    // Its point is where a flat one would be.
    equalizer.tuneBand(5, const EqualizerBand(1000, gain: -5.9));
    await tester.pumpAndSettle();
    final chart = tester.getRect(find.byType(ResponseCurve));
    final gesture = await tester.startGesture(
      Offset(pointOf(tester, 1000).dx, chart.top + 90),
    );
    await gesture.moveBy(const Offset(0, -12));
    await gesture.moveBy(const Offset(0, -100));
    await tester.pump();
    final raised = container.read(equalizerProvider).bands[5];
    expect(raised.gain, greaterThan(5));
    for (var step = 0; step < 10; step++) {
      await gesture.moveBy(const Offset(0, 10));
      await tester.pump();
    }
    expect(container.read(equalizerProvider).bands[5].gain, -5.9);
    await gesture.up();
    await tester.pumpAndSettle();
  });

  testWidgets('a page can close while a point is held', (tester) async {
    await open(tester, const EqualizerScreen());
    final gesture = await tester.startGesture(pointOf(tester, 1000));
    await gesture.moveBy(const Offset(0, -30));
    await tester.pump();
    Navigator.of(tester.element(find.byType(EqualizerScreen))).pop();
    await tester.pumpAndSettle();
    await gesture.up();
    expect(tester.takeException(), isNull);
  });

  for (final (name, screen) in [
    ('the equalizer', const EqualizerScreen()),
    ('band tuning', const BandTuningScreen()),
  ]) {
    testWidgets('resetting everything from $name can be undone', (
      tester,
    ) async {
      final container = await open(tester, screen);
      final controller = container.read(equalizerProvider.notifier)
        ..tuneBand(0, const EqualizerBand(61, gain: 2.5))
        ..tuneBand(9, const EqualizerBand(9000, gain: -4, q: .7))
        ..setAutoPreamp(false)
        ..setPreamp(-3)
        ..savePreset('Mío');
      final before = container.read(equalizerProvider);
      await tester.pumpAndSettle();
      final reset = find.byKey(const ValueKey('reset-equalizer'));

      await tapVisible(tester, reset);
      expect(container.read(equalizerProvider).bands, standardBands);
      expect(container.read(equalizerProvider).automaticPreamp, isTrue);

      await tapVisible(tester, find.text('Deshacer'));
      final after = container.read(equalizerProvider);
      expect(after.bands, before.bands);
      expect(after.preamp, before.preamp);
      expect(after.automaticPreamp, isFalse);
      expect(after.preset, before.preset);
      expect(after.presets, hasLength(1));

      await tapVisible(tester, reset);
      controller
        ..setEnabled(true)
        ..deletePreset(before.preset);
      await tapVisible(tester, find.text('Deshacer'));
      expect(container.read(equalizerProvider).bands, before.bands);
      expect(container.read(equalizerProvider).preset, isEmpty);
      expect(container.read(equalizerProvider).eqEnabled, isTrue);

      await tapVisible(tester, reset);
      controller.tuneBand(3, const EqualizerBand(250, gain: 1));
      await tester.pumpAndSettle();
      expect(find.text('Deshacer'), findsNothing);
      controller.selectPreset('flat');
      await tester.pumpAndSettle();
      expect(tester.widget<OutlinedButton>(reset).onPressed, isNull);
      expect(tester.takeException(), isNull);
    });
  }

  testWidgets('a reset can be undone after turning the device', (tester) async {
    final container = await open(tester, const EqualizerScreen());
    container
        .read(equalizerProvider.notifier)
        .tuneBand(0, const EqualizerBand(61, gain: 2.5));
    final bands = container.read(equalizerProvider).bands;
    await tester.pumpAndSettle();
    await tapVisible(tester, find.byKey(const ValueKey('reset-equalizer')));

    const portrait = Size(430, 932);
    for (final size in [portrait.flipped, portrait]) {
      tester.view.physicalSize = size;
      await tester.pumpAndSettle();
    }
    await tapVisible(tester, find.text('Deshacer'));
    expect(container.read(equalizerProvider).bands, bands);
    expect(tester.takeException(), isNull);
  });
}
