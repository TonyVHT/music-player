import 'package:flutter_test/flutter_test.dart';
import 'package:musixflow/core/text/name_policy.dart';
import 'package:musixflow/core/text/text_normalization.dart';

void main() {
  test(
    'BR-03 stores trimmed NFC and rejects canonical duplicate spellings',
    () {
      expect(validatedName('  Cafe\u0301  '), 'Café');
      expect(
        () => validatedName('Cafe\u0301', existingNames: ['CAFÉ']),
        throwsA(NameFailure.duplicate),
      );
      expect(validatedName('Cafe', existingNames: ['Café']), 'Cafe');
    },
  );

  test('full case folding handles expansions, sigma and Cherokee', () {
    for (final pair in [
      ('Straße', 'STRASSE'),
      ('Σίσυφος', 'ΣΊΣΥΦΟΣ'),
      ('ﬃ', 'FFI'),
      ('Ꭰ', 'ꭰ'),
      ('İ', 'i\u0307'),
    ]) {
      expect(
        identityKey(pair.$1),
        identityKey(pair.$2),
        reason: pair.toString(),
      );
      expect(
        () => validatedName(pair.$1, existingNames: [pair.$2]),
        throwsA(NameFailure.duplicate),
      );
    }
  });

  test('BR-02 counts graphemes and BR-03 rejects line breaks', () {
    expect(() => validatedName('  '), throwsA(NameFailure.empty));
    expect(() => validatedName('a' * 26), throwsA(NameFailure.invalid));
    final emoji = '👨‍👩‍👧‍👦' * 25;
    expect(validatedName(emoji), emoji);
    expect(() => validatedName('$emoji🙂'), throwsA(NameFailure.invalid));
    for (final separator in ['\n', '\r', '\u0085', '\u2028', '\u2029']) {
      expect(
        () => validatedName('a${separator}b'),
        throwsA(NameFailure.invalid),
      );
    }
  });

  test(
    'search removes diacritics separately from accent-preserving identity',
    () {
      expect(identityKey('Café'), isNot(identityKey('Cafe')));
      expect(
        searchable('  Corazón NIÑO Cafe\u0301 Straße  '),
        'corazon nino cafe strasse',
      );
      expect(searchable('ạộ'), 'ao');
      expect(normalizedName('가'), '가');
    },
  );
}
