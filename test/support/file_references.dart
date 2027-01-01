import 'dart:io';

import 'package:flutter_test/flutter_test.dart';

/// Files named like songs that refer to another file or to a local server,
/// which counts the requests it receives.
class FileReferences {
  FileReferences._(this._server, this._directory);

  final HttpServer _server;
  final Directory _directory;
  int requestCount = 0;

  static Future<FileReferences> start() async {
    final references = FileReferences._(
      await HttpServer.bind(InternetAddress.loopbackIPv4, 0),
      Directory.systemTemp.createTempSync('musixflow_references'),
    );
    addTearDown(references._close);
    final song = _song.readAsBytesSync();
    references._server.listen((request) {
      references.requestCount++;
      request.response
        ..add(song)
        ..close();
    });
    return references;
  }

  late final List<Uri> files = [
    for (final MapEntry(key: name, value: contents) in _contents.entries)
      (File('${_directory.path}/$name.mp3')..writeAsStringSync(contents)).uri,
  ];

  static final _song = File('test/fixtures/audio/mp3.mp3').absolute;
  late final _address = 'http://127.0.0.1:${_server.port}/song';
  late final _contents = {
    'm3u': '#EXTM3U\n$_address\n',
    'pls': '[playlist]\nFile1=$_address\nNumberOfEntries=1\n',
    'edl': '# mpv EDL v0\n$_address,0,10\n',
    'hls':
        '#EXTM3U\n#EXT-X-TARGETDURATION:10\n'
        '#EXTINF:10,\n$_address\n#EXT-X-ENDLIST\n',
    'local': '#EXTM3U\n${_song.path}\n',
    'cue':
        'FILE "${_song.path}" MP3\n  TRACK 01 AUDIO\n'
        '    INDEX 01 00:00:00\n',
  };

  Future<void> _close() async {
    await _server.close(force: true);
    _directory.deleteSync(recursive: true);
  }
}
