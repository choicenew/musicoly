import 'package:flutter/foundation.dart';

final officialMusicRegex = RegExp(
  r"official\s(video|audio|music\svideo|lyric\svideo|visualizer)",
  caseSensitive: false,
);

/// 打分候选包
class ScoredCandidate<T> {
  final T candidate;
  final int score;

  const ScoredCandidate({required this.candidate, required this.score});
}

/// 通用加权打分对齐器
class RankScorer {
  /// 对音频候选列表进行加权打分重排
  static List<Map<String, dynamic>> rankAudioCandidates(
    List<Map<String, dynamic>> results, {
    required String trackName,
    required List<String> artists,
  }) {
    if (results.isEmpty) return [];

    final scored = results.map((candidate) {
      int score = 0;
      final candTitle = candidate['title']?.toString().toLowerCase() ?? '';
      final candArtists = (candidate['artists'] as List?)
              ?.map((e) => e.toString().toLowerCase())
              .toList() ??
          [];

      final lowerTrackName = trackName.toLowerCase();

      for (final artist in artists) {
        final lowerArtist = artist.toLowerCase();
        if (lowerArtist.isEmpty) continue;

        final isSameArtist = candArtists.any((a) => a == lowerArtist);
        if (isSameArtist) score += 1;

        if (candTitle.contains(lowerArtist)) score += 1;
      }

      final titleContainsTrack = candTitle.contains(lowerTrackName);
      final hasOfficial = officialMusicRegex.hasMatch(candTitle);

      if (titleContainsTrack) score += 3;
      if (hasOfficial) score += 1;
      if (hasOfficial && titleContainsTrack) score += 2;

      return ScoredCandidate(candidate: candidate, score: score);
    }).toList();

    scored.sort((a, b) => b.score.compareTo(a.score));
    return scored.map((e) => e.candidate).toList();
  }
}
