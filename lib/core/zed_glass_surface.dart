import 'package:flutter/material.dart';
import 'package:glisse_flutter/glisse_flutter.dart';

/// Applies Glisse only to explicitly selected UI surfaces.
/// It has no connection to VPN state, engines, protocols or platform services.
class ZedGlassSurface extends StatelessWidget {
  const ZedGlassSurface({
    super.key,
    required this.enabled,
    required this.refraction,
    required this.animate,
    required this.child,
    this.radius = 16,
  });

  final bool enabled;
  final int refraction;
  final bool animate;
  final Widget child;
  final double radius;

  @override
  Widget build(BuildContext context) {
    final strength = refraction.clamp(0, 100) / 100.0;
    final Widget surface;
    if (!enabled) {
      surface = KeyedSubtree(
        key: const ValueKey('zed-classic-surface'),
        child: child,
      );
    } else {
      Widget buildGlass(double amount) => Glass(
        key: const ValueKey('zed-glass-surface'),
        borderRadius: radius,
        // Both controls map to the Glisse lens parameters. At 0%, the
        // surface keeps its frost/tint but has no colour split or bending.
        bend: 2.5 * amount,
        dispersion: 1.2 * amount,
        blur: 3.0,
        tint: const Color(0x1A2677FF),
        child: child,
      );

      surface = animate
          ? TweenAnimationBuilder<double>(
              key: const ValueKey('zed-glass-animated-surface'),
              tween: Tween<double>(begin: 0, end: strength),
              duration: const Duration(milliseconds: 260),
              curve: Curves.easeOutCubic,
              builder: (context, amount, _) => buildGlass(amount),
            )
          : buildGlass(strength);
    }

    return AnimatedSwitcher(
      duration: animate ? const Duration(milliseconds: 220) : Duration.zero,
      switchInCurve: Curves.easeOutCubic,
      switchOutCurve: Curves.easeInCubic,
      child: surface,
    );
  }
}
