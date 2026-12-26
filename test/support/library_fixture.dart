import 'package:musixflow/core/music/music_models.dart';

const _metadata = [
  Track('t1', 'A contraluz', 'Mar de Fondo', 'Horizonte', 'Indie', 224, 0),
  Track('t2', 'La última ola', 'Mar de Fondo', 'Horizonte', 'Indie', 198, 0),
  Track(
    't3',
    'Asfalto azul',
    'Club Lunar',
    'Después de las seis',
    'Electronic',
    256,
    1,
  ),
  Track(
    't4',
    'Órbita',
    'Club Lunar',
    'Después de las seis',
    'Electronic',
    213,
    1,
  ),
  Track('t5', 'Luz de patio', 'Elena Sur', 'Casa abierta', 'Acoustic', 182, 2),
  Track('t6', 'Domingo lento', 'Elena Sur', 'Casa abierta', 'Acoustic', 241, 2),
  Track('t7', 'Nubes de cobre', 'Trío Umbral', 'Entre líneas', 'Jazz', 306, 3),
  Track('t8', 'Punto y aparte', 'Trío Umbral', 'Entre líneas', 'Jazz', 275, 3),
];

final sampleTracks = List<Track>.unmodifiable([
  for (final track in _metadata)
    Track(
      track.id,
      track.title,
      track.artist,
      track.album,
      track.genre,
      track.seconds,
      track.art,
      source: Uri.file('/fixtures/${track.id}.flac'),
      addedOrder: int.parse(track.id.substring(1)),
    ),
]);
