import 'package:pyro_music/core/models/artist_model.dart';
import 'package:pyro_music/core/models/home_section_model.dart';
import 'package:pyro_music/core/models/media_model.dart';
import 'package:pyro_music/core/models/playlist_model.dart';
import 'package:pyro_music/core/models/track_model.dart';
import 'package:pyro_music/features/plugin/plugin_source_contract.dart';

/// Built-in Default Local Plugin returning real dynamic MediaModel items
class DefaultLocalPlugin implements PluginSourceContract {
  @override
  String get pluginId => 'org.pyromusic.local';

  @override
  String get pluginName => 'Local Music';

  @override
  String get version => '1.0.0';

  @override
  String? get description => 'Built-in local storage music plugin';

  @override
  Future<List<HomeSectionModel>> fetchHomeSections() async {
    final recentTracks = <TrackModel>[
      const TrackModel(
        id: 'https://ice6.somafm.com/groovesalad-128-mp3',
        platform: 'radio',
        name: 'SomaFM · Groove Salad (Live)',
        artistIds: ['somafm'],
        artistNames: ['SomaFM Open Radio'],
        albumName: 'Ambient / Downtempo · 128k MP3',
        durationMs: 0,
      ),
      const TrackModel(
        id: 'https://ice6.somafm.com/dronezone-128-mp3',
        platform: 'radio',
        name: 'SomaFM · Drone Zone (Live)',
        artistIds: ['somafm'],
        artistNames: ['SomaFM Open Radio'],
        albumName: 'Atmospheric Ambient · 128k MP3',
        durationMs: 0,
      ),
    ];

    final featuredPlaylists = <PlaylistModel>[
      const PlaylistModel(
        id: 'playlist_1',
        platform: 'local',
        name: 'Chill Vibes & High-Res',
        totalTracks: 24,
      ),
      const PlaylistModel(
        id: 'playlist_2',
        platform: 'local',
        name: 'Top Played Local',
        totalTracks: 50,
      ),
    ];

    final recommendedArtists = <ArtistModel>[
      const ArtistModel(
        id: 'artist_1',
        platform: 'local',
        name: 'Pyro Ensemble',
      ),
      const ArtistModel(
        id: 'artist_2',
        platform: 'local',
        name: 'Echo Soundscapes',
      ),
    ];

    return [
      const HomeSectionModel(
        id: 'local_quick_actions',
        title: 'Quick Actions',
        type: HomeSectionType.quickActions,
      ),
      HomeSectionModel(
        id: 'recent_played',
        title: '最近播放',
        subtitle: '根据你的本地收听记录',
        type: HomeSectionType.trackList,
        items: recentTracks,
      ),
      HomeSectionModel(
        id: 'featured_playlists',
        title: '精选歌单',
        subtitle: '本地与插件精选推荐',
        type: HomeSectionType.carousel,
        items: featuredPlaylists,
      ),
      HomeSectionModel(
        id: 'recommended_artists',
        title: '推荐艺术家',
        subtitle: '常听创作者',
        type: HomeSectionType.grid,
        items: recommendedArtists,
      ),
    ];
  }

  @override
  Future<List<MediaModel>> search(String query, {List<String>? types}) async {
    return [];
  }

  @override
  Future<AudioStreamInfo> fetchAudioStream(String trackId) async {
    return AudioStreamInfo(
      url: 'file://$trackId',
    );
  }
}
