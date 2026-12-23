import 'package:flutter/foundation.dart';
import 'package:isar_community/isar.dart';
import 'package:get_it/get_it.dart';
import 'package:pyro_music/core/services/base_service.dart';
import 'package:pyro_music/core/services/service_registry.dart';
import 'package:pyro_music/features/player/services/queue_service_impl.dart';
import 'package:pyro_music/features/player/services/playback_service_impl.dart';
import 'package:pyro_music/features/lyric/services/lyric_manager_impl.dart';
import 'package:pyro_music/features/track_source/services/track_source_manager_impl.dart';
import 'package:pyro_music/features/track_source/sources/local.dart';
import 'package:pyro_music/core/services/sleep_timer_service.dart';
import 'package:pyro_music/core/services/local_scanner_service.dart';
import 'package:pyro_music/core/services/backup_service.dart';
import 'package:pyro_music/core/services/equalizer_service.dart';
import 'package:pyro_music/core/services/desktop_service.dart';
import 'package:pyro_music/core/services/web_server_service.dart';
import 'package:pyro_music/core/services/scrobbler_manager.dart';
import 'package:pyro_music/features/scrobbler/plugins/lastfm_scrobbler.dart';
import 'package:pyro_music/features/statistics/services/play_stats_service_impl.dart';
import 'package:metadata_god/metadata_god.dart';

import 'package:pyro_music/features/plugin/registry/plugin_dispatcher.dart';
import 'package:pyro_music/features/plugin/runtime/default_system_plugin.dart';
import 'package:pyro_music/features/plugin/runtime/subsonic_plugin.dart';
import 'package:pyro_music/features/player/services/player_service_impl.dart';
import 'package:pyro_music/core/platform/platform_registry.dart';

import 'package:pyro_music/features/playlist/services/local_playlist_service.dart';
import 'package:pyro_music/features/playlist/services/playlist_service_impl.dart' as playlist_impl;

import 'package:music_source_connector/music_source_connector.dart';
import 'package:audio_player_connector/audio_player_connector.dart';
import 'package:scrobbler_connector/scrobbler_connector.dart';
import 'package:lyric_connector/lyric_connector.dart';
import 'package:storage_backup_connector/storage_backup_connector.dart';
import 'package:player_effects_connector/player_effects_connector.dart';
import 'package:sponsor_block_connector/sponsor_block_connector.dart';
import 'package:tag_editor_connector/tag_editor_connector.dart';

/// 系统服务初始化器
class ServiceInitializer {
  /// 初始化所有核心服务
  static Future<void> initialize(
    Isar isar, {
    void Function(String)? onLog,
  }) async {
    void log(String msg) {
      debugPrint(msg);
      onLog?.call(msg);
    }

    log('ServiceInitializer: start');
    final registry = ServiceRegistry();
    final platformRegistry = PlatformRegistry();

    // 0. 注册底层数据库（优先注册，防止后续可选模块失败导致数据库未就绪）
    if (!GetIt.instance.isRegistered<Isar>()) {
      GetIt.instance.registerSingleton<Isar>(isar);
    }

    // 初始化 MetadataGod（独立容错）
    try {
      MetadataGod.initialize();
    } catch (e) {
      debugPrint('MetadataGod.initialize failed: $e');
    }

    // 0.1 注册五层架构子包连接器 (Connector Assembly Line)
    try {
      MusicSourceConnector.registerAll();
      AudioPlayerConnector.registerAll();
      ScrobblerConnector.registerAll();
      LyricConnector.initialize();
      StorageBackupConnector.registerAll();
      PlayerEffectsConnector.registerAll();
      // 注入 SponsorBlock & TagEditor 集群连接器
      final sbConnector = SponsorBlockConnector.instance;
      final teConnector = TagEditorConnector.instance;
      debugPrint('SponsorBlock and TagEditor connectors initialized: $sbConnector, $teConnector');
    } catch (e) {
      debugPrint('Connector initialization failed: $e');
    }




    // 1. 注册基础核心插件 (如本地音源)
    registry.registerPlatformService<LocalTrackSourceService>(
      'local',
      () => LocalTrackSourceService(isar),
    );

    // 2. 注册核心服务工厂
    registry.registerServiceFactory<QueueServiceImpl>(
      'queue_service',
      () => QueueServiceImpl(),
    );

    // 3. 注册音源管理器 (初始为空，等待插件注入)
    registry.registerServiceFactory<TrackSourceManagerImpl>(
      'track_source_manager',
      () => TrackSourceManagerImpl(),
    );

    // 4. 注册歌词管理器
    registry.registerServiceFactory<LyricManagerImpl>(
      'lyric_manager',
      () => LyricManagerImpl(),
    );

    // 4.5 注册睡眠定时器
    registry.registerServiceFactory<SleepTimerService>(
      'sleep_timer',
      () => SleepTimerService(),
    );

    // 4.6 注册本地扫描器
    registry.registerServiceFactory<LocalScannerService>(
      'local_scanner',
      () => LocalScannerService(),
    );

    // 4.7 注册备份服务
    registry.registerServiceFactory<BackupService>(
      'backup_service',
      () => BackupService(),
    );

    // 4.8 注册均衡器服务
    registry.registerServiceFactory<EqualizerService>(
      'equalizer_service',
      () => EqualizerService(),
    );

    // 4.9 注册播放列表服务
    registry.registerPlatformService<LocalPlaylistService>(
      'local',
      () => LocalPlaylistService(isar),
    );

    registry.registerServiceFactory<playlist_impl.PlaylistServiceImpl>(
      'playlist_service',
      () {
        final localService = registry.getService<LocalPlaylistService>('local');
        return playlist_impl.PlaylistServiceImpl(
          platformServices: localService != null ? [localService] : [],
        );
      },
    );

    // 5. 注册播放器平台服务 (Native)
    registry.registerPlatformService<PlaybackServiceImpl>(
      'native',
      () => PlaybackServiceImpl(),
    );

    // 6. 注册统一播放器服务
    registry.registerServiceFactory<PlayerServiceImpl>(
      'player_service',
      () => PlayerServiceImpl(),
    );

    // 自动发现并注册（会调用 initialize 方法）
    try {
      log('ServiceInitializer: autoDiscoverAndRegister...');
      await registry.autoDiscoverAndRegister(onLog: log).timeout(const Duration(seconds: 3));
      log('ServiceInitializer: autoDiscoverAndRegister done');
    } catch (e) {
      log('ServiceInitializer: autoDiscoverAndRegister failed/timed out: $e');
    }

    // 设置默认活跃平台
    platformRegistry.activePlatformId = 'native';

    // 4.10 注册桌面集成服务（延迟到首帧渲染后再 initialize，避免阻塞窗口显示）
    registry.registerServiceFactory<DesktopService>(
      'desktop_service',
      () => DesktopService(),
    );

    // 4.10.1 注册局域网 Web 服务器
    registry.registerServiceFactory<WebServerService>(
      'web_server_service',
      () => WebServerService(),
    );

    // 4.11 注册播放统计服务
    registry.registerServiceFactory<PlayStatsServiceImpl>(
      'play_stats_service',
      () => PlayStatsServiceImpl(),
    );

    // 4.12 注册 Scrobbler 管理器
    registry.registerServiceFactory<ScrobblerManager>(
      'scrobbler_manager',
      () => ScrobblerManager(),
    );

    // 4.13 注册 Scrobbler 插件 (将来可动态加载)
    registry.registerPlatformService<LastfmScrobbler>(
      'lastfm',
      () => LastfmScrobbler(),
    );

    // 5. 启动基础服务（单项超时保护，绝不阻塞 runApp）
    for (final name in ['player_service', 'play_stats_service', 'scrobbler_manager']) {
      try {
        final svc = registry.getService<BaseService>(name);
        if (svc != null) {
          log('ServiceInitializer: initializing $name...');
          await svc.initialize().timeout(const Duration(seconds: 3));
          log('ServiceInitializer: $name done');
        }
      } catch (e) {
        log('ServiceInitializer: $name failed/timed out: $e');
      }
    }

    // 4.14 注册通用插件注册中心与调度分发引擎
    try {
      final pluginRegistry = PluginRegistry();
      final systemPlugin = DefaultSystemPlugin();
      final subsonicPlugin = SubsonicPlugin();

      pluginRegistry.registerPlugin(systemPlugin);
      pluginRegistry.registerPlugin(subsonicPlugin);

      if (!GetIt.instance.isRegistered<PluginRegistry>()) {
        GetIt.instance.registerSingleton<PluginRegistry>(pluginRegistry);
      }
      if (!GetIt.instance.isRegistered<PluginDispatcher>()) {
        GetIt.instance.registerSingleton<PluginDispatcher>(PluginDispatcher(registry: pluginRegistry));
      }
    } catch (e) {
      log('ServiceInitializer: PluginRegistry init failed: $e');
    }

    log('核心服务初始化完成 (Pure Core)');
  }
}
