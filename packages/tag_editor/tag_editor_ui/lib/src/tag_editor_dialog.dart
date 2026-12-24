import 'dart:io';

import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:tag_editor_hub/tag_editor_hub.dart';
import 'package:tag_editor_protocol/tag_editor_protocol.dart';

/// Harmonoid-inspired built-in metadata tag editor dialog with Material 3
/// adaptive light/dark theming, cover art fallback chain preview, and
/// plugin-driven metadata scraping hook.
class TagEditorDialog extends StatefulWidget {
  final String filePath;
  final AudioTagEntity? initialTag;
  final String? initialAlbumArtist;
  final Uint8List? embeddedCoverBytes;
  final String? fallbackCoverPath;
  final String? coverSourceLabel;
  final Future<AudioTagEntity?> Function(AudioTagEntity currentTag)?
      onScrapeWithPlugin;
  final Future<bool> Function(AudioTagEntity updatedTag, String albumArtist)?
      onSave;
  final TagEditorHub? hub;

  const TagEditorDialog({
    super.key,
    required this.filePath,
    this.initialTag,
    this.initialAlbumArtist,
    this.embeddedCoverBytes,
    this.fallbackCoverPath,
    this.coverSourceLabel,
    this.onScrapeWithPlugin,
    this.onSave,
    this.hub,
  });

  /// Convenience helper to present [TagEditorDialog].
  static Future<AudioTagEntity?> show(
    BuildContext context, {
    required String filePath,
    AudioTagEntity? initialTag,
    String? initialAlbumArtist,
    Uint8List? embeddedCoverBytes,
    String? fallbackCoverPath,
    String? coverSourceLabel,
    Future<AudioTagEntity?> Function(AudioTagEntity currentTag)?
        onScrapeWithPlugin,
    Future<bool> Function(AudioTagEntity updatedTag, String albumArtist)?
        onSave,
    TagEditorHub? hub,
  }) {
    return showDialog<AudioTagEntity>(
      context: context,
      barrierDismissible: false,
      builder: (context) => TagEditorDialog(
        filePath: filePath,
        initialTag: initialTag,
        initialAlbumArtist: initialAlbumArtist,
        embeddedCoverBytes: embeddedCoverBytes,
        fallbackCoverPath: fallbackCoverPath,
        coverSourceLabel: coverSourceLabel,
        onScrapeWithPlugin: onScrapeWithPlugin,
        onSave: onSave,
        hub: hub,
      ),
    );
  }

  @override
  State<TagEditorDialog> createState() => _TagEditorDialogState();
}

class _TagEditorDialogState extends State<TagEditorDialog> {
  static const double _maxDialogWidth = 620.0;
  static const String _fallbackChainHint =
      '内嵌封面 → cover.jpg → Folder.jpg → 刮削插件';

  late final TagEditorHub _hub;
  final GlobalKey<FormState> _formKey = GlobalKey<FormState>();

  late final TextEditingController _titleController;
  late final TextEditingController _artistController;
  late final TextEditingController _albumController;
  late final TextEditingController _albumArtistController;
  late final TextEditingController _genreController;
  late final TextEditingController _yearController;
  late final TextEditingController _trackNumberController;
  late final TextEditingController _lyricsController;

  AudioTagEntity? _baselineTag;
  String _baselineAlbumArtist = '';
  String? _currentArtworkPath;
  String? _activeCoverSource;
  bool _isLoading = true;
  bool _isSaving = false;
  bool _isScraping = false;
  String? _statusMessage;
  bool _statusIsError = false;

  @override
  void initState() {
    super.initState();
    _hub = widget.hub ?? TagEditorHub();
    _titleController = TextEditingController();
    _artistController = TextEditingController();
    _albumController = TextEditingController();
    _albumArtistController = TextEditingController();
    _genreController = TextEditingController();
    _yearController = TextEditingController();
    _trackNumberController = TextEditingController();
    _lyricsController = TextEditingController();

    _baselineAlbumArtist = widget.initialAlbumArtist ?? '';
    _activeCoverSource = widget.coverSourceLabel;

    if (widget.initialTag != null) {
      _baselineTag = widget.initialTag;
      _applyTag(widget.initialTag!, albumArtist: _baselineAlbumArtist);
      _isLoading = false;
    } else {
      _loadTags();
    }
  }

  @override
  void dispose() {
    _titleController.dispose();
    _artistController.dispose();
    _albumController.dispose();
    _albumArtistController.dispose();
    _genreController.dispose();
    _yearController.dispose();
    _trackNumberController.dispose();
    _lyricsController.dispose();
    super.dispose();
  }

  Future<void> _loadTags() async {
    debugPrint('TagEditorDialog: loading tags for ${widget.filePath}');
    try {
      final tags = await _hub.getTags(widget.filePath);
      if (!mounted) return;
      if (tags != null) {
        _baselineTag = tags;
        _applyTag(tags, albumArtist: _baselineAlbumArtist);
      } else {
        debugPrint('TagEditorDialog: no tags found for ${widget.filePath}');
      }
    } catch (e) {
      debugPrint('TagEditorDialog: failed to load tags: $e');
    } finally {
      if (mounted) {
        setState(() {
          _isLoading = false;
        });
      }
    }
  }

  void _applyTag(AudioTagEntity tag, {String? albumArtist}) {
    _titleController.text = tag.title;
    _artistController.text = tag.artist;
    _albumController.text = tag.album;
    if (albumArtist != null) {
      _albumArtistController.text = albumArtist;
    }
    _genreController.text = tag.genre;
    _yearController.text = tag.year > 0 ? tag.year.toString() : '';
    _trackNumberController.text =
        tag.trackNumber != null && tag.trackNumber! > 0
            ? tag.trackNumber.toString()
            : '';
    _lyricsController.text = tag.lyrics ?? '';
    _currentArtworkPath = tag.artworkPath ?? widget.fallbackCoverPath;
  }

  AudioTagEntity _buildTagFromForm() {
    final base = _baselineTag;
    final parsedYear = int.tryParse(_yearController.text.trim()) ?? 0;
    final parsedTrack = int.tryParse(_trackNumberController.text.trim());
    final rawLyrics = _lyricsController.text;

    return AudioTagEntity(
      title: _titleController.text.trim(),
      artist: _artistController.text.trim(),
      album: _albumController.text.trim(),
      year: parsedYear,
      genre: _genreController.text.trim(),
      trackNumber: parsedTrack,
      discNumber: base?.discNumber,
      lyrics: rawLyrics.trim().isEmpty ? null : rawLyrics,
      comment: base?.comment,
      artworkPath: _currentArtworkPath ?? base?.artworkPath,
    );
  }

  Future<void> _handleScrapeWithPlugin() async {
    final callback = widget.onScrapeWithPlugin;
    if (callback == null || _isScraping || _isSaving) return;

    debugPrint(
      'TagEditorDialog: triggering plugin scrape for ${widget.filePath}',
    );
    setState(() {
      _isScraping = true;
      _statusMessage = null;
      _statusIsError = false;
    });

    try {
      final current = _buildTagFromForm();
      final scraped = await callback(current);
      if (!mounted) return;

      if (scraped == null) {
        debugPrint('TagEditorDialog: plugin scrape returned no match');
        setState(() {
          _statusMessage = '刮削插件未返回匹配结果';
          _statusIsError = false;
        });
        return;
      }

      setState(() {
        if (scraped.title.trim().isNotEmpty) {
          _titleController.text = scraped.title.trim();
        }
        if (scraped.artist.trim().isNotEmpty) {
          _artistController.text = scraped.artist.trim();
        }
        if (scraped.album.trim().isNotEmpty) {
          _albumController.text = scraped.album.trim();
        }
        if (scraped.genre.trim().isNotEmpty) {
          _genreController.text = scraped.genre.trim();
        }
        if (scraped.year > 0) {
          _yearController.text = scraped.year.toString();
        }
        if (scraped.trackNumber != null && scraped.trackNumber! > 0) {
          _trackNumberController.text = scraped.trackNumber.toString();
        }
        if (scraped.lyrics != null && scraped.lyrics!.trim().isNotEmpty) {
          _lyricsController.text = scraped.lyrics!;
        }
        if (scraped.artworkPath != null &&
            scraped.artworkPath!.trim().isNotEmpty) {
          _currentArtworkPath = scraped.artworkPath!.trim();
          _activeCoverSource = '刮削插件';
        }
        _statusMessage = '已通过刮削插件补全元数据，请确认后保存';
        _statusIsError = false;
      });
      debugPrint('TagEditorDialog: plugin scrape applied successfully');
    } catch (e) {
      debugPrint('TagEditorDialog: plugin scrape error: $e');
      if (!mounted) return;
      setState(() {
        _statusMessage = '刮削插件执行失败：$e';
        _statusIsError = true;
      });
    } finally {
      if (mounted) {
        setState(() {
          _isScraping = false;
        });
      }
    }
  }

  void _handleReset() {
    debugPrint('TagEditorDialog: resetting fields for ${widget.filePath}');
    _formKey.currentState?.reset();
    setState(() {
      final baseline = _baselineTag;
      if (baseline != null) {
        _applyTag(baseline, albumArtist: _baselineAlbumArtist);
      } else {
        _titleController.clear();
        _artistController.clear();
        _albumController.clear();
        _albumArtistController.text = _baselineAlbumArtist;
        _genreController.clear();
        _yearController.clear();
        _trackNumberController.clear();
        _lyricsController.clear();
        _currentArtworkPath = widget.fallbackCoverPath;
      }
      _activeCoverSource = widget.coverSourceLabel;
      _statusMessage = '已重置为初始元数据';
      _statusIsError = false;
    });
  }

  void _handleCancel() {
    debugPrint('TagEditorDialog: cancelled editing ${widget.filePath}');
    Navigator.of(context).pop(null);
  }

  Future<void> _handleSave() async {
    final formState = _formKey.currentState;
    if (formState == null || !formState.validate()) {
      debugPrint('TagEditorDialog: validation failed for ${widget.filePath}');
      return;
    }

    setState(() {
      _isSaving = true;
      _statusMessage = null;
      _statusIsError = false;
    });

    final updatedTag = _buildTagFromForm();
    final albumArtist = _albumArtistController.text.trim();
    debugPrint(
      'TagEditorDialog: saving tags for ${widget.filePath} '
      '(title=${updatedTag.title}, artist=${updatedTag.artist}, '
      'album=${updatedTag.album}, albumArtist=$albumArtist, '
      'genre=${updatedTag.genre}, year=${updatedTag.year}, '
      'track=${updatedTag.trackNumber})',
    );

    try {
      final bool success;
      if (widget.onSave != null) {
        success = await widget.onSave!(updatedTag, albumArtist);
      } else {
        success = await _hub.saveTags(widget.filePath, updatedTag);
      }

      if (!mounted) return;
      if (success) {
        debugPrint('TagEditorDialog: tags saved successfully');
        Navigator.of(context).pop(updatedTag);
      } else {
        debugPrint('TagEditorDialog: saveTags returned false');
        setState(() {
          _isSaving = false;
          _statusMessage = '保存失败，请检查文件权限或格式是否受支持';
          _statusIsError = true;
        });
      }
    } catch (e) {
      debugPrint('TagEditorDialog: error saving tags: $e');
      if (!mounted) return;
      setState(() {
        _isSaving = false;
        _statusMessage = '保存出错：$e';
        _statusIsError = true;
      });
    }
  }

  String _resolveCoverSourceLabel() {
    if (widget.embeddedCoverBytes != null &&
        widget.embeddedCoverBytes!.isNotEmpty) {
      return '内嵌封面';
    }
    if (_activeCoverSource != null && _activeCoverSource!.trim().isNotEmpty) {
      return _activeCoverSource!.trim();
    }
    final path = _currentArtworkPath;
    if (path == null || path.trim().isEmpty) {
      return '未找到封面';
    }
    final lower = path.toLowerCase();
    if (lower.startsWith('http://') || lower.startsWith('https://')) {
      return '刮削插件';
    }
    final fileName = path.split(Platform.pathSeparator).last;
    if (fileName.toLowerCase() == 'cover.jpg') return 'cover.jpg';
    if (fileName.toLowerCase() == 'folder.jpg') return 'Folder.jpg';
    return fileName;
  }

  Widget _buildCoverPreview(ColorScheme colorScheme) {
    Widget placeholder() => Container(
          color: colorScheme.surfaceContainerHighest,
          alignment: Alignment.center,
          child: Icon(
            Icons.album_rounded,
            size: 48,
            color: colorScheme.onSurfaceVariant,
          ),
        );

    Widget imageWidget;
    final embedded = widget.embeddedCoverBytes;
    final path = _currentArtworkPath?.trim();

    if (embedded != null && embedded.isNotEmpty) {
      imageWidget = Image.memory(
        embedded,
        fit: BoxFit.cover,
        errorBuilder: (_, _, _) => placeholder(),
      );
    } else if (path != null && path.isNotEmpty) {
      if (path.startsWith('http://') || path.startsWith('https://')) {
        imageWidget = Image.network(
          path,
          fit: BoxFit.cover,
          errorBuilder: (_, _, _) => placeholder(),
        );
      } else {
        final file = File(path);
        imageWidget = file.existsSync()
            ? Image.file(
                file,
                fit: BoxFit.cover,
                errorBuilder: (_, _, _) => placeholder(),
              )
            : placeholder();
      }
    } else {
      imageWidget = placeholder();
    }

    return ClipRRect(
      borderRadius: BorderRadius.circular(12),
      child: SizedBox(
        width: 96,
        height: 96,
        child: imageWidget,
      ),
    );
  }

  Widget _buildHeaderSection(BuildContext context) {
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;
    final fileName = widget.filePath.split(Platform.pathSeparator).last;
    final sourceLabel = _resolveCoverSourceLabel();

    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: colorScheme.surfaceContainerLow,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(
          color: colorScheme.outlineVariant.withValues(alpha: 0.6),
        ),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          _buildCoverPreview(colorScheme),
          const SizedBox(width: 14),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  fileName,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: theme.textTheme.titleSmall?.copyWith(
                    fontWeight: FontWeight.w600,
                  ),
                ),
                const SizedBox(height: 6),
                Wrap(
                  spacing: 6,
                  runSpacing: 6,
                  crossAxisAlignment: WrapCrossAlignment.center,
                  children: [
                    Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 8,
                        vertical: 3,
                      ),
                      decoration: BoxDecoration(
                        color: colorScheme.primaryContainer,
                        borderRadius: BorderRadius.circular(6),
                      ),
                      child: Text(
                        '当前封面：$sourceLabel',
                        style: theme.textTheme.labelSmall?.copyWith(
                          color: colorScheme.onPrimaryContainer,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 8),
                Text(
                  '回退链：$_fallbackChainHint',
                  style: theme.textTheme.bodySmall?.copyWith(
                    color: colorScheme.onSurfaceVariant,
                  ),
                ),
                const SizedBox(height: 10),
                Tooltip(
                  message: widget.onScrapeWithPlugin == null
                      ? '未挂载元数据刮削插件（刮削完全由插件驱动）'
                      : '调用已启用的元数据刮削插件补全标签与封面',
                  child: OutlinedButton.icon(
                    onPressed: (widget.onScrapeWithPlugin == null ||
                            _isScraping ||
                            _isSaving ||
                            _isLoading)
                        ? null
                        : _handleScrapeWithPlugin,
                    icon: _isScraping
                        ? const SizedBox(
                            width: 14,
                            height: 14,
                            child: CircularProgressIndicator(strokeWidth: 2),
                          )
                        : const Icon(Icons.auto_fix_high_rounded, size: 16),
                    label: Text(_isScraping ? '刮削补全中...' : '通过插件刮削补全'),
                    style: OutlinedButton.styleFrom(
                      visualDensity: VisualDensity.compact,
                    ),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  String? _validateTitle(String? value) {
    if (value == null || value.trim().isEmpty) {
      return '标题不能为空';
    }
    return null;
  }

  String? _validateYear(String? value) {
    final trimmed = value?.trim() ?? '';
    if (trimmed.isEmpty) return null;
    final parsed = int.tryParse(trimmed);
    if (parsed == null || parsed < 1000 || parsed > 2100) {
      return '请输入有效年份 (1000-2100)';
    }
    return null;
  }

  String? _validateTrackNumber(String? value) {
    final trimmed = value?.trim() ?? '';
    if (trimmed.isEmpty) return null;
    final parsed = int.tryParse(trimmed);
    if (parsed == null || parsed <= 0) {
      return '请输入正整数音轨号';
    }
    return null;
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;
    final busy = _isSaving || _isScraping;

    return Dialog(
      insetPadding: const EdgeInsets.symmetric(horizontal: 20, vertical: 24),
      backgroundColor: colorScheme.surface,
      surfaceTintColor: colorScheme.surfaceTint,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
      child: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: _maxDialogWidth),
        child: Padding(
          padding: const EdgeInsets.fromLTRB(22, 20, 22, 16),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Row(
                children: [
                  Icon(
                    Icons.edit_note_rounded,
                    color: colorScheme.primary,
                    size: 26,
                  ),
                  const SizedBox(width: 10),
                  Expanded(
                    child: Text(
                      '编辑音频元数据',
                      style: theme.textTheme.titleLarge?.copyWith(
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ),
                  IconButton(
                    tooltip: '关闭',
                    onPressed: busy ? null : _handleCancel,
                    icon: const Icon(Icons.close_rounded),
                  ),
                ],
              ),
              const SizedBox(height: 12),
              Flexible(
                child: _isLoading
                    ? const SizedBox(
                        height: 160,
                        child: Center(child: CircularProgressIndicator()),
                      )
                    : SingleChildScrollView(
                        child: Form(
                          key: _formKey,
                          child: Column(
                            mainAxisSize: MainAxisSize.min,
                            crossAxisAlignment: CrossAxisAlignment.stretch,
                            children: [
                              _buildHeaderSection(context),
                              if (_statusMessage != null) ...[
                                const SizedBox(height: 10),
                                Container(
                                  padding: const EdgeInsets.symmetric(
                                    horizontal: 12,
                                    vertical: 8,
                                  ),
                                  decoration: BoxDecoration(
                                    color: _statusIsError
                                        ? colorScheme.errorContainer
                                        : colorScheme.secondaryContainer,
                                    borderRadius: BorderRadius.circular(10),
                                  ),
                                  child: Text(
                                    _statusMessage!,
                                    style: theme.textTheme.bodySmall?.copyWith(
                                      color: _statusIsError
                                          ? colorScheme.onErrorContainer
                                          : colorScheme.onSecondaryContainer,
                                    ),
                                  ),
                                ),
                              ],
                              const SizedBox(height: 16),
                              TextFormField(
                                controller: _titleController,
                                enabled: !busy,
                                decoration: const InputDecoration(
                                  labelText: '标题',
                                  border: OutlineInputBorder(),
                                  prefixIcon: Icon(Icons.music_note_rounded),
                                ),
                                textInputAction: TextInputAction.next,
                                validator: _validateTitle,
                              ),
                              const SizedBox(height: 12),
                              TextFormField(
                                controller: _artistController,
                                enabled: !busy,
                                decoration: const InputDecoration(
                                  labelText: '艺术家 (支持多艺人逗号分隔)',
                                  hintText: '例如：Artist A, Artist B',
                                  border: OutlineInputBorder(),
                                  prefixIcon: Icon(Icons.person_outline_rounded),
                                ),
                                textInputAction: TextInputAction.next,
                              ),
                              const SizedBox(height: 12),
                              Row(
                                children: [
                                  Expanded(
                                    child: TextFormField(
                                      controller: _albumController,
                                      enabled: !busy,
                                      decoration: const InputDecoration(
                                        labelText: '专辑',
                                        border: OutlineInputBorder(),
                                        prefixIcon: Icon(Icons.album_outlined),
                                      ),
                                      textInputAction: TextInputAction.next,
                                    ),
                                  ),
                                  const SizedBox(width: 12),
                                  Expanded(
                                    child: TextFormField(
                                      controller: _albumArtistController,
                                      enabled: !busy,
                                      decoration: const InputDecoration(
                                        labelText: '专辑艺术家',
                                        border: OutlineInputBorder(),
                                        prefixIcon: Icon(Icons.groups_outlined),
                                      ),
                                      textInputAction: TextInputAction.next,
                                    ),
                                  ),
                                ],
                              ),
                              const SizedBox(height: 12),
                              TextFormField(
                                controller: _genreController,
                                enabled: !busy,
                                decoration: const InputDecoration(
                                  labelText: '流派 (支持多流派)',
                                  hintText: '例如：Pop, Electronic',
                                  border: OutlineInputBorder(),
                                  prefixIcon: Icon(Icons.category_outlined),
                                ),
                                textInputAction: TextInputAction.next,
                              ),
                              const SizedBox(height: 12),
                              Row(
                                children: [
                                  Expanded(
                                    child: TextFormField(
                                      controller: _yearController,
                                      enabled: !busy,
                                      decoration: const InputDecoration(
                                        labelText: '发行年份',
                                        hintText: '例如：2024',
                                        border: OutlineInputBorder(),
                                        prefixIcon: Icon(
                                          Icons.calendar_today_outlined,
                                        ),
                                      ),
                                      keyboardType: TextInputType.number,
                                      inputFormatters: [
                                        FilteringTextInputFormatter.digitsOnly,
                                      ],
                                      textInputAction: TextInputAction.next,
                                      validator: _validateYear,
                                    ),
                                  ),
                                  const SizedBox(width: 12),
                                  Expanded(
                                    child: TextFormField(
                                      controller: _trackNumberController,
                                      enabled: !busy,
                                      decoration: const InputDecoration(
                                        labelText: '音轨号',
                                        hintText: '例如：1',
                                        border: OutlineInputBorder(),
                                        prefixIcon: Icon(Icons.tag_rounded),
                                      ),
                                      keyboardType: TextInputType.number,
                                      inputFormatters: [
                                        FilteringTextInputFormatter.digitsOnly,
                                      ],
                                      textInputAction: TextInputAction.next,
                                      validator: _validateTrackNumber,
                                    ),
                                  ),
                                ],
                              ),
                              const SizedBox(height: 12),
                              TextFormField(
                                controller: _lyricsController,
                                enabled: !busy,
                                decoration: const InputDecoration(
                                  labelText: '内嵌歌词',
                                  alignLabelWithHint: true,
                                  hintText: '支持纯文本或 LRC 时间轴歌词',
                                  border: OutlineInputBorder(),
                                ),
                                minLines: 3,
                                maxLines: 6,
                                keyboardType: TextInputType.multiline,
                              ),
                            ],
                          ),
                        ),
                      ),
              ),
              const SizedBox(height: 16),
              Row(
                children: [
                  TextButton.icon(
                    onPressed: (busy || _isLoading) ? null : _handleReset,
                    icon: const Icon(Icons.restart_alt_rounded, size: 18),
                    label: const Text('重置'),
                  ),
                  const Spacer(),
                  TextButton(
                    onPressed: busy ? null : _handleCancel,
                    child: const Text('取消'),
                  ),
                  const SizedBox(width: 8),
                  FilledButton.icon(
                    onPressed: (busy || _isLoading) ? null : _handleSave,
                    icon: _isSaving
                        ? const SizedBox(
                            width: 16,
                            height: 16,
                            child: CircularProgressIndicator(
                              strokeWidth: 2,
                              color: Colors.white,
                            ),
                          )
                        : const Icon(Icons.save_rounded, size: 18),
                    label: Text(_isSaving ? '保存中...' : '保存'),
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
