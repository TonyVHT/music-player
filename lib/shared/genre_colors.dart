import 'package:material_ui/material_ui.dart' show Color, HSLColor;

import '../core/text/text_normalization.dart';

/// The color of a known genre, or null for the default cover.
///
/// Spelling variants count as the same genre. A tag that lists several uses
/// the first one that is known.
Color? genreColor(String genre) {
  for (final name in genre.split(_separators)) {
    final key = searchable(name).replaceAll(_punctuation, '');
    if (_genres[_aliases[key] ?? key] case (final hue, final lightness)) {
      return HSLColor.fromAHSL(1, hue, .45, lightness).toColor();
    }
  }
  return null;
}

final _separators = RegExp(r'[;,/|]');
final _punctuation = RegExp(r"[\s\-_.&'’+]");

const _bright = .46, _deep = .33;

/// Hue and lightness, different for every genre.
const _genres = <String, (double, double)>{
  'rock': (0, _bright),
  'hardrock': (0, _deep),
  'salsa': (12, _bright),
  'metal': (12, _deep),
  'latin': (24, _bright),
  'country': (24, _deep),
  'indie': (36, _bright),
  'folk': (36, _deep),
  'hiphop': (48, _bright),
  'classical': (48, _deep),
  'merengue': (60, _bright),
  'techno': (60, _deep),
  'grunge': (75, _bright),
  'regionalmexican': (75, _deep),
  'ska': (90, _bright),
  'ranchera': (90, _deep),
  'punk': (105, _bright),
  'corrido': (105, _deep),
  'reggae': (120, _bright),
  'norteno': (120, _deep),
  'cumbia': (135, _bright),
  'world': (135, _deep),
  'acoustic': (150, _bright),
  'alternative': (150, _deep),
  'newage': (165, _bright),
  'folklore': (165, _deep),
  'house': (180, _bright),
  'soundtrack': (180, _deep),
  'electronic': (195, _bright),
  'ambient': (195, _deep),
  'dance': (210, _bright),
  'blues': (210, _deep),
  'jazz': (225, _bright),
  'instrumental': (225, _deep),
  'lofi': (240, _bright),
  'trance': (240, _deep),
  'rap': (255, _bright),
  'dubstep': (255, _deep),
  'soul': (270, _bright),
  'trap': (270, _deep),
  'rb': (285, _bright),
  'drumandbass': (285, _deep),
  'funk': (300, _bright),
  'disco': (300, _deep),
  'reggaeton': (315, _bright),
  'gospel': (315, _deep),
  'pop': (330, _bright),
  'bolero': (330, _deep),
  'kpop': (345, _bright),
  'bachata': (345, _deep),
};

const _aliases = {
  'rocknroll': 'rock',
  'rockandroll': 'rock',
  'classicrock': 'rock',
  'rockclasico': 'rock',
  'poprock': 'rock',
  'heavymetal': 'metal',
  'latina': 'latin',
  'latino': 'latin',
  'musicalatina': 'latin',
  'latinpop': 'latin',
  'indierock': 'indie',
  'indiepop': 'indie',
  'folkrock': 'folk',
  'clasica': 'classical',
  'musicaclasica': 'classical',
  'classicalmusic': 'classical',
  'regionalmexicano': 'regionalmexican',
  'mexicana': 'regionalmexican',
  'banda': 'regionalmexican',
  'mariachi': 'ranchera',
  'rancheras': 'ranchera',
  'punkrock': 'punk',
  'corridos': 'corrido',
  'corridostumbados': 'corrido',
  'nortena': 'norteno',
  'worldmusic': 'world',
  'acustico': 'acoustic',
  'acustica': 'acoustic',
  'alternativo': 'alternative',
  'alternativa': 'alternative',
  'alternativerock': 'alternative',
  'rockalternativo': 'alternative',
  'folclore': 'folklore',
  'folclor': 'folklore',
  'deephouse': 'house',
  'bandasonora': 'soundtrack',
  'ost': 'soundtrack',
  'score': 'soundtrack',
  'electronica': 'electronic',
  'edm': 'electronic',
  'electro': 'electronic',
  'ambiental': 'ambient',
  'chillout': 'ambient',
  'rnb': 'rb',
  'rhythmandblues': 'rb',
  'drumbass': 'drumandbass',
  'drumnbass': 'drumandbass',
  'dnb': 'drumandbass',
  'opera': 'classical',
  'regueton': 'reggaeton',
  'urbanolatino': 'reggaeton',
  'christian': 'gospel',
  'cristiana': 'gospel',
  'boleros': 'bolero',
};
