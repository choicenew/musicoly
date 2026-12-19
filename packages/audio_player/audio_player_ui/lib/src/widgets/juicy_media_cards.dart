import 'package:flutter/material.dart';

/// Juicy hover & press scale wrapper ported from Harmonoid's ScaleOnHover.
class JuicyScaleOnHover extends StatefulWidget {
  final Widget child;
  final double hoverScale;
  final double pressScale;
  final Duration duration;
  final Curve curve;

  const JuicyScaleOnHover({
    super.key,
    required this.child,
    this.hoverScale = 1.05,
    this.pressScale = 0.97,
    this.duration = const Duration(milliseconds: 160),
    this.curve = Curves.easeOutCubic,
  });

  @override
  State<JuicyScaleOnHover> createState() => _JuicyScaleOnHoverState();
}

class _JuicyScaleOnHoverState extends State<JuicyScaleOnHover> {
  bool _isHovered = false;
  bool _isPressed = false;

  double get _scale {
    if (_isPressed) return widget.pressScale;
    if (_isHovered) return widget.hoverScale;
    return 1.0;
  }

  @override
  Widget build(BuildContext context) {
    return MouseRegion(
      onEnter: (_) => setState(() => _isHovered = true),
      onExit: (_) => setState(() {
        _isHovered = false;
        _isPressed = false;
      }),
      child: GestureDetector(
        behavior: HitTestBehavior.translucent,
        onTapDown: (_) => setState(() => _isPressed = true),
        onTapUp: (_) => setState(() => _isPressed = false),
        onTapCancel: () => setState(() => _isPressed = false),
        child: AnimatedScale(
          scale: _scale,
          duration: widget.duration,
          curve: widget.curve,
          child: widget.child,
        ),
      ),
    );
  }
}

/// Juicy animated album card ported from Harmonoid's AlbumItem.
class JuicyAlbumCard extends StatefulWidget {
  final String title;
  final String? subtitle;
  final ImageProvider? coverImage;
  final Widget? placeholder;
  final double width;
  final double height;
  final bool outlined;
  final Object? heroTag;
  final VoidCallback? onTap;
  final VoidCallback? onPlayTap;
  final VoidCallback? onSecondaryTap;

  const JuicyAlbumCard({
    super.key,
    required this.title,
    this.subtitle,
    this.coverImage,
    this.placeholder,
    this.width = 168.0,
    this.height = 224.0,
    this.outlined = false,
    this.heroTag,
    this.onTap,
    this.onPlayTap,
    this.onSecondaryTap,
  });

  @override
  State<JuicyAlbumCard> createState() => _JuicyAlbumCardState();
}

class _JuicyAlbumCardState extends State<JuicyAlbumCard> {
  bool _isHovered = false;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;
    final cardColor =
        widget.outlined ? Colors.transparent : theme.cardTheme.color;
    final elevation = widget.outlined ? 0.0 : (theme.cardTheme.elevation ?? 1.0);
    final shape = widget.outlined
        ? RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(12),
            side: BorderSide(color: colorScheme.outlineVariant, width: 1.0),
          )
        : RoundedRectangleBorder(borderRadius: BorderRadius.circular(12));

    Widget artwork = SizedBox(
      width: widget.width,
      height: widget.width,
      child: Stack(
        fit: StackFit.expand,
        children: [
          JuicyScaleOnHover(
            child: widget.coverImage != null
                ? Image(
                    width: widget.width,
                    height: widget.width,
                    fit: BoxFit.cover,
                    image: widget.coverImage!,
                    gaplessPlayback: true,
                  )
                : (widget.placeholder ??
                    Container(
                      color: colorScheme.surfaceContainerHighest,
                      child: Icon(
                        Icons.album_rounded,
                        size: widget.width * 0.35,
                        color: colorScheme.onSurfaceVariant,
                      ),
                    )),
          ),
          if (widget.onPlayTap != null)
            Positioned(
              right: 8,
              bottom: 8,
              child: AnimatedOpacity(
                opacity: _isHovered ? 1.0 : 0.0,
                duration: const Duration(milliseconds: 160),
                child: AnimatedScale(
                  scale: _isHovered ? 1.0 : 0.85,
                  duration: const Duration(milliseconds: 160),
                  curve: Curves.easeOutBack,
                  child: FloatingActionButton.small(
                    heroTag: null,
                    onPressed: () {
                      debugPrint(
                        '[JuicyAlbumCard] Play tapped: ${widget.title}',
                      );
                      widget.onPlayTap?.call();
                    },
                    child: const Icon(Icons.play_arrow_rounded),
                  ),
                ),
              ),
            ),
        ],
      ),
    );

    if (widget.heroTag != null) {
      artwork = Hero(tag: widget.heroTag!, child: artwork);
    }

    return MouseRegion(
      onEnter: (_) => setState(() => _isHovered = true),
      onExit: (_) => setState(() => _isHovered = false),
      child: GestureDetector(
        onSecondaryTap: widget.onSecondaryTap,
        child: Card(
          margin: EdgeInsets.zero,
          color: cardColor,
          elevation: elevation,
          shape: shape,
          clipBehavior: Clip.antiAlias,
          child: InkWell(
            onTap: widget.onTap,
            child: SizedBox(
              width: widget.width,
              height: widget.height,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  artwork,
                  Expanded(
                    child: Container(
                      width: widget.width,
                      alignment: Alignment.centerLeft,
                      padding: const EdgeInsets.symmetric(horizontal: 10.0),
                      child: Column(
                        mainAxisSize: MainAxisSize.max,
                        mainAxisAlignment: MainAxisAlignment.center,
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            widget.title,
                            style: theme.textTheme.titleSmall,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                          ),
                          if (widget.subtitle != null &&
                              widget.subtitle!.isNotEmpty)
                            Text(
                              widget.subtitle!,
                              style: theme.textTheme.bodySmall?.copyWith(
                                color: colorScheme.onSurfaceVariant,
                              ),
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                            ),
                        ],
                      ),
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

/// Juicy animated track card ported from Harmonoid's TrackGridItem.
class JuicyTrackCard extends StatelessWidget {
  final String title;
  final String? subtitle;
  final ImageProvider? coverImage;
  final Widget? placeholder;
  final double height;
  final bool isPlaying;
  final bool isSelected;
  final bool showSelection;
  final ValueChanged<bool>? onSelectedChanged;
  final VoidCallback? onTap;
  final Widget? trailing;

  const JuicyTrackCard({
    super.key,
    required this.title,
    this.subtitle,
    this.coverImage,
    this.placeholder,
    this.height = 68.0,
    this.isPlaying = false,
    this.isSelected = false,
    this.showSelection = false,
    this.onSelectedChanged,
    this.onTap,
    this.trailing,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;

    return Card(
      margin: EdgeInsets.zero,
      elevation: isPlaying ? 2.0 : 0.0,
      color: isSelected
          ? colorScheme.primaryContainer.withValues(alpha: 0.45)
          : isPlaying
              ? colorScheme.surfaceContainerHigh
              : colorScheme.surfaceContainerLow,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(10),
        side: isPlaying
            ? BorderSide(color: colorScheme.primary, width: 1.0)
            : BorderSide.none,
      ),
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: onTap,
        child: SizedBox(
          height: height,
          child: Row(
            children: [
              SizedBox(
                width: height,
                height: height,
                child: Stack(
                  fit: StackFit.expand,
                  children: [
                    JuicyScaleOnHover(
                      hoverScale: 1.06,
                      child: coverImage != null
                          ? Image(
                              width: height,
                              height: height,
                              fit: BoxFit.cover,
                              image: coverImage!,
                              gaplessPlayback: true,
                            )
                          : (placeholder ??
                              Container(
                                color: colorScheme.surfaceContainerHighest,
                                child: Icon(
                                  Icons.music_note_rounded,
                                  color: colorScheme.onSurfaceVariant,
                                ),
                              )),
                    ),
                    if (isPlaying)
                      Container(
                        color: Colors.black45,
                        alignment: Alignment.center,
                        child: Icon(
                          Icons.graphic_eq_rounded,
                          color: colorScheme.primary,
                        ),
                      ),
                  ],
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      title,
                      style: theme.textTheme.titleSmall?.copyWith(
                        color: isPlaying ? colorScheme.primary : null,
                        fontWeight:
                            isPlaying ? FontWeight.w600 : FontWeight.w500,
                      ),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                    ),
                    if (subtitle != null && subtitle!.isNotEmpty)
                      Text(
                        subtitle!,
                        style: theme.textTheme.bodySmall?.copyWith(
                          color: colorScheme.onSurfaceVariant,
                        ),
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                      ),
                  ],
                ),
              ),
              if (showSelection && onSelectedChanged != null)
                Checkbox(
                  value: isSelected,
                  onChanged: (value) {
                    if (value != null) {
                      debugPrint(
                        '[JuicyTrackCard] Selection changed ($title): $value',
                      );
                      onSelectedChanged!(value);
                    }
                  },
                ),
              if (trailing != null) trailing!,
              const SizedBox(width: 4),
            ],
          ),
        ),
      ),
    );
  }
}
