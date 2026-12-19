import 'package:flutter/material.dart';
import 'package:glisse_flutter/glisse_flutter.dart';

/// Glisse treatment for a small, explicit set of interactive surfaces.
///
/// Glisse only bends pixels it can read. The app's home background is mostly
/// flat, and GlassMode.auto falls back to frost on renderers without a live
/// backdrop filter. A local GlassBackdrop gives the lens a real, deterministic
/// texture to refract on Skia as well as Impeller, without duplicating the
/// whole screen or adding a continuously repainting full-screen capture.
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

    Widget glassAt(double amount) {
      final dark = Theme.of(context).brightness == Brightness.dark;
      final accent = Theme.of(context).colorScheme.primary;
      final lensStrength = amount.clamp(0.0, 1.0);

      return ClipRRect(
        borderRadius: BorderRadius.circular(radius),
        child: GlassBackdrop(
          background: CustomPaint(
            painter: _ZedGlassBackdropPainter(
              accent: accent,
              dark: dark,
            ),
            child: const SizedBox.expand(),
          ),
          child: Glass(
            borderRadius: radius,
            bend: 2.5 * lensStrength,
            dispersion: 1.2 * lensStrength,
            blur: 3.2,
            saturation: 1.35,
            tint: const Color(0x1E6EA8FF),
            rimShine: 0.42,
            shadow: true,
            // captured mode is renderer-independent: unlike the automatic
            // live-backdrop path, it also refracts on Skia devices.
            mode: GlassMode.captured,
            child: child,
          ),
        ),
      );
    }

    if (!motionAllowed) return glassAt(strength);

    // Animate the lens itself, not the whole button/card. The hit target and
    // surrounding layout never scale or move.
    return TweenAnimationBuilder<double>(
      tween: Tween<double>(begin: 0, end: strength),
      duration: const Duration(milliseconds: 340),
      curve: Curves.easeOutCubic,
      builder: (context, amount, _) => glassAt(amount),
    );
  }
}

/// A small, static backdrop texture. It is deliberately local to each glass
/// control, so Glisse captures only a small surface instead of the full home
/// screen. The highlights give the lens something visible to bend.
class _ZedGlassBackdropPainter extends CustomPainter {
  const _ZedGlassBackdropPainter({
    required this.accent,
    required this.dark,
  });

  final Color accent;
  final bool dark;

  @override
  void paint(Canvas canvas, Size size) {
    if (size.isEmpty) return;

    final bounds = Offset.zero & size;
    canvas.save();
    canvas.clipRect(bounds);

    final base = Paint()
      ..shader = LinearGradient(
        begin: Alignment.topLeft,
        end: Alignment.bottomRight,
        colors: dark
            ? const [Color(0xFF0B1B2D), Color(0xFF172C45)]
            : const [Color(0xFFF5F9FF), Color(0xFFDCEBFA)],
      ).createShader(bounds);
    canvas.drawRect(bounds, base);

    final glowBounds = Rect.fromCircle(
      center: Offset(size.width * 0.76, size.height * 0.18),
      radius: size.longestSide * 0.95,
    );
    final glow = Paint()
      ..shader = RadialGradient(
        colors: [
          accent.withValues(alpha: dark ? 0.38 : 0.24),
          accent.withValues(alpha: 0),
        ],
      ).createShader(glowBounds);
    canvas.drawRect(bounds, glow);

    final highlight = Paint()
      ..color = (dark ? Colors.white : accent)
          .withValues(alpha: dark ? 0.16 : 0.13)
      ..strokeWidth = 0.85
      ..strokeCap = StrokeCap.round;
    canvas.drawLine(
      Offset(size.width * 0.08, size.height * 0.20),
      Offset(size.width * 0.72, size.height * 1.08),
      highlight,
    );
    canvas.drawLine(
      Offset(size.width * 0.38, -size.height * 0.10),
      Offset(size.width * 1.08, size.height * 0.62),
      highlight,
    );

    final rim = Paint()
      ..color = accent.withValues(alpha: dark ? 0.20 : 0.14)
      ..style = PaintingStyle.stroke
      ..strokeWidth = 0.7;
    final center = Offset(size.width * 0.70, size.height * 0.42);
    for (final factor in const [0.46, 0.72, 0.98]) {
      final rect = Rect.fromCenter(
        center: center,
        width: size.width * factor,
        height: size.height * factor * 1.35,
      );
      canvas.drawRRect(
        RRect.fromRectAndRadius(
          rect,
          Radius.circular(size.height * 0.42),
        ),
        rim,
      );
    }

    canvas.restore();
  }

  @override
  bool shouldRepaint(covariant _ZedGlassBackdropPainter oldDelegate) =>
      oldDelegate.accent != accent || oldDelegate.dark != dark;
}
