import 'dart:math' as math;
import 'package:flutter/material.dart';

/// Reusable animated loader that progressively fills the new MySect logo
/// from none (0%) to half (50%) to full (100%).
class MySectStrokeLogoLoader extends StatelessWidget {
  final double progress;
  final double width;
  final double height;
  final double strokeWidth;
  final Color primaryBlue;
  final Color navyBlue;

  const MySectStrokeLogoLoader({
    super.key,
    required this.progress,
    this.width = 170,
    this.height = 120,
    this.strokeWidth = 4.5,
    this.primaryBlue = const Color(0xFF062AAE),
    this.navyBlue = const Color(0xFF00B4FF),
  });

  @override
  Widget build(BuildContext context) {
    final clamped = progress.clamp(0.0, 1.0);
    final fillProgress =
        Curves.easeInOut.transform((clamped / 0.85).clamp(0.0, 1.0));

    return SizedBox(
      width: width,
      height: height,
      child: ClipRect(
        clipper: _HorizontalFillClipper(fillProgress),
        child: Image.asset(
          'assets/mysect_logo.png',
          width: width,
          height: height,
          fit: BoxFit.contain,
        ),
      ),
    );
  }
}

class _HorizontalFillClipper extends CustomClipper<Rect> {
  final double fillProgress;

  _HorizontalFillClipper(this.fillProgress);

  @override
  Rect getClip(Size size) {
    return Rect.fromLTWH(0, 0, size.width * fillProgress, size.height);
  }

  @override
  bool shouldReclip(covariant _HorizontalFillClipper oldClipper) {
    return oldClipper.fillProgress != fillProgress;
  }
}

/// Self-animating repeated logo loader with no text.
class RepeatingStrokeLogoLoader extends StatefulWidget {
  final double width;
  final double height;
  final Duration cycleDuration;

  const RepeatingStrokeLogoLoader({
    super.key,
    this.width = 140,
    this.height = 95,
    this.cycleDuration = const Duration(milliseconds: 1400),
  });

  @override
  State<RepeatingStrokeLogoLoader> createState() =>
      _RepeatingStrokeLogoLoaderState();
}

class _RepeatingStrokeLogoLoaderState extends State<RepeatingStrokeLogoLoader>
    with SingleTickerProviderStateMixin {
  late AnimationController _controller;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      vsync: this,
      duration: widget.cycleDuration,
    )..repeat();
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
        // Smooth breathing pulse (0.95 -> 1.03 -> 0.95)
        final pulse = 0.95 + 0.08 * (0.5 - 0.5 * math.cos(t * 2 * math.pi));
        // Shimmer sweep position (-0.4 -> 1.4)
        final shimmerPos = -0.4 + 1.8 * Curves.easeInOut.transform(t);
        // Indeterminate buffering bar slide (-0.45 -> 1.0)
        final barSlide = -0.45 + 1.45 * Curves.easeInOutCubic.transform(t);

        return Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Transform.scale(
              scale: pulse,
              child: SizedBox(
                width: widget.width,
                height: widget.height,
                child: ShaderMask(
                  blendMode: BlendMode.srcATop,
                  shaderCallback: (bounds) {
                    return LinearGradient(
                      begin: Alignment.centerLeft,
                      end: Alignment.centerRight,
                      colors: [
                        Colors.white.withValues(alpha: 0.0),
                        Colors.white.withValues(alpha: 0.55),
                        Colors.white.withValues(alpha: 0.0),
                      ],
                      stops: [
                        (shimmerPos - 0.25).clamp(0.0, 1.0),
                        shimmerPos.clamp(0.0, 1.0),
                        (shimmerPos + 0.25).clamp(0.0, 1.0),
                      ],
                    ).createShader(bounds);
                  },
                  child: Image.asset(
                    'assets/mysect_logo.png',
                    width: widget.width,
                    height: widget.height,
                    fit: BoxFit.contain,
                  ),
                ),
              ),
            ),
            const SizedBox(height: 8),
            SizedBox(
              width: widget.width * 0.85,
              height: 3.5,
              child: ClipRRect(
                borderRadius: BorderRadius.circular(4),
                child: Stack(
                  children: [
                    Container(
                      color: const Color(0xFF062AAE).withValues(alpha: 0.14),
                    ),
                    FractionallySizedBox(
                      widthFactor: 0.42,
                      alignment: Alignment(
                        barSlide * 2.0 - 1.0,
                        0,
                      ),
                      child: Container(
                        decoration: BoxDecoration(
                          borderRadius: BorderRadius.circular(4),
                          gradient: const LinearGradient(
                            colors: [
                              Color(0xFF062AAE),
                              Color(0xFF00B4FF),
                            ],
                          ),
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ],
        );
      },
    );
  }
}
