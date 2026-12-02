import 'package:dio/dio.dart';
import 'package:flutter/foundation.dart';
import 'package:scrobbler_protocol/scrobbler_protocol.dart';

class ListenBrainzDriver implements ScrobblerDriver {
  final Dio _dio = Dio();
  final String userToken;

  ListenBrainzDriver({this.userToken = ''});

  @override
  String get providerId => 'listenbrainz';

  @override
  Future<void> nowPlaying(PlayHistoryEntity history) async {
    if (userToken.isEmpty) return;
    try {
      await _dio.post(
        'https://api.listenbrainz.org/1/submit-listens',
        data: {
          'listen_type': 'playing_now',
          'payload': [
            {
              'track_metadata': {
                'artist_name': history.artistName,
                'track_name': history.trackName,
                'release_name': history.albumName,
              }
            }
          ]
        },
        options: Options(
          headers: {
            'Authorization': 'Token $userToken',
            'Content-Type': 'application/json',
          },
        ),
      );
    } catch (e) {
      debugPrint('ListenBrainz nowPlaying error: $e');
    }
  }

  @override
  Future<void> scrobble(PlayHistoryEntity history) async {
    if (userToken.isEmpty) return;
    try {
      await _dio.post(
        'https://api.listenbrainz.org/1/submit-listens',
        data: {
          'listen_type': 'single',
          'payload': [
            {
              'listened_at': history.playedAt.millisecondsSinceEpoch ~/ 1000,
              'track_metadata': {
                'artist_name': history.artistName,
                'track_name': history.trackName,
                'release_name': history.albumName,
              }
            }
          ]
        },
        options: Options(
          headers: {
            'Authorization': 'Token $userToken',
            'Content-Type': 'application/json',
          },
        ),
      );
    } catch (e) {
      debugPrint('ListenBrainz scrobble error: $e');
    }
  }
}
