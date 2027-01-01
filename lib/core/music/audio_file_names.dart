/// Extensions in the format matrix of `docs/audio-formats.md`.
const _audioExtensions = {
  'aac',
  'flac',
  'm4a',
  'mp3',
  'oga',
  'ogg',
  'opus',
  'wav',
};

bool hasAudioExtension(String fileName) => _extensionStart(fileName) != null;

/// Title of a file without one: its name, minus a recognized extension (BR-05).
String titleFromFileName(String fileName) {
  final title = fileName.substring(0, _extensionStart(fileName));
  return title.trim().isEmpty ? fileName : title;
}

int? _extensionStart(String fileName) {
  final dot = fileName.lastIndexOf('.');
  if (dot < 0) return null;
  final extension = fileName.substring(dot + 1).toLowerCase();
  return _audioExtensions.contains(extension) ? dot : null;
}
