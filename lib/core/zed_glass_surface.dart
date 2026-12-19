import 'package:flutter/material.dart';
import 'package:glisse_flutter/glisse_flutter.dart';

/// Glisse treatment for a small, explicit set of interactive surfaces.
/// The child's fill must be transparent while enabled; an opaque child would
/// paint over the lens and make refraction appear not to work.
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
    if (!enabled) return child;

    final strength = refraction.clamp(0, 100) / 100.0;
    final motionAllowed =
        animate && !(MediaQuery.maybeDisableAnimationsOf(context) ?? false);

    Widget glassAt(double amount) => Glass(
          borderRadius: radius,
          // 0% leaves a restrained frost; 100% reaches Glisse's full lens.
          bend: 2.5 * amount.clamp(0.0, 1.0),
          dispersion: 1.2 * amount.clamp(0.0, 1.0),
          blur: 2.8,
          saturation: 1.35,
          tint: const Color(0x1E6EA8FF),
          rimShine: 0.38,
          shadow: true,
          mode: GlassMode.auto,
          child: child,
        );

    if (!motionAllowed) return glassAt(strength);

    // Animate the lens itself, not the whole button/card: the refraction
    // grows from 0 to the selected percentage and smoothly retargets when
    // the slider changes. No geometry or hit-target scaling is involved.
    return TweenAnimationBuilder<double>(
      tween: Tween<double>(begin: 0, end: strength),
      duration: const Duration(milliseconds: 340),
      curve: Curves.easeOutCubic,
      builder: (context, amount, _) => glassAt(amount),
    );
  }
}
