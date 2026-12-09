import 'package:flutter/material.dart';

/// Button with spring physics scale gesture feedback inspired by Harmonoid.
class JuicySpringButton extends StatefulWidget {
  final Widget child;
  final VoidCallback onTap;

  const JuicySpringButton({
    super.key,
    required this.child,
    required this.onTap,
  });

  @override
  State<JuicySpringButton> createState() => _JuicySpringButtonState();
}

class _JuicySpringButtonState extends State<JuicySpringButton>
    with SingleTickerProviderStateMixin {
  late AnimationController _controller;
  late Animation<double> _scaleAnimation;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 150),
    );
    _scaleAnimation = Tween<double>(begin: 1.0, end: 0.92).animate(
      CurvedAnimation(parent: _controller, curve: Curves.easeInOut),
    );
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTapDown: (_) => _controller.forward(),
      onTapUp: (_) {
        _controller.reverse();
        widget.onTap();
      },
      onTapCancel: () => _controller.reverse(),
      child: ScaleTransition(
        scale: _scaleAnimation,
        child: widget.child,
      ),
    );
  }
}
