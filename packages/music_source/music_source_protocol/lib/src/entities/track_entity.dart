import 'package:meta/meta.dart';

/// Music track entity aligned as a strict subset of `pyro_media_models`'s
/// `MediaEntity` so plugins and JSON payloads are 100% compatible.
@immutable
class TrackEntity {
  final String id;
  final String title;
  final String sourceId;
  final String? coverUrl;
  final String contentUrl;
  final String? localPath;
  final Map<String, String> creators;
  final String? album;
  final Duration? duration;
  final int? bitrate;
  final String? lyrics;
  final List<String> tags;
  final bool isPlayable;
  final Map<String, dynamic> metadata;

  TrackEntity({
    required this.id,
    String? title,
    String? name,
    String? sourceId,
    String? platform,
    String? coverUrl,
    String? imageUrl,
    String? contentUrl,
    String? audioStreamUrl,
    this.localPath,
    Map<String, String>? creators,
    List<String>? artistNames,
    String? artist,
    String? artistName,
    String? album,
    String? albumName,
    Duration? duration,
    int? durationMs,
    this.bitrate,
    this.lyrics,
    this.tags = const [],
    this.isPlayable = true,
    this.metadata = const {},
  })  : title = title ?? name ?? '',
        sourceId = sourceId ?? platform ?? '',
        coverUrl = coverUrl ?? imageUrl,
        contentUrl = contentUrl ?? audioStreamUrl ?? '',
        creators = creators ??
            (artistNames != null && artistNames.isNotEmpty
                ? {'artist': artistNames.join(', ')}
                : (artist ?? artistName) != null
                    ? {'artist': (artist ?? artistName)!}
                    : const {}),
        album = album ?? albumName,
        duration = duration ??
            (durationMs != null ? Duration(milliseconds: durationMs) : null);
}
