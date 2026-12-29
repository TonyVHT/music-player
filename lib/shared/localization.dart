import 'package:material_ui/material_ui.dart';

import '../l10n/generated/app_localizations.dart';

extension LocalizedContext on BuildContext {
  AppLocalizations get l10n => AppLocalizations.of(this);
}

/// Labels for tags a file may lack, which are stored as empty strings (BR-05).
extension LocalizedMetadata on AppLocalizations {
  String artistLabel(String artist) =>
      artist.trim().isEmpty ? unknownArtist : artist;
  String albumLabel(String album) =>
      album.trim().isEmpty ? unknownAlbum : album;
  String genreLabel(String genre) => genre.trim().isEmpty ? otherGenre : genre;
}
