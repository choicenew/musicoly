import 'package:flutter/foundation.dart';
import '../models/source_match_entity.dart';
import '../scorer/rank_scorer.dart';
import '../swapper/siblings_swapper.dart';

/// 对等匹配解流结果对象
class SourcedMatchResult {
  final String entityId;
  final String mediaType;
  final String sourceType;
  final String? activeStreamUrl;
  final Map<String, dynamic> activeCandidate;
  final List<Map<String, dynamic>> siblings;
  final List<Map<String, dynamic>> streamManifest;
  final SiblingsSwapper swapper;

  SourcedMatchResult({
    required this.entityId,
    required this.mediaType,
    required this.sourceType,
    this.activeStreamUrl,
    required this.activeCandidate,
    required this.siblings,
    required this.streamManifest,
    required this.swapper,
  });
}

/// 通用对等匹配引擎门面
class SourceMatcher {
  /// 对音频/通用媒体查询与候选源进行加权匹配与组合
  static SourcedMatchResult createMatchResult({
    required String entityId,
    required String mediaType,
    required String sourceType,
    required List<Map<String, dynamic>> rawCandidates,
    required String trackName,
    required List<String> artists,
    required List<Map<String, dynamic>> streamManifest,
  }) {
    final ranked = RankScorer.rankAudioCandidates(
      rawCandidates,
      trackName: trackName,
      artists: artists,
    );

    final active = ranked.isNotEmpty ? ranked.first : <String, dynamic>{};
    final siblings = ranked.length > 1 ? ranked.skip(1).toList() : <Map<String, dynamic>>[];

    String? streamUrl;
    if (streamManifest.isNotEmpty) {
      final firstStream = streamManifest.first;
      streamUrl = firstStream['url']?.toString() ?? firstStream['streamUrl']?.toString();
    }

    final swapper = SiblingsSwapper(
      activeCandidate: active,
      siblings: siblings,
    );

    return SourcedMatchResult(
      entityId: entityId,
      mediaType: mediaType,
      sourceType: sourceType,
      activeStreamUrl: streamUrl,
      activeCandidate: active,
      siblings: siblings,
      streamManifest: streamManifest,
      swapper: swapper,
    );
  }
}
