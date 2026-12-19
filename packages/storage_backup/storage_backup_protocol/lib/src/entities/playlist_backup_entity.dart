import 'package:flutter/foundation.dart';

@immutable
class PlaylistTrackEntry {
  final String title;
  final String artist;
  final String album;
  final int durationSeconds;
  final String uri;

  const PlaylistTrackEntry({
    required this.title,
    this.artist = '',
    this.album = '',
    this.durationSeconds = 0,
    required this.uri,
  });

  Map<String, dynamic> toJson() => {
        'title': title,
        'artist': artist,
        'album': album,
        'durationSeconds': durationSeconds,
        'uri': uri,
      };

  factory PlaylistTrackEntry.fromJson(Map<String, dynamic> json) {
    return PlaylistTrackEntry(
      title: json['title'] as String? ?? 'Unknown Title',
      artist: json['artist'] as String? ?? '',
      album: json['album'] as String? ?? '',
      durationSeconds: (json['durationSeconds'] as num?)?.toInt() ?? 0,
      uri: json['uri'] as String? ?? '',
    );
  }
}

@immutable
class PlaylistBackupEntity {
  final String name;
  final List<PlaylistTrackEntry> tracks;
  final DateTime exportedAt;

  const PlaylistBackupEntity({
    required this.name,
    required this.tracks,
    required this.exportedAt,
  });

  Map<String, dynamic> toJson() => {
        'name': name,
        'exportedAt': exportedAt.toIso8601String(),
        'tracks': tracks.map((t) => t.toJson()).toList(),
      };

  factory PlaylistBackupEntity.fromJson(Map<String, dynamic> json) {
    final rawTracks = json['tracks'] as List<dynamic>? ?? const [];
    return PlaylistBackupEntity(
      name: json['name'] as String? ?? 'Imported Playlist',
      exportedAt: DateTime.tryParse(json['exportedAt'] as String? ?? '') ??
          DateTime.now(),
      tracks: rawTracks
          .whereType<Map<String, dynamic>>()
          .map(PlaylistTrackEntry.fromJson)
          .toList(),
    );
  }
}
