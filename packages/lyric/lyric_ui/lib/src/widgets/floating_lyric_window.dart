import 'package:flutter/material.dart';

/// 桌面端系统级置顶悬浮歌词小窗组件 (Floating Lyric Window UI)
class FloatingLyricWindowUI extends StatefulWidget {
  final String currentLyricText;
  final String? currentTranslation;
  final String? currentRomanization;
  final bool isLocked;
  final VoidCallback onToggleLock;
  final VoidCallback onClose;
  final VoidCallback? onPrevious;
  final VoidCallback? onTogglePlay;
  final VoidCallback? onNext;
  final bool isPlaying;
  final double fontSize;

  const FloatingLyricWindowUI({
    super.key,
    required this.currentLyricText,
    this.currentTranslation,
    this.currentRomanization,
    required this.isLocked,
    required this.onToggleLock,
    required this.onClose,
    this.onPrevious,
    this.onTogglePlay,
    this.onNext,
    this.isPlaying = false,
    this.fontSize = 24.0,
  });

  @override
  State<FloatingLyricWindowUI> createState() => _FloatingLyricWindowUIState();
}

class _FloatingLyricWindowUIState extends State<FloatingLyricWindowUI> {
  bool _isHovered = false;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final showChrome = !widget.isLocked && _isHovered;

    return MouseRegion(
      cursor: widget.isLocked ? SystemMouseCursors.basic : SystemMouseCursors.move,
      onEnter: (_) => setState(() => _isHovered = true),
      onExit: (_) => setState(() => _isHovered = false),
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 200),
        curve: Curves.easeOut,
        decoration: BoxDecoration(
          color: widget.isLocked
              ? Colors.transparent
              : (_isHovered ? Colors.black.withValues(alpha: 0.62) : Colors.black.withValues(alpha: 0.35)),
          borderRadius: BorderRadius.circular(14),
          border: widget.isLocked
              ? null
              : Border.all(
                  color: Colors.white.withValues(alpha: _isHovered ? 0.18 : 0.08),
                ),
          boxShadow: widget.isLocked
              ? const []
              : [
                  BoxShadow(
                    color: Colors.black.withValues(alpha: _isHovered ? 0.35 : 0.18),
                    blurRadius: 16,
                    offset: const Offset(0, 6),
                  ),
                ],
        ),
        child: Material(
          color: Colors.transparent,
          child: Stack(
            children: [
              // 歌词正文显示区
              Center(
                child: Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 24.0, vertical: 14.0),
                  child: AnimatedSwitcher(
                    duration: const Duration(milliseconds: 220),
                    child: Column(
                      key: ValueKey('${widget.currentLyricText}_${widget.currentTranslation ?? ''}'),
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        if (widget.currentRomanization != null && widget.currentRomanization!.isNotEmpty) ...[
                          Text(
                            widget.currentRomanization!,
                            textAlign: TextAlign.center,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: TextStyle(
                              fontSize: (widget.fontSize - 10).clamp(11.0, 18.0),
                              fontWeight: FontWeight.w400,
                              color: Colors.white.withValues(alpha: 0.78),
                              shadows: [
                                Shadow(
                                  color: Colors.black.withValues(alpha: 0.8),
                                  blurRadius: 4,
                                  offset: const Offset(1, 1),
                                ),
                              ],
                            ),
                          ),
                          const SizedBox(height: 2),
                        ],
                        Text(
                          widget.currentLyricText.isNotEmpty ? widget.currentLyricText : '... Musicoly ...',
                          textAlign: TextAlign.center,
                          maxLines: 2,
                          overflow: TextOverflow.ellipsis,
                          style: TextStyle(
                            fontSize: widget.fontSize,
                            fontWeight: FontWeight.bold,
                            color: theme.colorScheme.primary,
                            shadows: [
                              Shadow(
                                color: Colors.black.withValues(alpha: 0.85),
                                blurRadius: 6,
                                offset: const Offset(1, 1),
                              ),
                            ],
                          ),
                        ),
                        if (widget.currentTranslation != null && widget.currentTranslation!.isNotEmpty) ...[
                          const SizedBox(height: 4),
                          Text(
                            widget.currentTranslation!,
                            textAlign: TextAlign.center,
                            maxLines: 2,
                            overflow: TextOverflow.ellipsis,
                            style: TextStyle(
                              fontSize: (widget.fontSize - 8).clamp(12.0, 20.0),
                              fontWeight: FontWeight.w500,
                              color: Colors.white.withValues(alpha: 0.92),
                              shadows: [
                                Shadow(
                                  color: Colors.black.withValues(alpha: 0.8),
                                  blurRadius: 4,
                                  offset: const Offset(1, 1),
                                ),
                              ],
                            ),
                          ),
                        ],
                      ],
                    ),
                  ),
                ),
              ),

              // 悬浮窗控制栏 (未锁定时悬停显示)
              if (!widget.isLocked)
                Positioned(
                  top: 4,
                  right: 4,
                  child: AnimatedOpacity(
                    opacity: showChrome ? 1.0 : 0.45,
                    duration: const Duration(milliseconds: 180),
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        if (widget.onPrevious != null)
                          IconButton(
                            icon: const Icon(Icons.skip_previous, size: 18, color: Colors.white70),
                            tooltip: '上一首',
                            onPressed: widget.onPrevious,
                            visualDensity: VisualDensity.compact,
                          ),
                        if (widget.onTogglePlay != null)
                          IconButton(
                            icon: Icon(
                              widget.isPlaying ? Icons.pause : Icons.play_arrow,
                              size: 18,
                              color: Colors.white70,
                            ),
                            tooltip: widget.isPlaying ? '暂停' : '播放',
                            onPressed: widget.onTogglePlay,
                            visualDensity: VisualDensity.compact,
                          ),
                        if (widget.onNext != null)
                          IconButton(
                            icon: const Icon(Icons.skip_next, size: 18, color: Colors.white70),
                            tooltip: '下一首',
                            onPressed: widget.onNext,
                            visualDensity: VisualDensity.compact,
                          ),
                        IconButton(
                          icon: const Icon(Icons.push_pin, size: 18, color: Colors.white70),
                          tooltip: '锁定窗口 (鼠标穿透)',
                          onPressed: widget.onToggleLock,
                          visualDensity: VisualDensity.compact,
                        ),
                        IconButton(
                          icon: const Icon(Icons.close, size: 18, color: Colors.white70),
                          tooltip: '关闭悬浮歌词',
                          onPressed: widget.onClose,
                          visualDensity: VisualDensity.compact,
                        ),
                      ],
                    ),
                  ),
                ),
            ],
          ),
        ),
      ),
    );
  }
}
