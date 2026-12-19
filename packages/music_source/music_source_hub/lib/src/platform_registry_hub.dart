import 'package:music_source_protocol/music_source_protocol.dart';
import 'platform_service_error.dart';

class PlatformRegistryHub {
  String? activePlatformId;
  static final PlatformRegistryHub _instance = PlatformRegistryHub._internal();
  factory PlatformRegistryHub() => _instance;
  PlatformRegistryHub._internal();

  final Map<String, TrackSourceDriver> _trackDrivers = {};
  final Map<String, SearchSourceDriver> _searchDrivers = {};
  final Map<String, LyricsSourceDriver> _lyricsDrivers = {};
  final Map<String, PluginSourceDriver> _pluginDrivers = {};

  MusicPlatformType _activePlatform = MusicPlatformType.local;

  MusicPlatformType get activePlatform => _activePlatform;

  void setActivePlatform(MusicPlatformType platform) {
    if (_trackDrivers.containsKey(platform.id)) {
      _activePlatform = platform;
    }
  }

  void registerTrackDriver(TrackSourceDriver driver) {
    _trackDrivers[driver.platformId] = driver;
  }

  void registerSearchDriver(SearchSourceDriver driver) {
    _searchDrivers[driver.platformId] = driver;
  }

  void registerLyricsDriver(LyricsSourceDriver driver) {
    _lyricsDrivers[driver.platformId] = driver;
  }

  void registerPluginDriver(PluginSourceDriver driver) {
    _pluginDrivers[driver.pluginId] = driver;
  }

  TrackSourceDriver? getTrackDriver(MusicPlatformType platform) => _trackDrivers[platform.id];
  SearchSourceDriver? getSearchDriver(MusicPlatformType platform) => _searchDrivers[platform.id];
  LyricsSourceDriver? getLyricsDriver(MusicPlatformType platform) => _lyricsDrivers[platform.id];
  PluginSourceDriver? getPluginDriver(String pluginId) => _pluginDrivers[pluginId];

  List<MusicPlatformType> get availablePlatforms => 
      _trackDrivers.keys.map((id) => MusicPlatformType.fromId(id)).toList();

  Future<void> autoDiscoverAndRegister() async {
    for (final driver in _trackDrivers.values) {
      try {
        await driver.initialize();
      } catch (e) {
        throw PlatformServiceError.fromPlatformError(e);
      }
    }
  }

  Future<void> disposeAll() async {
    for (final driver in _trackDrivers.values) {
      await driver.dispose();
    }
    _trackDrivers.clear();
    _searchDrivers.clear();
    _lyricsDrivers.clear();
    _pluginDrivers.clear();
  }
}
