import 'dart:convert';

/// Stored tracks use integer row IDs; the rest of the app treats IDs as opaque
/// strings.
int trackRowId(String trackId) => int.parse(trackId);

/// Encodes IDs for the queries that read them with `json_each`.
String encodeTrackIds(Iterable<String> trackIds) =>
    jsonEncode([for (final id in trackIds) trackRowId(id)]);
