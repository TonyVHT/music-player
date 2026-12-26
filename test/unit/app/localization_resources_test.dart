import 'dart:convert';
import 'dart:io';

import 'package:flutter_test/flutter_test.dart';

void main() {
  test('English and Spanish declare matching messages with template descriptions', () {
    final english = jsonDecode(
      File('lib/l10n/app_en.arb').readAsStringSync(),
    ) as Map<String, dynamic>;
    final spanish = jsonDecode(
      File('lib/l10n/app_es.arb').readAsStringSync(),
    ) as Map<String, dynamic>;
    final messages = english.keys.where((key) => !key.startsWith('@')).toSet();
    expect(spanish.keys.where((key) => !key.startsWith('@')).toSet(), messages);
    for (final key in messages) {
      expect(english[key], isA<String>(), reason: key);
      expect(spanish[key], isA<String>(), reason: key);
      expect(spanish[key], isNotEmpty, reason: key);
      expect(english['@$key'], contains('description'), reason: key);
      final metadata = english['@$key'] as Map<String, dynamic>;
      expect(
        metadata['description'],
        isNot(
          matches(
            r'^(Application interface|Music browsing and playback interaction|Development integration status):',
          ),
        ),
        reason:
            'Provide translator context for $key instead of repeating its key.',
      );
    }
  });
}
