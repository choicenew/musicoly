import 'dart:io';
import 'package:flutter/material.dart';
import 'package:palette_generator/palette_generator.dart';
import 'package:pyro_music/features/player/providers/player_state_provider.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';

part 'dynamic_theme_provider.g.dart';

/// 皮肤预设模式 (Skin Presets)
enum ThemeSkinPreset {
  dynamic('封面自适应 (Dynamic)', null),
  amoledMidnight('AMOLED 纯黑 (Midnight)', Color(0xFF000000)),
  retroVinyl('复古黑胶 (Retro Vinyl)', Color(0xFF1C1A17)),
  neonCyberpunk('赛博朋克 (Neon Cyber)', Color(0xFF0D0221));

  final String label;
  final Color? primaryColor;
  const ThemeSkinPreset(this.label, this.primaryColor);
}

/// 动态主题状态 - 存储从封面提取的颜色或选中的预设
@riverpod
class DynamicThemeNotifier extends _$DynamicThemeNotifier {
  @override
  Color? build() {
    // 监听播放器状态中的当前曲目
    final playerState = ref.watch(playerStateProvider);
    final imageUrl = playerState.currentTrack?.imageUrl;

    if (imageUrl != null && imageUrl.isNotEmpty) {
      _updateColor(imageUrl);
    }

    return null;
  }

  Future<void> _updateColor(String url) async {
    try {
      ImageProvider imageProvider;
      if (url.startsWith('file://')) {
        imageProvider = FileImage(File(url.replaceFirst('file://', '')));
      } else if (url.startsWith('http')) {
        imageProvider = NetworkImage(url);
      } else {
        // Assume local path if not http or file://
        imageProvider = FileImage(File(url));
      }

      final paletteGenerator = await PaletteGenerator.fromImageProvider(
        imageProvider,
        maximumColorCount: 10,
      );
      
      final color = paletteGenerator.dominantColor?.color ?? 
                    paletteGenerator.vibrantColor?.color ??
                    paletteGenerator.mutedColor?.color;
      
      if (color != null) {
        state = color;
      }
    } catch (e) {
      debugPrint('提取图片颜色失败: $e');
    }
  }
}
