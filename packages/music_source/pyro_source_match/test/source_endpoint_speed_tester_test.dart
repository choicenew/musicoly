import 'package:flutter_test/flutter_test.dart';
import 'package:pyro_source_match/pyro_source_match.dart';

void main() {
  group('SourceEndpointSpeedTester Tests', () {
    test('tests endpoints concurrently and sorts reachable fastest first', () async {
      const tester = SourceEndpointSpeedTester();
      final results = await tester.testAll(
        ['https://slow.local', 'https://fast.local', 'https://down.local'],
        customProbe: (url) async {
          if (url.contains('down')) {
            throw Exception('unreachable');
          }
          if (url.contains('slow')) {
            await Future<void>.delayed(const Duration(milliseconds: 60));
            return 200;
          }
          await Future<void>.delayed(const Duration(milliseconds: 5));
          return 200;
        },
      );

      expect(results.length, 3);
      expect(results[0].url, 'https://fast.local');
      expect(results[0].reachable, isTrue);
      expect(results[0].quality, EndpointQuality.smooth);

      expect(results[1].url, 'https://slow.local');
      expect(results[1].reachable, isTrue);

      expect(results[2].url, 'https://down.local');
      expect(results[2].reachable, isFalse);
      expect(results[2].quality, EndpointQuality.unreachable);
    });
  });
}
