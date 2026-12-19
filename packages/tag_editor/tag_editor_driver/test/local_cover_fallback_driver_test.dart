import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:tag_editor_driver/tag_editor_driver.dart';

void main() {
  test('finds Folder.jpg case-insensitively as cover fallback', () async {
    final tempDir = await Directory.systemTemp.createTemp('musicoly_cover_');
    try {
      final audioFile = File('${tempDir.path}/01_track.flac');
      await audioFile.writeAsString('dummy');
      final folderCover = File('${tempDir.path}/Folder.jpg');
      await folderCover.writeAsString('img');

      final driver = LocalCoverFallbackDriver();
      final found = await driver.findCoverForTrack(audioFile.path);
      expect(found, isNotNull);
      expect(found!.path, folderCover.path);
    } finally {
      await tempDir.delete(recursive: true);
    }
  });
}
