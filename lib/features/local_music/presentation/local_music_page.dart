import 'dart:async';
import 'package:desktop_drop/desktop_drop.dart';
import 'package:file_picker/file_picker.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:get_it/get_it.dart';
import 'package:go_router/go_router.dart';
import 'package:isar_community/isar.dart';
import 'package:pyro_music/core/database/isar/entities/track_entity.dart';
import 'package:pyro_music/core/models/track_model.dart';
import 'package:pyro_music/core/router/router.dart' show getSharedJsPluginEngine;
import 'package:pyro_music/core/services/local_scanner_service.dart';
import 'package:pyro_music/core/services/service_registry.dart';
import 'package:pyro_music/features/local_music/providers/local_scanner_provider.dart';
import 'package:pyro_music/features/local_music/providers/multi_select_provider.dart';
import 'package:pyro_music/features/player/providers/playback_provider.dart';
import 'package:pyro_music/features/player/services/player_service.dart';
import 'package:pyro_music/features/playlist/providers/playlist_provider.dart';
import 'package:pyro_music/features/playlist/services/playlist_service.dart';
import 'package:pyro_music/generated/app_localizations.dart';
import 'package:pyro_music/presentation/widgets/common/selection_action_bar.dart';
import 'package:pyro_music/presentation/widgets/common/track_tile.dart';

enum _LibraryTab { songs, albums, artists, playlists, favorites }

/// Harmonoid / Metrolist / Spotube-inspired Library page.
class LocalMusicPage extends ConsumerStatefulWidget {
  const LocalMusicPage({super.key});

  @override
  ConsumerState<LocalMusicPage> createState() => _LocalMusicPageState();

  // Method for TrackTile and other widgets to show playlist selection
  static Future<String?> showPlaylistSelectionDialog(
    BuildContext context,
    WidgetRef ref,
  ) async {
    final l10n = AppLocalizations.of(context);
    final playlistService = ref.read(playlistServiceProvider);
    final playlists = await playlistService.getUserPlaylists();

    if (!context.mounted) return null;

    return showModalBottomSheet<String>(
      context: context,
      backgroundColor: Colors.transparent,
      isScrollControlled: true,
      builder: (context) => Container(
        decoration: BoxDecoration(
          color: Theme.of(context).colorScheme.surface,
          borderRadius: const BorderRadius.vertical(top: Radius.circular(24)),
        ),
        padding: const EdgeInsets.only(top: 24, bottom: 40),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(
              l10n.add_to_playlist,
              style: Theme.of(context)
                  .textTheme
                  .titleLarge
                  ?.copyWith(fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 16),
            if (playlists.isEmpty)
              Padding(
                padding: const EdgeInsets.symmetric(vertical: 40),
                child: Text(l10n.no_playlists),
              )
            else
              ConstrainedBox(
                constraints: BoxConstraints(
                  maxHeight: MediaQuery.of(context).size.height * 0.5,
                ),
                child: ListView.builder(
                  shrinkWrap: true,
                  itemCount: playlists.length,
                  itemBuilder: (context, index) {
                    final playlist = playlists[index];
                    return ListTile(
                      leading: const Icon(Icons.playlist_add),
                      title: Text(playlist.name),
                      subtitle: Text(l10n.track_count(playlist.totalTracks)),
                      onTap: () => Navigator.pop(context, playlist.id),
                    );
                  },
                ),
              ),
            const Divider(),
            ListTile(
              leading: const Icon(Icons.add),
              title: Text(l10n.create_playlist),
              onTap: () async {
                final newName = await showCreatePlaylistDialog(context);
                if (newName != null && context.mounted) {
                  final newPlaylist =
                      await playlistService.createPlaylist(name: newName);
                  if (newPlaylist != null && context.mounted) {
                    Navigator.pop(context, newPlaylist.id);
                  }
                }
              },
            ),
            ListTile(
              leading: const Icon(Icons.close),
              title: Text(l10n.cancel),
              onTap: () => Navigator.pop(context),
            ),
          ],
        ),
      ),
    );
  }

  static Future<String?> showCreatePlaylistDialog(BuildContext context) async {
    final l10n = AppLocalizations.of(context);
    final controller = TextEditingController();

    return showModalBottomSheet<String>(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (context) => Padding(
        padding:
            EdgeInsets.only(bottom: MediaQuery.of(context).viewInsets.bottom),
        child: Container(
          decoration: BoxDecoration(
            color: Theme.of(context).colorScheme.surface,
            borderRadius: const BorderRadius.vertical(top: Radius.circular(24)),
          ),
          padding: const EdgeInsets.all(24),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(
                l10n.create_playlist,
                style: Theme.of(context)
                    .textTheme
                    .titleLarge
                    ?.copyWith(fontWeight: FontWeight.bold),
              ),
              const SizedBox(height: 16),
              TextField(
                controller: controller,
                autofocus: true,
                decoration: InputDecoration(
                  hintText: l10n.playlist_name,
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(12),
                  ),
                ),
              ),
              const SizedBox(height: 24),
              Row(
                mainAxisAlignment: MainAxisAlignment.end,
                children: [
                  TextButton(
                    onPressed: () => Navigator.pop(context),
                    child: Text(l10n.cancel),
                  ),
                  const SizedBox(width: 16),
                  ElevatedButton(
                    onPressed: () => Navigator.pop(context, controller.text),
                    child: Text(l10n.create),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _LocalMusicPageState extends ConsumerState<LocalMusicPage> {
  final TextEditingController _searchController = TextEditingController();
  _LibraryTab _activeTab = _LibraryTab.songs;
  String _query = '';
  List<TrackEntity> _tracks = [];
  bool _isLoading = true;
  bool _isDragging = false;
  bool _isScraping = false;
  StreamSubscription? _subscription;

  @override
  void initState() {
    super.initState();
    _loadTracks();
    _subscribeToChanges();
  }

  @override
  void dispose() {
    _searchController.dispose();
    _subscription?.cancel();
    super.dispose();
  }

  void _subscribeToChanges() {
    final isar = GetIt.instance<Isar>();
    _subscription = isar.trackEntitys.watchLazy().listen((_) {
      _loadTracks();
    });
  }

  Future<void> _loadTracks() async {
    final isar = GetIt.instance<Isar>();
    final tracks =
        await isar.trackEntitys.filter().localPathIsNotNull().findAll();

    if (mounted) {
      setState(() {
        _tracks = tracks;
        _isLoading = false;
      });
    }
  }

  Future<void> _triggerScan() async {
    debugPrint('LocalMusicPage: scanning local music');
    await ref.read(localScannerProvider.notifier).scan();
    await _loadTracks();
  }

  Future<void> _importPaths(List<String> paths) async {
    if (paths.isEmpty) return;
    final scanner = ServiceRegistry().getService<LocalScannerService>('local_scanner');
    if (scanner == null) return;
    final imported = await scanner.scanPaths(paths);
    await _loadTracks();
    if (mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('已导入 $imported 首本地音频')),
      );
    }
  }

  Future<void> _pickFolderAndImport() async {
    final dirPath = await FilePicker.platform.getDirectoryPath(
      dialogTitle: '选择音乐文件夹导入',
    );
    if (dirPath != null && dirPath.isNotEmpty) {
      await _importPaths([dirPath]);
    }
  }

  Future<void> _scrapeWithPlugins() async {
    if (_isScraping) return;
    final engine = getSharedJsPluginEngine();
    final enabledPlugins = engine.plugins.where((p) => p.enabled).toList();
    if (enabledPlugins.isEmpty) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: const Text('尚未安装刮削 JS 插件，请先前往 JS 插件商店安装 MusicBrainz / LRCLIB 插件'),
            action: SnackBarAction(
              label: '去安装',
              onPressed: () => context.go('/plugins'),
            ),
          ),
        );
      }
      return;
    }
    if (_tracks.isEmpty) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('曲库暂无曲目，请先拖入文件夹或扫描本地音乐')),
        );
      }
      return;
    }
    setState(() => _isScraping = true);
    int updated = 0;
    try {
      final isar = GetIt.instance<Isar>();
      for (final track in _tracks) {
        final artist = (track.artistNames?.isNotEmpty == true)
            ? track.artistNames!.first
            : '';
        for (final plugin in enabledPlugins) {
          try {
            final res = await engine.scrapeMetadata(plugin.id, {
              'title': track.name,
              'artist': artist,
            });
            if (res is Map && res['ok'] == true && res['items'] is List) {
              final items = res['items'] as List;
              if (items.isNotEmpty && items.first is Map) {
                final first = items.first as Map;
                final newAlbum = first['album']?.toString();
                final newArt = first['artworkUrl']?.toString();
                if ((newAlbum != null && newAlbum.isNotEmpty) ||
                    (newArt != null && newArt.isNotEmpty)) {
                  await isar.writeTxn(() async {
                    if (newAlbum != null && newAlbum.isNotEmpty) {
                      track.albumName = newAlbum;
                    }
                    if (newArt != null && newArt.isNotEmpty) {
                      track.imageUrl = newArt;
                    }
                    await isar.trackEntitys.put(track);
                  });
                  updated++;
                  break;
                }
              }
            }
          } catch (e) {
            debugPrint('[LocalMusicPage] Scrape skipped for ${plugin.id}: $e');
          }
        }
      }
      await _loadTracks();
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('插件刮削完成：已更新 $updated 首曲目元信息')),
        );
      }
    } finally {
      if (mounted) setState(() => _isScraping = false);
    }
  }

  List<TrackEntity> _filterTracks(List<TrackEntity> source) {
    final q = _query.trim().toLowerCase();
    if (q.isEmpty) return source;
    return source.where((t) {
      final nameMatch = t.name.toLowerCase().contains(q);
      final albumMatch = (t.albumName ?? '').toLowerCase().contains(q);
      final artistMatch =
          (t.artistNames ?? const []).any((a) => a.toLowerCase().contains(q));
      return nameMatch || albumMatch || artistMatch;
    }).toList();
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final isScanning = ref.watch(localScannerProvider);
    final selectedIds = ref.watch(multiSelectProvider);
    final isSelectionMode = selectedIds.isNotEmpty;
    final theme = Theme.of(context);

    return Scaffold(
      appBar: AppBar(
        title: isSelectionMode
            ? Text('已选择 ${selectedIds.length} 首')
            : const Text(
                '曲库',
                style: TextStyle(fontWeight: FontWeight.w700),
              ),
        leading: isSelectionMode
            ? IconButton(
                icon: const Icon(Icons.close_rounded),
                onPressed: () =>
                    ref.read(multiSelectProvider.notifier).clear(),
              )
            : null,
        actions: [
          if (isSelectionMode)
            IconButton(
              icon: const Icon(Icons.select_all_rounded),
              tooltip: '全选',
              onPressed: () {
                final allIds = _tracks.map((t) => t.trackId).toList();
                ref.read(multiSelectProvider.notifier).selectAll(allIds);
              },
            )
          else ...[
            if (_activeTab == _LibraryTab.playlists)
              IconButton(
                icon: const Icon(Icons.playlist_add_rounded),
                tooltip: l10n.create_playlist,
                onPressed: () async {
                  final name =
                      await LocalMusicPage.showCreatePlaylistDialog(context);
                  if (name != null && name.trim().isNotEmpty) {
                    debugPrint('LocalMusicPage: create playlist "$name"');
                    await ref
                        .read(playlistServiceProvider)
                        .createPlaylist(name: name.trim());
                    if (mounted) setState(() {});
                  }
                },
              ),
            IconButton(
              icon: const Icon(Icons.create_new_folder_outlined),
              tooltip: '选择文件夹导入音乐（支持直接拖拽）',
              onPressed: isScanning ? null : _pickFolderAndImport,
            ),
            IconButton(
              icon: _isScraping
                  ? const SizedBox(
                      width: 18,
                      height: 18,
                      child: CircularProgressIndicator(strokeWidth: 2),
                    )
                  : const Icon(Icons.auto_fix_high_rounded),
              tooltip: '使用 JS 插件刮削补全元信息/封面',
              onPressed: _isScraping ? null : _scrapeWithPlugins,
            ),
            IconButton(
              icon: isScanning
                  ? const SizedBox(
                      width: 18,
                      height: 18,
                      child: CircularProgressIndicator(strokeWidth: 2),
                    )
                  : const Icon(Icons.refresh_rounded),
              tooltip: '扫描本地音乐',
              onPressed: isScanning ? null : _triggerScan,
            ),
          ],
        ],
      ),
      body: DropTarget(
        onDragEntered: (_) => setState(() => _isDragging = true),
        onDragExited: (_) => setState(() => _isDragging = false),
        onDragDone: (detail) async {
          setState(() => _isDragging = false);
          final paths = detail.files.map((f) => f.path).toList();
          debugPrint('[LocalMusicPage] Dropped ${paths.length} path(s)');
          await _importPaths(paths);
        },
        child: Stack(
          children: [
            Column(
              children: [
                // Segmented tabs + Quick-filter search bar
                _buildLibraryHeader(theme),

                // Subtle drag-drop hint bar when empty
                if (_tracks.isEmpty && !_isLoading)
                  Container(
                    margin: const EdgeInsets.fromLTRB(16, 8, 16, 0),
                    padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
                    decoration: BoxDecoration(
                      color: theme.colorScheme.primaryContainer.withValues(alpha: 0.35),
                      borderRadius: BorderRadius.circular(12),
                      border: Border.all(
                        color: theme.colorScheme.primary.withValues(alpha: 0.28),
                      ),
                    ),
                    child: Row(
                      children: [
                        Icon(
                          Icons.drive_folder_upload_rounded,
                          size: 20,
                          color: theme.colorScheme.primary,
                        ),
                        const SizedBox(width: 10),
                        Expanded(
                          child: Text(
                            '支持直接拖入音乐文件夹或音频文件（FLAC / MP3 / M4A / WAV / OGG / OPUS），或点击右上角「刮削」通过 JS 插件补全封面与元信息',
                            style: theme.textTheme.bodySmall?.copyWith(
                              color: theme.colorScheme.onSurface,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),

                // Active tab body
                Expanded(
                  child: _isLoading
                      ? const Center(child: CircularProgressIndicator())
                      : _buildActiveTabBody(l10n, isScanning, theme),
                ),
              ],
            ),
            if (_isDragging)
              Positioned.fill(
                child: Container(
                  color: theme.colorScheme.primary.withValues(alpha: 0.14),
                  alignment: Alignment.center,
                  child: Container(
                    padding: const EdgeInsets.symmetric(horizontal: 28, vertical: 20),
                    decoration: BoxDecoration(
                      color: theme.colorScheme.surface.withValues(alpha: 0.94),
                      borderRadius: BorderRadius.circular(18),
                      border: Border.all(
                        color: theme.colorScheme.primary,
                        width: 2,
                      ),
                    ),
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Icon(
                          Icons.drive_folder_upload_rounded,
                          size: 48,
                          color: theme.colorScheme.primary,
                        ),
                        const SizedBox(height: 10),
                        Text(
                          '松开鼠标即可导入文件夹或音频文件',
                          style: theme.textTheme.titleMedium?.copyWith(
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
          ],
        ),
      ),
      bottomNavigationBar: SelectionActionBar(
        allIds: _tracks.map((t) => t.trackId).toList(),
        onPlayNext: () async {
          final playerService =
              ServiceRegistry().getService<PlayerService>('player_service');
          if (playerService != null) {
            await playerService.addTracksNext(selectedIds.toList());
            if (context.mounted) {
              ScaffoldMessenger.of(context).showSnackBar(
                SnackBar(content: Text(l10n.added_to_queue(selectedIds.length))),
              );
              ref.read(multiSelectProvider.notifier).clear();
            }
          }
        },
        onAddToPlaylist: () async {
          final playlistId =
              await LocalMusicPage.showPlaylistSelectionDialog(context, ref);
          if (playlistId != null) {
            final success =
                await ref.read(playlistServiceProvider).addTracksToPlaylist(
                      playlistId: playlistId,
                      trackIds: selectedIds.toList(),
                    );
            if (success && context.mounted) {
              ScaffoldMessenger.of(context).showSnackBar(
                SnackBar(content: Text(l10n.added_to_playlist)),
              );
              ref.read(multiSelectProvider.notifier).clear();
            }
          }
        },
        onDelete: () async {
          final confirm = await showDialog<bool>(
            context: context,
            builder: (context) => AlertDialog(
              title: Text(l10n.delete),
              content: Text(l10n.confirm_delete_tracks(selectedIds.length)),
              actions: [
                TextButton(
                  onPressed: () => Navigator.pop(context, false),
                  child: Text(l10n.cancel),
                ),
                TextButton(
                  onPressed: () => Navigator.pop(context, true),
                  child: Text(
                    l10n.delete,
                    style: const TextStyle(color: Colors.red),
                  ),
                ),
              ],
            ),
          );

          if (confirm == true) {
            final scannerService = ServiceRegistry()
                .getService<LocalScannerService>('local_scanner');
            if (scannerService != null) {
              await scannerService.deleteTracks(selectedIds.toList());
              ref.read(multiSelectProvider.notifier).clear();
              await _loadTracks();
            }
          }
        },
      ),
    );
  }

  Widget _buildLibraryHeader(ThemeData theme) {
    const tabs = [
      (_LibraryTab.songs, '歌曲', Icons.music_note_rounded),
      (_LibraryTab.albums, '专辑', Icons.album_rounded),
      (_LibraryTab.artists, '艺术家', Icons.person_rounded),
      (_LibraryTab.playlists, '歌单', Icons.queue_music_rounded),
      (_LibraryTab.favorites, '收藏', Icons.favorite_rounded),
    ];

    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 4, 16, 10),
      child: LayoutBuilder(
        builder: (context, constraints) {
          final isWide = constraints.maxWidth >= 760;
          final chips = SingleChildScrollView(
            scrollDirection: Axis.horizontal,
            child: Row(
              children: tabs.map((tab) {
                final isSelected = _activeTab == tab.$1;
                return Padding(
                  padding: const EdgeInsets.only(right: 8),
                  child: ChoiceChip(
                    selected: isSelected,
                    showCheckmark: false,
                    avatar: Icon(
                      tab.$3,
                      size: 16,
                      color: isSelected
                          ? theme.colorScheme.onPrimaryContainer
                          : theme.colorScheme.onSurfaceVariant,
                    ),
                    label: Text(
                      tab.$2,
                      style: TextStyle(
                        fontSize: 13,
                        fontWeight:
                            isSelected ? FontWeight.w600 : FontWeight.w500,
                      ),
                    ),
                    selectedColor: theme.colorScheme.primaryContainer,
                    backgroundColor: theme.colorScheme.surfaceContainerHighest
                        .withValues(alpha: 0.45),
                    side: BorderSide(
                      color: isSelected
                          ? theme.colorScheme.primary.withValues(alpha: 0.35)
                          : Colors.transparent,
                    ),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(12),
                    ),
                    onSelected: (_) {
                      if (_activeTab != tab.$1) {
                        setState(() => _activeTab = tab.$1);
                        debugPrint('LocalMusicPage: tab -> ${tab.$1.name}');
                      }
                    },
                  ),
                );
              }).toList(),
            ),
          );

          final searchBox = SizedBox(
            height: 40,
            width: isWide ? 280 : double.infinity,
            child: TextField(
              controller: _searchController,
              onChanged: (value) => setState(() => _query = value),
              style: const TextStyle(fontSize: 13.5),
              decoration: InputDecoration(
                hintText: '快速筛选歌曲、专辑、艺术家...',
                hintStyle: TextStyle(
                  fontSize: 13,
                  color: theme.colorScheme.onSurfaceVariant
                      .withValues(alpha: 0.72),
                ),
                prefixIcon: const Icon(Icons.search_rounded, size: 18),
                suffixIcon: _query.isNotEmpty
                    ? IconButton(
                        icon: const Icon(Icons.close_rounded, size: 16),
                        onPressed: () {
                          _searchController.clear();
                          setState(() => _query = '');
                        },
                      )
                    : null,
                filled: true,
                fillColor: theme.colorScheme.surfaceContainerHighest
                    .withValues(alpha: 0.45),
                contentPadding: const EdgeInsets.symmetric(horizontal: 12),
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(12),
                  borderSide: BorderSide.none,
                ),
                focusedBorder: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(12),
                  borderSide: BorderSide(
                    color: theme.colorScheme.primary.withValues(alpha: 0.5),
                    width: 1,
                  ),
                ),
              ),
            ),
          );

          if (isWide) {
            return Row(
              children: [
                Expanded(child: chips),
                const SizedBox(width: 12),
                searchBox,
              ],
            );
          }

          return Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              chips,
              const SizedBox(height: 10),
              searchBox,
            ],
          );
        },
      ),
    );
  }

  Widget _buildActiveTabBody(
    AppLocalizations l10n,
    bool isScanning,
    ThemeData theme,
  ) {
    return switch (_activeTab) {
      _LibraryTab.songs => _buildTrackList(_filterTracks(_tracks), l10n, isScanning),
      _LibraryTab.albums => _buildAlbumsGrid(_filterTracks(_tracks), isScanning, theme),
      _LibraryTab.artists => _buildArtistsGrid(_filterTracks(_tracks), isScanning, theme),
      _LibraryTab.playlists => _buildPlaylistsGrid(l10n, theme),
      _LibraryTab.favorites => _buildFavoritesList(_filterTracks(_tracks), l10n, isScanning),
    };
  }

  Widget _buildTrackList(
    List<TrackEntity> tracks,
    AppLocalizations l10n,
    bool isScanning,
  ) {
    if (tracks.isEmpty) {
      return _buildEmptyState(
        icon: Icons.library_music_outlined,
        title: _query.isNotEmpty ? '没有匹配的歌曲' : '曲库还是空的',
        subtitle: _query.isNotEmpty
            ? '试试更换搜索关键词'
            : '扫描设备上的本地音频文件，即刻开始构建你的个人音乐库',
        isScanning: isScanning,
        showScanButton: _query.isEmpty,
      );
    }

    final trackIds = tracks.map((t) => t.trackId).toList();

    return ListView.builder(
      padding: const EdgeInsets.only(bottom: 100),
      itemCount: tracks.length + 1,
      itemBuilder: (context, index) {
        if (index == 0) {
          return _buildPlayHeader(trackIds, l10n);
        }
        final entity = tracks[index - 1];
        return _buildTrackTile(entity, trackIds, index - 1);
      },
    );
  }

  Widget _buildFavoritesList(
    List<TrackEntity> filteredTracks,
    AppLocalizations l10n,
    bool isScanning,
  ) {
    final favorites = filteredTracks.where((t) => t.isFavorite).toList();
    if (favorites.isEmpty) {
      return _buildEmptyState(
        icon: Icons.favorite_border_rounded,
        title: _query.isNotEmpty ? '没有匹配的收藏歌曲' : '暂无收藏歌曲',
        subtitle: _query.isNotEmpty
            ? '试试更换搜索关键词'
            : '点击歌曲旁的爱心按钮，你喜欢的音乐会自动出现在这里',
        isScanning: isScanning,
        showScanButton: _tracks.isEmpty && _query.isEmpty,
      );
    }

    final trackIds = favorites.map((t) => t.trackId).toList();

    return ListView.builder(
      padding: const EdgeInsets.only(bottom: 100),
      itemCount: favorites.length + 1,
      itemBuilder: (context, index) {
        if (index == 0) {
          return _buildPlayHeader(trackIds, l10n);
        }
        final entity = favorites[index - 1];
        return _buildTrackTile(entity, trackIds, index - 1);
      },
    );
  }

  Widget _buildAlbumsGrid(
    List<TrackEntity> tracks,
    bool isScanning,
    ThemeData theme,
  ) {
    final grouped = <String, List<TrackEntity>>{};
    for (final track in tracks) {
      final album = (track.albumName != null && track.albumName!.trim().isNotEmpty)
          ? track.albumName!.trim()
          : '未知专辑';
      grouped.putIfAbsent(album, () => []).add(track);
    }

    if (grouped.isEmpty) {
      return _buildEmptyState(
        icon: Icons.album_outlined,
        title: _query.isNotEmpty ? '没有匹配的专辑' : '暂无本地专辑',
        subtitle: _query.isNotEmpty
            ? '试试更换搜索关键词'
            : '扫描本地音乐后将自动按专辑整理封面与曲目',
        isScanning: isScanning,
        showScanButton: _query.isEmpty,
      );
    }

    final entries = grouped.entries.toList()
      ..sort((a, b) => a.key.compareTo(b.key));

    return GridView.builder(
      padding: const EdgeInsets.fromLTRB(16, 4, 16, 100),
      gridDelegate: const SliverGridDelegateWithMaxCrossAxisExtent(
        maxCrossAxisExtent: 190,
        mainAxisSpacing: 14,
        crossAxisSpacing: 14,
        childAspectRatio: 0.78,
      ),
      itemCount: entries.length,
      itemBuilder: (context, index) {
        final entry = entries[index];
        final first = entry.value.first;
        final artistLabel = (first.artistNames != null &&
                first.artistNames!.isNotEmpty)
            ? first.artistNames!.join(', ')
            : '未知艺术家';
        final ids = entry.value.map((t) => t.trackId).toList();

        return _LibraryGridCard(
          title: entry.key,
          subtitle: '$artistLabel · ${entry.value.length} 首',
          imageUrl: first.imageUrl,
          fallbackIcon: Icons.album_rounded,
          onTap: () {
            debugPrint('LocalMusicPage: play album "${entry.key}"');
            ref
                .read(playbackStateProvider.notifier)
                .playTracks(ids, initialIndex: 0);
          },
        );
      },
    );
  }

  Widget _buildArtistsGrid(
    List<TrackEntity> tracks,
    bool isScanning,
    ThemeData theme,
  ) {
    final grouped = <String, List<TrackEntity>>{};
    for (final track in tracks) {
      final names = (track.artistNames != null && track.artistNames!.isNotEmpty)
          ? track.artistNames!
          : const ['未知艺术家'];
      for (final raw in names) {
        final artist = raw.trim().isNotEmpty ? raw.trim() : '未知艺术家';
        grouped.putIfAbsent(artist, () => []).add(track);
      }
    }

    if (grouped.isEmpty) {
      return _buildEmptyState(
        icon: Icons.person_outline_rounded,
        title: _query.isNotEmpty ? '没有匹配的艺术家' : '暂无艺术家',
        subtitle: _query.isNotEmpty
            ? '试试更换搜索关键词'
            : '扫描本地音乐后将自动按艺术家归类作品',
        isScanning: isScanning,
        showScanButton: _query.isEmpty,
      );
    }

    final entries = grouped.entries.toList()
      ..sort((a, b) => a.key.compareTo(b.key));

    return GridView.builder(
      padding: const EdgeInsets.fromLTRB(16, 4, 16, 100),
      gridDelegate: const SliverGridDelegateWithMaxCrossAxisExtent(
        maxCrossAxisExtent: 180,
        mainAxisSpacing: 14,
        crossAxisSpacing: 14,
        childAspectRatio: 0.80,
      ),
      itemCount: entries.length,
      itemBuilder: (context, index) {
        final entry = entries[index];
        final first = entry.value.first;
        final ids = entry.value.map((t) => t.trackId).toList();

        return _LibraryGridCard(
          title: entry.key,
          subtitle: '${entry.value.length} 首歌曲',
          imageUrl: first.imageUrl,
          fallbackIcon: Icons.person_rounded,
          isCircular: true,
          onTap: () {
            debugPrint('LocalMusicPage: play artist "${entry.key}"');
            ref
                .read(playbackStateProvider.notifier)
                .playTracks(ids, initialIndex: 0);
          },
        );
      },
    );
  }

  Widget _buildPlaylistsGrid(AppLocalizations l10n, ThemeData theme) {
    return FutureBuilder<List<PlaylistInterface>>(
      future: ref.read(playlistServiceProvider).getUserPlaylists(),
      builder: (context, snapshot) {
        if (snapshot.connectionState == ConnectionState.waiting) {
          return const Center(child: CircularProgressIndicator());
        }
        if (snapshot.hasError) {
          return _buildEmptyState(
            icon: Icons.error_outline_rounded,
            title: '加载歌单失败',
            subtitle: '${snapshot.error}',
            isScanning: false,
            showScanButton: false,
          );
        }

        final q = _query.trim().toLowerCase();
        final playlists = (snapshot.data ?? []).where((p) {
          if (q.isEmpty) return true;
          return p.name.toLowerCase().contains(q) ||
              (p.description ?? '').toLowerCase().contains(q);
        }).toList();

        if (playlists.isEmpty) {
          return _buildEmptyState(
            icon: Icons.queue_music_rounded,
            title: _query.isNotEmpty ? '没有匹配的歌单' : '还没有自建歌单',
            subtitle: _query.isNotEmpty
                ? '试试更换搜索关键词'
                : '创建歌单来整理你的最爱歌曲与主题合集',
            isScanning: false,
            showScanButton: false,
            customAction: FilledButton.icon(
              onPressed: () async {
                final name =
                    await LocalMusicPage.showCreatePlaylistDialog(context);
                if (name != null && name.trim().isNotEmpty) {
                  await ref
                      .read(playlistServiceProvider)
                      .createPlaylist(name: name.trim());
                  if (mounted) setState(() {});
                }
              },
              icon: const Icon(Icons.add_rounded, size: 18),
              label: Text(l10n.create_playlist),
            ),
          );
        }

        return GridView.builder(
          padding: const EdgeInsets.fromLTRB(16, 4, 16, 100),
          gridDelegate: const SliverGridDelegateWithMaxCrossAxisExtent(
            maxCrossAxisExtent: 190,
            mainAxisSpacing: 14,
            crossAxisSpacing: 14,
            childAspectRatio: 0.78,
          ),
          itemCount: playlists.length,
          itemBuilder: (context, index) {
            final playlist = playlists[index];
            return _LibraryGridCard(
              title: playlist.name,
              subtitle: l10n.track_count(playlist.totalTracks),
              imageUrl: playlist.imageUrl,
              fallbackIcon: Icons.queue_music_rounded,
              onTap: () async {
                debugPrint('LocalMusicPage: open playlist "${playlist.name}"');
                final tracks = await ref
                    .read(playlistServiceProvider)
                    .getPlaylistTracks(playlist.id);
                if (tracks.isNotEmpty) {
                  await ref.read(playbackStateProvider.notifier).playTracks(
                        tracks.map((t) => t.id).toList(),
                        initialIndex: 0,
                      );
                } else if (context.mounted) {
                  ScaffoldMessenger.of(context).showSnackBar(
                    const SnackBar(content: Text('该歌单暂无歌曲')),
                  );
                }
              },
            );
          },
        );
      },
    );
  }

  Widget _buildPlayHeader(List<String> trackIds, AppLocalizations l10n) {
    final theme = Theme.of(context);
    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 2, 16, 8),
      child: Row(
        children: [
          FilledButton.icon(
            onPressed: () {
              ref
                  .read(playbackStateProvider.notifier)
                  .playTracks(trackIds, initialIndex: 0);
            },
            icon: const Icon(Icons.play_arrow_rounded, size: 18),
            label: Text(l10n.play_all),
          ),
          const SizedBox(width: 10),
          OutlinedButton.icon(
            onPressed: () {
              final shuffledIds = List<String>.from(trackIds)..shuffle();
              ref
                  .read(playbackStateProvider.notifier)
                  .playTracks(shuffledIds, initialIndex: 0);
            },
            icon: const Icon(Icons.shuffle_rounded, size: 17),
            label: Text(l10n.shuffle_all),
          ),
          const Spacer(),
          Text(
            '共 ${trackIds.length} 首',
            style: TextStyle(
              fontSize: 12.5,
              color: theme.colorScheme.onSurfaceVariant,
              fontFeatures: const [FontFeature.tabularFigures()],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildTrackTile(
    TrackEntity entity,
    List<String> playlistTrackIds,
    int index,
  ) {
    final track = TrackModel(
      id: entity.trackId,
      platform: 'local',
      name: entity.name,
      artistIds: const [],
      artistNames: entity.artistNames ?? const [],
      albumName: entity.albumName,
      durationMs: entity.durationMs,
      imageUrl: entity.imageUrl,
      previewUrl: entity.localPath != null ? 'file://${entity.localPath}' : null,
      localPath: entity.localPath,
      isFavorite: entity.isFavorite,
    );
    return TrackTile(
      track: track,
      onTap: () {
        ref
            .read(playbackStateProvider.notifier)
            .playTracks(playlistTrackIds, initialIndex: index);
      },
    );
  }

  Widget _buildEmptyState({
    required IconData icon,
    required String title,
    required String subtitle,
    required bool isScanning,
    bool showScanButton = true,
    Widget? customAction,
  }) {
    final theme = Theme.of(context);

    return Center(
      child: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: 400),
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 28),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Container(
                width: 84,
                height: 84,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  color: theme.colorScheme.primaryContainer
                      .withValues(alpha: 0.45),
                ),
                child: Icon(
                  icon,
                  size: 38,
                  color: theme.colorScheme.primary,
                ),
              ),
              const SizedBox(height: 20),
              Text(
                title,
                style: theme.textTheme.titleLarge?.copyWith(
                  fontWeight: FontWeight.w700,
                ),
                textAlign: TextAlign.center,
              ),
              const SizedBox(height: 8),
              Text(
                subtitle,
                textAlign: TextAlign.center,
                style: theme.textTheme.bodyMedium?.copyWith(
                  color: theme.colorScheme.onSurfaceVariant,
                  height: 1.45,
                ),
              ),
              const SizedBox(height: 24),
              if (customAction != null)
                customAction
              else if (showScanButton)
                FilledButton.icon(
                  style: FilledButton.styleFrom(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 22,
                      vertical: 13,
                    ),
                  ),
                  icon: isScanning
                      ? const SizedBox(
                          width: 18,
                          height: 18,
                          child: CircularProgressIndicator(
                            strokeWidth: 2,
                            color: Colors.white,
                          ),
                        )
                      : const Icon(Icons.folder_open_rounded, size: 18),
                  label: Text(isScanning ? '正在扫描...' : '扫描本地音乐'),
                  onPressed: isScanning ? null : _triggerScan,
                ),
            ],
          ),
        ),
      ),
    );
  }
}

class _LibraryGridCard extends StatelessWidget {
  final String title;
  final String subtitle;
  final String? imageUrl;
  final IconData fallbackIcon;
  final bool isCircular;
  final VoidCallback onTap;

  const _LibraryGridCard({
    required this.title,
    required this.subtitle,
    required this.imageUrl,
    required this.fallbackIcon,
    this.isCircular = false,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final hasImage = imageUrl != null && imageUrl!.isNotEmpty;

    final artFallback = Container(
      decoration: BoxDecoration(
        shape: isCircular ? BoxShape.circle : BoxShape.rectangle,
        borderRadius: isCircular ? null : BorderRadius.circular(12),
        gradient: LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [
            theme.colorScheme.surfaceContainerHighest,
            theme.colorScheme.surfaceContainerLow,
          ],
        ),
      ),
      child: Center(
        child: Icon(
          fallbackIcon,
          size: 36,
          color: theme.colorScheme.onSurfaceVariant.withValues(alpha: 0.6),
        ),
      ),
    );

    final artwork = hasImage
        ? (isCircular
            ? ClipOval(
                child: Image.network(
                  imageUrl!,
                  fit: BoxFit.cover,
                  errorBuilder: (_, __, ___) => artFallback,
                ),
              )
            : ClipRRect(
                borderRadius: BorderRadius.circular(12),
                child: Image.network(
                  imageUrl!,
                  fit: BoxFit.cover,
                  errorBuilder: (_, __, ___) => artFallback,
                ),
              ))
        : artFallback;

    return Material(
      color: theme.colorScheme.surfaceContainerLow.withValues(alpha: 0.65),
      borderRadius: BorderRadius.circular(14),
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.all(10),
          child: Column(
            crossAxisAlignment: isCircular
                ? CrossAxisAlignment.center
                : CrossAxisAlignment.start,
            children: [
              Expanded(
                child: AspectRatio(
                  aspectRatio: 1,
                  child: artwork,
                ),
              ),
              const SizedBox(height: 10),
              Text(
                title,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                textAlign: isCircular ? TextAlign.center : TextAlign.start,
                style: theme.textTheme.bodyMedium?.copyWith(
                  fontWeight: FontWeight.w600,
                ),
              ),
              const SizedBox(height: 2),
              Text(
                subtitle,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                textAlign: isCircular ? TextAlign.center : TextAlign.start,
                style: theme.textTheme.bodySmall?.copyWith(
                  color: theme.colorScheme.onSurfaceVariant,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
