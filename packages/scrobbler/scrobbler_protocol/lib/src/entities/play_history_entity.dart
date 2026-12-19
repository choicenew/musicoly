import 'package:meta/meta.dart';

@immutable
class PlayHistoryEntity {
  final String trackId;
  final String trackName;
  final String artistName;
  final String? albumName;
  final DateTime timestamp;

  const PlayHistoryEntity({
    required this.trackId,
    required this.trackName,
    required this.artistName,
    this.albumName,
    required this.timestamp,
  });

  DateTime get playedAt => timestamp;
}
