import 'dart:ui';
import 'package:flutter/material.dart';

/// Floating desktop lyrics overlay with hover chrome, always-on-top toggle,
/// lock toggle, and compact playback controls.
class DesktopLyricsOverlay extends StatefulWidget {
  final String currentLine;
  final String? nextLine;
  final bool isPlaying;
  final bool isAlwaysOnTop;
  final bool isLocked;
  final double opacity;
  final double fontSize;
  final Color? accentColor;
  final VoidCallback? onPlayPause;
  final VoidCallback? onPrevious;
  final VoidCallback? onNext;
  final VoidCallback? onToggleAlwaysOnTop;
  final VoidCallback? onToggleLock;
  final VoidCallback? onClose;

  const DesktopLyricsOverlay({
    super.key,
    required this.currentLine,
    this.nextLine,
    this.isPlaying = false,
    this.isAlwaysOnTop = true,
    this.isLocked = false,
    this.opacity = 0.92,
    this.fontSize = 22.0,
    this.accentColor,
    this.onPlayPause,
    this.onPrevious,
    this.onNext,
    this.onToggleAlwaysOnTop,
    this.onToggleLock,
    this.onClose,
  });

  @override
  State<DesktopLyricsOverlay> createState() => _DesktopLyricsOverlayState();
}

class _DesktopLyricsOverlayState extends State<DesktopLyricsOverlay> {
  bool _isHovered = false;

  void _handleAction(String name, VoidCallback? callback) {
    if (callback != null) {
      callback();
    } else {
      debugPrint('DesktopLyricsOverlay: $name pressed (no handler attached)');
    }
  }

  @override
  Widget build(BuildContext context) {
    final accent = widget.accentColor ?? const Color(0xFF64D2FF);
    final showChrome = _isHovered && !widget.isLocked;

    return MouseRegion(
      onEnter: (_) => setState(() => _isHovered = true),
      onExit: (_) => setState(() => _isHovered = false),
      child: Opacity(
        opacity: widget.opacity.clamp(0.1, 1.0),
        child: ClipRRect(
          borderRadius: BorderRadius.circular(16.0),
          child: BackdropFilter(
            filter: ImageFilter.blur(
              sigmaX: showChrome ? 18.0 : 8.0,
              sigmaY: showChrome ? 18.0 : 8.0,
            ),
            child: AnimatedContainer(
              duration: const Duration(milliseconds: 180),
              padding: const EdgeInsets.symmetric(
                horizontal: 20.0,
                vertical: 12.0,
              ),
              decoration: BoxDecoration(
                color: Colors.black.withValues(alpha: showChrome ? 0.55 : 0.25),
                borderRadius: BorderRadius.circular(16.0),
                border: Border.all(
                  color: Colors.white.withValues(alpha: showChrome ? 0.22 : 0.08),
                  width: 1.0,
                ),
              ),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  AnimatedOpacity(
                    opacity: _isHovered ? 1.0 : 0.0,
                    duration: const Duration(milliseconds: 150),
                    child: IgnorePointer(
                      ignoring: !_isHovered,
                      child: Padding(
                        padding: const EdgeInsets.only(bottom: 6.0),
                        child: Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            _ChromeIconButton(
                              icon: widget.isAlwaysOnTop
                                  ? Icons.push_pin_rounded
                                  : Icons.push_pin_outlined,
                              tooltip: widget.isAlwaysOnTop
                                  ? 'Always on top: On'
                                  : 'Always on top: Off',
                              color: widget.isAlwaysOnTop
                                  ? accent
                                  : Colors.white70,
                              onPressed: () => _handleAction(
                                'toggleAlwaysOnTop',
                                widget.onToggleAlwaysOnTop,
                              ),
                            ),
                            _ChromeIconButton(
                              icon: widget.isLocked
                                  ? Icons.lock_rounded
                                  : Icons.lock_open_rounded,
                              tooltip: widget.isLocked
                                  ? 'Unlock overlay'
                                  : 'Lock overlay',
                              color: widget.isLocked ? accent : Colors.white70,
                              onPressed: () => _handleAction(
                                'toggleLock',
                                widget.onToggleLock,
                              ),
                            ),
                            if (!widget.isLocked) ...[
                              const SizedBox(width: 8.0),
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
                                onPressed: () => _handleAction(
                                  'playPause',
                                  widget.onPlayPause,
                                ),
                              ),
                              _ChromeIconButton(
                                icon: Icons.skip_next_rounded,
                                tooltip: 'Next',
                                onPressed: () =>
                                    _handleAction('next', widget.onNext),
                              ),
                              const SizedBox(width: 8.0),
                              _ChromeIconButton(
                                icon: Icons.close_rounded,
                                tooltip: 'Close lyrics',
                                onPressed: () =>
                                    _handleAction('close', widget.onClose),
                              ),
                            ],
                          ],
                        ),
                      ),
                    ),
                  ),
                  Text(
                    widget.currentLine,
                    textAlign: TextAlign.center,
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                    style: TextStyle(
                      color: Colors.white,
                      fontSize: widget.fontSize,
                      fontWeight: FontWeight.w600,
                      height: 1.3,
                      shadows: const [
                        Shadow(
                          color: Colors.black54,
                          blurRadius: 8.0,
                          offset: Offset(0, 2),
                        ),
                      ],
                    ),
                  ),
                  if (widget.nextLine != null &&
                      widget.nextLine!.isNotEmpty) ...[
                    const SizedBox(height: 4.0),
                    Text(
                      widget.nextLine!,
                      textAlign: TextAlign.center,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: TextStyle(
                        color: Colors.white.withValues(alpha: 0.65),
                        fontSize: (widget.fontSize * 0.68).clamp(12.0, 18.0),
                        fontWeight: FontWeight.w400,
                        shadows: const [
                          Shadow(
                            color: Colors.black45,
                            blurRadius: 6.0,
                            offset: Offset(0, 1),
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
      ),
    );
  }
}

class _ChromeIconButton extends StatelessWidget {
  final IconData icon;
  final String tooltip;
  final Color color;
  final VoidCallback onPressed;

  const _ChromeIconButton({
    required this.icon,
    required this.tooltip,
    this.color = Colors.white70,
    required this.onPressed,
  });

  @override
  Widget build(BuildContext context) {
    return Tooltip(
      message: tooltip,
      child: InkWell(
        onTap: onPressed,
        borderRadius: BorderRadius.circular(8.0),
        child: Padding(
          padding: const EdgeInsets.all(6.0),
          child: Icon(icon, size: 18.0, color: color),
        ),
      ),
    );
  }
}
