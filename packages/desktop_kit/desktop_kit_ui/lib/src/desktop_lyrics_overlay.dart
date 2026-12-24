import 'dart:ui';

import 'package:flutter/material.dart';

/// Floating desktop lyrics overlay with a translucent frosted glass bar,
/// high-contrast lyric + optional translation lines, and a hover toolbar
/// supporting pin-on-top, click-through lock, font scaling (A-/A+), opacity
/// adjustment, text alignment toggle, playback controls, and close.
class DesktopLyricsOverlay extends StatefulWidget {
  final String currentLine;
  final String? translationLine;
  final String? nextLine;
  final bool isPlaying;
  final bool isAlwaysOnTop;
  final bool isLocked;
  final double opacity;
  final double fontSize;
  final TextAlign? textAlign;
  final Color? accentColor;
  final VoidCallback? onPlayPause;
  final VoidCallback? onPrevious;
  final VoidCallback? onNext;
  final VoidCallback? onToggleAlwaysOnTop;
  final VoidCallback? onToggleLock;
  final VoidCallback? onClose;
  final ValueChanged<double>? onOpacityChanged;
  final ValueChanged<double>? onFontSizeChanged;
  final ValueChanged<TextAlign>? onTextAlignChanged;

  const DesktopLyricsOverlay({
    super.key,
    required this.currentLine,
    this.translationLine,
    this.nextLine,
    this.isPlaying = false,
    this.isAlwaysOnTop = true,
    this.isLocked = false,
    this.opacity = 0.92,
    this.fontSize = 22.0,
    this.textAlign,
    this.accentColor,
    this.onPlayPause,
    this.onPrevious,
    this.onNext,
    this.onToggleAlwaysOnTop,
    this.onToggleLock,
    this.onClose,
    this.onOpacityChanged,
    this.onFontSizeChanged,
    this.onTextAlignChanged,
  });

  @override
  State<DesktopLyricsOverlay> createState() => _DesktopLyricsOverlayState();
}

class _DesktopLyricsOverlayState extends State<DesktopLyricsOverlay> {
  static const double _minFontSize = 14.0;
  static const double _maxFontSize = 36.0;
  static const double _fontStep = 2.0;
  static const double _minOpacity = 0.15;
  static const double _maxOpacity = 1.0;

  bool _isHovered = false;
  late double _opacity;
  late double _fontSize;
  late TextAlign _textAlign;
  late bool _isLocked;
  late bool _isAlwaysOnTop;

  @override
  void initState() {
    super.initState();
    _opacity = widget.opacity.clamp(_minOpacity, _maxOpacity);
    _fontSize = widget.fontSize.clamp(_minFontSize, _maxFontSize);
    _textAlign = widget.textAlign ?? TextAlign.center;
    _isLocked = widget.isLocked;
    _isAlwaysOnTop = widget.isAlwaysOnTop;
  }

  @override
  void didUpdateWidget(covariant DesktopLyricsOverlay oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.opacity != widget.opacity) {
      _opacity = widget.opacity.clamp(_minOpacity, _maxOpacity);
    }
    if (oldWidget.fontSize != widget.fontSize) {
      _fontSize = widget.fontSize.clamp(_minFontSize, _maxFontSize);
    }
    if (oldWidget.textAlign != widget.textAlign && widget.textAlign != null) {
      _textAlign = widget.textAlign!;
    }
    if (oldWidget.isLocked != widget.isLocked) {
      _isLocked = widget.isLocked;
    }
    if (oldWidget.isAlwaysOnTop != widget.isAlwaysOnTop) {
      _isAlwaysOnTop = widget.isAlwaysOnTop;
    }
  }

  void _handleAction(String name, VoidCallback? callback) {
    if (callback != null) {
      callback();
    } else {
      debugPrint('DesktopLyricsOverlay: $name pressed (no handler attached)');
    }
  }

  void _toggleAlwaysOnTop() {
    setState(() => _isAlwaysOnTop = !_isAlwaysOnTop);
    _handleAction('toggleAlwaysOnTop', widget.onToggleAlwaysOnTop);
  }

  void _toggleLock() {
    setState(() => _isLocked = !_isLocked);
    _handleAction('toggleLock', widget.onToggleLock);
  }

  void _changeFontSize(double delta) {
    final next = (_fontSize + delta).clamp(_minFontSize, _maxFontSize);
    if (next == _fontSize) return;
    setState(() => _fontSize = next);
    if (widget.onFontSizeChanged != null) {
      widget.onFontSizeChanged!(next);
    } else {
      debugPrint('DesktopLyricsOverlay: fontSize set to ${next.round()}px');
    }
  }

  void _changeOpacity(double value) {
    final next = value.clamp(_minOpacity, _maxOpacity);
    setState(() => _opacity = next);
    if (widget.onOpacityChanged != null) {
      widget.onOpacityChanged!(next);
    } else {
      debugPrint(
        'DesktopLyricsOverlay: opacity set to ${(next * 100).round()}%',
      );
    }
  }

  void _cycleAlignment() {
    final next = switch (_textAlign) {
      TextAlign.left => TextAlign.center,
      TextAlign.center => TextAlign.right,
      _ => TextAlign.left,
    };
    setState(() => _textAlign = next);
    if (widget.onTextAlignChanged != null) {
      widget.onTextAlignChanged!(next);
    } else {
      debugPrint('DesktopLyricsOverlay: alignment changed to ${next.name}');
    }
  }

  IconData _alignmentIcon(TextAlign align) {
    return switch (align) {
      TextAlign.left => Icons.format_align_left_rounded,
      TextAlign.right => Icons.format_align_right_rounded,
      _ => Icons.format_align_center_rounded,
    };
  }

  String _alignmentTooltip(TextAlign align) {
    return switch (align) {
      TextAlign.left => 'Align: Left',
      TextAlign.right => 'Align: Right',
      _ => 'Align: Center',
    };
  }

  CrossAxisAlignment _crossAxisForAlign(TextAlign align) {
    return switch (align) {
      TextAlign.left => CrossAxisAlignment.start,
      TextAlign.right => CrossAxisAlignment.end,
      _ => CrossAxisAlignment.center,
    };
  }

  @override
  Widget build(BuildContext context) {
    final accent = widget.accentColor ?? const Color(0xFF64D2FF);
    final showFullChrome = _isHovered && !_isLocked;
    final hasTranslation =
        widget.translationLine != null && widget.translationLine!.isNotEmpty;
    final hasNextLine = widget.nextLine != null && widget.nextLine!.isNotEmpty;

    return MouseRegion(
      onEnter: (_) => setState(() => _isHovered = true),
      onExit: (_) => setState(() => _isHovered = false),
      child: Opacity(
        opacity: _opacity,
        child: DecoratedBox(
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(18.0),
            boxShadow: showFullChrome
                ? [
                    BoxShadow(
                      color: Colors.black.withValues(alpha: 0.36),
                      blurRadius: 24.0,
                      offset: const Offset(0, 10),
                    ),
                  ]
                : null,
          ),
          child: ClipRRect(
            borderRadius: BorderRadius.circular(18.0),
            child: BackdropFilter(
              filter: ImageFilter.blur(
                sigmaX: showFullChrome ? 20.0 : 10.0,
                sigmaY: showFullChrome ? 20.0 : 10.0,
              ),
              child: AnimatedContainer(
                duration: const Duration(milliseconds: 180),
                curve: Curves.easeOutCubic,
                padding: EdgeInsets.symmetric(
                  horizontal: 24.0,
                  vertical: showFullChrome ? 12.0 : 14.0,
                ),
                decoration: BoxDecoration(
                  gradient: LinearGradient(
                    begin: Alignment.topCenter,
                    end: Alignment.bottomCenter,
                    colors: [
                      const Color(0xFF1C1C22).withValues(
                        alpha: showFullChrome ? 0.72 : 0.34,
                      ),
                      const Color(0xFF0E0E12).withValues(
                        alpha: showFullChrome ? 0.80 : 0.42,
                      ),
                    ],
                  ),
                  borderRadius: BorderRadius.circular(18.0),
                  border: Border.all(
                    color: Colors.white.withValues(
                      alpha: showFullChrome ? 0.22 : 0.10,
                    ),
                    width: 1.0,
                  ),
                ),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    _buildHoverToolbar(accent, showFullChrome),
                    Column(
                      mainAxisSize: MainAxisSize.min,
                      crossAxisAlignment: _crossAxisForAlign(_textAlign),
                      children: [
                        Text(
                          widget.currentLine,
                          textAlign: _textAlign,
                          maxLines: 2,
                          overflow: TextOverflow.ellipsis,
                          style: TextStyle(
                            color: Colors.white,
                            fontSize: _fontSize,
                            fontWeight: FontWeight.w700,
                            letterSpacing: 0.2,
                            height: 1.28,
                            shadows: const [
                              Shadow(
                                color: Colors.black87,
                                blurRadius: 10.0,
                                offset: Offset(0, 2),
                              ),
                              Shadow(
                                color: Colors.black54,
                                blurRadius: 3.0,
                                offset: Offset(0, 1),
                              ),
                            ],
                          ),
                        ),
                        if (hasTranslation) ...[
                          const SizedBox(height: 5.0),
                          Text(
                            widget.translationLine!,
                            textAlign: _textAlign,
                            maxLines: 2,
                            overflow: TextOverflow.ellipsis,
                            style: TextStyle(
                              color: Color.lerp(Colors.white, accent, 0.28)
                                  ?.withValues(alpha: 0.90),
                              fontSize: (_fontSize * 0.66).clamp(12.0, 20.0),
                              fontWeight: FontWeight.w500,
                              height: 1.25,
                              shadows: const [
                                Shadow(
                                  color: Colors.black87,
                                  blurRadius: 8.0,
                                  offset: Offset(0, 1),
                                ),
                              ],
                            ),
                          ),
                        ],
                        if (hasNextLine) ...[
                          const SizedBox(height: 4.0),
                          Text(
                            widget.nextLine!,
                            textAlign: _textAlign,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: TextStyle(
                              color: Colors.white.withValues(alpha: 0.56),
                              fontSize: (_fontSize * 0.60).clamp(11.0, 17.0),
                              fontWeight: FontWeight.w400,
                              shadows: const [
                                Shadow(
                                  color: Colors.black54,
                                  blurRadius: 6.0,
                                  offset: Offset(0, 1),
                                ),
                              ],
                            ),
                          ),
                        ],
                      ],
                    ),
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildHoverToolbar(Color accent, bool showFullChrome) {
    return AnimatedSize(
      duration: const Duration(milliseconds: 160),
      curve: Curves.easeOutCubic,
      alignment: Alignment.topCenter,
      child: _isHovered
          ? Padding(
              padding: const EdgeInsets.only(bottom: 10.0),
              child: Center(
                child: Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 8.0,
                    vertical: 3.0,
                  ),
                  decoration: BoxDecoration(
                    color: Colors.black.withValues(alpha: 0.42),
                    borderRadius: BorderRadius.circular(999.0),
                    border: Border.all(
                      color: Colors.white.withValues(alpha: 0.14),
                      width: 0.8,
                    ),
                  ),
                  child: SingleChildScrollView(
                    scrollDirection: Axis.horizontal,
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        _ChromeIconButton(
                          icon: _isLocked
                              ? Icons.lock_rounded
                              : Icons.lock_open_rounded,
                          tooltip: _isLocked
                              ? 'Unlock click-through'
                              : 'Lock click-through',
                          color: _isLocked ? accent : Colors.white70,
                          onPressed: _toggleLock,
                        ),
                        if (_isLocked)
                          Padding(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 6.0,
                            ),
                            child: Text(
                              'Locked · Click-through',
                              style: TextStyle(
                                color: Colors.white.withValues(alpha: 0.72),
                                fontSize: 11.0,
                                fontWeight: FontWeight.w500,
                              ),
                            ),
                          ),
                        if (showFullChrome) ...[
                          _ChromeIconButton(
                            icon: _isAlwaysOnTop
                                ? Icons.push_pin_rounded
                                : Icons.push_pin_outlined,
                            tooltip: _isAlwaysOnTop
                                ? 'Always on top: On'
                                : 'Always on top: Off',
                            color: _isAlwaysOnTop ? accent : Colors.white70,
                            onPressed: _toggleAlwaysOnTop,
                          ),
                          const _ToolbarDivider(),
                          _ChromeTextButton(
                            label: 'A-',
                            tooltip: 'Decrease font size',
                            enabled: _fontSize > _minFontSize,
                            onPressed: () => _changeFontSize(-_fontStep),
                          ),
                          Padding(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 2.0,
                            ),
                            child: Text(
                              '${_fontSize.round()}',
                              style: TextStyle(
                                color: Colors.white.withValues(alpha: 0.72),
                                fontSize: 11.0,
                                fontWeight: FontWeight.w600,
                                fontFeatures: const [
                                  FontFeature.tabularFigures(),
                                ],
                              ),
                            ),
                          ),
                          _ChromeTextButton(
                            label: 'A+',
                            tooltip: 'Increase font size',
                            enabled: _fontSize < _maxFontSize,
                            onPressed: () => _changeFontSize(_fontStep),
                          ),
                          const _ToolbarDivider(),
                          Tooltip(
                            message:
                                'Opacity: ${(_opacity * 100).round()}%',
                            child: Row(
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                Icon(
                                  Icons.opacity_rounded,
                                  size: 14.0,
                                  color: Colors.white.withValues(alpha: 0.72),
                                ),
                                SizedBox(
                                  width: 68.0,
                                  height: 24.0,
                                  child: SliderTheme(
                                    data: SliderThemeData(
                                      trackHeight: 2.0,
                                      activeTrackColor: accent,
                                      inactiveTrackColor: Colors.white
                                          .withValues(alpha: 0.22),
                                      thumbColor: Colors.white,
                                      thumbShape: const RoundSliderThumbShape(
                                        enabledThumbRadius: 5.0,
                                      ),
                                      overlayShape:
                                          const RoundSliderOverlayShape(
                                        overlayRadius: 10.0,
                                      ),
                                      overlayColor: accent.withValues(
                                        alpha: 0.24,
                                      ),
                                    ),
                                    child: Slider(
                                      value: _opacity,
                                      min: _minOpacity,
                                      max: _maxOpacity,
                                      onChanged: _changeOpacity,
                                    ),
                                  ),
                                ),
                              ],
                            ),
                          ),
                          const _ToolbarDivider(),
                          _ChromeIconButton(
                            icon: _alignmentIcon(_textAlign),
                            tooltip: _alignmentTooltip(_textAlign),
                            onPressed: _cycleAlignment,
                          ),
                          const _ToolbarDivider(),
                          _ChromeIconButton(
                            icon: Icons.skip_previous_rounded,
                            tooltip: 'Previous',
                            onPressed: () =>
                                _handleAction('previous', widget.onPrevious),
                          ),
                          _ChromeIconButton(
                            icon: widget.isPlaying
                                ? Icons.pause_rounded
                                : Icons.play_arrow_rounded,
                            tooltip: widget.isPlaying ? 'Pause' : 'Play',
                            color: Colors.white,
                            onPressed: () =>
                                _handleAction('playPause', widget.onPlayPause),
                          ),
                          _ChromeIconButton(
                            icon: Icons.skip_next_rounded,
                            tooltip: 'Next',
                            onPressed: () =>
                                _handleAction('next', widget.onNext),
                          ),
                          const _ToolbarDivider(),
                          _ChromeIconButton(
                            icon: Icons.close_rounded,
                            tooltip: 'Close lyrics',
                            hoverColor: const Color(0xFFFF5E5E),
                            onPressed: () =>
                                _handleAction('close', widget.onClose),
                          ),
                        ],
                      ],
                    ),
                  ),
                ),
              ),
            )
          : const SizedBox.shrink(),
    );
  }
}

class _ToolbarDivider extends StatelessWidget {
  const _ToolbarDivider();

  @override
  Widget build(BuildContext context) {
    return Container(
      width: 1.0,
      height: 14.0,
      margin: const EdgeInsets.symmetric(horizontal: 5.0),
      color: Colors.white.withValues(alpha: 0.16),
    );
  }
}

class _ChromeIconButton extends StatefulWidget {
  final IconData icon;
  final String tooltip;
  final Color color;
  final Color? hoverColor;
  final VoidCallback onPressed;

  const _ChromeIconButton({
    required this.icon,
    required this.tooltip,
    this.color = Colors.white70,
    this.hoverColor,
    required this.onPressed,
  });

  @override
  State<_ChromeIconButton> createState() => _ChromeIconButtonState();
}

class _ChromeIconButtonState extends State<_ChromeIconButton> {
  bool _hovered = false;

  @override
  Widget build(BuildContext context) {
    final activeColor =
        _hovered ? (widget.hoverColor ?? Colors.white) : widget.color;
    return Tooltip(
      message: widget.tooltip,
      child: MouseRegion(
        onEnter: (_) => setState(() => _hovered = true),
        onExit: (_) => setState(() => _hovered = false),
        child: Material(
          color: Colors.transparent,
          child: InkWell(
            onTap: widget.onPressed,
            borderRadius: BorderRadius.circular(999.0),
            child: AnimatedContainer(
              duration: const Duration(milliseconds: 120),
              padding: const EdgeInsets.all(5.0),
              decoration: BoxDecoration(
                color: _hovered
                    ? Colors.white.withValues(alpha: 0.14)
                    : Colors.transparent,
                shape: BoxShape.circle,
              ),
              child: Icon(widget.icon, size: 16.0, color: activeColor),
            ),
          ),
        ),
      ),
    );
  }
}

class _ChromeTextButton extends StatefulWidget {
  final String label;
  final String tooltip;
  final bool enabled;
  final VoidCallback onPressed;

  const _ChromeTextButton({
    required this.label,
    required this.tooltip,
    required this.enabled,
    required this.onPressed,
  });

  @override
  State<_ChromeTextButton> createState() => _ChromeTextButtonState();
}

class _ChromeTextButtonState extends State<_ChromeTextButton> {
  bool _hovered = false;

  @override
  Widget build(BuildContext context) {
    final color = !widget.enabled
        ? Colors.white.withValues(alpha: 0.28)
        : (_hovered ? Colors.white : Colors.white.withValues(alpha: 0.82));
    return Tooltip(
      message: widget.tooltip,
      child: MouseRegion(
        onEnter: (_) => setState(() => _hovered = true),
        onExit: (_) => setState(() => _hovered = false),
        child: Material(
          color: Colors.transparent,
          child: InkWell(
            onTap: widget.enabled ? widget.onPressed : null,
            borderRadius: BorderRadius.circular(6.0),
            child: AnimatedContainer(
              duration: const Duration(milliseconds: 120),
              padding: const EdgeInsets.symmetric(
                horizontal: 5.0,
                vertical: 3.0,
              ),
              decoration: BoxDecoration(
                color: _hovered && widget.enabled
                    ? Colors.white.withValues(alpha: 0.14)
                    : Colors.transparent,
                borderRadius: BorderRadius.circular(6.0),
              ),
              child: Text(
                widget.label,
                style: TextStyle(
                  color: color,
                  fontSize: 12.0,
                  fontWeight: FontWeight.w700,
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
