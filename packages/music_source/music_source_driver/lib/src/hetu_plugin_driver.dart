import 'dart:convert';

import 'package:crypto/crypto.dart';
import 'package:hetu_script/hetu_script.dart';
import 'package:http/http.dart' as http;
import 'package:music_source_protocol/music_source_protocol.dart';

/// Minimal in-process Hetu Script runtime implementing [PluginSourceDriver].
///
/// Provides the standard music-plugin external functions (`httpGet`, `httpPost`,
/// `jsonDecode`, `jsonEncode`, `md5Hex`, `sha256Hex`, `base64EncodeStr`,
/// `base64DecodeStr`) so community `.ht` plugins run identically in `musicoly`
/// and in the full `pyro_hetu_script_engine`.
class HetuPluginDriver implements PluginSourceDriver {
  final String _id;
  final String _name;
  final String _version;

  Hetu? _hetu;

  HetuPluginDriver({
    required String id,
    required String name,
    required String version,
  })  : _id = id,
        _name = name,
        _version = version;

  @override
  String get pluginId => _id;

  @override
  String get pluginName => _name;

  @override
  String get pluginVersion => _version;

  void _ensureInitialized() {
    if (_hetu != null) return;
    final hetu = Hetu();
    hetu.init(
      externalFunctions: {
        'httpGet': (
          String url, {
          Map<String, dynamic>? headers,
        }) async {
          final resp = await http.get(
            Uri.parse(url),
            headers: headers?.map((k, v) => MapEntry(k, v.toString())),
          );
          return {
            'statusCode': resp.statusCode,
            'body': resp.body,
            'headers': resp.headers,
          };
        },
        'httpPost': (
          String url, {
          dynamic body,
          Map<String, dynamic>? headers,
        }) async {
          final resp = await http.post(
            Uri.parse(url),
            headers: headers?.map((k, v) => MapEntry(k, v.toString())),
            body: body is String ? body : jsonEncode(body),
          );
          return {
            'statusCode': resp.statusCode,
            'body': resp.body,
            'headers': resp.headers,
          };
        },
        'jsonDecode': (String source) => jsonDecode(source),
        'jsonEncode': (dynamic object) => jsonEncode(object),
        'md5Hex': (String input) => md5.convert(utf8.encode(input)).toString(),
        'sha256Hex': (String input) =>
            sha256.convert(utf8.encode(input)).toString(),
        'base64EncodeStr': (String input) => base64Encode(utf8.encode(input)),
        'base64DecodeStr': (String input) => utf8.decode(base64Decode(input)),
      },
    );
    _hetu = hetu;
  }

  dynamic _toDartValue(dynamic value) {
    if (value is HTStruct) {
      final map = <String, dynamic>{};
      for (final k in value.keys) {
        map[k.toString()] = _toDartValue(value[k]);
      }
      return map;
    }
    if (value is Map) {
      return value.map((k, v) => MapEntry(k.toString(), _toDartValue(v)));
    }
    if (value is List) {
      return value.map(_toDartValue).toList();
    }
    return value;
  }

  @override
  Future<void> loadScript(String scriptContent) async {
    _ensureInitialized();
    _hetu!.eval(scriptContent);
  }

  @override
  Future<dynamic> invokeMethod(String methodName, [List<dynamic>? args]) async {
    if (_hetu == null) {
      throw StateError('Hetu script not loaded. Call loadScript first.');
    }
    final result = _hetu!.invoke(methodName, positionalArgs: args ?? const []);
    final resolved = result is Future ? await result : result;
    return _toDartValue(resolved);
  }

  @override
  Future<void> unload() async {
    _hetu = null;
  }
}
