import 'dart:typed_data';
import 'dart:ui' as ui;

import 'package:musixflow/features/library/domain/cover_images.dart';

/// Encodes a small image of one color. Call it inside `tester.runAsync`.
Future<Uint8List> encodedImage(ui.Color color) async {
  final recorder = ui.PictureRecorder();
  ui.Canvas(recorder).drawColor(color, ui.BlendMode.src);
  final image = await recorder.endRecording().toImage(4, 4);
  final bytes = await image.toByteData(format: ui.ImageByteFormat.png);
  image.dispose();
  return bytes!.buffer.asUint8List();
}

/// Keeps images in memory and answers [pick] with [picked].
class FakeCoverImages implements CoverImageRepository, CoverPicker {
  final stored = <Uint8List>[];
  Uint8List? picked;
  bool hasFailed = false, isFull = false;

  @override
  Future<int> add(Uint8List jpeg) async {
    if (isFull) throw Exception('disk full');
    stored.add(jpeg);
    return stored.length;
  }

  @override
  Future<Uint8List?> load(int id) async => stored.elementAtOrNull(id - 1);

  @override
  Future<Uint8List?> pick() async =>
      hasFailed ? throw const CoverImageFailure() : picked;
}
