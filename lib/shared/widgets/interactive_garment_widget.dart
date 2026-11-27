
import 'dart:math' as math;

import 'package:flutter/material.dart';

import '../../features/catalog/presentation/painters/garment_painter.dart';

class InteractiveGarmentWidget extends StatelessWidget {
  final Color color;
  final double rotationY;
  final bool showBack;
  final bool showPriceTag;

  const InteractiveGarmentWidget({
    super.key,
    required this.color,
    this.rotationY = 0,
    this.showBack = false,
    this.showPriceTag = false,
  });

  @override
  Widget build(BuildContext context) {
    return AspectRatio(
      // A wider drawing area makes the hanger and hoodie look larger.
      aspectRatio: 300 / 390,
      child: CustomPaint(
        painter: _GarmentShadowPainter(
          rotationY: rotationY,
        ),
        child: Transform(
          alignment: Alignment.topCenter,
          transform: Matrix4.identity()
            ..setEntry(3, 2, 0.0015)
            ..rotateY(rotationY),
          child: Transform(
            alignment: Alignment.topCenter,
            transform: Matrix4.identity()
              ..rotateY(showBack ? math.pi : 0),
            child: TweenAnimationBuilder<Color?>(
              tween: ColorTween(end: color),
              duration: const Duration(milliseconds: 450),
              curve: Curves.easeInOut,
              builder: (context, animatedColor, child) {
                return CustomPaint(
                  painter: GarmentPainter(
                    hoodieColor: animatedColor ?? color,
                    showBack: showBack,
                    showPriceTag: showPriceTag,
                  ),
                  child: const SizedBox.expand(),
                );
              },
            ),
          ),
        ),
      ),
    );
  }
}

// Draws soft dynamic shadows based on the garment rotation.
class _GarmentShadowPainter extends CustomPainter {
  final double rotationY;

  const _GarmentShadowPainter({
    required this.rotationY,
  });

  @override
  void paint(Canvas canvas, Size size) {
    final rotationStrength = math.sin(rotationY).abs();

    // The shadow moves in the opposite direction of the garment.
    final shadowDirection = -math.sin(rotationY);

    final horizontalOffset = shadowDirection * size.width * 0.045;

    // Soft ambient shadow on the background wall.
    final ambientPaint = Paint()
      ..color = const Color(0xFF292823).withValues(alpha: 0.045)
      ..maskFilter = const MaskFilter.blur(
        BlurStyle.normal,
        22,
      );

    final ambientRect = Rect.fromCenter(
      center: Offset(
        size.width * 0.5 + horizontalOffset * 0.35,
        size.height * 0.48,
      ),
      width: size.width * 0.76,
      height: size.height * 0.72,
    );

    canvas.drawOval(ambientRect, ambientPaint);

    // Directional shadow becomes more noticeable while rotating.
    final directionalPaint = Paint()
      ..color = const Color(0xFF292823).withValues(
        alpha: 0.035 + (rotationStrength * 0.055),
      )
      ..maskFilter = MaskFilter.blur(
        BlurStyle.normal,
        14 + (rotationStrength * 9),
      );

    final directionalRect = Rect.fromCenter(
      center: Offset(
        size.width * 0.5 + horizontalOffset,
        size.height * 0.68,
      ),
      width: size.width * 0.66,
      height: size.height * 0.30,
    );

    canvas.drawOval(
      directionalRect,
      directionalPaint,
    );

    // A subtle grounding shadow beneath the garment.
    final groundingPaint = Paint()
      ..color = const Color(0xFF292823).withValues(alpha: 0.075)
      ..maskFilter = const MaskFilter.blur(
        BlurStyle.normal,
        12,
      );

    final groundingRect = Rect.fromCenter(
      center: Offset(
        size.width * 0.5 + horizontalOffset * 0.55,
        size.height * 0.94,
      ),
      width: size.width * 0.42,
      height: size.height * 0.025,
    );

    canvas.drawOval(
      groundingRect,
      groundingPaint,
    );
  }

  @override
  bool shouldRepaint(covariant _GarmentShadowPainter oldDelegate) {
    return oldDelegate.rotationY != rotationY;
  }
}
