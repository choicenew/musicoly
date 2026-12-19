import 'package:flutter_test/flutter_test.dart';
import 'package:pyro_source_match/pyro_source_match.dart';

void main() {
  group('pyro_source_match tests', () {
    test('RankScorer correctly scores and ranks candidates', () {
      final candidates = [
        {
          'id': 'cand_1',
          'title': 'Nocturne Cover Song',
          'artists': ['Cover Singer'],
        },
        {
          'id': 'cand_2',
          'title': 'Nocturne Official Music Video',
          'artists': ['Jay Chou'],
        },
        {
          'id': 'cand_3',
          'title': 'Jay Chou - Random Music',
          'artists': ['Jay Chou'],
        },
      ];

      final ranked = RankScorer.rankAudioCandidates(
        candidates,
        trackName: 'Nocturne',
        artists: ['Jay Chou'],
      );

      expect(ranked.isNotEmpty, isTrue);
      // 'cand_2' has Jay Chou artist (+1), title contains artist (+1), title contains Nocturne (+3), official (+1), official+track (+2) => highest score!
      expect(ranked.first['id'], equals('cand_2'));
    });

    test('SiblingsSwapper swaps candidates correctly', () {
      final swapper = SiblingsSwapper(
        activeCandidate: {'id': 'a', 'title': 'Active'},
        siblings: [
          {'id': 'b', 'title': 'Option B'},
          {'id': 'c', 'title': 'Option C'},
        ],
      );

      final swapped = swapper.swapWithIndex(0);
      expect(swapped, isNotNull);
      expect(swapped!.activeCandidate['id'], equals('b'));
      expect(swapped.siblings.first['id'], equals('a'));
    });

    test('SourceMatcher creates match result successfully', () {
      final result = SourceMatcher.createMatchResult(
        entityId: 'track_001',
        mediaType: 'audio',
        sourceType: 'piped',
        rawCandidates: [
          {'id': 'c1', 'title': 'Track A Official Video', 'artists': ['Singer A']},
          {'id': 'c2', 'title': 'Track A Remix', 'artists': ['Singer B']},
        ],
        trackName: 'Track A',
        artists: ['Singer A'],
        streamManifest: [
          {'url': 'https://cdn.example.com/stream.m4a', 'bitrate': 320000},
        ],
      );

      expect(result.entityId, equals('track_001'));
      expect(result.activeStreamUrl, equals('https://cdn.example.com/stream.m4a'));
      expect(result.activeCandidate['id'], equals('c1'));
      expect(result.siblings.length, equals(1));
    });
  });
}
