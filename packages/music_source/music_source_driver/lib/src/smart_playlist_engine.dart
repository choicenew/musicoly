import 'package:music_source_protocol/music_source_protocol.dart';

/// Play statistics for a single track.
class TrackPlayStats {
  final String trackId;
  int playCount;
  DateTime lastPlayedAt;

  TrackPlayStats({
    required this.trackId,
    required this.playCount,
    required this.lastPlayedAt,
  });
}

/// Engine for generating dynamic smart playlists:
/// - Recently Played
/// - Most Played
/// - Lossless Only
class SmartPlaylistEngine {
  static const Set<String> losslessExtensions = {
    'flac',
    'wav',
    'alac',
    'ape',
    'dsf',
  };

  final Map<String, TrackPlayStats> _statsByTrackId = {};

  /// Records a play event for [track].
  void recordPlay(TrackEntity track, {DateTime? playedAt}) {
    final timestamp = playedAt ?? DateTime.now().toUtc();
    final existing = _statsByTrackId[track.id];
    if (existing != null) {
      existing.playCount += 1;
      if (timestamp.isAfter(existing.lastPlayedAt)) {
        existing.lastPlayedAt = timestamp;
      }
    } else {
      _statsByTrackId[track.id] = TrackPlayStats(
        trackId: track.id,
        playCount: 1,
        lastPlayedAt: timestamp,
      );
    }
  }

  /// Returns play stats for [trackId], if any.
  TrackPlayStats? getStats(String trackId) => _statsByTrackId[trackId];

  /// Clears all recorded play history.
  void clearHistory() {
    _statsByTrackId.clear();
  }

  /// Returns tracks from [library] ordered by most recently played first.
  List<TrackEntity> getRecentlyPlayed(
    List<TrackEntity> library, {
    int limit = 50,
  }) {
    final played = library
        .where((track) => _statsByTrackId.containsKey(track.id))
        .toList();

    played.sort((a, b) {
      final aTime = _statsByTrackId[a.id]!.lastPlayedAt;
      final bTime = _statsByTrackId[b.id]!.lastPlayedAt;
      return bTime.compareTo(aTime);
    });

    if (limit > 0 && played.length > limit) {
      return played.sublist(0, limit);
    }
    return played;
  }

  /// Returns tracks from [library] ordered by play count descending.
  List<TrackEntity> getMostPlayed(
    List<TrackEntity> library, {
    int limit = 50,
  }) {
    final played = library
        .where((track) => _statsByTrackId.containsKey(track.id))
        .toList();

    played.sort((a, b) {
      final aStats = _statsByTrackId[a.id]!;
      final bStats = _statsByTrackId[b.id]!;
      final countCmp = bStats.playCount.compareTo(aStats.playCount);
      if (countCmp != 0) return countCmp;
      return bStats.lastPlayedAt.compareTo(aStats.lastPlayedAt);
    });

    if (limit > 0 && played.length > limit) {
      return played.sublist(0, limit);
    }
    return played;
  }

  /// Returns only lossless tracks from [library].
  List<TrackEntity> getLosslessOnly(List<TrackEntity> library) {
    return library.where(isLosslessTrack).toList();
  }

  /// Checks whether [track] is lossless based on metadata, tags, or path/URL extension.
  bool isLosslessTrack(TrackEntity track) {
    if (track.metadata['isLossless'] == true) {
      return true;
    }
    if (track.tags.any((t) => t.toLowerCase() == 'lossless')) {
      return true;
    }
    final extMeta = track.metadata['extension']?.toString().toLowerCase();
    if (extMeta != null && losslessExtensions.contains(extMeta)) {
      return true;
    }

    final candidatePath = track.localPath ?? track.contentUrl;
    final dotIndex = candidatePath.lastIndexOf('.');
    if (dotIndex != -1 && dotIndex < candidatePath.length - 1) {
      final ext = candidatePath.substring(dotIndex + 1).toLowerCase();
      if (losslessExtensions.contains(ext)) {
        return true;
      }
    }
    return false;
  }

  /// Generates all three smart playlists as [PlaylistEntity] instances.
  List<PlaylistEntity> generateSmartPlaylists(
    List<TrackEntity> library, {
    int limit = 50,
  }) {
    final recentlyPlayed = getRecentlyPlayed(library, limit: limit);
    final mostPlayed = getMostPlayed(library, limit: limit);
    final losslessOnly = getLosslessOnly(library);

    return [
      PlaylistEntity(
        id: 'smart_recently_played',
        platform: 'smart_playlist',
        name: 'Recently Played',
        trackCount: recentlyPlayed.length,
      ),
      PlaylistEntity(
        id: 'smart_most_played',
        platform: 'smart_playlist',
        name: 'Most Played',
        trackCount: mostPlayed.length,
      ),
      PlaylistEntity(
        id: 'smart_lossless_only',
        platform: 'smart_playlist',
        name: 'Lossless Only',
        trackCount: losslessOnly.length,
      ),
    ];
  }
}
