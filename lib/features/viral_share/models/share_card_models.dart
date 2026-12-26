import 'package:flutter/material.dart';

/// Viral share card templates designed for Xiaohongshu (3:4), X, and Instagram Stories.
enum ShareCardTemplate {
  receipt(
    id: 'receipt',
    title: '听歌小票',
    subtitle: '热敏撕纸 · 条码印章',
    icon: Icons.receipt_long_rounded,
  ),
  vinylPoster(
    id: 'vinyl',
    title: '黑胶画报',
    subtitle: '唱片纹理 · 策展排版',
    icon: Icons.album_rounded,
  ),
  moodRecap(
    id: 'recap',
    title: '情绪画报',
    subtitle: '年度总结 · 节律光晕',
    icon: Icons.auto_awesome_rounded,
  ),
  persona(
    id: 'persona',
    title: '听歌人格',
    subtitle: '测试结果 · 稀有度徽章',
    icon: Icons.psychology_rounded,
  ),
  widgetPreview(
    id: 'widget',
    title: '锁屏小组件',
    subtitle: '桌面美学 · 一键晒图',
    icon: Icons.widgets_rounded,
  );

  const ShareCardTemplate({
    required this.id,
    required this.title,
    required this.subtitle,
    required this.icon,
  });

  final String id;
  final String title;
  final String subtitle;
  final IconData icon;

  static ShareCardTemplate fromId(String? id) {
    return ShareCardTemplate.values.firstWhere(
      (t) => t.id == id,
      orElse: () => ShareCardTemplate.receipt,
    );
  }
}

/// Curated 2027 paper/ink finishes for share cards.
enum ShareCardFinish {
  washiWarm(
    label: '和纸暖白',
    background: Color(0xFFF6F1E6),
    surface: Color(0xFFFDFBF6),
    ink: Color(0xFF1F1D19),
    muted: Color(0xFF6B6559),
    accent: Color(0xFFC84B31),
  ),
  obsidianVinyl(
    label: '黑胶曜石',
    background: Color(0xFF151412),
    surface: Color(0xFF1F1D1A),
    ink: Color(0xFFF4EFE4),
    muted: Color(0xFFA79F92),
    accent: Color(0xFFD69F4C),
  ),
  celadonMist(
    label: '青瓷薄雾',
    background: Color(0xFFE9F0EC),
    surface: Color(0xFFF5F9F7),
    ink: Color(0xFF1D2926),
    muted: Color(0xFF566B65),
    accent: Color(0xFF3E7065),
  ),
  vermilionInk(
    label: '朱砂印泥',
    background: Color(0xFF2B1815),
    surface: Color(0xFF3A211C),
    ink: Color(0xFFFBF3EA),
    muted: Color(0xFFCBB1A7),
    accent: Color(0xFFE86A4D),
  );

  const ShareCardFinish({
    required this.label,
    required this.background,
    required this.surface,
    required this.ink,
    required this.muted,
    required this.accent,
  });

  final String label;
  final Color background;
  final Color surface;
  final Color ink;
  final Color muted;
  final Color accent;
}

class ShareTrackItem {
  const ShareTrackItem({
    required this.title,
    required this.artist,
    required this.duration,
    required this.playCount,
  });

  final String title;
  final String artist;
  final String duration;
  final int playCount;
}

class PersonaTrait {
  const PersonaTrait({required this.label, required this.score});

  final String label;
  final double score; // 0.0 - 1.0
}

class MusicPersonaProfile {
  const MusicPersonaProfile({
    required this.code,
    required this.title,
    required this.tagline,
    required this.rarityText,
    required this.traits,
  });

  final String code;
  final String title;
  final String tagline;
  final String rarityText;
  final List<PersonaTrait> traits;
}

class ShareCardData {
  const ShareCardData({
    required this.listenerName,
    required this.periodLabel,
    required this.orderNumber,
    required this.totalTracksPlayed,
    required this.totalHours,
    required this.topGenre,
    required this.featuredLyric,
    required this.tracks,
    required this.weeklyBars,
    required this.persona,
  });

  final String listenerName;
  final String periodLabel;
  final String orderNumber;
  final int totalTracksPlayed;
  final double totalHours;
  final String topGenre;
  final String featuredLyric;
  final List<ShareTrackItem> tracks;
  final List<double> weeklyBars; // 7 values 0.0-1.0
  final MusicPersonaProfile persona;

  String get totalDurationLabel {
    final totalMinutes = (totalHours * 60).round();
    final h = totalMinutes ~/ 60;
    final m = totalMinutes % 60;
    return '${h}h ${m}m';
  }

  /// Curated editorial default data so the Viral Share Studio looks
  /// stunning immediately on first launch even before importing music.
  factory ShareCardData.curatedDemo() {
    return const ShareCardData(
      listenerName: 'Musicoly Listener',
      periodLabel: '2026 · WINTER EDITION',
      orderNumber: 'MCL-2026-1226',
      totalTracksPlayed: 1248,
      totalHours: 86.5,
      topGenre: 'Indie · City Pop · Lo-Fi',
      featuredLyric: '“世界太吵，好在耳机里还留着一寸安静的晚风。”',
      tracks: [
        ShareTrackItem(
          title: 'Pyro Symphony No. 9',
          artist: 'Pyro Ensemble',
          duration: '04:00',
          playCount: 42,
        ),
        ShareTrackItem(
          title: 'Acoustic Horizon',
          artist: 'Echo Soundscapes',
          duration: '03:05',
          playCount: 36,
        ),
        ShareTrackItem(
          title: 'Rain on Shinjuku Vinyl',
          artist: 'Koto & Tape',
          duration: '03:48',
          playCount: 29,
        ),
        ShareTrackItem(
          title: 'Midnight Tramway',
          artist: 'Velvet Harbor',
          duration: '04:22',
          playCount: 25,
        ),
        ShareTrackItem(
          title: 'Paper Lantern Waltz',
          artist: 'Nora Lin',
          duration: '03:31',
          playCount: 21,
        ),
      ],
      weeklyBars: [0.42, 0.68, 0.55, 0.84, 0.96, 0.72, 0.88],
      persona: MusicPersonaProfile(
        code: 'VNL-08',
        title: '深夜黑胶收藏家',
        tagline: '在所有人入睡后，你用无损底噪和温暖的磁带声修复一整天。',
        rarityText: 'TOP 8% 稀有听觉体质',
        traits: [
          PersonaTrait(label: '夜行沉浸度', score: 0.92),
          PersonaTrait(label: '音质洁癖值', score: 0.86),
          PersonaTrait(label: '小众挖掘力', score: 0.79),
          PersonaTrait(label: '情绪共振指数', score: 0.94),
        ],
      ),
    );
  }

  /// Generates ready-to-post caption for Xiaohongshu / X / Instagram.
  String buildSocialCaption(ShareCardTemplate template) {
    return switch (template) {
      ShareCardTemplate.receipt =>
        '🖨️ 我的近期听歌小票出炉！累计聆听 $totalTracksPlayed 首 · $totalDurationLabel\n'
            '单曲循环 Top 1：${tracks.first.title} - ${tracks.first.artist}\n'
            '#Musicoly #听歌小票 #独立音乐播放器 #歌单分享',
      ShareCardTemplate.vinylPoster =>
        '💿 本周循环黑胶：《${tracks.first.title}》\n$featuredLyric\n'
            '#Musicoly #黑胶画报 #每日一曲 #音乐审美',
      ShareCardTemplate.moodRecap =>
        '✨ 我的 $periodLabel 听歌画报：共沉浸 ${totalHours.toStringAsFixed(1)} 小时，偏好 $topGenre。\n'
            '#Musicoly #年度听歌报告 #情绪歌单',
      ShareCardTemplate.persona =>
        '🔮 测出我的听歌人格：【${persona.title}】(${persona.rarityText})\n'
            '“${persona.tagline}”\n'
            '#Musicoly #听歌人格测试 #音乐MBTI',
      ShareCardTemplate.widgetPreview =>
        '📱 把正在听的黑胶挂在锁屏与桌面，这就是 2027 年的手机美学。\n'
            '#Musicoly #锁屏小组件 #桌面美化',
    };
  }
}
