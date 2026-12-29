import 'package:unorm_dart/unorm_dart.dart' as unorm;

import 'unicode_case_folding.g.dart';

/// Unicode 17.0.0 NFC for stored display names (unorm_dart 0.3.2).
String normalizedName(String value) => unorm.nfc(value.trim());

/// Locale-independent full case folding followed by NFC, preserving accents.
String identityKey(String value) => _isAscii(value)
    ? value.trim().toLowerCase()
    : unorm.nfc(_caseFold(normalizedName(value)));

/// ASCII is already normalized and its case folding is plain lowercasing.
bool _isAscii(String value) => value.codeUnits.every((unit) => unit < 0x80);

String _caseFold(String value) => String.fromCharCodes([
  for (final rune in value.runes)
    ...(unicodeCaseFolding[rune]?.runes ?? [rune]),
]);

final _marks = RegExp(r'\p{M}', unicode: true);

/// Search keys intentionally remove marks; identity keys retain them.
String searchable(String value) => _isAscii(value)
    ? value.trim().toLowerCase()
    : unorm.nfd(_caseFold(normalizedName(value))).replaceAll(_marks, '');
