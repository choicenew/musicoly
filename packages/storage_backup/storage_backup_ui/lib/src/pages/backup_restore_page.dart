import 'package:flutter/material.dart';
import 'package:storage_backup_protocol/storage_backup_protocol.dart';

class BackupRestorePageUI extends StatefulWidget {
  final StorageBackupDriver? jsonBackupDriver;
  final PlaylistBackupDriver? m3uDriver;
  final PlaylistBackupDriver? csvDriver;
  final Future<BackupEntity> Function()? onBuildLibraryBackup;
  final Future<void> Function(BackupEntity backup)? onRestoreLibraryBackup;
  final Future<PlaylistBackupEntity> Function(String playlistName)?
      onBuildPlaylistExport;
  final Future<void> Function(PlaylistBackupEntity playlist)? onPlaylistImported;

  const BackupRestorePageUI({
    super.key,
    this.jsonBackupDriver,
    this.m3uDriver,
    this.csvDriver,
    this.onBuildLibraryBackup,
    this.onRestoreLibraryBackup,
    this.onBuildPlaylistExport,
    this.onPlaylistImported,
  });

  @override
  State<BackupRestorePageUI> createState() => _BackupRestorePageUIState();
}

class _BackupRestorePageUIState extends State<BackupRestorePageUI> {
  final TextEditingController _playlistNameController =
      TextEditingController(text: 'My Musicoly Playlist');
  final TextEditingController _filePathController = TextEditingController();

  bool _isBusy = false;
  String _statusMessage = '就绪：支持全库 JSON 备份恢复与 M3U/CSV 歌单导入导出';

  @override
  void dispose() {
    _playlistNameController.dispose();
    _filePathController.dispose();
    super.dispose();
  }

  void _setStatus(String message) {
    debugPrint('BackupRestorePageUI: $message');
    if (!mounted) return;
    setState(() {
      _statusMessage = message;
    });
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text(message)),
    );
  }

  Future<void> _handleExportLibraryJson() async {
    if (_isBusy) return;
    setState(() => _isBusy = true);
    try {
      final driver = widget.jsonBackupDriver;
      if (driver == null) {
        _setStatus('未配置 JSON 备份驱动');
        return;
      }
      final backup = widget.onBuildLibraryBackup != null
          ? await widget.onBuildLibraryBackup!()
          : BackupEntity(
              version: '1.0.0',
              exportDate: DateTime.now(),
              data: const {
                'tracks': [],
                'playlists': [],
                'favorites': [],
                'playHistory': [],
              },
            );
      final ok = await driver.exportBackup(backup);
      _setStatus(ok ? '全库 JSON 备份导出成功' : '全库 JSON 备份导出失败');
    } catch (e) {
      _setStatus('全库 JSON 导出异常: $e');
    } finally {
      if (mounted) setState(() => _isBusy = false);
    }
  }

  Future<void> _handleImportLibraryJson() async {
    if (_isBusy) return;
    setState(() => _isBusy = true);
    try {
      final driver = widget.jsonBackupDriver;
      if (driver == null) {
        _setStatus('未配置 JSON 备份驱动');
        return;
      }
      final backup = await driver.importBackup();
      if (backup == null) {
        _setStatus('未找到可用的 JSON 备份文件');
        return;
      }
      if (widget.onRestoreLibraryBackup != null) {
        await widget.onRestoreLibraryBackup!(backup);
      }
      _setStatus('全库 JSON 备份恢复成功 (版本: ${backup.version})');
    } catch (e) {
      _setStatus('全库 JSON 恢复异常: $e');
    } finally {
      if (mounted) setState(() => _isBusy = false);
    }
  }

  Future<void> _handleExportPlaylist(PlaylistBackupDriver? driver) async {
    if (_isBusy) return;
    setState(() => _isBusy = true);
    try {
      if (driver == null) {
        _setStatus('未配置歌单导出驱动');
        return;
      }
      final name = _playlistNameController.text.trim().isEmpty
          ? 'My Musicoly Playlist'
          : _playlistNameController.text.trim();
      final playlist = widget.onBuildPlaylistExport != null
          ? await widget.onBuildPlaylistExport!(name)
          : PlaylistBackupEntity(
              name: name,
              tracks: const [],
              exportedAt: DateTime.now(),
            );
      final customPath = _filePathController.text.trim();
      final ok = await driver.exportPlaylist(
        playlist,
        targetFilePath: customPath.isEmpty ? null : customPath,
      );
      _setStatus(
        ok
            ? '${driver.fileExtension.toUpperCase()} 歌单导出成功: ${playlist.name}'
            : '${driver.fileExtension.toUpperCase()} 歌单导出失败',
      );
    } catch (e) {
      _setStatus('歌单导出异常: $e');
    } finally {
      if (mounted) setState(() => _isBusy = false);
    }
  }

  Future<void> _handleImportPlaylist(PlaylistBackupDriver? driver) async {
    if (_isBusy) return;
    setState(() => _isBusy = true);
    try {
      if (driver == null) {
        _setStatus('未配置歌单导入驱动');
        return;
      }
      final customPath = _filePathController.text.trim();
      final playlist = await driver.importPlaylist(
        sourceFilePath: customPath.isEmpty ? null : customPath,
      );
      if (playlist == null) {
        _setStatus('未找到可导入的 ${driver.fileExtension.toUpperCase()} 歌单文件');
        return;
      }
      if (widget.onPlaylistImported != null) {
        await widget.onPlaylistImported!(playlist);
      }
      _setStatus(
        '${driver.fileExtension.toUpperCase()} 歌单导入成功: ${playlist.name} (${playlist.tracks.length} 首)',
      );
    } catch (e) {
      _setStatus('歌单导入异常: $e');
    } finally {
      if (mounted) setState(() => _isBusy = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Scaffold(
      appBar: AppBar(
        title: const Text('曲库备份与歌单迁移'),
      ),
      body: ListView(
        padding: const EdgeInsets.all(16.0),
        children: [
          Card(
            child: Padding(
              padding: const EdgeInsets.all(16.0),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Icon(Icons.library_music, color: theme.colorScheme.primary),
                      const SizedBox(width: 8),
                      Text(
                        '全库 JSON 备份与恢复',
                        style: theme.textTheme.titleMedium,
                      ),
                    ],
                  ),
                  const SizedBox(height: 8),
                  const Text('导出或恢复曲库元数据、歌单、收藏夹与播放历史。'),
                  const SizedBox(height: 12),
                  Wrap(
                    spacing: 12,
                    runSpacing: 8,
                    children: [
                      FilledButton.icon(
                        onPressed: _isBusy ? null : _handleExportLibraryJson,
                        icon: const Icon(Icons.upload_file),
                        label: const Text('导出全库 JSON'),
                      ),
                      OutlinedButton.icon(
                        onPressed: _isBusy ? null : _handleImportLibraryJson,
                        icon: const Icon(Icons.restore),
                        label: const Text('恢复最新 JSON 备份'),
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ),
          const SizedBox(height: 16),
          Card(
            child: Padding(
              padding: const EdgeInsets.all(16.0),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Icon(Icons.playlist_play, color: theme.colorScheme.secondary),
                      const SizedBox(width: 8),
                      Text(
                        '歌单导入与导出 (M3U / CSV)',
                        style: theme.textTheme.titleMedium,
                      ),
                    ],
                  ),
                  const SizedBox(height: 12),
                  TextField(
                    controller: _playlistNameController,
                    decoration: const InputDecoration(
                      labelText: '歌单名称',
                      border: OutlineInputBorder(),
                    ),
                  ),
                  const SizedBox(height: 12),
                  TextField(
                    controller: _filePathController,
                    decoration: const InputDecoration(
                      labelText: '自定义文件路径 (可选)',
                      hintText: '留空则使用默认应用文档目录',
                      border: OutlineInputBorder(),
                    ),
                  ),
                  const SizedBox(height: 12),
                  Wrap(
                    spacing: 12,
                    runSpacing: 8,
                    children: [
                      FilledButton.icon(
                        onPressed: _isBusy
                            ? null
                            : () => _handleExportPlaylist(widget.m3uDriver),
                        icon: const Icon(Icons.queue_music),
                        label: const Text('导出 M3U'),
                      ),
                      OutlinedButton.icon(
                        onPressed: _isBusy
                            ? null
                            : () => _handleImportPlaylist(widget.m3uDriver),
                        icon: const Icon(Icons.file_open),
                        label: const Text('导入 M3U'),
                      ),
                      FilledButton.tonalIcon(
                        onPressed: _isBusy
                            ? null
                            : () => _handleExportPlaylist(widget.csvDriver),
                        icon: const Icon(Icons.table_chart),
                        label: const Text('导出 CSV'),
                      ),
                      OutlinedButton.icon(
                        onPressed: _isBusy
                            ? null
                            : () => _handleImportPlaylist(widget.csvDriver),
                        icon: const Icon(Icons.upload),
                        label: const Text('导入 CSV'),
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ),
          const SizedBox(height: 16),
          ListTile(
            leading: _isBusy
                ? const SizedBox(
                    width: 20,
                    height: 20,
                    child: CircularProgressIndicator(strokeWidth: 2),
                  )
                : const Icon(Icons.info_outline),
            title: const Text('当前状态'),
            subtitle: Text(_statusMessage),
          ),
        ],
      ),
    );
  }
}
