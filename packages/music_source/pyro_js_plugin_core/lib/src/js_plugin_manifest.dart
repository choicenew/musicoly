import 'dart:convert';
import 'dart:io';

import 'package:crypto/crypto.dart' as crypto;
import 'package:flutter/foundation.dart';

/// Strongly-typed immutable manifest model for Pyro QuickJS plugins.
@immutable
class JsPluginManifest {
  const JsPluginManifest({
    this.schemaVersion = '1.0.0',
    required this.id,
    required this.name,
    this.version = '1.0.0',
    this.protocol = 'js',
    this.contentType = 'universal',
    this.entry = 'source.js',
    this.baseUrl,
    this.defaultLanguage = 'en',
    this.countryCode = 'GLOBAL',
    this.isNsfw = true,
    String? riskLevel,
    this.description,
    this.author,
    this.homepage,
    this.checksumSha256,
    this.capabilities = const <String>[],
    this.extra = const <String, dynamic>{},
  }) : riskLevel = riskLevel ?? (isNsfw ? 'unsafe' : 'safe');

  static const Set<String> _knownKeys = <String>{
    'schemaVersion',
    'id',
    'name',
    'version',
    'protocol',
    'contentType',
    'entry',
    'baseUrl',
    'defaultLanguage',
    'countryCode',
    'isNsfw',
    'riskLevel',
    'description',
    'author',
    'homepage',
    'checksumSha256',
    'capabilities',
    'extra',
  };

  final String schemaVersion;
  final String id;
  final String name;
  final String version;
  final String protocol;
  final String contentType;
  final String entry;
  final String? baseUrl;
  final String defaultLanguage;
  final String countryCode;
  final bool isNsfw;
  final String riskLevel;
  final String? description;
  final String? author;
  final String? homepage;
  final String? checksumSha256;
  final List<String> capabilities;
  final Map<String, dynamic> extra;

  /// Computes lowercase hex SHA-256 checksum for [scriptContent].
  static String computeSha256(String scriptContent) {
    return crypto.sha256.convert(utf8.encode(scriptContent)).toString();
  }

  /// Parses a [JsPluginManifest] from a decoded JSON [Map].
  factory JsPluginManifest.fromJson(Map<String, dynamic> json) {
    final id = json['id']?.toString().trim() ?? '';
    if (id.isEmpty) {
      throw const FormatException('JsPluginManifest missing required field "id".');
    }

    final rawName = json['name']?.toString().trim() ?? '';
    final name = rawName.isNotEmpty ? rawName : id;

    final rawBaseUrl = _optionalString(json['baseUrl']) ??
        _optionalString(json['homepage']);
    final isNsfw = json['isNsfw'] is bool ? json['isNsfw'] as bool : true;
    final rawRiskLevel = _optionalString(json['riskLevel']);
    final riskLevel = rawRiskLevel ?? (isNsfw ? 'unsafe' : 'safe');

    final capabilities = json['capabilities'] is List
        ? List<String>.unmodifiable(
            (json['capabilities'] as List)
                .map((e) => e.toString())
                .where((e) => e.isNotEmpty),
          )
        : const <String>[];

    final extraMap = <String, dynamic>{};
    if (json['extra'] is Map) {
      extraMap.addAll(Map<String, dynamic>.from(json['extra'] as Map));
    }
    for (final entry in json.entries) {
      if (!_knownKeys.contains(entry.key)) {
        extraMap.putIfAbsent(entry.key, () => entry.value);
      }
    }

    return JsPluginManifest(
      schemaVersion: _optionalString(json['schemaVersion']) ?? '1.0.0',
      id: id,
      name: name,
      version: _optionalString(json['version']) ?? '1.0.0',
      protocol: _optionalString(json['protocol']) ?? 'js',
      contentType: _optionalString(json['contentType']) ?? 'universal',
      entry: _optionalString(json['entry']) ?? 'source.js',
      baseUrl: rawBaseUrl,
      defaultLanguage: _optionalString(json['defaultLanguage']) ?? 'en',
      countryCode: _optionalString(json['countryCode']) ?? 'GLOBAL',
      isNsfw: isNsfw,
      riskLevel: riskLevel,
      description: _optionalString(json['description']),
      author: _optionalString(json['author']),
      homepage: _optionalString(json['homepage']),
      checksumSha256: _optionalString(json['checksumSha256']),
      capabilities: capabilities,
      extra: Map<String, dynamic>.unmodifiable(extraMap),
    );
  }

  /// Reads and parses a [JsPluginManifest] from [filePath].
  static Future<JsPluginManifest> fromFile(String filePath) async {
    final file = File(filePath);
    if (!file.existsSync()) {
      throw FileSystemException('Manifest file not found', filePath);
    }
    final content = await file.readAsString();
    final decoded = jsonDecode(content);
    if (decoded is! Map) {
      throw const FormatException('Manifest JSON root must be an object.');
    }
    return JsPluginManifest.fromJson(Map<String, dynamic>.from(decoded));
  }

  /// Serializes this manifest into a JSON-compatible [Map].
  Map<String, dynamic> toJson() {
    return <String, dynamic>{
      'schemaVersion': schemaVersion,
      'id': id,
      'name': name,
      'version': version,
      'protocol': protocol,
      'contentType': contentType,
      'entry': entry,
      if (baseUrl != null) 'baseUrl': baseUrl,
      'defaultLanguage': defaultLanguage,
      'countryCode': countryCode,
      'isNsfw': isNsfw,
      'riskLevel': riskLevel,
      if (description != null) 'description': description,
      if (author != null) 'author': author,
      if (homepage != null) 'homepage': homepage,
      if (checksumSha256 != null) 'checksumSha256': checksumSha256,
      'capabilities': List<String>.from(capabilities),
      'extra': Map<String, dynamic>.from(extra),
    };
  }

  /// Verifies [scriptContent] against [checksumSha256] using SHA-256.
  ///
  /// When [checksumSha256] is null or empty, returns [allowMissing] (defaults to
  /// `true` so manifests without a checksum remain runnable unless strict
  /// verification is requested).
  bool verifyChecksum(String scriptContent, {bool allowMissing = true}) {
    final expectedRaw = checksumSha256?.trim();
    if (expectedRaw == null || expectedRaw.isEmpty) {
      return allowMissing;
    }
    final normalizedExpected = expectedRaw
        .toLowerCase()
        .replaceFirst(RegExp(r'^sha256:'), '');
    final actual = computeSha256(scriptContent).toLowerCase();
    return actual == normalizedExpected;
  }

  JsPluginManifest copyWith({
    String? schemaVersion,
    String? id,
    String? name,
    String? version,
    String? protocol,
    String? contentType,
    String? entry,
    String? baseUrl,
    String? defaultLanguage,
    String? countryCode,
    bool? isNsfw,
    String? riskLevel,
    String? description,
    String? author,
    String? homepage,
    String? checksumSha256,
    List<String>? capabilities,
    Map<String, dynamic>? extra,
  }) {
    return JsPluginManifest(
      schemaVersion: schemaVersion ?? this.schemaVersion,
      id: id ?? this.id,
      name: name ?? this.name,
      version: version ?? this.version,
      protocol: protocol ?? this.protocol,
      contentType: contentType ?? this.contentType,
      entry: entry ?? this.entry,
      baseUrl: baseUrl ?? this.baseUrl,
      defaultLanguage: defaultLanguage ?? this.defaultLanguage,
      countryCode: countryCode ?? this.countryCode,
      isNsfw: isNsfw ?? this.isNsfw,
      riskLevel: riskLevel ?? this.riskLevel,
      description: description ?? this.description,
      author: author ?? this.author,
      homepage: homepage ?? this.homepage,
      checksumSha256: checksumSha256 ?? this.checksumSha256,
      capabilities: capabilities ?? this.capabilities,
      extra: extra ?? this.extra,
    );
  }

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) return true;
    return other is JsPluginManifest &&
        other.schemaVersion == schemaVersion &&
        other.id == id &&
        other.name == name &&
        other.version == version &&
        other.protocol == protocol &&
        other.contentType == contentType &&
        other.entry == entry &&
        other.baseUrl == baseUrl &&
        other.defaultLanguage == defaultLanguage &&
        other.countryCode == countryCode &&
        other.isNsfw == isNsfw &&
        other.riskLevel == riskLevel &&
        other.description == description &&
        other.author == author &&
        other.homepage == homepage &&
        other.checksumSha256 == checksumSha256 &&
        listEquals(other.capabilities, capabilities) &&
        mapEquals(other.extra, extra);
  }

  @override
  int get hashCode => Object.hash(
        schemaVersion,
        id,
        name,
        version,
        protocol,
        contentType,
        entry,
        baseUrl,
        defaultLanguage,
        countryCode,
        isNsfw,
        riskLevel,
        description,
        author,
        homepage,
        checksumSha256,
        Object.hashAll(capabilities),
        Object.hashAllUnordered(
          extra.entries.map((e) => Object.hash(e.key, e.value)),
        ),
      );

  @override
  String toString() =>
      'JsPluginManifest(id: $id, name: $name, version: $version, protocol: $protocol)';

  static String? _optionalString(dynamic value) {
    if (value == null) return null;
    final text = value.toString().trim();
    return text.isEmpty ? null : text;
  }
}
