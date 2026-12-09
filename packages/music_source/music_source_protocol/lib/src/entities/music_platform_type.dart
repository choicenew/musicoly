enum MusicPlatformType {
  netease('netease', 'NetEase Cloud Music'),
  qqmusic('qqmusic', 'QQ Music'),
  spotify('spotify', 'Spotify'),
  bilibili('bilibili', 'Bilibili Audio/Video'),
  plexJellyfin('plex_jellyfin', 'Plex & Jellyfin NAS'),
  spotubeMatch('spotube_match', 'Spotube Hybrid'),
  innertubeYoutube('innertube_youtube', 'YouTube Music'),
  local('local', 'Local Storage'),
  subsonic('subsonic', 'Subsonic NAS');

  final String id;
  final String displayName;
  const MusicPlatformType(this.id, this.displayName);

  static MusicPlatformType fromId(String id) {
    return MusicPlatformType.values.firstWhere(
      (element) => element.id == id,
      orElse: () => MusicPlatformType.local,
    );
  }
}
