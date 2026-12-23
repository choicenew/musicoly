import 'package:audio_service/audio_service.dart' hide PlaybackState;
import 'package:isar_community/isar.dart';
import 'package:get_it/get_it.dart';
import 'package:pyro_music/core/models/playback_state.dart';
import 'package:pyro_music/features/player/services/player_service.dart';
import 'package:pyro_music/core/services/service_registry.dart';
import 'package:pyro_music/core/database/isar/entities/track_entity.dart';

class PyroAudioHandler extends BaseAudioHandler with QueueHandler, SeekHandler {
  PlayerService? _playerService;
  Isar? _isar;
  
  PyroAudioHandler() {
    final registry = ServiceRegistry();
    _playerService = registry.getService<PlayerService>('player_service');
    if (GetIt.instance.isRegistered<Isar>()) {
      _isar = GetIt.instance<Isar>();
    }
    if (_playerService != null && _isar != null) {
      _init();
    }
  }

  void _init() {
    final playerService = _playerService;
    final isar = _isar;
    if (playerService == null || isar == null) return;

    // 监听播放器状态并映射到 AudioService
    playerService.playback.playbackStateStream.listen((state) {
      playbackState.add(playbackState.value.copyWith(
        controls: [
          MediaControl.skipToPrevious,
          state == PlaybackState.playing ? MediaControl.pause : MediaControl.play,
          MediaControl.stop,
          MediaControl.skipToNext,
        ],
        systemActions: const {
          MediaAction.seek,
          MediaAction.seekForward,
          MediaAction.seekBackward,
        },
        androidCompactActionIndices: const [0, 1, 3],
        processingState: _mapProcessingState(state),
        playing: state == PlaybackState.playing,
      ));
    });

    playerService.playback.positionStream.listen((pos) {
      playbackState.add(playbackState.value.copyWith(updatePosition: pos));
    });
    
    // 监听当前轨道变化
    playerService.playback.currentTrackStream.listen((trackId) async {
      if (trackId == null) {
        mediaItem.add(null);
        return;
      }
      
      final track = await isar.trackEntitys.filter().trackIdEqualTo(trackId).findFirst();
      if (track != null) {
        mediaItem.add(MediaItem(
          id: track.trackId,
          album: track.albumName ?? '',
          title: track.name,
          artist: track.artistNames?.join(', ') ?? '',
          duration: Duration(milliseconds: track.durationMs),
          artUri: track.imageUrl != null ? Uri.parse(track.imageUrl!) : null,
        ));
      }
    });
  }

  AudioProcessingState _mapProcessingState(PlaybackState state) {
    switch (state) {
      case PlaybackState.none:
      case PlaybackState.stopped: return AudioProcessingState.idle;
      case PlaybackState.loading:
      case PlaybackState.buffering: return AudioProcessingState.buffering;
      case PlaybackState.playing: return AudioProcessingState.ready;
      case PlaybackState.paused: return AudioProcessingState.ready;
      case PlaybackState.completed: return AudioProcessingState.completed;
      case PlaybackState.error: return AudioProcessingState.error;
    }
  }

  @override
  Future<void> play() {
    final playerService = _playerService;
    final trackId = playerService?.currentTrackId;
    if (playerService != null && trackId != null) {
      return playerService.play(trackId: trackId);
    }
    return Future.value();
  }

  @override
  Future<void> pause() => _playerService?.pause() ?? Future.value();

  @override
  Future<void> stop() => _playerService?.stop() ?? Future.value();

  @override
  Future<void> seek(Duration position) => _playerService?.seekTo(position) ?? Future.value();

  @override
  Future<void> skipToNext() => _playerService?.next() ?? Future.value();

  @override
  Future<void> skipToPrevious() => _playerService?.previous() ?? Future.value();
}
