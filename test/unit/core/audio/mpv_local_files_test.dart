import 'dart:async';

import 'package:flutter_test/flutter_test.dart';
import 'package:mpv_audio_kit/mpv_audio_kit.dart' as mpv;
import 'package:musixflow/core/audio/mpv_local_files.dart';

import '../../../support/file_references.dart';

void main() {
  setUpAll(mpv.MpvAudioKit.ensureInitialized);

  for (final followsReferences in [false, true]) {
    test(
      'no request is made, following references: $followsReferences',
      () async {
        final references = await FileReferences.start();
        for (final file in references.files) {
          final player = mpv.Player();
          addTearDown(player.dispose);
          await player.setAudioDriver('null');
          await restrictToLocalFiles(player);
          // The second barrier has to hold without the first one.
          if (followsReferences) {
            await player.setRawProperty('access-references', 'yes');
          }
          final ended = Completer<void>();
          void finish(Object? _) {
            if (!ended.isCompleted) ended.complete();
          }

          player.stream.error
              .where((error) => error is mpv.EndFileError)
              .listen(finish);
          player.stream.audioParams
              .where((params) => params.sampleRate != null)
              .listen(finish);
          await player.open(mpv.Media('$file'), play: false);
          await ended.future;
        }
        expect(references.requestCount, 0);
      },
    );
  }
}
