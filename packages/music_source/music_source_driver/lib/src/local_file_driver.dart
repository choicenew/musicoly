import 'package:metadata_god/metadata_god.dart';
import 'package:music_source_protocol/music_source_protocol.dart';

class LocalFileDriver implements TrackSourceDriver {
  @override
  String get platformId => MusicPlatformType.local.id;

  @override
  String get platformName => MusicPlatformType.local.displayName;

  @override
  Future<void> initialize() async {
    MetadataGod.initialize();
  }

  @override
  Future<bool> isAvailable() async => true;

  @override
  Future<TrackEntity?> getTrackDetails(String trackId) async {
    try {
      final metadata = await MetadataGod.readMetadata(file: trackId);
      return TrackEntity(
        id: trackId,
        platform: platformId,
        name: metadata.title ?? 'Unknown Title',
        artistName: metadata.artist ?? 'Unknown Artist',
        albumName: metadata.album,
        durationMs: metadata.duration?.inMilliseconds ?? 0,
      );
    } catch (e) {
      return TrackEntity(
        id: trackId,
        platform: platformId,
        name: 'Local Audio File',
        durationMs: 0,
      );
    }
  }

  @override
  Future<String?> getAudioStreamUrl(String trackId) async => trackId;

  @override
  Future<void> dispose() async {}
}
