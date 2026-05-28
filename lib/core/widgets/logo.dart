import 'dart:math' as math;
import 'package:flutter/material.dart';

/// LoreDumpLogo — a camera-aperture / dramatic-eye logo for LoreDump.
///
/// Usage:
///   LoreDumpLogo(size: 48)   // small / nav-bar
///   LoreDumpLogo(size: 512)  // large / splash
class LoreDumpLogo extends StatelessWidget {
  const LoreDumpLogo({super.key, required this.size});

  final double size;

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: size,
      height: size,
      child: CustomPaint(
        painter: _AperturePainter(),
      ),
    );
  }
}

class _AperturePainter extends CustomPainter {
  // Brand colours
  static const Color _bg = Color(0xFF0A0A0A);
  static const Color _goldPrimary = Color(0xFFD4A853);
  static const Color _goldDark = Color(0xFFB8912E);
  static const Color _offWhite = Color(0xFFF5F0E8);

  @override
  void paint(Canvas canvas, Size size) {
    final double w = size.width;
    final double h = size.height;
    final Offset center = Offset(w / 2, h / 2);
    final double radius = math.min(w, h) / 2;

    // ── 1. Rounded-rectangle background ─────────────────────────────────────
    final rrect = RRect.fromRectAndRadius(
      Rect.fromLTWH(0, 0, w, h),
      Radius.circular(radius * 0.18),
    );
    canvas.drawRRect(rrect, Paint()..color = _bg);

    // Clip everything to the rounded rect
    canvas.save();
    canvas.clipRRect(rrect);

    // ── 2. Subtle outer ring border ──────────────────────────────────────────
    canvas.drawCircle(
      center,
      radius * 0.90,
      Paint()
        ..color = _goldPrimary.withValues(alpha: 0.35)
        ..style = PaintingStyle.stroke
        ..strokeWidth = radius * 0.018,
    );

    // ── 3. Six-blade gold aperture ───────────────────────────────────────────
    //
    // Each blade is a tapered, slightly curved fan shape built with a cubic
    // Bézier path.  Blades alternate between _goldPrimary and _goldDark to
    // give the depth / layering effect you'd see on a real iris.
    const int bladeCount = 6;
    final double bladeOuter = radius * 0.82; // tip radius
    final double bladeInner = radius * 0.14; // root radius (meets lens)
    final double halfAngle = math.pi / bladeCount; // half the arc per blade
    final double curveOffset = radius * 0.28; // lateral Bézier bulge

    for (int i = 0; i < bladeCount; i++) {
      final double baseAngle = (2 * math.pi / bladeCount) * i;
      // Each blade spans from (baseAngle - halfAngle) to (baseAngle + halfAngle)
      final double aLeft = baseAngle - halfAngle * 0.85;
      final double aRight = baseAngle + halfAngle * 0.85;

      // Root points (inner circle edge)
      final Offset rootLeft = center +
          Offset(math.cos(aLeft), math.sin(aLeft)) * bladeInner;
      final Offset rootRight = center +
          Offset(math.cos(aRight), math.sin(aRight)) * bladeInner;

      // Tip point (outer circle, at blade centre angle)
      final Offset tip = center +
          Offset(math.cos(baseAngle), math.sin(baseAngle)) * bladeOuter;

      // Control points give the blade a slight curve / sweep
      final double cpAngleL = aLeft + halfAngle * 0.5;
      final double cpAngleR = aRight - halfAngle * 0.5;
      final double cpRadius = bladeInner + (bladeOuter - bladeInner) * 0.55;

      final Offset cpLeft = center +
          Offset(math.cos(cpAngleL), math.sin(cpAngleL)) * cpRadius +
          Offset(-math.sin(cpAngleL), math.cos(cpAngleL)) * curveOffset;
      final Offset cpRight = center +
          Offset(math.cos(cpAngleR), math.sin(cpAngleR)) * cpRadius -
          Offset(-math.sin(cpAngleR), math.cos(cpAngleR)) * curveOffset;

      final path = Path()
        ..moveTo(rootLeft.dx, rootLeft.dy)
        ..cubicTo(
          cpLeft.dx, cpLeft.dy,
          tip.dx, tip.dy,
          tip.dx, tip.dy,
        )
        ..cubicTo(
          tip.dx, tip.dy,
          cpRight.dx, cpRight.dy,
          rootRight.dx, rootRight.dy,
        )
        ..close();

      final color = (i % 2 == 0) ? _goldPrimary : _goldDark;
      canvas.drawPath(path, Paint()..color = color);
    }

    // ── 4. Centre lens element ───────────────────────────────────────────────
    // White ring
    canvas.drawCircle(
      center,
      radius * 0.20,
      Paint()..color = _offWhite,
    );
    // Black inner ring (creates the ring-within-ring lens look)
    canvas.drawCircle(
      center,
      radius * 0.14,
      Paint()..color = _bg,
    );
    // Gold centre dot
    canvas.drawCircle(
      center,
      radius * 0.072,
      Paint()..color = _goldPrimary,
    );

    canvas.restore();
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}
