/// Zed VPN's home hero mark. The neutral silver mark represents an idle
/// tunnel; the blue mark appears while the engine is connecting or once the
/// tunnel is genuinely connected. The original 58° pose is intentionally
/// removed: it obscured the new folded-Z silhouette.
///
/// The established Spark Loader remains for real connection progress; it is
/// never used to imply that a tunnel has connected.
library;

import 'package:flutter/material.dart';

import '../../../core/app_activity.dart';
import '../../../core/app_assets.dart';
import '../../../core/design_tokens.dart';
import '../../../core/fx/spark_loader.dart';
import '../../../core/motion.dart';

class HeroLogo extends StatelessWidget {
  const HeroLogo({
    super.key,
    required this.connected,
    required this.style,
    this.sparking = false,
    this.noirTheme = false,
  });

  final bool connected;
  final MotionStyle style;

  /// The engine-walk flag (starting / waiting / connecting / reconnecting):
  /// the spark-march runs while true. [HomeScreen] derives it from the REAL
  /// [VpnState] — nothing here fakes a walk.
  final bool sparking;
  final bool noirTheme;

  @override
  Widget build(BuildContext context) {
    final s = MediaQuery.sizeOf(context).width / AethGeometry.refWidth;
    final size = AethGeometry.heroSize * s;
    final duration = motionDuration(style, MotionDurations.state);
    final asset = noirTheme || !(connected || sparking)
        ? AppAssets.zedMarkGray
        : AppAssets.zedMarkBlue;

    // The Zed mark stays upright so its folded-Z silhouette remains legible.
    // The existing Spark Loader is retained only while the real engine is
    // walking through connection states.
    return SparkLoaderSpin(
      active: sparking,
      style: style,
      restTurns: 0.0,
      child: AnimatedSwitcher(
        duration: duration,
        switchInCurve: Curves.easeOutCubic,
        switchOutCurve: Curves.easeInCubic,
        transitionBuilder: (child, animation) => FadeTransition(
          opacity: animation,
          child: ScaleTransition(
            scale: Tween<double>(begin: 0.94, end: 1).animate(animation),
            child: child,
          ),
        ),
        child: Image.asset(
          asset,
          key: ValueKey(asset),
          width: size,
          height: size,
          fit: BoxFit.contain,
          filterQuality: FilterQuality.high,
          gaplessPlayback: true,
        ),
      ),
    );
  }
}

/// Scanning halo behind the central icon while the engine is trying to
/// connect (owner defect #10: «حین اتصال ... پشت آیکون وسط صفحه باید
/// انیمیشن نمایش داده شود»). Two expanding, fading rings + a breathing
/// core glow — pure Flutter animation, repeats until the state leaves the
/// connecting walk.
class ScanRings extends StatefulWidget {
  const ScanRings({super.key, required this.color, required this.size});

  final Color color;
  final double size;

  @override
  State<ScanRings> createState() => _ScanRingsState();
}

class _ScanRingsState extends State<ScanRings>
    with SingleTickerProviderStateMixin, LoopGate {
  late final AnimationController _controller = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: MotionDurations.scanRings),
  );

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    _sync();
  }

  @override
  void onLoopGateChanged() => _sync();

  void _sync() {
    // r27 — animations-off: a still mid-expansion frame, no repeat.
    if (MotionScope.of(context) == MotionStyle.off) {
      _controller
        ..stop()
        ..value = 0.5;
    } else if (!loopsAllowed) {
      _controller.stop(); // r33 — parked while the window is in background
    } else if (!_controller.isAnimating) {
      _controller.repeat();
    }
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: _controller,
      builder: (context, _) {
        final t = _controller.value;
        return SizedBox(
          width: widget.size,
          height: widget.size,
          child: Stack(
            alignment: Alignment.center,
            children: [
              _ring(t, startScale: 0.85, endScale: 1.65, baseOpacity: 0.40),
              _ring(
                (t + 0.5) % 1.0,
                startScale: 0.85,
                endScale: 1.65,
                baseOpacity: 0.28,
              ),
              // Breathing core glow hugging the icon.
              Transform.scale(
                scale: 0.72 + 0.06 * (0.5 - (t - 0.5).abs()) * 2,
                child: Container(
                  width: widget.size * 0.62,
                  height: widget.size * 0.62,
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    color: widget.color.withValues(alpha: 0.10),
                  ),
                ),
              ),
            ],
          ),
        );
      },
    );
  }

  Widget _ring(
    double t, {
    required double startScale,
    required double endScale,
    required double baseOpacity,
  }) {
    final eased = Curves.easeOutCubic.transform(t);
    final scale = startScale + (endScale - startScale) * eased;
    final opacity = baseOpacity * (1 - eased);
    return Transform.scale(
      scale: scale,
      child: Container(
        width: widget.size * 0.62,
        height: widget.size * 0.62,
        decoration: BoxDecoration(
          shape: BoxShape.circle,
          border: Border.all(
            color: widget.color.withValues(alpha: opacity),
            width: 2.5,
          ),
        ),
      ),
    );
  }
}
