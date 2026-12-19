import 'package:meta/meta.dart';

/// Music track entity aligned as a strict subset of `pyro_media_models`'s
/// `MediaEntity` so plugins and JSON payloads are 100% compatible without
/// any adapter layer.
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

  const TrackEntity({
    required this.id,
    required this.title,
    required this.sourceId,
    this.coverUrl,
    this.contentUrl = '',
    this.localPath,
    this.creators = const {},
    this.album,
    this.duration,
    this.bitrate,
    this.lyrics,
    this.tags = const [],
    this.isPlayable = true,
    this.metadata = const {},
  });
}
