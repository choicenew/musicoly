import 'dart:ui';
import 'package:desktop_kit_protocol/desktop_kit_protocol.dart';
import 'package:flutter/material.dart';

/// Compact desktop mini-player window with always-on-top toggle,
/// hover window chrome, and compact playback controls.
class MiniPlayerWindow extends StatefulWidget {
  final String title;
  final String artist;
  final Widget? albumArt;
  final bool isPlaying;
  final double? progress;
  final DesktopWindowState windowState;
  final VoidCallback onPlayPause;
  final VoidCallback onPrevious;
  final VoidCallback onNext;
  final VoidCallback? onToggleAlwaysOnTop;
  final VoidCallback? onExpand;
  final VoidCallback? onClose;

  const MiniPlayerWindow({
    super.key,
    required this.title,
    required this.artist,
    this.albumArt,
    required this.isPlaying,
    this.progress,
    this.windowState = const DesktopWindowState(),
    required this.onPlayPause,
    required this.onPrevious,
    required this.onNext,
    this.onToggleAlwaysOnTop,
    this.onExpand,
    this.onClose,
  });

  @override
  State<MiniPlayerWindow> createState() => _MiniPlayerWindowState();
}

class _MiniPlayerWindowState extends State<MiniPlayerWindow> {
  bool _isHovered = false;

  void _handleOptionalAction(String name, VoidCallback? callback) {
    if (callback != null) {
      callback();
    } else {
      debugPrint('MiniPlayerWindow: $name pressed (no handler attached)');
    }
  }

  @override
  Widget build(BuildContext context) {
    final isAlwaysOnTop = widget.windowState.isAlwaysOnTop;
    final opacity = widget.windowState.windowOpacity.clamp(0.2, 1.0);

    return MouseRegion(
      onEnter: (_) => setState(() => _isHovered = true),
      onExit: (_) => setState(() => _isHovered = false),
      child: Opacity(
        opacity: opacity,
        child: ClipRRect(
          borderRadius: BorderRadius.circular(18.0),
          child: BackdropFilter(
            filter: ImageFilter.blur(sigmaX: 24.0, sigmaY: 24.0),
            child: Container(
              width: 320.0,
              decoration: BoxDecoration(
                color: const Color(0xFF161618).withValues(alpha: 0.78),
                borderRadius: BorderRadius.circular(18.0),
                border: Border.all(
                  color: Colors.white.withValues(alpha: _isHovered ? 0.24 : 0.14),
                  width: 1.0,
                ),
                boxShadow: [
                  BoxShadow(
                    color: Colors.black.withValues(alpha: 0.35),
                    blurRadius: 20.0,
                    offset: const Offset(0, 8),
                  ),
                ],
              ),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Padding(
                    padding: const EdgeInsets.fromLTRB(12.0, 12.0, 12.0, 10.0),
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Row(
                          children: [
                            ClipRRect(
                              borderRadius: BorderRadius.circular(10.0),
                              child: SizedBox(
                                width: 48.0,
                                height: 48.0,
                                child: widget.albumArt ??
                                    Container(
                                      color: Colors.white.withValues(alpha: 0.1),
                                      child: const Icon(
                                        Icons.music_note_rounded,
                                        color: Colors.white70,
                                      ),
                                    ),
                              ),
                            ),
                            const SizedBox(width: 12.0),
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                mainAxisSize: MainAxisSize.min,
                                children: [
                                  Text(
                                    widget.title,
                                    maxLines: 1,
                                    overflow: TextOverflow.ellipsis,
                                    style: const TextStyle(
                                      color: Colors.white,
                                      fontSize: 14.0,
                                      fontWeight: FontWeight.w600,
                                    ),
                                  ),
                                  const SizedBox(height: 2.0),
                                  Text(
                                    widget.artist,
                                    maxLines: 1,
                                    overflow: TextOverflow.ellipsis,
                                    style: TextStyle(
                                      color: Colors.white.withValues(alpha: 0.68),
                                      fontSize: 12.0,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                            AnimatedOpacity(
                              opacity: _isHovered ? 1.0 : 0.0,
                              duration: const Duration(milliseconds: 150),
                              child: IgnorePointer(
                                ignoring: !_isHovered,
                                child: Row(
                                  mainAxisSize: MainAxisSize.min,
                                  children: [
                                    _WindowChromeButton(
                                      icon: isAlwaysOnTop
                                          ? Icons.push_pin_rounded
                                          : Icons.push_pin_outlined,
                                      tooltip: isAlwaysOnTop
                                          ? 'Unpin from top'
                                          : 'Keep on top',
                                      color: isAlwaysOnTop
                                          ? const Color(0xFF64D2FF)
                                          : Colors.white70,
                                      onPressed: () => _handleOptionalAction(
                                        'toggleAlwaysOnTop',
                                        widget.onToggleAlwaysOnTop,
                                      ),
                                    ),
                                    _WindowChromeButton(
                                      icon: Icons.open_in_full_rounded,
                                      tooltip: 'Expand player',
                                      onPressed: () => _handleOptionalAction(
                                        'expand',
                                        widget.onExpand,
                                      ),
                                    ),
                                    _WindowChromeButton(
                                      icon: Icons.close_rounded,
                                      tooltip: 'Close mini player',
                                      onPressed: () => _handleOptionalAction(
                                        'close',
                                        widget.onClose,
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 8.0),
                        Row(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            IconButton(
                              visualDensity: VisualDensity.compact,
                              icon: const Icon(
                                Icons.skip_previous_rounded,
                                color: Colors.white,
                                size: 22.0,
                              ),
                              onPressed: widget.onPrevious,
                            ),
                            const SizedBox(width: 8.0),
                            Container(
                              decoration: BoxDecoration(
                                color: Colors.white.withValues(alpha: 0.16),
                                shape: BoxShape.circle,
                              ),
                              child: IconButton(
                                visualDensity: VisualDensity.compact,
                                icon: Icon(
                                  widget.isPlaying
                                      ? Icons.pause_rounded
                                      : Icons.play_arrow_rounded,
                                  color: Colors.white,
                                  size: 24.0,
                                ),
                                onPressed: widget.onPlayPause,
                              ),
                            ),
                            const SizedBox(width: 8.0),
                            IconButton(
                              visualDensity: VisualDensity.compact,
                              icon: const Icon(
                                Icons.skip_next_rounded,
                                color: Colors.white,
                                size: 22.0,
                              ),
                              onPressed: widget.onNext,
                            ),
                          ],
                        ),
                      ],
                    ),
                  ),
                  if (widget.progress != null)
                    LinearProgressIndicator(
                      value: widget.progress!.clamp(0.0, 1.0),
                      minHeight: 2.5,
                      backgroundColor: Colors.white.withValues(alpha: 0.1),
                      valueColor: const AlwaysStoppedAnimation<Color>(
                        Color(0xFF64D2FF),
                      ),
                    ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _WindowChromeButton extends StatelessWidget {
  final IconData icon;
  final String tooltip;
  final Color color;
  final VoidCallback onPressed;

  const _WindowChromeButton({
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
        borderRadius: BorderRadius.circular(6.0),
        child: Padding(
          padding: const EdgeInsets.all(4.0),
          child: Icon(icon, size: 16.0, color: color),
        ),
      ),
    );
  }
}
