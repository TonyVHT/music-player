import 'dart:convert';

import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:musixflow/app/licenses.dart';
import 'package:musixflow/features/settings/presentation/settings_screens.dart';

import '../support/interface_harness.dart';

void main() {
  test(
    'native notice manifest includes libmpv, FFmpeg and their complete texts',
    () async {
      TestWidgetsFlutterBinding.ensureInitialized();
      final manifest = jsonDecode(
        await rootBundle.loadString('assets/legal/native_licenses.json'),
      ) as Map<String, dynamic>;
      expect(manifest['version'], '0.9.4');
      expect(manifest['nativeRelease'], 'r32');
      final entries = (manifest['licenses'] as List<dynamic>)
          .cast<Map<String, dynamic>>();
      expect(entries, hasLength(48));
      final names = entries
          .expand((e) => (e['packages'] as List<dynamic>).cast<String>())
          .toSet();
      expect(names, contains('libmpv'));
      expect(
        names.any((name) => name.toLowerCase().contains('ffmpeg')),
        isTrue,
      );
      expect(entries.every((e) => (e['text'] as String).isNotEmpty), isTrue);
      expect(
        entries.map((e) => e['text']).join('\n'),
        contains('GNU LESSER GENERAL PUBLIC LICENSE'),
      );
    },
  );

  test(
    'app registers offline native notices without creating an audio engine',
    () async {
      LicenseRegistry.reset();
      addTearDown(LicenseRegistry.reset);
      registerAppLicenses();
      final entries = await LicenseRegistry.licenses.toList();
      expect(entries.any((e) => e.packages.contains('libmpv')), isTrue);
      expect(
        entries.any(
          (e) => e.packages.contains('Unicode Character Database 17.0.0'),
        ),
        isTrue,
      );
      final unicode = entries.last.paragraphs.map((p) => p.text).join('\n');
      expect(unicode, contains('UNICODE LICENSE V3'));
    },
  );

  testWidgets(
    'the licenses route displays registry texts instead of the inventory note',
    (tester) async {
      LicenseRegistry.reset();
      addTearDown(LicenseRegistry.reset);
      LicenseRegistry.addLicense(
        () => Stream.value(
          LicenseEntryWithLineBreaks([
            'Verified component',
          ], 'Original offline license text.'),
        ),
      );
      await mountInterface(tester, language: 'en');
      final context = tester.element(find.byType(Scaffold).first);
      Navigator.of(
        context,
      ).push(MaterialPageRoute<void>(builder: (_) => const LicensesScreen()));
      await tester.pumpAndSettle();
      expect(find.byType(LicensePage), findsOneWidget);
      await tapVisible(tester, find.text('Verified component'));
      expect(
        find.textContaining('Original offline license text.'),
        findsOneWidget,
      );
      expect(
        find.textContaining('not a completed release inventory'),
        findsNothing,
      );
    },
  );
}
