import 'dart:async';
import 'dart:io';

enum EndpointQuality { smooth, normal, laggy, unreachable }

class EndpointSpeedResult {
  final String url;
  final bool reachable;
  final int? latencyMs;
  final int? statusCode;
  final EndpointQuality quality;

  const EndpointSpeedResult({
    required this.url,
    required this.reachable,
    required this.quality,
    this.latencyMs,
    this.statusCode,
  });
}

/// 多域名/图床候选端点并发测速与延迟分级选择器（移植自 JoyComic `source_speed_test`）
class SourceEndpointSpeedTester {
  final Duration timeout;

  const SourceEndpointSpeedTester({
    this.timeout = const Duration(seconds: 5),
  });

  static EndpointQuality classifyLatency(int? latencyMs, {required bool reachable}) {
    if (!reachable || latencyMs == null) return EndpointQuality.unreachable;
    if (latencyMs < 350) return EndpointQuality.smooth;
    if (latencyMs <= 900) return EndpointQuality.normal;
    return EndpointQuality.laggy;
  }

  /// 并发探测候选 URL 列表并按延迟由低到高排序返回
  Future<List<EndpointSpeedResult>> testAll(
    List<String> urls, {
    Future<int> Function(String url)? customProbe,
  }) async {
    final results = await Future.wait(
      urls.map((url) => _probeOne(url, customProbe: customProbe)),
    );
    results.sort((a, b) {
      if (a.reachable != b.reachable) return a.reachable ? -1 : 1;
      return (a.latencyMs ?? 999999).compareTo(b.latencyMs ?? 999999);
    });
    return results;
  }

  Future<EndpointSpeedResult> _probeOne(
    String url, {
    Future<int> Function(String url)? customProbe,
  }) async {
    final sw = Stopwatch()..start();
    try {
      int statusCode;
      if (customProbe != null) {
        statusCode = await customProbe(url).timeout(timeout);
      } else {
        final client = HttpClient()..connectionTimeout = timeout;
        try {
          final req = await client.headUrl(Uri.parse(url)).timeout(timeout);
          final res = await req.close().timeout(timeout);
          statusCode = res.statusCode;
        } finally {
          client.close();
        }
      }
      sw.stop();
      final reachable = statusCode >= 200 && statusCode < 500;
      final latency = sw.elapsedMilliseconds;
      return EndpointSpeedResult(
        url: url,
        reachable: reachable,
        latencyMs: reachable ? latency : null,
        statusCode: statusCode,
        quality: classifyLatency(latency, reachable: reachable),
      );
    } catch (_) {
      return EndpointSpeedResult(
        url: url,
        reachable: false,
        quality: EndpointQuality.unreachable,
      );
    }
  }
}
