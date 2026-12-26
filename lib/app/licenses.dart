import 'dart:convert';

import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';

/// Adds data notices independently of engine creation. Flutter registers the
/// Dart/Flutter package notices from its build-generated NOTICES asset.
void registerAppLicenses() {
  LicenseRegistry.addLicense(() async* {
    final manifest = jsonDecode(
      await rootBundle.loadString('assets/legal/native_licenses.json'),
    ) as Map<String, dynamic>;
    final entries = manifest['licenses'] as List<dynamic>;
    for (final item in entries) {
      final entry = item as Map<String, dynamic>;
      yield LicenseEntryWithLineBreaks(
        (entry['packages'] as List<dynamic>).cast<String>(),
        entry['text'] as String,
      );
    }
    yield LicenseEntryWithLineBreaks([
      'Unicode Character Database 17.0.0',
    ], await rootBundle.loadString('assets/legal/unicode.txt'));
  });
}
