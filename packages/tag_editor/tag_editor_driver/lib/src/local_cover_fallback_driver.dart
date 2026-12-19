import 'dart:io';

/// Resolves local folder cover art fallback (`cover.jpg`, `Folder.jpg`,
/// `front.png`, `album.jpg`, etc.) when embedded ID3 artwork is absent.
class LocalCoverFallbackDriver {
  static const List<String> defaultCandidates = [
    'cover.jpg',
    'cover.jpeg',
    'cover.png',
    'cover.webp',
    'folder.jpg',
    'folder.jpeg',
    'folder.png',
    'front.jpg',
    'front.png',
    'album.jpg',
    'album.png',
  ];

  /// Returns the first matching cover image file in the directory of
  /// [audioFilePath], performing case-insensitive filename matching.
  Future<File?> findCoverForTrack(String audioFilePath) async {
    final parentDir = File(audioFilePath).parent;
    if (!await parentDir.exists()) return null;

    final entries = await parentDir.list(followLinks: false).toList();
    final filesByLowerName = <String, File>{};

    for (final entity in entries) {
      if (entity is File) {
        final name = entity.uri.pathSegments.last.toLowerCase();
        filesByLowerName[name] = entity;
      }
    }

    for (final candidate in defaultCandidates) {
      final match = filesByLowerName[candidate];
      if (match != null) return match;
    }
    return null;
  }
}
