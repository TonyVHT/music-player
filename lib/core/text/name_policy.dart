import 'package:characters/characters.dart';

import 'text_normalization.dart';

enum NameFailure implements Exception { empty, invalid, duplicate }

/// Validates BR-02/BR-03 and returns the trimmed, NFC display name.
String validatedName(
  String value, {
  Iterable<String> existingNames = const [],
}) {
  final name = normalizedName(value);
  if (name.isEmpty) throw NameFailure.empty;
  if (name.characters.length > 25 ||
      name.contains(RegExp(r'[\r\n\u0085\u2028\u2029]'))) {
    throw NameFailure.invalid;
  }
  final key = identityKey(name);
  if (existingNames.any((existing) => identityKey(existing) == key)) {
    throw NameFailure.duplicate;
  }
  return name;
}
