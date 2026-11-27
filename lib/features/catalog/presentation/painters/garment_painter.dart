
import 'dart:math' as math;

import 'package:flutter/material.dart';

class GarmentPainter extends CustomPainter {
  final Color hoodieColor;
  final bool showBack;
  final bool showPriceTag;

  // 0.0 = Front view, 1.35 = Side view.
  final double viewAngle;

  const GarmentPainter({
    required this.hoodieColor,
    this.showBack = false,
    this.showPriceTag = false,
    this.viewAngle = 0,
  });

  static const double designWidth = 300;
  static const double designHeight = 430;

  @override
  void paint(Canvas canvas, Size size) {
    final scaleX = size.width / designWidth;
    final scaleY = size.height / designHeight;

    canvas.save();
    canvas.scale(scaleX, scaleY);

    // Blend between the original front/back drawing and the side profile.
    final sideProgress =
        ((viewAngle.abs() - 0.65) / (1.35 - 0.65)).clamp(0.0, 1.0);

    if (sideProgress < 1) {
      canvas.saveLayer(
        const Rect.fromLTWH(0, 0, designWidth, designHeight),
        Paint()..color = Colors.white.withValues(alpha: 1 - sideProgress),
      );

      _drawOriginalGarment(canvas);

      canvas.restore();
    }

    if (sideProgress > 0) {
      canvas.saveLayer(
        const Rect.fromLTWH(0, 0, designWidth, designHeight),
        Paint()..color = Colors.white.withValues(alpha: sideProgress),
      );

      _drawSideGarment(canvas);

      canvas.restore();
    }

    canvas.restore();
  }

  // ---------------------------------------------------------------------------
  // Original front/back garment
  // ---------------------------------------------------------------------------

  void _drawOriginalGarment(Canvas canvas) {
    _drawHanger(canvas);
    _drawHood(canvas);
    _drawHoodieBody(canvas);
    _drawSleeveShadows(canvas);
    _drawCuffs(canvas);

    if (showBack) {
      _drawBackDetails(canvas);
    } else {
      _drawFrontDetails(canvas);
    }

    if (showPriceTag) {
      _drawPriceTag(canvas);
    }
  }

  // ---------------------------------------------------------------------------
  // Side profile garment
  // ---------------------------------------------------------------------------

  void _drawSideGarment(Canvas canvas) {
    _drawSideHanger(canvas);
    _drawSideHood(canvas);
    _drawSideBody(canvas);
    _drawSideSleeve(canvas);
    _drawSideFabricDetails(canvas);

    if (showPriceTag) {
      _drawSidePriceTag(canvas);
    }
  }

  void _drawSideHanger(Canvas canvas) {
    const centerX = 150.0;

    // Rear part of the hook.
    final rearHook = Path()
      ..moveTo(centerX + 8, 8)
      ..quadraticBezierTo(centerX + 2, -4, centerX - 4, 7)
      ..cubicTo(centerX - 10, 18, centerX - 1, 25, centerX, 34);

    final hookPaint = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = 5
      ..strokeCap = StrokeCap.round
      ..shader = const LinearGradient(
        colors: [
          Color(0xFFF7F7F2),
          Color(0xFF858985),
          Color(0xFFE7E9E4),
          Color(0xFF6E716E),
        ],
      ).createShader(const Rect.fromLTWH(130, 0, 40, 38));

    canvas.drawPath(rearHook, hookPaint);

    // Edge-on wooden hanger.
    final hangerPath = Path()
      ..moveTo(150, 34)
      ..cubicTo(139, 48, 139, 73, 145, 92)
      ..quadraticBezierTo(150, 101, 155, 92)
      ..cubicTo(161, 73, 161, 48, 150, 34)
      ..close();

    canvas.drawShadow(
      hangerPath,
      Colors.black.withValues(alpha: 0.18),
      4,
      true,
    );

    final woodPaint = Paint()
      ..shader = const LinearGradient(
        begin: Alignment.centerLeft,
        end: Alignment.centerRight,
        colors: [
          Color(0xFF805837),
          Color(0xFFD9B88E),
          Color(0xFF805837),
        ],
      ).createShader(const Rect.fromLTWH(140, 30, 20, 70));

    canvas.drawPath(hangerPath, woodPaint);

    final highlightPaint = Paint()
      ..color = const Color(0xFFFFE4BE).withValues(alpha: 0.6)
      ..strokeWidth = 1
      ..style = PaintingStyle.stroke;

    canvas.drawLine(
      const Offset(149, 45),
      const Offset(149, 83),
      highlightPaint,
    );
  }

  void _drawSideHood(Canvas canvas) {
    // The hood is visible behind the body in profile.
    final hoodPath = Path()
      ..moveTo(137, 91)
      ..cubicTo(119, 72, 119, 51, 139, 48)
      ..cubicTo(164, 44, 180, 62, 176, 87)
      ..cubicTo(173, 105, 162, 123, 150, 132)
      ..cubicTo(139, 121, 134, 106, 137, 91)
      ..close();

    canvas.drawShadow(
      hoodPath,
      Colors.black.withValues(alpha: 0.17),
      7,
      true,
    );

    final hoodPaint = Paint()
      ..shader = LinearGradient(
        begin: Alignment.topLeft,
        end: Alignment.bottomRight,
        colors: [
          _shade(hoodieColor, 0.25),
          hoodieColor,
          _shade(hoodieColor, 0.38),
        ],
      ).createShader(const Rect.fromLTWH(118, 45, 65, 90));

    canvas.drawPath(hoodPath, hoodPaint);

    // Hood opening and folds.
    final foldPaint = Paint()
      ..color = _shade(hoodieColor, 0.4).withValues(alpha: 0.7)
      ..style = PaintingStyle.stroke
      ..strokeWidth = 2
      ..strokeCap = StrokeCap.round;

    final folds = Path()
      ..moveTo(139, 65)
      ..quadraticBezierTo(159, 88, 151, 116)
      ..moveTo(151, 57)
      ..quadraticBezierTo(173, 78, 164, 103);

    canvas.drawPath(folds, foldPaint);

    final seamPaint = Paint()
      ..color = _highlight(hoodieColor).withValues(alpha: 0.5)
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1;

    canvas.drawPath(
      Path()
        ..moveTo(137, 91)
        ..quadraticBezierTo(145, 121, 150, 132),
      seamPaint,
    );
  }

  void _drawSideBody(Canvas canvas) {
    // A narrow but volumetric side silhouette.
    final bodyPath = Path()
      ..moveTo(143, 112)
      ..cubicTo(132, 118, 128, 135, 130, 158)
      ..cubicTo(133, 188, 126, 226, 132, 260)
      ..cubicTo(137, 296, 132, 343, 137, 374)
      ..quadraticBezierTo(150, 385, 164, 374)
      ..cubicTo(169, 343, 163, 296, 168, 260)
      ..cubicTo(174, 226, 167, 188, 170, 158)
      ..cubicTo(172, 135, 168, 118, 157, 112)
      ..cubicTo(153, 125, 147, 125, 143, 112)
      ..close();

    canvas.drawShadow(
      bodyPath,
      Colors.black.withValues(alpha: 0.2),
      12,
      true,
    );

    final bodyPaint = Paint()
      ..shader = const LinearGradient(
        begin: Alignment.centerLeft,
        end: Alignment.centerRight,
        colors: [
          Color(0x33000000),
          Colors.transparent,
          Color(0x26000000),
        ],
        stops: [0, 0.48, 1],
      ).createShader(const Rect.fromLTWH(125, 110, 50, 280));

    canvas.drawPath(
      bodyPath,
      Paint()..color = hoodieColor,
    );

    canvas.drawPath(bodyPath, bodyPaint);

    // Highlight along the visible side edge.
    final edgePaint = Paint()
      ..color = _highlight(hoodieColor).withValues(alpha: 0.5)
      ..strokeWidth = 2
      ..strokeCap = StrokeCap.round
      ..style = PaintingStyle.stroke;

    final edgePath = Path()
      ..moveTo(143, 132)
      ..cubicTo(139, 190, 145, 255, 141, 365);

    canvas.drawPath(edgePath, edgePaint);

    // Dark inner edge gives the body thickness.
    final innerEdgePaint = Paint()
      ..color = _shade(hoodieColor, 0.32).withValues(alpha: 0.55)
      ..strokeWidth = 3
      ..strokeCap = StrokeCap.round
      ..style = PaintingStyle.stroke;

    final innerEdge = Path()
      ..moveTo(159, 134)
      ..cubicTo(165, 205, 157, 290, 160, 369);

    canvas.drawPath(innerEdge, innerEdgePaint);

    // Side seam.
    final seamPaint = Paint()
      ..color = _shade(hoodieColor, 0.3).withValues(alpha: 0.5)
      ..strokeWidth = 1.2
      ..style = PaintingStyle.stroke;

    canvas.drawPath(
      Path()
        ..moveTo(137, 158)
        ..cubicTo(140, 220, 134, 300, 140, 365),
      seamPaint,
    );
  }

  void _drawSideSleeve(Canvas canvas) {
    // The near sleeve is intentionally visible in the middle of the profile.
    final sleevePath = Path()
      ..moveTo(139, 125)
      ..cubicTo(121, 130, 111, 153, 116, 180)
      ..cubicTo(120, 205, 126, 225, 133, 246)
      ..quadraticBezierTo(139, 254, 147, 247)
      ..cubicTo(144, 220, 144, 186, 151, 159)
      ..cubicTo(155, 143, 151, 130, 139, 125)
      ..close();

    canvas.drawShadow(
      sleevePath,
      Colors.black.withValues(alpha: 0.16),
      7,
      true,
    );

    final sleevePaint = Paint()
      ..shader = LinearGradient(
        begin: Alignment.topLeft,
        end: Alignment.bottomRight,
        colors: [
          _highlight(hoodieColor),
          hoodieColor,
          _shade(hoodieColor, 0.28),
        ],
      ).createShader(const Rect.fromLTWH(110, 120, 50, 140));

    canvas.drawPath(sleevePath, sleevePaint);

    // Sleeve folds.
    final foldPaint = Paint()
      ..color = _shade(hoodieColor, 0.32).withValues(alpha: 0.48)
      ..strokeWidth = 1.5
      ..style = PaintingStyle.stroke
      ..strokeCap = StrokeCap.round;

    canvas.drawPath(
      Path()
        ..moveTo(126, 154)
        ..quadraticBezierTo(139, 184, 137, 222)
        ..moveTo(133, 145)
        ..quadraticBezierTo(145, 178, 143, 211),
      foldPaint,
    );

    // Cuff.
    final cuffPath = Path()
      ..moveTo(127, 231)
      ..quadraticBezierTo(139, 240, 147, 237)
      ..lineTo(151, 251)
      ..quadraticBezierTo(139, 260, 131, 250)
      ..close();

    final cuffPaint = Paint()
      ..shader = LinearGradient(
        begin: Alignment.topCenter,
        end: Alignment.bottomCenter,
        colors: [
          _shade(hoodieColor, 0.15),
          _shade(hoodieColor, 0.32),
        ],
      ).createShader(const Rect.fromLTWH(125, 230, 30, 30));

    canvas.drawPath(cuffPath, cuffPaint);

    final ribPaint = Paint()
      ..color = _shade(hoodieColor, 0.42).withValues(alpha: 0.45)
      ..strokeWidth = 0.8;

    for (int i = 0; i < 4; i++) {
      canvas.drawLine(
        Offset(132 + i * 4.0, 241),
        Offset(136 + i * 3.0, 253),
        ribPaint,
      );
    }
  }

  void _drawSideFabricDetails(Canvas canvas) {
    // Bottom ribbing.
    final waistPath = Path()
      ..moveTo(137, 365)
      ..quadraticBezierTo(151, 372, 164, 365)
      ..lineTo(164, 382)
      ..quadraticBezierTo(150, 390, 137, 382)
      ..close();

    final waistPaint = Paint()
      ..shader = LinearGradient(
        begin: Alignment.topCenter,
        end: Alignment.bottomCenter,
        colors: [
          _shade(hoodieColor, 0.18),
          _shade(hoodieColor, 0.34),
        ],
      ).createShader(const Rect.fromLTWH(135, 365, 32, 25));

    canvas.drawPath(waistPath, waistPaint);

    final ribPaint = Paint()
      ..color = _shade(hoodieColor, 0.42).withValues(alpha: 0.5)
      ..strokeWidth = 0.8;

    for (int i = 0; i < 4; i++) {
      final x = 140.0 + i * 5;

      canvas.drawLine(
        Offset(x, 370),
        Offset(x, 384),
        ribPaint,
      );
    }
  }

  void _drawSidePriceTag(Canvas canvas) {
    // The tag hangs visibly beside the garment in profile.
    final stringPaint = Paint()
      ..color = const Color(0xFF8A7968)
      ..strokeWidth = 1.2
      ..style = PaintingStyle.stroke;

    final stringPath = Path()
      ..moveTo(157, 132)
      ..quadraticBezierTo(182, 143, 193, 158);

    canvas.drawPath(stringPath, stringPaint);

    final tagRect = RRect.fromRectAndRadius(
      const Rect.fromLTWH(181, 155, 43, 55),
      const Radius.circular(3),
    );

    canvas.drawShadow(
      Path()..addRRect(tagRect),
      Colors.black.withValues(alpha: 0.16),
      4,
      true,
    );

    canvas.drawRRect(
      tagRect,
      Paint()..color = const Color(0xFFF0E8DA),
    );

    canvas.drawRRect(
      tagRect,
      Paint()
        ..color = const Color(0xFFC8B9A4)
        ..style = PaintingStyle.stroke
        ..strokeWidth = 0.8,
    );

    canvas.drawCircle(
      const Offset(202, 161),
      2,
      Paint()..color = const Color(0xFF9B826A),
    );

    final textPainter = TextPainter(
      text: const TextSpan(
        text: 'NEW',
        style: TextStyle(
          color: Color(0xFF6B5847),
          fontSize: 8,
          fontWeight: FontWeight.w700,
          letterSpacing: 0.5,
        ),
      ),
      textDirection: TextDirection.ltr,
    );

    textPainter.layout();
    textPainter.paint(canvas, const Offset(189, 181));
  }

  // ---------------------------------------------------------------------------
  // Original wooden hanger and metallic hook
  // ---------------------------------------------------------------------------

  void _drawHanger(Canvas canvas) {
    const centerX = 150.0;

    final hookPath = Path()
      ..moveTo(centerX + 11, 8)
      ..quadraticBezierTo(centerX, -8, centerX - 9, 8)
      ..cubicTo(centerX - 14, 20, centerX - 2, 27, centerX, 34);

    final hookPaint = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = 5
      ..strokeCap = StrokeCap.round
      ..strokeJoin = StrokeJoin.round
      ..shader = const LinearGradient(
        begin: Alignment.topLeft,
        end: Alignment.bottomRight,
        colors: [
          Color(0xFFF7F7F2),
          Color(0xFF858985),
          Color(0xFFE7E9E4),
          Color(0xFF6E716E),
        ],
      ).createShader(const Rect.fromLTWH(130, 0, 40, 38));

    canvas.drawPath(hookPath, hookPaint);

    final hookHighlight = Paint()
      ..color = Colors.white.withValues(alpha: 0.75)
      ..strokeWidth = 1
      ..style = PaintingStyle.stroke
      ..strokeCap = StrokeCap.round;

    final highlightPath = Path()
      ..moveTo(centerX + 7, 8)
      ..quadraticBezierTo(centerX, 1, centerX - 6, 8);

    canvas.drawPath(highlightPath, hookHighlight);

    final hangerPath = Path()
      ..moveTo(centerX, 34)
      ..cubicTo(centerX - 22, 46, 65, 75, 27, 96)
      ..quadraticBezierTo(18, 103, 31, 107)
      ..cubicTo(75, 102, 115, 92, centerX, 88)
      ..cubicTo(185, 92, 225, 102, 269, 107)
      ..quadraticBezierTo(282, 103, 273, 96)
      ..cubicTo(235, 75, centerX + 22, 46, centerX, 34)
      ..close();

    canvas.drawShadow(
      hangerPath,
      Colors.black.withValues(alpha: 0.16),
      5,
      true,
    );

    final woodPaint = Paint()
      ..shader = const LinearGradient(
        begin: Alignment.topCenter,
        end: Alignment.bottomCenter,
        colors: [
          Color(0xFFD9B88E),
          Color(0xFFA97A4E),
          Color(0xFF805837),
          Color(0xFFC59A6D),
        ],
        stops: [0, 0.35, 0.72, 1],
      ).createShader(const Rect.fromLTWH(18, 30, 264, 82));

    canvas.drawPath(hangerPath, woodPaint);

    final woodHighlight = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = 2
      ..strokeCap = StrokeCap.round
      ..color = const Color(0xFFFFE4BE).withValues(alpha: 0.55);

    final highlight = Path()
      ..moveTo(centerX - 5, 43)
      ..cubicTo(105, 68, 62, 89, 36, 98);

    canvas.drawPath(highlight, woodHighlight);

    final grainPaint = Paint()
      ..color = const Color(0xFF70482F).withValues(alpha: 0.23)
      ..strokeWidth = 0.8
      ..style = PaintingStyle.stroke;

    canvas.drawArc(
      const Rect.fromLTWH(42, 83, 48, 8),
      0.1,
      1.2,
      false,
      grainPaint,
    );

    canvas.drawArc(
      const Rect.fromLTWH(207, 83, 48, 8),
      2,
      1.2,
      false,
      grainPaint,
    );
  }

  // ---------------------------------------------------------------------------
  // Original hoodie hood
  // ---------------------------------------------------------------------------

  void _drawHood(Canvas canvas) {
    final hoodPath = Path()
      ..moveTo(115, 91)
      ..cubicTo(112, 66, 122, 54, 150, 53)
      ..cubicTo(178, 54, 188, 66, 185, 91)
      ..cubicTo(180, 112, 174, 124, 150, 130)
      ..cubicTo(126, 124, 120, 112, 115, 91)
      ..close();

    canvas.drawShadow(
      hoodPath,
      Colors.black.withValues(alpha: 0.12),
      8,
      true,
    );

    final hoodPaint = Paint()
      ..shader = LinearGradient(
        begin: Alignment.topLeft,
        end: Alignment.bottomRight,
        colors: [
          _shade(hoodieColor, 0.13),
          hoodieColor,
          _shade(hoodieColor, 0.19),
        ],
      ).createShader(const Rect.fromLTWH(110, 50, 80, 85));

    canvas.drawPath(hoodPath, hoodPaint);

    final hoodFoldPaint = Paint()
      ..color = _shade(hoodieColor, 0.24).withValues(alpha: 0.65)
      ..strokeWidth = 2
      ..style = PaintingStyle.stroke
      ..strokeCap = StrokeCap.round;

    if (showBack) {
      final centerFold = Path()
        ..moveTo(150, 64)
        ..cubicTo(137, 82, 137, 108, 150, 123);

      canvas.drawPath(centerFold, hoodFoldPaint);

      final leftFold = Path()
        ..moveTo(121, 77)
        ..quadraticBezierTo(131, 103, 143, 112);

      final rightFold = Path()
        ..moveTo(179, 77)
        ..quadraticBezierTo(169, 103, 157, 112);

      canvas.drawPath(leftFold, hoodFoldPaint);
      canvas.drawPath(rightFold, hoodFoldPaint);
    } else {
      final openingPaint = Paint()
        ..color = _shade(hoodieColor, 0.34)
        ..style = PaintingStyle.stroke
        ..strokeWidth = 3;

      final opening = Path()
        ..moveTo(127, 78)
        ..quadraticBezierTo(150, 111, 173, 78);

      canvas.drawPath(opening, openingPaint);
    }

    final seamPaint = Paint()
      ..color = _highlight(hoodieColor).withValues(alpha: 0.55)
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1.1;

    final seam = Path()
      ..moveTo(116, 89)
      ..quadraticBezierTo(150, 143, 184, 89);

    canvas.drawPath(seam, seamPaint);
  }

  // ---------------------------------------------------------------------------
  // Original hoodie body and sleeves
  // ---------------------------------------------------------------------------

  Path _createBodyPath() {
    return Path()
      ..moveTo(112, 105)
      ..lineTo(91, 111)
      ..cubicTo(78, 115, 69, 125, 59, 140)
      ..lineTo(20, 224)
      ..cubicTo(17, 233, 23, 241, 32, 245)
      ..lineTo(57, 256)
      ..cubicTo(64, 259, 70, 254, 73, 246)
      ..lineTo(85, 218)
      ..lineTo(80, 367)
      ..cubicTo(79, 377, 86, 382, 97, 384)
      ..lineTo(203, 384)
      ..cubicTo(214, 382, 221, 377, 220, 367)
      ..lineTo(215, 218)
      ..lineTo(227, 246)
      ..cubicTo(230, 254, 236, 259, 243, 256)
      ..lineTo(268, 245)
      ..cubicTo(277, 241, 283, 233, 280, 224)
      ..lineTo(241, 140)
      ..cubicTo(231, 125, 222, 115, 209, 111)
      ..lineTo(188, 105)
      ..cubicTo(180, 119, 169, 128, 150, 130)
      ..cubicTo(131, 128, 120, 119, 112, 105)
      ..close();
  }

  void _drawHoodieBody(Canvas canvas) {
    final bodyPath = _createBodyPath();

    canvas.drawShadow(
      bodyPath,
      Colors.black.withValues(alpha: 0.17),
      12,
      true,
    );

    final bodyPaint = Paint()
      ..shader = LinearGradient(
        begin: Alignment.topLeft,
        end: Alignment.bottomRight,
        colors: [
          _highlight(hoodieColor),
          hoodieColor,
          _shade(hoodieColor, 0.16),
          hoodieColor,
          _shade(hoodieColor, 0.24),
        ],
        stops: const [0, 0.22, 0.52, 0.78, 1],
      ).createShader(const Rect.fromLTWH(15, 105, 270, 285));

    canvas.drawPath(bodyPath, bodyPaint);

    final lightPath = Path()
      ..moveTo(123, 134)
      ..cubicTo(133, 150, 133, 250, 130, 365)
      ..lineTo(169, 365)
      ..cubicTo(166, 250, 167, 150, 177, 134)
      ..close();

    final lightPaint = Paint()
      ..shader = LinearGradient(
        begin: Alignment.centerLeft,
        end: Alignment.centerRight,
        colors: [
          Colors.transparent,
          Colors.white.withValues(alpha: 0.09),
          Colors.transparent,
        ],
      ).createShader(const Rect.fromLTWH(120, 130, 60, 240));

    canvas.drawPath(lightPath, lightPaint);

    final seamPaint = Paint()
      ..color = _shade(hoodieColor, 0.22).withValues(alpha: 0.55)
      ..strokeWidth = 1.2
      ..style = PaintingStyle.stroke
      ..strokeCap = StrokeCap.round;

    final leftShoulder = Path()
      ..moveTo(112, 115)
      ..quadraticBezierTo(91, 123, 72, 151);

    final rightShoulder = Path()
      ..moveTo(188, 115)
      ..quadraticBezierTo(209, 123, 228, 151);

    canvas.drawPath(leftShoulder, seamPaint);
    canvas.drawPath(rightShoulder, seamPaint);

    final foldPaint = Paint()
      ..color = _shade(hoodieColor, 0.22).withValues(alpha: 0.35)
      ..strokeWidth = 2
      ..style = PaintingStyle.stroke
      ..strokeCap = StrokeCap.round;

    canvas.drawLine(const Offset(86, 180), const Offset(92, 300), foldPaint);
    canvas.drawLine(const Offset(214, 180), const Offset(208, 300), foldPaint);
  }

  // ---------------------------------------------------------------------------
  // Original sleeve shadows and folds
  // ---------------------------------------------------------------------------

  void _drawSleeveShadows(Canvas canvas) {
    final shadowPaint = Paint()
      ..shader = LinearGradient(
        begin: Alignment.topCenter,
        end: Alignment.bottomCenter,
        colors: [
          _shade(hoodieColor, 0.27).withValues(alpha: 0.3),
          Colors.transparent,
        ],
      ).createShader(const Rect.fromLTWH(18, 145, 60, 105));

    final leftShadow = Path()
      ..moveTo(60, 147)
      ..cubicTo(49, 176, 34, 208, 26, 231)
      ..lineTo(45, 240)
      ..cubicTo(55, 211, 65, 181, 75, 160)
      ..close();

    canvas.drawPath(leftShadow, shadowPaint);

    final rightShadowPaint = Paint()
      ..shader = LinearGradient(
        begin: Alignment.topCenter,
        end: Alignment.bottomCenter,
        colors: [
          _shade(hoodieColor, 0.27).withValues(alpha: 0.3),
          Colors.transparent,
        ],
      ).createShader(const Rect.fromLTWH(222, 145, 60, 105));

    final rightShadow = Path()
      ..moveTo(240, 147)
      ..cubicTo(251, 176, 266, 208, 274, 231)
      ..lineTo(255, 240)
      ..cubicTo(245, 211, 235, 181, 225, 160)
      ..close();

    canvas.drawPath(rightShadow, rightShadowPaint);

    final foldsPaint = Paint()
      ..color = _shade(hoodieColor, 0.3).withValues(alpha: 0.35)
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1.4;

    final leftFold = Path()
      ..moveTo(49, 170)
      ..quadraticBezierTo(54, 197, 39, 225);

    final rightFold = Path()
      ..moveTo(251, 170)
      ..quadraticBezierTo(246, 197, 261, 225);

    canvas.drawPath(leftFold, foldsPaint);
    canvas.drawPath(rightFold, foldsPaint);
  }

  // ---------------------------------------------------------------------------
  // Original ribbed cuffs and waist
  // ---------------------------------------------------------------------------

  void _drawCuffs(Canvas canvas) {
    final cuffPaint = Paint()
      ..shader = LinearGradient(
        begin: Alignment.topCenter,
        end: Alignment.bottomCenter,
        colors: [
          _shade(hoodieColor, 0.16),
          _shade(hoodieColor, 0.28),
          _shade(hoodieColor, 0.12),
        ],
      ).createShader(const Rect.fromLTWH(0, 225, 300, 165));

    final leftCuff = Path()
      ..moveTo(24, 231)
      ..lineTo(59, 246)
      ..lineTo(48, 268)
      ..lineTo(17, 253)
      ..close();

    final rightCuff = Path()
      ..moveTo(276, 231)
      ..lineTo(241, 246)
      ..lineTo(252, 268)
      ..lineTo(283, 253)
      ..close();

    canvas.drawPath(leftCuff, cuffPaint);
    canvas.drawPath(rightCuff, cuffPaint);

    final waist = Path()
      ..moveTo(80, 365)
      ..quadraticBezierTo(150, 375, 220, 365)
      ..lineTo(220, 384)
      ..quadraticBezierTo(150, 397, 80, 384)
      ..close();

    canvas.drawPath(waist, cuffPaint);

    final ribPaint = Paint()
      ..color = _shade(hoodieColor, 0.3).withValues(alpha: 0.35)
      ..strokeWidth = 0.8
      ..style = PaintingStyle.stroke;

    for (int i = 0; i < 6; i++) {
      final x = 87.0 + i * 5;
      canvas.drawLine(Offset(x, 373), Offset(x, 386), ribPaint);

      final rightX = 213.0 - i * 5;
      canvas.drawLine(Offset(rightX, 373), Offset(rightX, 386), ribPaint);
    }

    for (int i = 0; i < 5; i++) {
      final y = 235.0 + i * 4;

      canvas.drawLine(Offset(22, y), Offset(49, y + 12), ribPaint);
      canvas.drawLine(Offset(278, y), Offset(251, y + 12), ribPaint);
    }
  }

  // ---------------------------------------------------------------------------
  // Original front details
  // ---------------------------------------------------------------------------

  void _drawFrontDetails(Canvas canvas) {
    _drawDrawstrings(canvas);
    _drawKangarooPocket(canvas);
    _drawLogo(canvas);
  }

  void _drawDrawstrings(Canvas canvas) {
    final stringPaint = Paint()
      ..color = _highlight(hoodieColor)
      ..strokeWidth = 3
      ..strokeCap = StrokeCap.round
      ..style = PaintingStyle.stroke;

    final leftString = Path()
      ..moveTo(138, 108)
      ..cubicTo(135, 125, 137, 142, 134, 157);

    final rightString = Path()
      ..moveTo(162, 108)
      ..cubicTo(165, 125, 163, 142, 166, 157);

    canvas.drawPath(leftString, stringPaint);
    canvas.drawPath(rightString, stringPaint);

    final tipPaint = Paint()
      ..color = _shade(hoodieColor, 0.35)
      ..strokeWidth = 3.5
      ..strokeCap = StrokeCap.round;

    canvas.drawLine(const Offset(134, 153), const Offset(134, 160), tipPaint);
    canvas.drawLine(const Offset(166, 153), const Offset(166, 160), tipPaint);
  }

  void _drawKangarooPocket(Canvas canvas) {
    final pocket = Path()
      ..moveTo(94, 247)
      ..cubicTo(105, 242, 195, 242, 206, 247)
      ..lineTo(197, 293)
      ..quadraticBezierTo(150, 309, 103, 293)
      ..close();

    final pocketPaint = Paint()
      ..shader = LinearGradient(
        begin: Alignment.topLeft,
        end: Alignment.bottomRight,
        colors: [
          _shade(hoodieColor, 0.07),
          hoodieColor,
          _shade(hoodieColor, 0.12),
        ],
      ).createShader(const Rect.fromLTWH(94, 242, 112, 67));

    canvas.drawPath(pocket, pocketPaint);

    final pocketSeam = Paint()
      ..color = _shade(hoodieColor, 0.26).withValues(alpha: 0.7)
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1.3;

    final seam = Path()
      ..moveTo(94, 247)
      ..cubicTo(120, 260, 180, 260, 206, 247)
      ..moveTo(103, 293)
      ..quadraticBezierTo(150, 307, 197, 293);

    canvas.drawPath(seam, pocketSeam);

    canvas.drawLine(const Offset(99, 252), const Offset(112, 275), pocketSeam);
    canvas.drawLine(const Offset(201, 252), const Offset(188, 275), pocketSeam);
  }

  void _drawLogo(Canvas canvas) {
    final logoPaint = Paint()
      ..color = _highlight(hoodieColor).withValues(alpha: 0.9)
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1.5;

    canvas.drawCircle(const Offset(150, 193), 8, logoPaint);

    final logoPath = Path()
      ..moveTo(145, 193)
      ..lineTo(150, 187)
      ..lineTo(155, 193)
      ..lineTo(150, 199)
      ..close();

    canvas.drawPath(logoPath, logoPaint);
  }

  // ---------------------------------------------------------------------------
  // Original back details
  // ---------------------------------------------------------------------------

  void _drawBackDetails(Canvas canvas) {
    final seamPaint = Paint()
      ..color = _shade(hoodieColor, 0.3).withValues(alpha: 0.5)
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1.5
      ..strokeCap = StrokeCap.round;

    final shoulderSeams = Path()
      ..moveTo(112, 116)
      ..quadraticBezierTo(130, 143, 150, 147)
      ..quadraticBezierTo(170, 143, 188, 116);

    canvas.drawPath(shoulderSeams, seamPaint);

    canvas.drawLine(
      const Offset(150, 146),
      const Offset(150, 355),
      seamPaint,
    );

    final foldPaint = Paint()
      ..color = _highlight(hoodieColor).withValues(alpha: 0.23)
      ..strokeWidth = 2
      ..style = PaintingStyle.stroke
      ..strokeCap = StrokeCap.round;

    final leftFold = Path()
      ..moveTo(112, 160)
      ..cubicTo(123, 200, 117, 260, 126, 330);

    final rightFold = Path()
      ..moveTo(188, 160)
      ..cubicTo(177, 200, 183, 260, 174, 330);

    canvas.drawPath(leftFold, foldPaint);
    canvas.drawPath(rightFold, foldPaint);

    final yoke = Path()
      ..moveTo(87, 154)
      ..quadraticBezierTo(150, 178, 213, 154);

    canvas.drawPath(yoke, seamPaint);
  }

  // ---------------------------------------------------------------------------
  // Original price tag
  // ---------------------------------------------------------------------------

  void _drawPriceTag(Canvas canvas) {
    final stringPaint = Paint()
      ..color = const Color(0xFF8A7968)
      ..strokeWidth = 1.2;

    canvas.drawLine(
      const Offset(188, 118),
      const Offset(212, 150),
      stringPaint,
    );

    final tagRect = RRect.fromRectAndRadius(
      const Rect.fromLTWH(195, 148, 43, 55),
      const Radius.circular(3),
    );

    final tagPaint = Paint()
      ..color = const Color(0xFFF0E8DA);

    canvas.drawShadow(
      Path()..addRRect(tagRect),
      Colors.black.withValues(alpha: 0.15),
      4,
      true,
    );

    canvas.drawRRect(tagRect, tagPaint);

    final holePaint = Paint()
      ..color = const Color(0xFF9B826A);

    canvas.drawCircle(const Offset(216, 154), 2, holePaint);

    final borderPaint = Paint()
      ..color = const Color(0xFFC8B9A4)
      ..style = PaintingStyle.stroke
      ..strokeWidth = 0.8;

    canvas.drawRRect(tagRect, borderPaint);

    final textPainter = TextPainter(
      text: const TextSpan(
        text: 'NEW',
        style: TextStyle(
          color: Color(0xFF6B5847),
          fontSize: 8,
          fontWeight: FontWeight.w700,
          letterSpacing: 0.5,
        ),
      ),
      textDirection: TextDirection.ltr,
    );

    textPainter.layout();
    textPainter.paint(canvas, const Offset(203, 174));
  }

  // ---------------------------------------------------------------------------
  // Color helpers
  // ---------------------------------------------------------------------------

  Color _shade(Color color, double amount) {
    final hsl = HSLColor.fromColor(color);

    return hsl
        .withLightness(
          (hsl.lightness - amount).clamp(0.0, 1.0),
        )
        .toColor();
  }

  Color _highlight(Color color) {
    final hsl = HSLColor.fromColor(color);

    return hsl
        .withLightness(
          (hsl.lightness + 0.15).clamp(0.0, 1.0),
        )
        .toColor();
  }

  @override
  bool shouldRepaint(covariant GarmentPainter oldDelegate) {
    return oldDelegate.hoodieColor != hoodieColor ||
        oldDelegate.showBack != showBack ||
        oldDelegate.showPriceTag != showPriceTag ||
        oldDelegate.viewAngle != viewAngle;
  }
}
