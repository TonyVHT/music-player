import 'dart:io';

import 'package:flutter_test/flutter_test.dart';

import '../../../tool/check_coverage.dart';

void main() {
  test('rejects a report that omits a required source', () {
    final output = <String>[];
    final valid = checkCoverage(
      _report(1, 1, source: 'lib/core/covered.dart'),
      requiredSources: ['lib/core/covered.dart', 'lib/core/unloaded.dart'],
      writeLine: output.add,
    );

    expect(valid, isFalse);
    expect(output.single, contains('lib/core/unloaded.dart'));
  });

  test('rejects an empty record for a required source', () {
    final output = <String>[];
    final valid = checkCoverage(
      '${_report(1, 1, source: 'lib/core/covered.dart')}'
      'SF:lib/core/unloaded.dart\nend_of_record\n',
      requiredSources: ['lib/core/covered.dart', 'lib/core/unloaded.dart'],
      writeLine: output.add,
    );

    expect(valid, isFalse);
    expect(output.single, contains('lib/core/unloaded.dart'));
  });

  test('discovers scoped files without relying on test imports', () {
    final root = Directory.systemTemp.createTempSync('musixflow-coverage-');
    addTearDown(() => root.deleteSync(recursive: true));
    final sources = {
      'lib/core/unimported_policy.dart': 'bool allowed() => true;',
      'lib/features/playback/application/new_controller.dart':
          'void execute() {}',
      'lib/core/audio/audio_engine.dart':
          'abstract interface class AudioEngine {}',
      'lib/core/audio/audio_engine_failure.dart':
          'enum AudioEngineFailure { unavailable }',
      'lib/features/equalizer/application/built_in_presets.dart':
          'const builtInGains = <String, List<double>>{};',
      'lib/core/audio/mpv_audio_engine.dart': 'void nativeAdapter() {}',
      'lib/core/generated.g.dart': 'void generated() {}',
      'lib/features/home/presentation/home_screen.dart': 'void render() {}',
    };
    for (final entry in sources.entries) {
      final file = File('${root.path}/${entry.key}');
      file.parent.createSync(recursive: true);
      file.writeAsStringSync(entry.value);
    }

    expect(requiredCoverageSources(root), [
      'lib/core/unimported_policy.dart',
      'lib/features/playback/application/new_controller.dart',
    ]);
  });

  test('accepts the exact coverage threshold', () {
    final output = <String>[];

    expect(checkCoverage(_report(80, 100), writeLine: output.add), isTrue);
    expect(output.last, contains('80.00% (80/100'));
  });

  test('rejects coverage below the threshold', () {
    final output = <String>[];
    expect(checkCoverage(_report(79, 100), writeLine: output.add), isFalse);
    expect(output.last, contains('79.00% (79/100'));
  });

  test(
    'combines repeated records without double-counting executable lines',
    () {
      const report = '''
SF:lib/core/example.dart
DA:1,1
DA:2,0
DA:3,0
end_of_record
SF:lib/core/example.dart
DA:1,0
DA:2,1
DA:3,1
end_of_record
''';
      final output = <String>[];

      expect(checkCoverage(report, writeLine: output.add), isTrue);
      expect(output.last, contains('100.00% (3/3'));
    },
  );

  test('measures only the documented business-logic scope', () {
    final output = <String>[];
    final report = [
      for (final source in [
        'lib/core/audio/example.dart',
        'lib/features/playback/application/example.dart',
        'lib/features/library/domain/example.dart',
        'lib/features/library/data/repositories/example.dart',
      ])
        _report(1, 1, source: source),
      for (final source in [
        'lib/app/app.dart',
        'lib/features/home/presentation/home_screen.dart',
        'lib/features/library/data/adapters/example.dart',
        'lib/core/audio/mpv_audio_engine.dart',
        'lib/l10n/generated/app_localizations.dart',
        'lib/core/example.g.dart',
        'lib/core/example.freezed.dart',
        'lib/core/vendor/example.dart',
        'lib/core/vendored/example.dart',
      ])
        _report(0, 10, source: source),
    ].join('\n');

    expect(checkCoverage(report, writeLine: output.add), isTrue);
    expect(output, hasLength(5));
    expect(output.last, contains('100.00% (4/4'));
  });

  test('rejects an empty measured scope', () {
    final output = <String>[];

    expect(checkCoverage('', writeLine: output.add), isFalse);
    expect(output.single, contains('No executable lines'));
    expect(
      checkCoverage(
        'SF:lib/core/contract.dart\nend_of_record',
        writeLine: output.add,
      ),
      isFalse,
    );
  });

  test('normalizes absolute source paths', () {
    final output = <String>[];
    final source = '${Directory.current.absolute.path}/lib/core/example.dart';

    expect(
      checkCoverage(_report(1, 1, source: source), writeLine: output.add),
      isTrue,
    );
    expect(output.first, startsWith('lib/core/example.dart:'));
  });

  test('rejects malformed line coverage instead of accepting the report', () {
    expect(
      () => checkCoverage(
        'SF:lib/core/example.dart\nDA:invalid,1',
        writeLine: print,
      ),
      throwsFormatException,
    );
    expect(
      () =>
          checkCoverage('SF:lib/core/example.dart\nDA:1,-1', writeLine: print),
      throwsFormatException,
    );
  });
}

String _report(
  int covered,
  int total, {
  String source = 'lib/core/example.dart',
}) {
  final lines = List.generate(
    total,
    (index) => 'DA:${index + 1},${index < covered ? 1 : 0}',
  ).join('\n');
  return 'SF:$source\n$lines\nend_of_record\n';
}
