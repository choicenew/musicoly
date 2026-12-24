import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:pyro_music/core/models/stats_model.dart';
import 'package:pyro_music/features/statistics/providers/artist_stats_provider.dart';
import 'package:pyro_music/features/statistics/providers/play_stats_provider.dart';

/// Metrolist / Harmonoid / Feishin Style Listening Recap & Analytics Page
class StatisticsPage extends ConsumerStatefulWidget {
  const StatisticsPage({super.key});

  @override
  ConsumerState<StatisticsPage> createState() => _StatisticsPageState();
}

class _StatisticsPageState extends ConsumerState<StatisticsPage> {
  int? _selectedHour;

  Future<void> _refreshStats() async {
    try {
      await Future.wait([
        ref.read(playStatsProvider.notifier).loadStats(),
        ref.read(artistStatsProvider.notifier).loadStats(),
      ]);
    } catch (e) {
      debugPrint('[StatisticsPage] Failed to refresh stats: $e');
    }
  }

  @override
  Widget build(BuildContext context) {
    final playStats = ref.watch(playStatsProvider);
    final artistStats = ref.watch(artistStatsProvider);
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;

    final hasData = playStats.totalPlayCount > 0 ||
        playStats.totalPlayDuration > 0 ||
        playStats.topTracks.isNotEmpty ||
        playStats.recentPlays.isNotEmpty ||
        artistStats.topArtists.isNotEmpty;

    final recap = _RecapMetrics.fromStats(playStats, artistStats);

    return Scaffold(
      appBar: AppBar(
        title: const Text('听歌统计与年度回顾'),
        centerTitle: false,
        actions: [
          IconButton(
            tooltip: '刷新统计',
            icon: const Icon(Icons.refresh_rounded),
            onPressed: _refreshStats,
          ),
        ],
      ),
      body: RefreshIndicator(
        onRefresh: _refreshStats,
        child: hasData
            ? _buildDashboard(context, playStats, recap, colorScheme)
            : _buildEmptyState(context, colorScheme),
      ),
    );
  }

  Widget _buildEmptyState(BuildContext context, ColorScheme colorScheme) {
    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;

    return LayoutBuilder(
      builder: (context, constraints) {
        return SingleChildScrollView(
          physics: const AlwaysScrollableScrollPhysics(),
          padding: const EdgeInsets.all(24),
          child: ConstrainedBox(
            constraints: BoxConstraints(minHeight: constraints.maxHeight - 48),
            child: Center(
              child: ConstrainedBox(
                constraints: const BoxConstraints(maxWidth: 420),
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Container(
                      width: 108,
                      height: 108,
                      decoration: BoxDecoration(
                        shape: BoxShape.circle,
                        gradient: LinearGradient(
                          begin: Alignment.topLeft,
                          end: Alignment.bottomRight,
                          colors: isDark
                              ? [
                                  colorScheme.primaryContainer.withValues(alpha: 0.7),
                                  colorScheme.tertiaryContainer.withValues(alpha: 0.5),
                                ]
                              : [
                                  colorScheme.primaryContainer,
                                  colorScheme.tertiaryContainer.withValues(alpha: 0.8),
                                ],
                        ),
                        border: Border.all(
                          color: colorScheme.primary.withValues(alpha: 0.18),
                        ),
                      ),
                      child: Icon(
                        Icons.auto_graph_rounded,
                        size: 52,
                        color: colorScheme.primary,
                      ),
                    ),
                    const SizedBox(height: 24),
                    Text(
                      '暂无听歌回顾数据',
                      style: theme.textTheme.headlineSmall?.copyWith(
                        fontWeight: FontWeight.w700,
                        color: colorScheme.onSurface,
                      ),
                      textAlign: TextAlign.center,
                    ),
                    const SizedBox(height: 10),
                    Text(
                      '开始听歌后将自动生成回顾统计，\n包括听歌时长、24 小时活跃热力图与常听榜单。',
                      style: theme.textTheme.bodyMedium?.copyWith(
                        color: colorScheme.onSurfaceVariant,
                        height: 1.5,
                      ),
                      textAlign: TextAlign.center,
                    ),
                    const SizedBox(height: 24),
                    FilledButton.tonalIcon(
                      onPressed: _refreshStats,
                      icon: const Icon(Icons.refresh_rounded, size: 18),
                      label: const Text('重新加载'),
                    ),
                  ],
                ),
              ),
            ),
          ),
        );
      },
    );
  }

  Widget _buildDashboard(
    BuildContext context,
    PlayStatsState playStats,
    _RecapMetrics recap,
    ColorScheme colorScheme,
  ) {
    final theme = Theme.of(context);

    return LayoutBuilder(
      builder: (context, constraints) {
        final isWide = constraints.maxWidth >= 900;
        final isMedium = constraints.maxWidth >= 600;
        final horizontalPadding = isWide ? 24.0 : 16.0;

        return SingleChildScrollView(
          physics: const AlwaysScrollableScrollPhysics(),
          padding: EdgeInsets.fromLTRB(
            horizontalPadding,
            12,
            horizontalPadding,
            32,
          ),
          child: Center(
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 1200),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // 1. Gradient Hero Summary Card
                  _HeroSummaryCard(recap: recap),
                  const SizedBox(height: 16),

                  // 2. Compact Responsive KPI Cards
                  _KpiGrid(recap: recap, isWide: isMedium),
                  const SizedBox(height: 24),

                  // 3. 24-Hour Listening Activity Heatmap
                  _SectionHeader(
                    icon: Icons.schedule_rounded,
                    title: '24 小时听歌热力图',
                    subtitle: recap.peakHourLabel,
                  ),
                  const SizedBox(height: 12),
                  _HourlyHeatmapCard(
                    hourlyCounts: recap.hourlyCounts,
                    peakHour: recap.peakHour,
                    selectedHour: _selectedHour,
                    onHourSelected: (hour) {
                      setState(() {
                        _selectedHour = _selectedHour == hour ? null : hour;
                      });
                    },
                  ),
                  const SizedBox(height: 24),

                  // 4. Top Tracks & Top Artists Ranked Lists
                  if (isWide)
                    Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Expanded(
                          child: _TopTracksSection(
                            topTracks: playStats.topTracks,
                          ),
                        ),
                        const SizedBox(width: 20),
                        Expanded(
                          child: _TopArtistsSection(
                            artists: recap.rankedArtists,
                          ),
                        ),
                      ],
                    )
                  else ...[
                    _TopTracksSection(topTracks: playStats.topTracks),
                    const SizedBox(height: 24),
                    _TopArtistsSection(artists: recap.rankedArtists),
                  ],

                  // 5. Recent Plays Timeline
                  if (playStats.recentPlays.isNotEmpty) ...[
                    const SizedBox(height: 24),
                    _SectionHeader(
                      icon: Icons.history_rounded,
                      title: '最近播放',
                      subtitle: '最近 ${playStats.recentPlays.length.clamp(0, 10)} 首',
                    ),
                    const SizedBox(height: 12),
                    Card(
                      elevation: 0,
                      color: colorScheme.surfaceContainerLow,
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(18),
                        side: BorderSide(
                          color: colorScheme.outlineVariant.withValues(alpha: 0.45),
                        ),
                      ),
                      clipBehavior: Clip.antiAlias,
                      child: ListView.separated(
                        shrinkWrap: true,
                        physics: const NeverScrollableScrollPhysics(),
                        itemCount: playStats.recentPlays.length.clamp(0, 10),
                        separatorBuilder: (_, __) => Divider(
                          height: 1,
                          indent: 68,
                          color: colorScheme.outlineVariant.withValues(alpha: 0.35),
                        ),
                        itemBuilder: (context, index) {
                          final item = playStats.recentPlays[index];
                          return ListTile(
                            contentPadding: const EdgeInsets.symmetric(
                              horizontal: 14,
                              vertical: 4,
                            ),
                            leading: _TrackArtwork(
                              imageUrl: item.track.imageUrl,
                              title: item.track.name,
                              size: 42,
                              borderRadius: 10,
                            ),
                            title: Text(
                              item.track.name,
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: theme.textTheme.bodyMedium?.copyWith(
                                fontWeight: FontWeight.w600,
                              ),
                            ),
                            subtitle: Text(
                              item.track.artistNames.isNotEmpty
                                  ? item.track.artistNames.join(', ')
                                  : '未知艺术家',
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: theme.textTheme.bodySmall?.copyWith(
                                color: colorScheme.onSurfaceVariant,
                              ),
                            ),
                            trailing: Column(
                              mainAxisAlignment: MainAxisAlignment.center,
                              crossAxisAlignment: CrossAxisAlignment.end,
                              children: [
                                Text(
                                  _formatRelativeTime(item.lastPlayed),
                                  style: theme.textTheme.labelSmall?.copyWith(
                                    color: colorScheme.onSurfaceVariant,
                                  ),
                                ),
                                const SizedBox(height: 2),
                                Text(
                                  _formatShortDuration(item.playDuration),
                                  style: theme.textTheme.labelSmall?.copyWith(
                                    color: colorScheme.primary,
                                    fontWeight: FontWeight.w600,
                                  ),
                                ),
                              ],
                            ),
                          );
                        },
                      ),
                    ),
                  ],
                ],
              ),
            ),
          ),
        );
      },
    );
  }
}

/// Aggregated derived metrics for the Listening Recap dashboard.
class _RecapMetrics {
  final int totalDurationSeconds;
  final int totalPlayCount;
  final int uniqueTrackCount;
  final int activeDays;
  final int topStreakDays;
  final String topArtistName;
  final String topGenre;
  final List<int> hourlyCounts;
  final int? peakHour;
  final List<_RankedArtist> rankedArtists;

  const _RecapMetrics({
    required this.totalDurationSeconds,
    required this.totalPlayCount,
    required this.uniqueTrackCount,
    required this.activeDays,
    required this.topStreakDays,
    required this.topArtistName,
    required this.topGenre,
    required this.hourlyCounts,
    required this.peakHour,
    required this.rankedArtists,
  });

  String get formattedHeroDuration {
    if (totalDurationSeconds >= 3600) {
      final hours = totalDurationSeconds / 3600;
      return '${hours.toStringAsFixed(hours >= 100 ? 0 : 1)} 小时';
    }
    if (totalDurationSeconds >= 60) {
      return '${(totalDurationSeconds / 60).round()} 分钟';
    }
    return '$totalDurationSeconds 秒';
  }

  String get formattedCompactDuration {
    final hours = totalDurationSeconds ~/ 3600;
    final minutes = (totalDurationSeconds % 3600) ~/ 60;
    if (hours > 0) {
      return '${hours}h ${minutes}m';
    }
    if (minutes > 0) {
      return '${minutes}m';
    }
    return '${totalDurationSeconds}s';
  }

  String get peakHourLabel {
    if (peakHour == null) return '尚无时段分布';
    final start = peakHour!.toString().padLeft(2, '0');
    final end = ((peakHour! + 1) % 24).toString().padLeft(2, '0');
    return '$start:00–$end:00 最活跃';
  }

  factory _RecapMetrics.fromStats(
    PlayStatsState playStats,
    ArtistStatsState artistStats,
  ) {
    final allPlaysByTrackId = <String, PlayStatsModel>{};
    for (final p in playStats.topTracks) {
      allPlaysByTrackId[p.track.id] = p;
    }
    for (final p in playStats.recentPlays) {
      allPlaysByTrackId.putIfAbsent(p.track.id, () => p);
    }

    // Hourly activity distribution (0..23)
    final hourly = List<int>.filled(24, 0);
    final activeDateKeys = <DateTime>{};

    for (final p in allPlaysByTrackId.values) {
      final hour = p.lastPlayed.hour.clamp(0, 23);
      hourly[hour] += math.max(1, p.playCount);
      final day = DateTime(p.lastPlayed.year, p.lastPlayed.month, p.lastPlayed.day);
      activeDateKeys.add(day);
    }

    int? peakHour;
    int maxHourly = 0;
    for (int i = 0; i < 24; i++) {
      if (hourly[i] > maxHourly) {
        maxHourly = hourly[i];
        peakHour = i;
      }
    }

    // Compute longest consecutive streak from active dates
    final sortedDays = activeDateKeys.toList()..sort();
    int longestStreak = 0;
    int currentStreak = 0;
    DateTime? prevDay;
    for (final day in sortedDays) {
      if (prevDay != null && day.difference(prevDay).inDays == 1) {
        currentStreak += 1;
      } else {
        currentStreak = 1;
      }
      if (currentStreak > longestStreak) {
        longestStreak = currentStreak;
      }
      prevDay = day;
    }

    // Ranked artists: prefer ArtistStatsNotifier, fallback to track aggregation
    final rankedArtists = <_RankedArtist>[];
    if (artistStats.topArtists.isNotEmpty) {
      for (final a in artistStats.topArtists) {
        rankedArtists.add(
          _RankedArtist(
            name: a.artist.name,
            imageUrl: a.artist.imageUrl,
            playCount: a.playCount,
            totalDurationSeconds: a.totalPlayDuration,
          ),
        );
      }
      rankedArtists.sort((a, b) => b.playCount.compareTo(a.playCount));
    } else {
      final agg = <String, _RankedArtist>{};
      for (final p in allPlaysByTrackId.values) {
        final names = p.track.artistNames;
        if (names.isEmpty) continue;
        for (final rawName in names) {
          final name = rawName.trim();
          if (name.isEmpty) continue;
          final existing = agg[name];
          if (existing == null) {
            agg[name] = _RankedArtist(
              name: name,
              imageUrl: p.track.imageUrl,
              playCount: p.playCount,
              totalDurationSeconds: p.playDuration,
            );
          } else {
            agg[name] = _RankedArtist(
              name: name,
              imageUrl: existing.imageUrl ?? p.track.imageUrl,
              playCount: existing.playCount + p.playCount,
              totalDurationSeconds: existing.totalDurationSeconds + p.playDuration,
            );
          }
        }
      }
      rankedArtists.addAll(agg.values);
      rankedArtists.sort((a, b) => b.playCount.compareTo(a.playCount));
    }

    // Top genre detection from artist genres/tags or track tags/metadata
    final genreCounts = <String, int>{};
    void countTag(String? raw, int weight) {
      final cleaned = raw?.trim();
      if (cleaned == null || cleaned.isEmpty) return;
      genreCounts[cleaned] = (genreCounts[cleaned] ?? 0) + weight;
    }

    for (final a in artistStats.topArtists) {
      final weight = math.max(1, a.playCount);
      for (final g in a.artist.genres ?? const <String>[]) {
        countTag(g, weight);
      }
      for (final t in a.artist.tags ?? const <String>[]) {
        countTag(t, weight);
      }
    }

    if (genreCounts.isEmpty) {
      for (final p in allPlaysByTrackId.values) {
        final weight = math.max(1, p.playCount);
        for (final t in p.track.tags ?? const <String>[]) {
          countTag(t, weight);
        }
        final metaGenre = p.track.platformMetadata['genre'];
        if (metaGenre is String) {
          countTag(metaGenre, weight);
        }
      }
    }

    String topGenre = '多元流派';
    if (genreCounts.isNotEmpty) {
      final sortedGenres = genreCounts.entries.toList()
        ..sort((a, b) => b.value.compareTo(a.value));
      topGenre = sortedGenres.first.key;
    }

    final totalCount = playStats.totalPlayCount > 0
        ? playStats.totalPlayCount
        : allPlaysByTrackId.values.fold<int>(0, (sum, p) => sum + p.playCount);

    final totalDuration = playStats.totalPlayDuration > 0
        ? playStats.totalPlayDuration
        : allPlaysByTrackId.values.fold<int>(0, (sum, p) => sum + p.playDuration);

    return _RecapMetrics(
      totalDurationSeconds: totalDuration,
      totalPlayCount: totalCount,
      uniqueTrackCount: allPlaysByTrackId.length,
      activeDays: activeDateKeys.length,
      topStreakDays: longestStreak,
      topArtistName: rankedArtists.isNotEmpty ? rankedArtists.first.name : '—',
      topGenre: topGenre,
      hourlyCounts: hourly,
      peakHour: peakHour,
      rankedArtists: rankedArtists.take(10).toList(),
    );
  }
}

class _RankedArtist {
  final String name;
  final String? imageUrl;
  final int playCount;
  final int totalDurationSeconds;

  const _RankedArtist({
    required this.name,
    this.imageUrl,
    required this.playCount,
    required this.totalDurationSeconds,
  });
}

class _HeroSummaryCard extends StatelessWidget {
  final _RecapMetrics recap;

  const _HeroSummaryCard({required this.recap});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;
    final currentYear = DateTime.now().year;

    final gradientColors = isDark
        ? const [
            Color(0xFF312E81), // deep indigo
            Color(0xFF6D28D9), // royal violet
            Color(0xFFBE185D), // deep rose
          ]
        : const [
            Color(0xFF4F46E5), // indigo
            Color(0xFF7C3AED), // violet
            Color(0xFFDB2777), // pink
          ];

    return Container(
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(24),
        gradient: LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: gradientColors,
        ),
        boxShadow: [
          BoxShadow(
            color: gradientColors[1].withValues(alpha: isDark ? 0.28 : 0.22),
            blurRadius: 20,
            offset: const Offset(0, 8),
          ),
        ],
      ),
      child: ClipRRect(
        borderRadius: BorderRadius.circular(24),
        child: Stack(
          children: [
            // Subtle decorative rings
            Positioned(
              right: -36,
              top: -36,
              child: IgnorePointer(
                child: Container(
                  width: 168,
                  height: 168,
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    color: Colors.white.withValues(alpha: 0.08),
                  ),
                ),
              ),
            ),
            Positioned(
              right: 28,
              bottom: -48,
              child: IgnorePointer(
                child: Container(
                  width: 120,
                  height: 120,
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    color: Colors.white.withValues(alpha: 0.06),
                  ),
                ),
              ),
            ),
            Positioned(
              right: 20,
              top: 20,
              child: IgnorePointer(
                child: Icon(
                  Icons.graphic_eq_rounded,
                  size: 64,
                  color: Colors.white.withValues(alpha: 0.14),
                ),
              ),
            ),
            Padding(
              padding: const EdgeInsets.all(22),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 10,
                          vertical: 5,
                        ),
                        decoration: BoxDecoration(
                          color: Colors.white.withValues(alpha: 0.18),
                          borderRadius: BorderRadius.circular(999),
                        ),
                        child: Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            const Icon(
                              Icons.auto_awesome_rounded,
                              size: 14,
                              color: Colors.white,
                            ),
                            const SizedBox(width: 5),
                            Text(
                              '$currentYear 年度听歌回顾',
                              style: theme.textTheme.labelSmall?.copyWith(
                                color: Colors.white,
                                fontWeight: FontWeight.w700,
                                letterSpacing: 0.3,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 18),
                  Text(
                    '累计沉浸聆听',
                    style: theme.textTheme.bodyMedium?.copyWith(
                      color: Colors.white.withValues(alpha: 0.85),
                      fontWeight: FontWeight.w500,
                    ),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    recap.formattedHeroDuration,
                    style: theme.textTheme.displaySmall?.copyWith(
                      color: Colors.white,
                      fontWeight: FontWeight.w800,
                      letterSpacing: -0.5,
                    ),
                  ),
                  const SizedBox(height: 18),
                  Wrap(
                    spacing: 12,
                    runSpacing: 10,
                    children: [
                      _HeroStatPill(
                        icon: Icons.play_circle_outline_rounded,
                        label: '${recap.totalPlayCount} 次播放',
                      ),
                      _HeroStatPill(
                        icon: Icons.library_music_outlined,
                        label: '${recap.uniqueTrackCount} 首曲目',
                      ),
                      _HeroStatPill(
                        icon: Icons.local_fire_department_rounded,
                        label: recap.topStreakDays > 1
                            ? '最长连续 ${recap.topStreakDays} 天'
                            : '活跃 ${recap.activeDays} 天',
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _HeroStatPill extends StatelessWidget {
  final IconData icon;
  final String label;

  const _HeroStatPill({required this.icon, required this.label});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
      decoration: BoxDecoration(
        color: Colors.white.withValues(alpha: 0.14),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(
          color: Colors.white.withValues(alpha: 0.16),
        ),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, size: 15, color: Colors.white),
          const SizedBox(width: 6),
          Text(
            label,
            style: const TextStyle(
              color: Colors.white,
              fontSize: 12,
              fontWeight: FontWeight.w600,
            ),
          ),
        ],
      ),
    );
  }
}

class _KpiGrid extends StatelessWidget {
  final _RecapMetrics recap;
  final bool isWide;

  const _KpiGrid({required this.recap, required this.isWide});

  @override
  Widget build(BuildContext context) {
    final cards = [
      _KpiCard(
        label: '总时长',
        value: recap.formattedCompactDuration,
        icon: Icons.timer_rounded,
        accentColor: const Color(0xFF3B82F6),
      ),
      _KpiCard(
        label: '播放次数',
        value: '${recap.totalPlayCount} 次',
        icon: Icons.headphones_rounded,
        accentColor: const Color(0xFF8B5CF6),
      ),
      _KpiCard(
        label: '常听艺术家',
        value: recap.topArtistName,
        icon: Icons.person_rounded,
        accentColor: const Color(0xFFEC4899),
      ),
      _KpiCard(
        label: '偏好流派',
        value: recap.topGenre,
        icon: Icons.style_rounded,
        accentColor: const Color(0xFF10B981),
      ),
    ];

    if (isWide) {
      return Row(
        children: [
          for (int i = 0; i < cards.length; i++) ...[
            if (i > 0) const SizedBox(width: 12),
            Expanded(child: cards[i]),
          ],
        ],
      );
    }

    return Column(
      children: [
        Row(
          children: [
            Expanded(child: cards[0]),
            const SizedBox(width: 12),
            Expanded(child: cards[1]),
          ],
        ),
        const SizedBox(height: 12),
        Row(
          children: [
            Expanded(child: cards[2]),
            const SizedBox(width: 12),
            Expanded(child: cards[3]),
          ],
        ),
      ],
    );
  }
}

class _KpiCard extends StatelessWidget {
  final String label;
  final String value;
  final IconData icon;
  final Color accentColor;

  const _KpiCard({
    required this.label,
    required this.value,
    required this.icon,
    required this.accentColor,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;
    final isDark = theme.brightness == Brightness.dark;

    return Card(
      elevation: 0,
      color: colorScheme.surfaceContainerLow,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(18),
        side: BorderSide(
          color: colorScheme.outlineVariant.withValues(alpha: 0.45),
        ),
      ),
      child: Padding(
        padding: const EdgeInsets.all(14),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Container(
              width: 34,
              height: 34,
              decoration: BoxDecoration(
                color: accentColor.withValues(alpha: isDark ? 0.22 : 0.14),
                borderRadius: BorderRadius.circular(10),
              ),
              child: Icon(icon, color: accentColor, size: 18),
            ),
            const SizedBox(height: 12),
            Text(
              value,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: theme.textTheme.titleMedium?.copyWith(
                fontWeight: FontWeight.w700,
                color: colorScheme.onSurface,
              ),
            ),
            const SizedBox(height: 2),
            Text(
              label,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: theme.textTheme.labelSmall?.copyWith(
                color: colorScheme.onSurfaceVariant,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _HourlyHeatmapCard extends StatelessWidget {
  final List<int> hourlyCounts;
  final int? peakHour;
  final int? selectedHour;
  final ValueChanged<int> onHourSelected;

  const _HourlyHeatmapCard({
    required this.hourlyCounts,
    required this.peakHour,
    required this.selectedHour,
    required this.onHourSelected,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;
    final isDark = theme.brightness == Brightness.dark;
    final maxCount = hourlyCounts.fold<int>(0, math.max);
    final activeHour = selectedHour ?? peakHour;

    Color barColor(double intensity, bool isHighlighted) {
      if (intensity <= 0) {
        return colorScheme.surfaceContainerHighest.withValues(alpha: isDark ? 0.55 : 0.75);
      }
      if (isHighlighted) {
        return colorScheme.tertiary;
      }
      final base = colorScheme.primary;
      return base.withValues(alpha: 0.22 + (intensity * 0.78));
    }

    return Card(
      elevation: 0,
      color: colorScheme.surfaceContainerLow,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(18),
        side: BorderSide(
          color: colorScheme.outlineVariant.withValues(alpha: 0.45),
        ),
      ),
      child: Padding(
        padding: const EdgeInsets.fromLTRB(16, 16, 16, 14),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                if (activeHour != null)
                  Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 10,
                      vertical: 5,
                    ),
                    decoration: BoxDecoration(
                      color: colorScheme.primaryContainer.withValues(alpha: 0.65),
                      borderRadius: BorderRadius.circular(10),
                    ),
                    child: Text(
                      '${activeHour.toString().padLeft(2, '0')}:00 · ${hourlyCounts[activeHour]} 次播放',
                      style: theme.textTheme.labelMedium?.copyWith(
                        color: colorScheme.onPrimaryContainer,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  )
                else
                  Text(
                    '点击柱体查看各时段播放次数',
                    style: theme.textTheme.labelMedium?.copyWith(
                      color: colorScheme.onSurfaceVariant,
                    ),
                  ),
                const Spacer(),
                Text(
                  '少',
                  style: theme.textTheme.labelSmall?.copyWith(
                    color: colorScheme.onSurfaceVariant,
                  ),
                ),
                const SizedBox(width: 4),
                for (final alpha in const [0.18, 0.42, 0.7, 1.0]) ...[
                  Container(
                    width: 8,
                    height: 8,
                    margin: const EdgeInsets.symmetric(horizontal: 1.5),
                    decoration: BoxDecoration(
                      color: colorScheme.primary.withValues(alpha: alpha),
                      borderRadius: BorderRadius.circular(2),
                    ),
                  ),
                ],
                const SizedBox(width: 4),
                Text(
                  '多',
                  style: theme.textTheme.labelSmall?.copyWith(
                    color: colorScheme.onSurfaceVariant,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 16),
            SizedBox(
              height: 108,
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.end,
                children: List.generate(24, (hour) {
                  final count = hourlyCounts[hour];
                  final ratio = maxCount > 0 ? count / maxCount : 0.0;
                  final isHighlighted = selectedHour == hour ||
                      (selectedHour == null && peakHour == hour && count > 0);
                  final barHeight = count == 0
                      ? 8.0
                      : math.max(14.0, ratio * 94.0);

                  return Expanded(
                    child: Tooltip(
                      message: '${hour.toString().padLeft(2, '0')}:00  $count 次播放',
                      child: GestureDetector(
                        behavior: HitTestBehavior.opaque,
                        onTap: () => onHourSelected(hour),
                        child: Padding(
                          padding: const EdgeInsets.symmetric(horizontal: 1.5),
                          child: Align(
                            alignment: Alignment.bottomCenter,
                            child: AnimatedContainer(
                              duration: const Duration(milliseconds: 220),
                              curve: Curves.easeOutCubic,
                              height: barHeight,
                              decoration: BoxDecoration(
                                color: barColor(ratio, isHighlighted),
                                borderRadius: BorderRadius.circular(4),
                              ),
                            ),
                          ),
                        ),
                      ),
                    ),
                  );
                }),
              ),
            ),
            const SizedBox(height: 8),
            // Heat-cell row underneath for instant density scanning
            Row(
              children: List.generate(24, (hour) {
                final count = hourlyCounts[hour];
                final ratio = maxCount > 0 ? count / maxCount : 0.0;
                final isHighlighted = selectedHour == hour;
                return Expanded(
                  child: Container(
                    height: 6,
                    margin: const EdgeInsets.symmetric(horizontal: 1.5),
                    decoration: BoxDecoration(
                      color: barColor(ratio, isHighlighted),
                      borderRadius: BorderRadius.circular(2),
                    ),
                  ),
                );
              }),
            ),
            const SizedBox(height: 8),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                for (final label in const ['00:00', '06:00', '12:00', '18:00', '23:00'])
                  Text(
                    label,
                    style: theme.textTheme.labelSmall?.copyWith(
                      color: colorScheme.onSurfaceVariant,
                      fontSize: 10,
                    ),
                  ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}

class _TopTracksSection extends StatelessWidget {
  final List<PlayStatsModel> topTracks;

  const _TopTracksSection({required this.topTracks});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;
    final items = topTracks.take(10).toList();
    final maxPlays = items.isEmpty
        ? 1
        : math.max(1, items.map((e) => e.playCount).reduce(math.max));

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        _SectionHeader(
          icon: Icons.local_fire_department_rounded,
          title: '最常听歌曲 TOP 10',
          subtitle: items.isEmpty ? null : '按播放次数排序',
        ),
        const SizedBox(height: 12),
        if (items.isEmpty)
          const _InlineEmptyCard(message: '暂无歌曲榜单，开始听歌后将自动生成回顾统计')
        else
          Card(
            elevation: 0,
            color: colorScheme.surfaceContainerLow,
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(18),
              side: BorderSide(
                color: colorScheme.outlineVariant.withValues(alpha: 0.45),
              ),
            ),
            clipBehavior: Clip.antiAlias,
            child: ListView.separated(
              shrinkWrap: true,
              physics: const NeverScrollableScrollPhysics(),
              itemCount: items.length,
              separatorBuilder: (_, __) => Divider(
                height: 1,
                indent: 16,
                endIndent: 16,
                color: colorScheme.outlineVariant.withValues(alpha: 0.3),
              ),
              itemBuilder: (context, index) {
                final item = items[index];
                final progress = (item.playCount / maxPlays).clamp(0.08, 1.0);
                final artistText = item.track.artistNames.isNotEmpty
                    ? item.track.artistNames.join(', ')
                    : '未知艺术家';

                return Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
                  child: Row(
                    children: [
                      _RankBadge(rank: index + 1),
                      const SizedBox(width: 12),
                      _TrackArtwork(
                        imageUrl: item.track.imageUrl,
                        title: item.track.name,
                        size: 46,
                        borderRadius: 10,
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              item.track.name,
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: theme.textTheme.bodyMedium?.copyWith(
                                fontWeight: FontWeight.w600,
                                color: colorScheme.onSurface,
                              ),
                            ),
                            const SizedBox(height: 2),
                            Text(
                              artistText,
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: theme.textTheme.bodySmall?.copyWith(
                                color: colorScheme.onSurfaceVariant,
                              ),
                            ),
                            const SizedBox(height: 6),
                            ClipRRect(
                              borderRadius: BorderRadius.circular(999),
                              child: LinearProgressIndicator(
                                value: progress,
                                minHeight: 4,
                                backgroundColor: colorScheme.surfaceContainerHighest,
                                valueColor: AlwaysStoppedAnimation<Color>(
                                  index == 0
                                      ? const Color(0xFFF59E0B)
                                      : colorScheme.primary,
                                ),
                              ),
                            ),
                          ],
                        ),
                      ),
                      const SizedBox(width: 12),
                      Column(
                        crossAxisAlignment: CrossAxisAlignment.end,
                        children: [
                          Container(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 8,
                              vertical: 3,
                            ),
                            decoration: BoxDecoration(
                              color: colorScheme.primaryContainer.withValues(alpha: 0.7),
                              borderRadius: BorderRadius.circular(999),
                            ),
                            child: Text(
                              '${item.playCount} 次',
                              style: theme.textTheme.labelSmall?.copyWith(
                                fontWeight: FontWeight.w700,
                                color: colorScheme.onPrimaryContainer,
                              ),
                            ),
                          ),
                          const SizedBox(height: 4),
                          Text(
                            _formatShortDuration(item.playDuration),
                            style: theme.textTheme.labelSmall?.copyWith(
                              color: colorScheme.onSurfaceVariant,
                            ),
                          ),
                        ],
                      ),
                    ],
                  ),
                );
              },
            ),
          ),
      ],
    );
  }
}

class _TopArtistsSection extends StatelessWidget {
  final List<_RankedArtist> artists;

  const _TopArtistsSection({required this.artists});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;
    final maxPlays = artists.isEmpty
        ? 1
        : math.max(1, artists.map((e) => e.playCount).reduce(math.max));

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        _SectionHeader(
          icon: Icons.star_rounded,
          title: '常听艺术家 TOP 10',
          subtitle: artists.isEmpty ? null : '共 ${artists.length} 位',
        ),
        const SizedBox(height: 12),
        if (artists.isEmpty)
          const _InlineEmptyCard(message: '暂无艺术家统计，开始听歌后将自动生成回顾统计')
        else
          Card(
            elevation: 0,
            color: colorScheme.surfaceContainerLow,
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(18),
              side: BorderSide(
                color: colorScheme.outlineVariant.withValues(alpha: 0.45),
              ),
            ),
            clipBehavior: Clip.antiAlias,
            child: ListView.separated(
              shrinkWrap: true,
              physics: const NeverScrollableScrollPhysics(),
              itemCount: artists.length,
              separatorBuilder: (_, __) => Divider(
                height: 1,
                indent: 16,
                endIndent: 16,
                color: colorScheme.outlineVariant.withValues(alpha: 0.3),
              ),
              itemBuilder: (context, index) {
                final artist = artists[index];
                final progress = (artist.playCount / maxPlays).clamp(0.08, 1.0);

                return Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
                  child: Row(
                    children: [
                      _RankBadge(rank: index + 1),
                      const SizedBox(width: 12),
                      _ArtistAvatar(
                        name: artist.name,
                        imageUrl: artist.imageUrl,
                        size: 46,
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              artist.name,
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: theme.textTheme.bodyMedium?.copyWith(
                                fontWeight: FontWeight.w600,
                                color: colorScheme.onSurface,
                              ),
                            ),
                            const SizedBox(height: 6),
                            ClipRRect(
                              borderRadius: BorderRadius.circular(999),
                              child: LinearProgressIndicator(
                                value: progress,
                                minHeight: 4,
                                backgroundColor: colorScheme.surfaceContainerHighest,
                                valueColor: AlwaysStoppedAnimation<Color>(
                                  index == 0
                                      ? const Color(0xFFEC4899)
                                      : colorScheme.secondary,
                                ),
                              ),
                            ),
                          ],
                        ),
                      ),
                      const SizedBox(width: 12),
                      Column(
                        crossAxisAlignment: CrossAxisAlignment.end,
                        children: [
                          Text(
                            '${artist.playCount} 次',
                            style: theme.textTheme.labelMedium?.copyWith(
                              fontWeight: FontWeight.w700,
                              color: colorScheme.primary,
                            ),
                          ),
                          const SizedBox(height: 2),
                          Text(
                            _formatShortDuration(artist.totalDurationSeconds),
                            style: theme.textTheme.labelSmall?.copyWith(
                              color: colorScheme.onSurfaceVariant,
                            ),
                          ),
                        ],
                      ),
                    ],
                  ),
                );
              },
            ),
          ),
      ],
    );
  }
}

class _RankBadge extends StatelessWidget {
  final int rank;

  const _RankBadge({required this.rank});

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;

    if (rank <= 3) {
      final colors = switch (rank) {
        1 => const [Color(0xFFF59E0B), Color(0xFFD97706)],
        2 => const [Color(0xFF94A3B8), Color(0xFF64748B)],
        _ => const [Color(0xFFEA580C), Color(0xFFB45309)],
      };

      return Container(
        width: 28,
        height: 28,
        alignment: Alignment.center,
        decoration: BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
            colors: colors,
          ),
          borderRadius: BorderRadius.circular(8),
          boxShadow: [
            BoxShadow(
              color: colors.first.withValues(alpha: 0.35),
              blurRadius: 6,
              offset: const Offset(0, 2),
            ),
          ],
        ),
        child: Text(
          '$rank',
          style: const TextStyle(
            color: Colors.white,
            fontSize: 13,
            fontWeight: FontWeight.w800,
          ),
        ),
      );
    }

    return Container(
      width: 28,
      height: 28,
      alignment: Alignment.center,
      decoration: BoxDecoration(
        color: colorScheme.surfaceContainerHighest,
        borderRadius: BorderRadius.circular(8),
      ),
      child: Text(
        '$rank',
        style: TextStyle(
          color: colorScheme.onSurfaceVariant,
          fontSize: 12,
          fontWeight: FontWeight.w700,
        ),
      ),
    );
  }
}

class _TrackArtwork extends StatelessWidget {
  final String? imageUrl;
  final String title;
  final double size;
  final double borderRadius;

  const _TrackArtwork({
    required this.imageUrl,
    required this.title,
    required this.size,
    required this.borderRadius,
  });

  @override
  Widget build(BuildContext context) {
    final fallback = _GradientFallbackBox(
      seed: title,
      size: size,
      borderRadius: borderRadius,
      icon: Icons.music_note_rounded,
    );

    final url = imageUrl?.trim();
    if (url == null || url.isEmpty || (!url.startsWith('http://') && !url.startsWith('https://'))) {
      return fallback;
    }

    return ClipRRect(
      borderRadius: BorderRadius.circular(borderRadius),
      child: Image.network(
        url,
        width: size,
        height: size,
        fit: BoxFit.cover,
        errorBuilder: (_, __, ___) => fallback,
        loadingBuilder: (context, child, loadingProgress) {
          if (loadingProgress == null) return child;
          return fallback;
        },
      ),
    );
  }
}

class _ArtistAvatar extends StatelessWidget {
  final String name;
  final String? imageUrl;
  final double size;

  const _ArtistAvatar({
    required this.name,
    required this.imageUrl,
    required this.size,
  });

  @override
  Widget build(BuildContext context) {
    final initials = name.trim().isNotEmpty ? name.trim().characters.first.toUpperCase() : '?';
    final fallback = _GradientFallbackBox(
      seed: name,
      size: size,
      borderRadius: size / 2,
      text: initials,
    );

    final url = imageUrl?.trim();
    if (url == null || url.isEmpty || (!url.startsWith('http://') && !url.startsWith('https://'))) {
      return fallback;
    }

    return ClipOval(
      child: Image.network(
        url,
        width: size,
        height: size,
        fit: BoxFit.cover,
        errorBuilder: (_, __, ___) => fallback,
        loadingBuilder: (context, child, loadingProgress) {
          if (loadingProgress == null) return child;
          return fallback;
        },
      ),
    );
  }
}

class _GradientFallbackBox extends StatelessWidget {
  final String seed;
  final double size;
  final double borderRadius;
  final IconData? icon;
  final String? text;

  const _GradientFallbackBox({
    required this.seed,
    required this.size,
    required this.borderRadius,
    this.icon,
    this.text,
  });

  static const _palettes = [
    [Color(0xFF6366F1), Color(0xFF8B5CF6)],
    [Color(0xFFEC4899), Color(0xFFF43F5E)],
    [Color(0xFF0EA5E9), Color(0xFF2563EB)],
    [Color(0xFF10B981), Color(0xFF0D9488)],
    [Color(0xFFF59E0B), Color(0xFFEA580C)],
  ];

  @override
  Widget build(BuildContext context) {
    final palette = _palettes[seed.hashCode.abs() % _palettes.length];
    return Container(
      width: size,
      height: size,
      alignment: Alignment.center,
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(borderRadius),
        gradient: LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: palette,
        ),
      ),
      child: text != null
          ? Text(
              text!,
              style: TextStyle(
                color: Colors.white,
                fontSize: size * 0.4,
                fontWeight: FontWeight.w700,
              ),
            )
          : Icon(
              icon ?? Icons.music_note_rounded,
              color: Colors.white,
              size: size * 0.48,
            ),
    );
  }
}

class _SectionHeader extends StatelessWidget {
  final IconData icon;
  final String title;
  final String? subtitle;

  const _SectionHeader({
    required this.icon,
    required this.title,
    this.subtitle,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;

    return Row(
      children: [
        Icon(icon, size: 20, color: colorScheme.primary),
        const SizedBox(width: 8),
        Expanded(
          child: Text(
            title,
            style: theme.textTheme.titleMedium?.copyWith(
              fontWeight: FontWeight.w700,
              color: colorScheme.onSurface,
            ),
          ),
        ),
        if (subtitle != null && subtitle!.isNotEmpty)
          Text(
            subtitle!,
            style: theme.textTheme.labelMedium?.copyWith(
              color: colorScheme.onSurfaceVariant,
            ),
          ),
      ],
    );
  }
}

class _InlineEmptyCard extends StatelessWidget {
  final String message;

  const _InlineEmptyCard({required this.message});

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;
    return Card(
      elevation: 0,
      color: colorScheme.surfaceContainerLow,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(18),
        side: BorderSide(
          color: colorScheme.outlineVariant.withValues(alpha: 0.45),
        ),
      ),
      child: Padding(
        padding: const EdgeInsets.all(24),
        child: Center(
          child: Text(
            message,
            style: TextStyle(color: colorScheme.onSurfaceVariant),
            textAlign: TextAlign.center,
          ),
        ),
      ),
    );
  }
}

String _formatShortDuration(int seconds) {
  if (seconds >= 3600) {
    final hours = seconds ~/ 3600;
    final mins = (seconds % 3600) ~/ 60;
    return mins > 0 ? '${hours}h ${mins}m' : '${hours}h';
  }
  if (seconds >= 60) {
    return '${seconds ~/ 60} 分钟';
  }
  return '$seconds 秒';
}

String _formatRelativeTime(DateTime dateTime) {
  final diff = DateTime.now().difference(dateTime);
  if (diff.isNegative || diff.inMinutes < 1) return '刚刚';
  if (diff.inMinutes < 60) return '${diff.inMinutes} 分钟前';
  if (diff.inHours < 24) return '${diff.inHours} 小时前';
  if (diff.inDays < 7) return '${diff.inDays} 天前';
  return '${dateTime.month}/${dateTime.day}';
}
