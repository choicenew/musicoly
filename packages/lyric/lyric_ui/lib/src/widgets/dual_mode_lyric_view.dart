import 'package:flutter/material.dart';
import 'package:lyric_protocol/lyric_protocol.dart';
import 'official_synced_lyrics_list_view.dart';

/// Dual-mode lyric view supporting both synced (time-aligned, word-by-word)
/// and unsynced (plain text) lyrics, with toggles for translation,
/// romanization, and word-by-word highlighting.
class DualModeLyricView extends StatefulWidget {
  final List<LyricLineEntity> lines;
  final String? unsyncedLyrics;
  final Duration currentPosition;
  final Function(Duration seekPosition)? onSeek;
  final double fontSize;
  final bool? initialSyncedMode;
  final bool initialShowTranslation;
  final bool initialShowRomanization;
  final bool initialEnableWordByWord;
  final ValueChanged<bool>? onModeChanged;

  const DualModeLyricView({
    super.key,
    required this.lines,
    this.unsyncedLyrics,
    required this.currentPosition,
    this.onSeek,
    this.fontSize = 24.0,
    this.initialSyncedMode,
    this.initialShowTranslation = true,
    this.initialShowRomanization = true,
    this.initialEnableWordByWord = true,
    this.onModeChanged,
  });

  @override
  State<DualModeLyricView> createState() => _DualModeLyricViewState();
}

class _DualModeLyricViewState extends State<DualModeLyricView> {
  late bool _isSyncedMode;
  late bool _showTranslation;
  late bool _showRomanization;
  late bool _enableWordByWord;

  @override
  void initState() {
    super.initState();
    _isSyncedMode = widget.initialSyncedMode ?? widget.lines.isNotEmpty;
    _showTranslation = widget.initialShowTranslation;
    _showRomanization = widget.initialShowRomanization;
    _enableWordByWord = widget.initialEnableWordByWord;
  }

  bool get _hasTranslation =>
      widget.lines.any((line) => line.translation != null && line.translation!.isNotEmpty);

  bool get _hasRomanization =>
      widget.lines.any((line) => line.romanization != null && line.romanization!.isNotEmpty);

  bool get _hasWordByWord => widget.lines.any((line) => line.words.isNotEmpty);

  String get _resolvedUnsyncedText {
    if (widget.unsyncedLyrics != null && widget.unsyncedLyrics!.trim().isNotEmpty) {
      return widget.unsyncedLyrics!.trim();
    }
    if (widget.lines.isNotEmpty) {
      return widget.lines.map((line) => line.text).join('\n');
    }
    return '';
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final activeColor = theme.colorScheme.primary;

    return Column(
      children: [
        Expanded(
          child: AnimatedSwitcher(
            duration: const Duration(milliseconds: 250),
            child: _isSyncedMode
                ? OfficialSyncedLyricsListViewUI(
                    key: const ValueKey('synced_lyrics_view'),
                    lines: widget.lines,
                    currentPosition: widget.currentPosition,
                    onSeek: widget.onSeek,
                    fontSize: widget.fontSize,
                    showTranslation: _showTranslation,
                    showRomanization: _showRomanization,
                    enableWordByWord: _enableWordByWord,
                  )
                : _buildUnsyncedView(context),
          ),
        ),
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
          child: Wrap(
            spacing: 8,
            runSpacing: 8,
            alignment: WrapAlignment.center,
            children: [
              _TogglePillButton(
                icon: _isSyncedMode ? Icons.sync : Icons.notes,
                label: _isSyncedMode ? '滚动歌词' : '纯文本',
                isActive: _isSyncedMode,
                activeColor: activeColor,
                onTap: () {
                  setState(() {
                    _isSyncedMode = !_isSyncedMode;
                  });
                  widget.onModeChanged?.call(_isSyncedMode);
                },
              ),
              if (_isSyncedMode && _hasTranslation)
                _TogglePillButton(
                  icon: Icons.translate,
                  label: '译',
                  isActive: _showTranslation,
                  activeColor: activeColor,
                  onTap: () {
                    setState(() {
                      _showTranslation = !_showTranslation;
                    });
                  },
                ),
              if (_isSyncedMode && _hasRomanization)
                _TogglePillButton(
                  icon: Icons.abc,
                  label: '音',
                  isActive: _showRomanization,
                  activeColor: activeColor,
                  onTap: () {
                    setState(() {
                      _showRomanization = !_showRomanization;
                    });
                  },
                ),
              if (_isSyncedMode && _hasWordByWord)
                _TogglePillButton(
                  icon: Icons.auto_awesome,
                  label: '逐字',
                  isActive: _enableWordByWord,
                  activeColor: activeColor,
                  onTap: () {
                    setState(() {
                      _enableWordByWord = !_enableWordByWord;
                    });
                  },
                ),
            ],
          ),
        ),
      ],
    );
  }

  Widget _buildUnsyncedView(BuildContext context) {
    final text = _resolvedUnsyncedText;
    if (text.isEmpty) {
      return const Center(
        key: ValueKey('unsynced_empty_view'),
        child: Text(
          '暂无歌词',
          style: TextStyle(color: Colors.white54, fontSize: 16),
        ),
      );
    }

    return SingleChildScrollView(
      key: const ValueKey('unsynced_lyrics_view'),
      padding: const EdgeInsets.symmetric(horizontal: 28, vertical: 32),
      child: Center(
        child: SelectableText(
          text,
          textAlign: TextAlign.center,
          style: TextStyle(
            fontSize: widget.fontSize - 2,
            height: 1.8,
            color: Colors.white.withValues(alpha: 0.88),
            fontWeight: FontWeight.w500,
          ),
        ),
      ),
    );
  }
}

class _TogglePillButton extends StatelessWidget {
  final IconData icon;
  final String label;
  final bool isActive;
  final Color activeColor;
  final VoidCallback onTap;

  const _TogglePillButton({
    required this.icon,
    required this.label,
    required this.isActive,
    required this.activeColor,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return Material(
      color: isActive
          ? activeColor.withValues(alpha: 0.22)
          : Colors.white.withValues(alpha: 0.08),
      borderRadius: BorderRadius.circular(20),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(20),
        child: Container(
          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(20),
            border: Border.all(
              color: isActive
                  ? activeColor.withValues(alpha: 0.7)
                  : Colors.white.withValues(alpha: 0.16),
            ),
          ),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              Icon(
                icon,
                size: 15,
                color: isActive ? activeColor : Colors.white70,
              ),
              const SizedBox(width: 5),
              Text(
                label,
                style: TextStyle(
                  fontSize: 12,
                  fontWeight: isActive ? FontWeight.w600 : FontWeight.w400,
                  color: isActive ? activeColor : Colors.white70,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
