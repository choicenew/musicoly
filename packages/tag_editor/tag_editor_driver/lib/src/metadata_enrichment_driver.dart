import 'dart:convert';
import 'dart:io';

import 'package:flutter/foundation.dart';
import 'package:tag_editor_protocol/tag_editor_protocol.dart';

/// Result returned by [MetadataEnrichmentDriver] from online metadata sources
/// (AcoustID, MusicBrainz, Cover Art Archive, or iTunes).
@immutable
class MetadataEnrichmentResult {
  final String? title;
  final String? artist;
  final String? album;
  final int? year;
  final String? genre;
  final int? trackNumber;
  final String? coverArtUrl;
  final String? musicBrainzRecordingId;
  final String? musicBrainzReleaseId;
  final String? acoustId;
  final String source;

  const MetadataEnrichmentResult({
    this.title,
    this.artist,
    this.album,
    this.year,
    this.genre,
    this.trackNumber,
    this.coverArtUrl,
    this.musicBrainzRecordingId,
    this.musicBrainzReleaseId,
    this.acoustId,
    required this.source,
  });

  /// Merges non-null enriched fields onto [base].
  AudioTagEntity mergeInto(AudioTagEntity base, {String? localArtworkPath}) {
    return base.copyWith(
      title: (title != null && title!.isNotEmpty) ? title : base.title,
      artist: (artist != null && artist!.isNotEmpty) ? artist : base.artist,
      album: (album != null && album!.isNotEmpty) ? album : base.album,
      year: (year != null && year! > 0) ? year : base.year,
      genre: (genre != null && genre!.isNotEmpty) ? genre : base.genre,
      trackNumber: trackNumber ?? base.trackNumber,
      artworkPath: localArtworkPath ?? base.artworkPath,
    );
  }
}

/// Enriches audio track metadata and cover art using AcoustID, MusicBrainz,
/// Cover Art Archive, and iTunes Search APIs.
class MetadataEnrichmentDriver {
  static const String defaultUserAgent =
      'Musicoly/1.0.0 (https://github.com/choicenew/musicoly)';

  final HttpClient _httpClient;
  final bool _ownsClient;
  final String userAgent;

  MetadataEnrichmentDriver({
    HttpClient? httpClient,
    this.userAgent = defaultUserAgent,
  })  : _httpClient = httpClient ?? HttpClient(),
        _ownsClient = httpClient == null;

  void dispose() {
    if (_ownsClient) {
      _httpClient.close();
    }
  }

  /// Looks up a track by its Chromaprint [fingerprint] and [durationSeconds]
  /// using the AcoustID v2 API.
  Future<MetadataEnrichmentResult?> lookupByAcoustId({
    required String fingerprint,
    required int durationSeconds,
    required String apiKey,
  }) async {
    if (fingerprint.isEmpty || apiKey.isEmpty || durationSeconds <= 0) {
      return null;
    }

    final uri = Uri.https('api.acoustid.org', '/v2/lookup', {
      'client': apiKey,
      'meta': 'recordings releasegroups compress',
      'duration': durationSeconds.toString(),
      'fingerprint': fingerprint,
    });

    final json = await _getJson(uri);
    if (json == null || json['status'] != 'ok') return null;

    final results = json['results'];
    if (results is! List || results.isEmpty) return null;

    final top = results.first as Map<String, dynamic>;
    final acoustId = top['id'] as String?;
    final recordings = top['recordings'];
    if (recordings is! List || recordings.isEmpty) return null;

    final rec = recordings.first as Map<String, dynamic>;
    final title = rec['title'] as String?;
    final mbRecordingId = rec['id'] as String?;
    final artist = _extractAcoustIdArtist(rec['artists']);
    final album = _extractAcoustIdAlbum(rec['releasegroups']);

    return MetadataEnrichmentResult(
      title: title,
      artist: artist,
      album: album,
      musicBrainzRecordingId: mbRecordingId,
      acoustId: acoustId,
      source: 'acoustid',
    );
  }

  /// Searches MusicBrainz recordings by [title], optional [artist], and [album].
  /// Automatically constructs a Cover Art Archive URL when a release ID exists.
  Future<MetadataEnrichmentResult?> searchMusicBrainz({
    required String title,
    String? artist,
    String? album,
  }) async {
    if (title.trim().isEmpty) return null;

    final queryParts = <String>['recording:"${_escapeLucene(title)}"'];
    if (artist != null && artist.trim().isNotEmpty) {
      queryParts.add('artist:"${_escapeLucene(artist)}"');
    }
    if (album != null && album.trim().isNotEmpty) {
      queryParts.add('release:"${_escapeLucene(album)}"');
    }

    final uri = Uri.https('musicbrainz.org', '/ws/2/recording/', {
      'query': queryParts.join(' AND '),
      'fmt': 'json',
      'limit': '5',
    });

    final json = await _getJson(uri);
    if (json == null) return null;

    final recordings = json['recordings'];
    if (recordings is! List || recordings.isEmpty) return null;

    final rec = recordings.first as Map<String, dynamic>;
    final recId = rec['id'] as String?;
    final recTitle = rec['title'] as String?;
    final recArtist = _extractMusicBrainzArtist(rec['artist-credit']);

    String? releaseId;
    String? releaseTitle;
    int? year;

    final releases = rec['releases'];
    if (releases is List && releases.isNotEmpty) {
      final firstRelease = releases.first as Map<String, dynamic>;
      releaseId = firstRelease['id'] as String?;
      releaseTitle = firstRelease['title'] as String?;
      year = _parseYear(firstRelease['date'] as String?);
    }

    final coverArtUrl = releaseId != null
        ? 'https://coverartarchive.org/release/$releaseId/front-500'
        : null;

    return MetadataEnrichmentResult(
      title: recTitle,
      artist: recArtist,
      album: releaseTitle,
      year: year,
      coverArtUrl: coverArtUrl,
      musicBrainzRecordingId: recId,
      musicBrainzReleaseId: releaseId,
      source: 'musicbrainz',
    );
  }

  /// Searches the iTunes Search API for track metadata and high-res cover art.
  Future<MetadataEnrichmentResult?> searchItunes({
    required String title,
    String? artist,
  }) async {
    if (title.trim().isEmpty) return null;

    final term = (artist != null && artist.trim().isNotEmpty)
        ? '$artist $title'
        : title;

    final uri = Uri.https('itunes.apple.com', '/search', {
      'term': term,
      'media': 'music',
      'entity': 'song',
      'limit': '5',
    });

    final json = await _getJson(uri);
    if (json == null) return null;

    final results = json['results'];
    if (results is! List || results.isEmpty) return null;

    final item = results.first as Map<String, dynamic>;
    final artwork100 = item['artworkUrl100'] as String?;
    final coverArtUrl = artwork100?.replaceAll('100x100bb', '600x600bb');

    return MetadataEnrichmentResult(
      title: item['trackName'] as String?,
      artist: item['artistName'] as String?,
      album: item['collectionName'] as String?,
      year: _parseYear(item['releaseDate'] as String?),
      genre: item['primaryGenreName'] as String?,
      trackNumber: item['trackNumber'] as int?,
      coverArtUrl: coverArtUrl,
      source: 'itunes',
    );
  }

  /// Runs the enrichment cascade: AcoustID (if fingerprint provided) ->
  /// MusicBrainz -> iTunes fallback.
  Future<MetadataEnrichmentResult?> enrich({
    required String title,
    String? artist,
    String? album,
    String? acoustIdFingerprint,
    int? durationSeconds,
    String? acoustIdApiKey,
  }) async {
    if (acoustIdFingerprint != null &&
        durationSeconds != null &&
        acoustIdApiKey != null) {
      final acoustResult = await lookupByAcoustId(
        fingerprint: acoustIdFingerprint,
        durationSeconds: durationSeconds,
        apiKey: acoustIdApiKey,
      );
      if (acoustResult != null) return acoustResult;
    }

    final mbResult = await searchMusicBrainz(
      title: title,
      artist: artist,
      album: album,
    );
    if (mbResult != null) return mbResult;

    return searchItunes(title: title, artist: artist);
  }

  /// Downloads cover art bytes from [coverArtUrl]. Returns `null` on failure.
  Future<Uint8List?> downloadCoverArt(String coverArtUrl) async {
    try {
      final uri = Uri.parse(coverArtUrl);
      final request = await _httpClient.getUrl(uri);
      request.headers.set(HttpHeaders.userAgentHeader, userAgent);
      final response = await request.close();
      if (response.statusCode != HttpStatus.ok) {
        debugPrint(
          'MetadataEnrichmentDriver: cover art HTTP ${response.statusCode} for $coverArtUrl',
        );
        return null;
      }
      final bytes = await consolidateHttpClientResponseBytes(response);
      return bytes.isEmpty ? null : bytes;
    } catch (e) {
      debugPrint('MetadataEnrichmentDriver: failed to download cover art: $e');
      return null;
    }
  }

  Future<Map<String, dynamic>?> _getJson(Uri uri) async {
    try {
      final request = await _httpClient.getUrl(uri);
      request.headers.set(HttpHeaders.userAgentHeader, userAgent);
      request.headers.set(HttpHeaders.acceptHeader, 'application/json');
      final response = await request.close();
      if (response.statusCode != HttpStatus.ok) {
        debugPrint(
          'MetadataEnrichmentDriver: HTTP ${response.statusCode} for $uri',
        );
        return null;
      }
      final body = await response.transform(utf8.decoder).join();
      final decoded = jsonDecode(body);
      return decoded is Map<String, dynamic> ? decoded : null;
    } catch (e) {
      debugPrint('MetadataEnrichmentDriver: request error for $uri: $e');
      return null;
    }
  }

  String? _extractAcoustIdArtist(dynamic artists) {
    if (artists is! List || artists.isEmpty) return null;
    return artists
        .whereType<Map<String, dynamic>>()
        .map((a) => a['name'] as String?)
        .whereType<String>()
        .join(', ');
  }

  String? _extractAcoustIdAlbum(dynamic releaseGroups) {
    if (releaseGroups is! List || releaseGroups.isEmpty) return null;
    final first = releaseGroups.first;
    return first is Map<String, dynamic> ? first['title'] as String? : null;
  }

  String? _extractMusicBrainzArtist(dynamic artistCredit) {
    if (artistCredit is! List || artistCredit.isEmpty) return null;
    final buffer = StringBuffer();
    for (final entry in artistCredit) {
      if (entry is Map<String, dynamic>) {
        final name = entry['name'] as String? ??
            (entry['artist'] is Map<String, dynamic>
                ? entry['artist']['name'] as String?
                : null);
        if (name != null) buffer.write(name);
        final joinphrase = entry['joinphrase'] as String?;
        if (joinphrase != null) buffer.write(joinphrase);
      }
    }
    final result = buffer.toString().trim();
    return result.isEmpty ? null : result;
  }

  int? _parseYear(String? dateStr) {
    if (dateStr == null || dateStr.length < 4) return null;
    return int.tryParse(dateStr.substring(0, 4));
  }

  String _escapeLucene(String input) {
    return input.replaceAll('"', '\\"');
  }
}
