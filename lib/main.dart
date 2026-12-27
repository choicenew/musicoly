import 'dart:async';
import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:isar_community/isar.dart';
import 'package:just_audio_media_kit/just_audio_media_kit.dart';
import 'package:path_provider/path_provider.dart';
import 'package:pyro_music/features/settings/providers/user_preferences_provider.dart';
import 'package:pyro_music/generated/app_localizations.dart';
import 'package:pyro_music/features/theme/providers/dynamic_theme_provider.dart';
import 'package:pyro_music/core/design/musicoly_theme.dart';
import 'package:pyro_music/core/design/tactile_widgets.dart';
import 'package:pyro_music/core/router/router.dart';
import 'package:pyro_music/core/database/isar/entities/index.dart';
import 'package:pyro_music/core/init/service_initializer.dart';
import 'package:pyro_music/core/services/pyro_audio_handler.dart';
import 'package:pyro_music/presentation/widgets/keyboard_shortcuts_handler.dart';
import 'package:pyro_music/core/services/base_service.dart';
import 'package:pyro_music/core/services/scrobbler_manager.dart';
import 'package:pyro_music/core/services/service_registry.dart';
import 'package:audio_service/audio_service.dart' hide PlaybackState;
import 'package:app_links/app_links.dart';

AudioHandler? audioHandler;

void _logStartup(String message) {
  debugPrint(message);
  try {
    final exeDir = File(Platform.resolvedExecutable).parent.path;
    final logFile = File('$exeDir${Platform.pathSeparator}musicoly_startup.log');
    logFile.writeAsStringSync(
      '[${DateTime.now().toIso8601String()}] $message\n',
      mode: FileMode.append,
      flush: true,
    );
  } catch (_) {}
}

void main() async {
  runZonedGuarded(() async {
    WidgetsFlutterBinding.ensureInitialized();
    if (Platform.isLinux) {
      try {
        JustAudioMediaKit.ensureInitialized();
        _logStartup('JustAudioMediaKit initialized for Linux');
      } catch (e) {
        _logStartup('JustAudioMediaKit init failed: $e');
      }
    }
    FlutterError.onError = (details) {
      _logStartup('FlutterError: ${details.exceptionAsString()}\n${details.stack}');
    };

    _logStartup('Starting Musicoly...');

    // 初始化数据库（带多路径回退与可见错误页）
    Isar? isar;
    Object? dbError;
    StackTrace? dbStack;
    for (final getDir in [
      getApplicationDocumentsDirectory,
      getApplicationSupportDirectory,
      getTemporaryDirectory,
    ]) {
      try {
        final dir = await getDir();
        if (!await dir.exists()) {
          await dir.create(recursive: true);
        }
        isar = await Isar.open(
          [
            TrackEntitySchema,
            PlaylistEntitySchema,
            LyricsEntitySchema,
          ],
          directory: dir.path,
        );
        _logStartup('Isar opened at ${dir.path}');
        break;
      } catch (e, st) {
        dbError = e;
        dbStack = st;
        _logStartup('Isar.open failed: $e\n$st');
      }
    }

    if (isar == null) {
      runApp(
        MaterialApp(
          home: Scaffold(
            backgroundColor: TactilePalette.obsidianDark,
            body: Center(
              child: Padding(
                padding: const EdgeInsets.all(24),
                child: SelectableText(
                  'Failed to initialize database:\n$dbError\n\n$dbStack',
                  style: const TextStyle(color: Colors.white),
                ),
              ),
            ),
          ),
        ),
      );
      return;
    }

    // 初始化核心服务
    try {
      await ServiceInitializer.initialize(isar, onLog: _logStartup);
      _logStartup('ServiceInitializer completed');
    } catch (e, st) {
      _logStartup('ServiceInitializer.initialize failed: $e\n$st');
    }

    // 处理深层链接
    try {
      final appLinks = AppLinks();
      appLinks.uriLinkStream.listen((uri) {
        final scrobblerManager = ServiceRegistry().getService<ScrobblerManager>('scrobbler_manager');
        scrobblerManager?.handleDeepLink(uri);
      });
    } catch (e) {
      _logStartup('AppLinks init failed: $e');
    }

    // 仅在移动端初始化 AudioService，桌面端由 DesktopService 负责 SMTC / MPRIS
    if (Platform.isAndroid || Platform.isIOS) {
      try {
        audioHandler = await AudioService.init(
          builder: () => PyroAudioHandler(),
          config: const AudioServiceConfig(
            androidNotificationChannelId: 'com.pyromusic.app.channel.audio',
            androidNotificationChannelName: 'Pyro Music Playback',
            androidNotificationOngoing: true,
          ),
        );
      } catch (e, st) {
        _logStartup('AudioService.init failed: $e\n$st');
      }
    }

    _logStartup('Calling runApp...');
    runApp(const ProviderScope(child: PyroMusicApp()));

    // 首帧显示后再初始化桌面服务（托盘、通知、SMTC），避免阻塞窗口启动
    if (Platform.isWindows || Platform.isLinux || Platform.isMacOS) {
      WidgetsBinding.instance.addPostFrameCallback((_) async {
        try {
          final desktopService = ServiceRegistry().getService<BaseService>('desktop_service');
          if (desktopService != null) {
            await desktopService.initialize().timeout(const Duration(seconds: 3));
            _logStartup('DesktopService initialized (post-frame)');
          }
        } catch (e) {
          _logStartup('DesktopService post-frame init failed: $e');
        }
      });
    }
  }, (error, stack) {
    _logStartup('Uncaught zone error: $error\n$stack');
  });
}

/// 自定义滚动行为，全局启用弹性滚动
class BouncyScrollBehavior extends MaterialScrollBehavior {
  @override
  ScrollPhysics getScrollPhysics(BuildContext context) {
    return const BouncingScrollPhysics(parent: AlwaysScrollableScrollPhysics());
  }
}

class PyroMusicApp extends ConsumerWidget {
  const PyroMusicApp({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final prefsAsync = ref.watch(userPreferencesProvider);
    final dynamicColor = ref.watch(dynamicThemeProvider);

    return prefsAsync.when(
      data: (prefs) {
        final seedColor = dynamicColor ?? prefs.accentColor;

        return MaterialApp.router(
          title: 'Musicoly',
          scrollBehavior: BouncyScrollBehavior(),
          themeMode: prefs.themeMode,
          theme: MusicolyTheme.light(seedColor: seedColor),
          darkTheme: MusicolyTheme.dark(
            seedColor: seedColor,
            amoledDark: prefs.amoledDark,
          ),
          supportedLocales: AppLocalizations.supportedLocales,
          locale: prefs.locale,
          localizationsDelegates: AppLocalizations.localizationsDelegates,
          routerConfig: router,
          builder: (context, child) {
            return KeyboardShortcutsHandler(child: child!);
          },
        );
      },
      loading: () => MaterialApp(
        theme: MusicolyTheme.light(),
        darkTheme: MusicolyTheme.dark(),
        home: const Scaffold(body: Center(child: CircularProgressIndicator())),
      ),
      error: (e, st) => MaterialApp(
        theme: MusicolyTheme.light(),
        darkTheme: MusicolyTheme.dark(),
        home: Scaffold(body: Center(child: Text('Error: $e'))),
      ),
    );
  }
}
