import 'dart:math' as math;

import 'package:material_ui/material_ui.dart' show Color;

import '../core/text/text_normalization.dart';

/// The color of a known genre, or null for the default cover.
///
/// Spelling variants count as the same genre. A tag that lists several uses
/// the first one that is known.
Color? genreColor(String genre) {
  for (final name in genre.split(_separators)) {
    final key = searchable(name).replaceAll(_punctuation, '');
    if (_genres[_aliases[key] ?? key] case (final hue, final tone)) {
      return _oklch(tone.lightness, tone.chroma, hue + 25);
    }
  }
  return null;
}

final _separators = RegExp(r'[;,/|]');
final _punctuation = RegExp(r"[\s\-_.&'’+]");

typedef _Tone = ({double lightness, double chroma});
const _Tone _bright = (lightness: .58, chroma: .105);
const _Tone _deep = (lightness: .43, chroma: .075);

/// Converts from OKLCH, where equal lightness looks equal in every hue. In HSL,
/// greens and yellows look much brighter than blues.
Color _oklch(double lightness, double chroma, double hue) {
  final a = chroma * math.cos(hue * math.pi / 180);
  final b = chroma * math.sin(hue * math.pi / 180);
  final l = math.pow(lightness + .3963377774 * a + .2158037573 * b, 3);
  final m = math.pow(lightness - .1055613458 * a - .0638541728 * b, 3);
  final s = math.pow(lightness - .0894841775 * a - 1.2914855480 * b, 3);
  double encode(double linear) {
    final value = linear.clamp(0.0, 1.0);
    return value <= .0031308
        ? value * 12.92
        : 1.055 * math.pow(value, 1 / 2.4) - .055;
  }

  return Color.from(
    alpha: 1,
    red: encode(4.0767416621 * l - 3.3077115913 * m + .2309699292 * s),
    green: encode(-1.2684380046 * l + 2.6097574011 * m - .3413193965 * s),
    blue: encode(-.0041960863 * l - .7034186147 * m + 1.7076147010 * s),
  );
}

/// Hue and tone, different for every genre.
const _genres = <String, (double, _Tone)>{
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
