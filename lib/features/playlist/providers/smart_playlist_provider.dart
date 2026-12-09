import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:get_it/get_it.dart';
import 'package:isar_community/isar.dart';
import 'package:pyro_music/core/database/isar/entities/track_entity.dart';
import 'package:pyro_music/core/models/track_model.dart';

enum SmartPlaylistType {
  recentlyPlayed('最近播放', 'history'),
  mostPlayed('最近常听 Top 50', 'star'),
  recentlyAdded('最新添加', 'new_releases'),
  favorites('我的最爱', 'favorite');

  final String title;
  final String iconName;
  const SmartPlaylistType(this.title, this.iconName);
}

class SmartPlaylistService {
  final Isar _isar = GetIt.instance<Isar>();

  /// 获取指定类型的智能歌单数据
  Future<List<TrackModel>> getSmartPlaylist(SmartPlaylistType type, {int limit = 50}) async {
    List<TrackEntity> entities = [];

    switch (type) {
      case SmartPlaylistType.recentlyPlayed:
        entities = await _isar.trackEntitys
            .filter()
            .lastPlayedAtIsNotNull()
            .sortByLastPlayedAtDesc()
            .limit(limit)
            .findAll();
        break;

      case SmartPlaylistType.mostPlayed:
        entities = await _isar.trackEntitys
            .filter()
            .playCountGreaterThan(0)
            .sortByPlayCountDesc()
            .limit(limit)
            .findAll();
        break;

      case SmartPlaylistType.recentlyAdded:
        entities = await _isar.trackEntitys
            .where()
            .limit(limit)
            .findAll();
        break;

      case SmartPlaylistType.favorites:
        entities = await _isar.trackEntitys
            .filter()
            .isFavoriteEqualTo(true)
            .limit(limit)
            .findAll();
        break;
    }

    return entities.map((e) => _entityToModel(e)).toList();
  }

  TrackModel _entityToModel(TrackEntity entity) {
    return TrackModel(
      id: entity.trackId,
      platform: entity.platform,
      name: entity.name,
      imageUrl: entity.imageUrl,
      artistIds: entity.artistIds ?? [],
      artistNames: entity.artistNames ?? [],
      albumId: entity.albumId,
      albumName: entity.albumName,
      durationMs: entity.durationMs,
      isPlayable: entity.isPlayable,
      previewUrl: entity.previewUrl,
      localPath: entity.localPath,
      isFavorite: entity.isFavorite,
    );
  }
}

final smartPlaylistServiceProvider = Provider<SmartPlaylistService>((ref) {
  return SmartPlaylistService();
});

final smartPlaylistProvider = FutureProvider.family<List<TrackModel>, SmartPlaylistType>((ref, type) async {
  final service = ref.watch(smartPlaylistServiceProvider);
  return await service.getSmartPlaylist(type);
});
