import 'dart:math' as math;

import 'package:material_ui/material_ui.dart';

/// A circular progress ring around [child] that animates between values.
class ProgressRing extends StatelessWidget {
  const new({
    required this.progress,
    required this.color,
    super.key,
    this.trackColor,
    this.strokeWidth = 4,
    this.size = 48,
    this.child,
  });

  /// 0 to 1.
  final double progress;
  final Color color;
  final Color? trackColor;
  final double strokeWidth;
  final double size;
  final Widget? child;

  @override
  Widget build(BuildContext context) {
    final track = trackColor ?? color.withValues(alpha: 0.18);
    return TweenAnimationBuilder<double>(
      tween: Tween(end: progress.clamp(0, 1)),
      duration: const Duration(milliseconds: 450),
      curve: Curves.easeOutCubic,
      builder: (context, value, child) => CustomPaint(
        painter: RingPainter(
          progress: value,
          color: color,
          trackColor: track,
          strokeWidth: strokeWidth,
        ),
        child: child,
      ),
      child: SizedBox.square(
        dimension: size,
        child: Center(child: child),
      ),
    );
  }
}

/// Paints a track and an arc that starts at twelve o'clock.
class RingPainter extends CustomPainter {
  const new({
    required this.progress,
    required this.color,
    required this.trackColor,
    required this.strokeWidth,
  });

  final double progress;
  final Color color;
  final Color trackColor;
  final double strokeWidth;

  @override
  void paint(Canvas canvas, Size size) {
    final rect = (Offset.zero & size).deflate(strokeWidth / 2);
    final paint = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = strokeWidth
      ..strokeCap = StrokeCap.round;
    canvas.drawArc(rect, 0, math.pi * 2, false, paint..color = trackColor);
    if (progress <= 0) return;
    canvas.drawArc(rect, -math.pi / 2, math.pi * 2 * progress, false, paint..color = color);
  }

  @override
  bool shouldRepaint(RingPainter oldDelegate) =>
      oldDelegate.progress != progress ||
      oldDelegate.color != color ||
      oldDelegate.trackColor != trackColor ||
      oldDelegate.strokeWidth != strokeWidth;
}
