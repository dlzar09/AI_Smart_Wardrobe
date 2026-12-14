import 'dart:math' as math;

import 'package:flutter/material.dart';

import '../constants/app_colors.dart';
import '../constants/app_text_styles.dart';

/// Match Score: suitability ring (0–100). ≥85 success green, lower scores
/// use the clay accent as the warning tone.
class MatchScore extends StatelessWidget {
  const MatchScore({super.key, required this.value, this.size = 44});

  final int value;
  final double size;

  @override
  Widget build(BuildContext context) {
    final color =
        value >= 85 ? AppColors.statusSuccess : AppColors.accentDefault;
    return Semantics(
      label: 'Match score $value',
      child: SizedBox.square(
        dimension: size,
        child: CustomPaint(
          painter: _RingPainter(
            progress: value / 100,
            color: color,
            stroke: size * 0.09,
          ),
          child: Center(
            child: Text(
              '$value',
              style: AppTextStyles.labelSmall.copyWith(
                fontSize: size >= 56 ? size * 0.3 : null,
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _RingPainter extends CustomPainter {
  _RingPainter({
    required this.progress,
    required this.color,
    required this.stroke,
  });

  final double progress;
  final Color color;

  /// 3.96 at the 44px default.
  final double stroke;

  @override
  void paint(Canvas canvas, Size size) {
    final rect = Offset.zero & size;
    final arcRect = rect.deflate(stroke / 2);
    canvas.drawArc(
      arcRect,
      0,
      math.pi * 2,
      false,
      Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = stroke
        ..color = AppColors.bgMuted,
    );
    canvas.drawArc(
      arcRect,
      -math.pi / 2,
      math.pi * 2 * progress.clamp(0, 1),
      false,
      Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = stroke
        ..color = color,
    );
  }

  @override
  bool shouldRepaint(_RingPainter old) =>
      old.progress != progress || old.color != color || old.stroke != stroke;
}
