import 'package:flutter_test/flutter_test.dart';
import 'package:musixflow/shared/genre_colors.dart';

void main() {
  test('known genres have different colors', () {
    const genres = [
      'Rock', 'Hard Rock', 'Metal', 'Punk', 'Grunge', 'Indie', 'Alternative', //
      'Pop', 'K-Pop', 'Hip-Hop', 'Rap', 'Trap', 'R&B', 'Soul', 'Funk', //
      'Disco', 'Jazz', 'Blues', 'Classical', 'Soundtrack', 'Electronic', //
      'House', 'Techno', 'Trance', 'Dubstep', 'Drum & Bass', 'Ambient', //
      'Dance', 'Lo-Fi', 'Reggae', 'Ska', 'Reggaeton', 'Latin', 'Salsa', //
      'Merengue', 'Bachata', 'Cumbia', 'Bolero', 'Ranchera', 'Corrido', //
      'Regional Mexican', 'Norteño', 'Folk', 'Country', 'Gospel', 'World', //
      'Acoustic', 'New Age', 'Folklore', 'Instrumental',
    ];
    final colors = genres.map(genreColor).toList();
    expect(colors, isNot(contains(null)));
    expect(colors.toSet(), hasLength(genres.length));
  });

  test('no genre color looks much brighter than the others', () {
    double whiteContrast(String genre) =>
        1.05 / (genreColor(genre)!.computeLuminance() + .05);
    for (final genre in ['Rock', 'Merengue', 'Ska', 'Reggae', 'House', 'Rap']) {
      expect(whiteContrast(genre), inInclusiveRange(4, 5), reason: genre);
    }
    for (final genre in ['Metal', 'Techno', 'Norteño', 'Trance', 'Disco']) {
      expect(whiteContrast(genre), inInclusiveRange(7, 9), reason: genre);
    }
  });

  test('spelling, accents, and translations do not change the color', () {
    for (final (first, second) in [
      ('Hip-Hop', 'hip hop'),
      ('R&B', 'RnB'),
      ('Electronic', 'Electrónica'),
      ('Classical', 'Música Clásica'),
      ('Drum & Bass', 'Drum and Bass'),
      ('Reggaeton', 'REGUETÓN'),
      ('Rock', 'Nightcore; Rock / Pop'),
    ]) {
      expect(genreColor(second), isNotNull, reason: second);
      expect(genreColor(second), genreColor(first), reason: second);
    }
  });

  test('missing and unknown genres have no color', () {
    for (final genre in ['', '  ', ';', 'Nightcore', 'Rocketry']) {
      expect(genreColor(genre), isNull, reason: genre);
    }
  });
}
