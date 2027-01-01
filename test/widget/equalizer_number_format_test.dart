import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:musixflow/features/equalizer/application/equalizer_controller.dart';
import 'package:musixflow/features/equalizer/presentation/equalizer_screen.dart';
import 'package:musixflow/features/home/presentation/home_screen.dart';
import 'package:musixflow/shared/widgets/common.dart';

import '../support/interface_harness.dart';

void main() {
  for (final language in ['en', 'es']) {
    testWidgets(
      'band gains, preamp, tooltips and semantics use $language decimals',
      (tester) async {
        final container = await mountInterface(tester, language: language);
        final separator = language == 'es' ? ',' : '.';
        openScreen(
          tester.element(find.byType(HomeScreen)),
          const EqualizerScreen(),
        );
        await tester.pumpAndSettle();
        final band = find.byKey(const ValueKey('eq-band-0'));
        await tester.ensureVisible(band);
        await tester.pumpAndSettle();
        var slider = tester.widget<Slider>(band);
        expect(slider.label, '0${separator}0 dB');
        expect(
          slider.semanticFormatterCallback!(1.5),
          contains('1${separator}5 dB'),
        );
        expect(find.byTooltip('31 Hz +0${separator}5 dB'), findsOneWidget);
        container.read(equalizerProvider.notifier).setBand(0, 1.5);
        await tester.pumpAndSettle();
        slider = tester.widget<Slider>(band);
        expect(slider.label, '1${separator}5 dB');
        expect(find.text('+1${separator}5 dB'), findsOneWidget);
        container.read(equalizerProvider.notifier).setAutoPreamp(false);
        container.read(equalizerProvider.notifier).setPreamp(-2.5);
        await tester.pumpAndSettle();
        final preamp = find.byWidgetPredicate((w) => w is Slider && w.max == 0);
        await tester.scrollUntilVisible(
          preamp,
          250,
          scrollable: find.byType(Scrollable).first,
        );
        await tester.pumpAndSettle();
        final preampSlider = tester.widget<Slider>(preamp);
        expect(preampSlider.label, '-2${separator}5 dB');
        expect(
          preampSlider.semanticFormatterCallback!(-2.5),
          contains('-2${separator}5 dB'),
        );
      },
    );
  }
}
