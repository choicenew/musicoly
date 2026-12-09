import 'dart:io';
import 'package:just_audio/just_audio.dart';

/// 音频流代理源工厂 (Audio Stream Proxy Source)
///
/// 支持在线 HTTP/HTTPS 边听边存缓存 (`LockCachingAudioSource`)、
/// 本地离线文件与网络自适应码率路由。
class AudioStreamProxySource {
  /// 创建工业级 AudioSource
  ///
  /// [url] 音源 URL（HTTP/HTTPS 或 file://）
  /// [tag] 对应的 Track ID 或唯一元数据对象
  /// [localPath] 本地文件缓存路径（若有）
  /// [headers] HTTP 请求头信息
  /// [enableStreamCache] 是否开启边听边存 LRU 流式缓存
  static Future<AudioSource> createAudioSource({
    required String url,
    Object? tag,
    String? localPath,
    Map<String, String>? headers,
    bool enableStreamCache = true,
  }) async {
    // 1. 优先使用已显式下载的本地文件路径
    if (localPath != null && localPath.isNotEmpty) {
      final file = File(localPath);
      if (await file.exists()) {
        return AudioSource.file(localPath, tag: tag);
      }
    }

    // 2. 本地 URI 处理
    if (url.startsWith('file://')) {
      final filePath = url.replaceFirst('file://', '');
      return AudioSource.file(filePath, tag: tag);
    }

    final uri = Uri.parse(url);

    // 3. 边听边存网络流缓存代理 (LockCachingAudioSource)
    if (enableStreamCache && (uri.scheme == 'http' || uri.scheme == 'https')) {
      return LockCachingAudioSource(
        uri,
        tag: tag,
        headers: headers,
      );
    }

    // 4. 标准网络流 AudioSource
    return AudioSource.uri(
      uri,
      tag: tag,
      headers: headers,
    );
  }
}
