import 'dart:io';
import 'dart:ui' as ui;

import 'package:flutter/foundation.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter/widgets.dart';
import 'package:path_provider/path_provider.dart';

/// Captures any [RepaintBoundary] share card into a crisp 3x PNG file.
class ShareCardExporter {
  const ShareCardExporter._();

  static Future<File?> exportBoundaryToPng({
    required GlobalKey boundaryKey,
    required String filePrefix,
    double pixelRatio = 3.0,
  }) async {
    try {
      final context = boundaryKey.currentContext;
      if (context == null) return null;
      final renderObject = context.findRenderObject();
      if (renderObject is! RenderRepaintBoundary) return null;

      final image = await renderObject.toImage(pixelRatio: pixelRatio);
      final byteData = await image.toByteData(format: ui.ImageByteFormat.png);
      if (byteData == null) return null;
      final bytes = byteData.buffer.asUint8List();

      final dir = await _resolveExportDirectory();
      if (!await dir.exists()) {
        await dir.create(recursive: true);
      }

      final ts = DateTime.now().millisecondsSinceEpoch;
      final file = File('${dir.path}/${filePrefix}_$ts.png');
      await file.writeAsBytes(bytes, flush: true);
      debugPrint('[ShareCardExporter] Saved HD PNG to ${file.path} (${bytes.length} bytes)');
      return file;
    } catch (e, st) {
      debugPrint('[ShareCardExporter] Export failed: $e\n$st');
      return null;
    }
  }

  static Future<Directory> _resolveExportDirectory() async {
    if (!kIsWeb && (Platform.isLinux || Platform.isMacOS)) {
      final home = Platform.environment['HOME'];
      if (home != null && home.isNotEmpty) {
        return Directory('$home/Pictures/Musicoly');
      }
    }
    if (!kIsWeb && Platform.isWindows) {
      final profile = Platform.environment['USERPROFILE'];
      if (profile != null && profile.isNotEmpty) {
        return Directory('$profile\\Pictures\\Musicoly');
      }
    }
    final docs = await getApplicationDocumentsDirectory();
    return Directory('${docs.path}/MusicolyCards');
  }
}
