import 'dart:ui';

import 'package:flutter/material.dart';

/// Visual-only Liquid Glass preferences shared by interactive controls.
abstract final class GlassModeState {
  static final enabled = ValueNotifier<bool>(false);
  static final refraction = ValueNotifier<int>(55);
  static final animation = ValueNotifier<int>(55);

  static void configure({
    required bool isEnabled,
    required int bend,
    required int motion,
  }) {
    enabled.value = isEnabled;
    refraction.value = bend.clamp(0, 100).toInt();
    animation.value = motion.clamp(0, 100).toInt();
  }
}

/// Restrained glass treatment for controls only; it does not decorate icons,
/// labels, or passive layout surfaces.
class ZedGlassSurface extends StatelessWidget {
  const ZedGlassSurface({super.key, required this.child, this.radius = 16});

  final Widget child;
  final double radius;

  @override
  Widget build(BuildContext context) => ValueListenableBuilder<bool>(
    valueListenable: GlassModeState.enabled,
    builder: (context, active, _) {
      if (!active) return child;
      return ValueListenableBuilder<int>(
        valueListenable: GlassModeState.refraction,
        builder: (context, bend, _) => ValueListenableBuilder<int>(
          valueListenable: GlassModeState.animation,
          builder: (context, motion, _) {
            final sigma = bend / 100 * 7.0;
            final duration = Duration(milliseconds: 80 + motion * 3);
            return AnimatedContainer(
              duration: duration,
              curve: Curves.easeOutCubic,
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(radius),
                border: Border.all(
                  color: Colors.white.withValues(alpha: 0.30 + bend / 500),
                ),
                gradient: LinearGradient(
                  begin: Alignment.topLeft,
                  end: Alignment.bottomRight,
                  colors: [
                    Colors.white.withValues(alpha: 0.18 + bend / 1000),
                    Colors.white.withValues(alpha: 0.035),
                  ],
                ),
              ),
              child: ClipRRect(
                borderRadius: BorderRadius.circular(radius),
                child: BackdropFilter(
                  filter: ImageFilter.blur(sigmaX: sigma, sigmaY: sigma),
                  child: Opacity(opacity: 0.88, child: child),
                ),
              ),
            );
          },
        ),
      );
    },
  );
}
