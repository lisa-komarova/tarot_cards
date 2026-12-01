import 'package:flutter/material.dart';

import '../theme/theme.dart';

/// A widget that displays an animated glowing star symbol.
/// The glow and scale pulse continuously to highlight the symbol.
class GlowingSymbolDot extends StatefulWidget {
  final bool isLarge;

  const GlowingSymbolDot({this.isLarge = false});

  @override
  State<GlowingSymbolDot> createState() => _GlowingSymbolDotState();
}

class _GlowingSymbolDotState extends State<GlowingSymbolDot>
    with SingleTickerProviderStateMixin {
  late final AnimationController _controller;
  late final Animation<double> _animation;

  /// Initializes the pulsing animation.
  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 1400),
    )..repeat(reverse: true);

    _animation = Tween<double>(begin: 0.3, end: 1.0).animate(
      CurvedAnimation(parent: _controller, curve: Curves.easeInOut),
    );
  }

  /// Releases the animation controller when the widget is removed.
  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  /// Builds the animated glowing symbol marker.
  @override
  Widget build(BuildContext context) {
    final double iconSize = widget.isLarge ? 20.0 : 15.0;

    return AnimatedBuilder(
      animation: _animation,
      builder: (context, child) {
        return Stack(
          alignment: Alignment.center,
          clipBehavior: Clip.none,
          children: [
            Container(
              width: iconSize * 0.6,
              height: iconSize * 0.6,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                boxShadow: [
                  BoxShadow(
                    color: AppColors.primary
                        .withValues(alpha: 0.45 * _animation.value),
                    blurRadius:
                        (widget.isLarge ? 10.0 : 7.0) * _animation.value + 3,
                    spreadRadius:
                        (widget.isLarge ? 3.5 : 2.0) * _animation.value,
                  ),
                  BoxShadow(
                    color: AppColors.lavenderLight
                        .withValues(alpha: 0.7 * _animation.value),
                    blurRadius:
                        (widget.isLarge ? 6.0 : 4.0) * _animation.value + 2,
                    spreadRadius:
                        (widget.isLarge ? 1.5 : 1.0) * _animation.value,
                  ),
                ],
              ),
            ),
            Transform.scale(
              scale: 0.92 + (0.14 * _animation.value),
              child: Icon(
                Icons.star_rounded,
                size: iconSize,
                color: AppColors.lavenderLight,
                shadows: const [
                  Shadow(
                    color: AppColors.primary,
                    blurRadius: 2.0,
                  ),
                ],
              ),
            ),
          ],
        );
      },
    );
  }
}
