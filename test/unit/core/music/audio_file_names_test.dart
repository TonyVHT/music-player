import 'package:flutter_test/flutter_test.dart';
import 'package:musixflow/core/music/audio_file_names.dart';

void main() {
  test('a fallback title drops only a recognized extension', () {
    expect(titleFromFileName('Concert.FLAC'), 'Concert');
    expect(titleFromFileName('Concert.m4a'), 'Concert');
    expect(titleFromFileName('Live. Vol 1.ogg'), 'Live. Vol 1');
    expect(titleFromFileName('Concert.txt'), 'Concert.txt');
    expect(titleFromFileName('Concert'), 'Concert');
    expect(titleFromFileName('.mp3'), '.mp3');
  });

  test('recognition ignores case and requires a real extension', () {
    expect(hasAudioExtension('a.Opus'), isTrue);
    expect(hasAudioExtension('a.mid'), isFalse);
    expect(hasAudioExtension('mp3'), isFalse);
  });
}
