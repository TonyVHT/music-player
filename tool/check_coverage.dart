import 'dart:io';

const _minimumCoveragePercent = 80;
const _nativeAdapters = {'lib/core/audio/mpv_audio_engine.dart'};
// These declaration-only libraries produce no executable LCOV records.
const _declarationsOnly = {
  'lib/core/audio/audio_engine.dart',
  'lib/core/audio/audio_engine_failure.dart',
  'lib/features/equalizer/application/built_in_presets.dart',
  'lib/features/equalizer/domain/equalizer_repository.dart',
};

void main(List<String> arguments) {
  if (arguments.length > 1) {
    stderr.writeln('Usage: dart run tool/check_coverage.dart [lcov-file]');
    exitCode = 2;
    return;
  }

  final file = File(
    arguments.isEmpty ? 'coverage/lcov.info' : arguments.single,
  );
  try {
    if (!checkCoverage(
      file.readAsStringSync(),
      requiredSources: requiredCoverageSources(Directory.current),
      writeLine: stdout.writeln,
    )) {
      exitCode = 1;
    }
  } on FileSystemException catch (error) {
    stderr.writeln('Cannot read coverage report: ${error.message}');
    exitCode = 1;
  } on FormatException catch (error) {
    stderr.writeln('Invalid coverage report: ${error.message}');
    exitCode = 1;
  }
}

bool checkCoverage(
  String report, {
  Iterable<String> requiredSources = const [],
  required void Function(String) writeLine,
}) {
  final sources = <String, Map<int, bool>>{};
  Map<int, bool>? currentLines;
  final root = '${Directory.current.absolute.path.replaceAll('\\', '/')}/';

  for (final line in report.split('\n')) {
    if (line.startsWith('SF:')) {
      var source = line.substring(3).trim().replaceAll('\\', '/');
      if (source.startsWith(root)) source = source.substring(root.length);
      if (source.startsWith('./')) source = source.substring(2);
      currentLines = _isIncluded(source)
          ? sources.putIfAbsent(source, () => <int, bool>{})
          : null;
    } else if (line.startsWith('end_of_record')) {
      currentLines = null;
    } else if (line.startsWith('DA:') && currentLines != null) {
      final fields = line.substring(3).trim().split(',');
      if (fields.length < 2) throw const FormatException('Invalid DA record');
      final number = int.parse(fields[0]);
      final hits = int.parse(fields[1]);
      if (number < 1 || hits < 0) {
        throw const FormatException('Invalid line number or hit count');
      }
      currentLines[number] = (currentLines[number] ?? false) || hits > 0;
    }
  }

  final missing =
      requiredSources
          .toSet()
          .where((source) => sources[source]?.isNotEmpty != true)
          .toList()
        ..sort();
  if (missing.isNotEmpty) {
    for (final source in missing) {
      writeLine('Missing executable coverage records for $source');
    }
    return false;
  }

  var covered = 0;
  var total = 0;
  final entries = sources.entries.toList()
    ..sort((first, second) => first.key.compareTo(second.key));
  for (final entry in entries) {
    final source = entry.key;
    final lines = entry.value;
    final hits = lines.values.where((hit) => hit).length;
    covered += hits;
    total += lines.length;
    writeLine('$source: $hits/${lines.length} executable lines covered');
  }

  if (total == 0) {
    writeLine('No executable lines measured in the business-logic scope.');
    return false;
  }

  final percent = (100 * covered / total).toStringAsFixed(2);
  writeLine(
    'Business-logic coverage: $percent% ($covered/$total; '
    'minimum $_minimumCoveragePercent%)',
  );
  return covered * 100 >= total * _minimumCoveragePercent;
}

List<String> requiredCoverageSources(Directory projectRoot) {
  final root = '${projectRoot.absolute.path.replaceAll('\\', '/')}/';
  final library = Directory('${root}lib');
  final sources = <String>[];
  for (final file
      in library
          .listSync(recursive: true, followLinks: false)
          .whereType<File>()) {
    final source = file.path.replaceAll('\\', '/').substring(root.length);
    if (_isIncluded(source) && !_declarationsOnly.contains(source)) {
      sources.add(source);
    }
  }
  return sources..sort();
}

bool _isIncluded(String source) {
  if (!source.endsWith('.dart') ||
      _nativeAdapters.contains(source) ||
      source.endsWith('.g.dart') ||
      source.endsWith('.freezed.dart') ||
      source.contains('/vendor/') ||
      source.contains('/vendored/')) {
    return false;
  }

  return source.startsWith('lib/core/') ||
      RegExp(r'^lib/features/[^/]+/(domain|application|data/repositories)/')
          .hasMatch(source);
}
