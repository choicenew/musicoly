import 'dart:async';
import 'dart:convert';

import 'package:crypto/crypto.dart' as crypto;

import '../js_bridge_module.dart';

/// Provides `pyroCrypto` (`md5`, `sha256`, `hmacSha256`, `base64Encode`,
/// `base64Decode`) to JS.
class CryptoJsModule extends JsBridgeModule {
  static const String _md5Channel = '__pyro_crypto_md5__';
  static const String _sha256Channel = '__pyro_crypto_sha256__';
  static const String _hmacSha256Channel = '__pyro_crypto_hmac_sha256__';
  static const String _b64EncodeChannel = '__pyro_crypto_b64_encode__';
  static const String _b64DecodeChannel = '__pyro_crypto_b64_decode__';

  @override
  String get moduleId => 'crypto';

  /// Computes lowercase hex MD5 digest of [input].
  String md5(String input) =>
      crypto.md5.convert(utf8.encode(input)).toString();

  /// Computes lowercase hex SHA-256 digest of [input].
  String sha256(String input) =>
      crypto.sha256.convert(utf8.encode(input)).toString();

  /// Computes lowercase hex HMAC-SHA256 digest of [data] with [key].
  String hmacSha256(String key, String data) {
    final hmac = crypto.Hmac(crypto.sha256, utf8.encode(key));
    return hmac.convert(utf8.encode(data)).toString();
  }

  /// Encodes [input] as UTF-8 Base64.
  String base64Encode(String input) => base64.encode(utf8.encode(input));

  /// Decodes Base64 [input] as UTF-8 string.
  String base64Decode(String input) => utf8.decode(base64.decode(input));

  @override
  FutureOr<void> install(JsModuleContext context) {
    context.registerChannel(_md5Channel, (dynamic args) {
      return md5(_extractInput(args));
    });
    context.registerChannel(_sha256Channel, (dynamic args) {
      return sha256(_extractInput(args));
    });
    context.registerChannel(_hmacSha256Channel, (dynamic args) {
      final map = _extractMap(args);
      final key = map['key']?.toString() ?? '';
      final data = map['data']?.toString() ?? '';
      return hmacSha256(key, data);
    });
    context.registerChannel(_b64EncodeChannel, (dynamic args) {
      return base64Encode(_extractInput(args));
    });
    context.registerChannel(_b64DecodeChannel, (dynamic args) {
      return base64Decode(_extractInput(args));
    });

    context.injectScript('''
(function() {
  if (typeof globalThis === 'undefined') { return; }
  globalThis.pyroCrypto = {
    md5: function(input) {
      return sendMessage('$_md5Channel', JSON.stringify({ input: String(input ?? '') }));
    },
    sha256: function(input) {
      return sendMessage('$_sha256Channel', JSON.stringify({ input: String(input ?? '') }));
    },
    hmacSha256: function(key, data) {
      return sendMessage('$_hmacSha256Channel', JSON.stringify({
        key: String(key ?? ''),
        data: String(data ?? '')
      }));
    },
    base64Encode: function(input) {
      return sendMessage('$_b64EncodeChannel', JSON.stringify({ input: String(input ?? '') }));
    },
    base64Decode: function(input) {
      return sendMessage('$_b64DecodeChannel', JSON.stringify({ input: String(input ?? '') }));
    }
  };
})();
''');
  }

  String _extractInput(dynamic args) {
    final map = _extractMap(args);
    if (map.containsKey('input')) {
      return map['input']?.toString() ?? '';
    }
    return args?.toString() ?? '';
  }

  Map<String, dynamic> _extractMap(dynamic args) {
    dynamic payload = args;
    if (payload is List && payload.isNotEmpty) {
      payload = payload.first;
    }
    if (payload is String) {
      try {
        payload = jsonDecode(payload);
      } catch (_) {}
    }
    if (payload is Map) {
      return Map<String, dynamic>.from(payload);
    }
    return const <String, dynamic>{};
  }
}
