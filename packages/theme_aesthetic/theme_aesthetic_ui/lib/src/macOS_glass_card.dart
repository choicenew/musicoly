import 'dart:ui';
import 'package:flutter/material.dart';
import 'package:theme_aesthetic_protocol/theme_aesthetic_protocol.dart';

/// Translucent macOS frosted glass card container inspired by IINA.
class MacOSGlassCard extends StatelessWidget {
  final Widget child;
  final AestheticTokens tokens;
  final EdgeInsetsGeometry? padding;
  final VoidCallback? onTap;

  const MacOSGlassCard({
    super.key,
    required this.child,
    required this.tokens,
    this.padding,
    this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return ClipRRect(
      borderRadius: BorderRadius.circular(tokens.cardRadius),
      child: BackdropFilter(
        filter: ImageFilter.blur(
          sigmaX: tokens.glassBlurSigma,
          sigmaY: tokens.glassBlurSigma,
        ),
        child: InkWell(
          onTap: onTap,
          borderRadius: BorderRadius.circular(tokens.cardRadius),
          child: Container(
            padding: padding ?? const EdgeInsets.all(16.0),
            decoration: BoxDecoration(
              color: tokens.surfaceColor,
              borderRadius: BorderRadius.circular(tokens.cardRadius),
              border: Border.all(
                color: Colors.white.withValues(alpha: 0.15),
                width: 1.0,
              ),
            ),
            child: child,
          ),
        ),
      ),
    );
  }
}
