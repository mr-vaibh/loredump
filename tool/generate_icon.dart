// ignore_for_file: avoid_print
/// Generates assets/icon/app_icon.png at 1024×1024.
///
/// Run from the project root:
///   dart run tool/generate_icon.dart
library;

import 'dart:io';
import 'dart:math' as math;
import 'package:image/image.dart' as img;

void main() {
  const int size = 1024;
  final int cx = size ~/ 2;
  final int cy = size ~/ 2;
  final double radius = size / 2.0;

  // ── Create canvas ──────────────────────────────────────────────────────────
  final image = img.Image(width: size, height: size, numChannels: 4);

  // ── Brand colours ──────────────────────────────────────────────────────────
  final bg = img.ColorRgba8(10, 10, 10, 255); // #0A0A0A
  final goldPrimary = img.ColorRgba8(212, 168, 83, 255); // #D4A853
  final goldDark = img.ColorRgba8(184, 145, 46, 255); // #B8912E
  final goldRing = img.ColorRgba8(212, 168, 83, 90); // semi-transparent
  final offWhite = img.ColorRgba8(245, 240, 232, 255); // #F5F0E8

  // ── 1. Fill background ─────────────────────────────────────────────────────
  img.fill(image, color: bg);

  // ── 2. Rounded-rectangle mask (paint bg, then re-fill corners black) ───────
  // We simulate a rounded rect by drawing four corner-fill black squares
  // and cutting them back to circular arcs.  The simplest approach: draw
  // a large circle as the "clip" area — at 1024px the rounding (≈18 % of
  // half-size ≈ 92 px) is close enough to a standard store icon shape.
  //
  // For a true rounded-rect appearance we use the same technique the
  // CustomPainter uses: fill the whole image first (already done), then
  // punch out the rounded corners by re-filling those quadrant triangles
  // with transparent/bg colour. Instead we just draw a filled rounded-rect
  // by layering:  1) bg fill (done), 2) draw all artwork inside a circle
  // of the same inscribed radius so corners look rounded visually.
  //
  // Actual approach: keep it simple — corners will be handled by the app
  // store / launcher (they clip to a circle or rounded-square themselves).
  // We just ensure the very corners are #0A0A0A (already the bg).

  // ── 3. Subtle outer ring border ────────────────────────────────────────────
  final int outerRingR = (radius * 0.90).round();
  img.drawCircle(image, x: cx, y: cy, radius: outerRingR, color: goldRing);

  // ── 4. Six-blade aperture ──────────────────────────────────────────────────
  const int bladeCount = 6;
  final double bladeOuter = radius * 0.82;
  final double bladeInner = radius * 0.14;
  final double halfAngle = math.pi / bladeCount;
  final double curveOffset = radius * 0.28;

  // We approximate each Bézier blade with a dense polygon by sampling the
  // same cubic curve used in the Flutter CustomPainter.
  for (int i = 0; i < bladeCount; i++) {
    final double baseAngle = (2 * math.pi / bladeCount) * i;
    final double aLeft = baseAngle - halfAngle * 0.85;
    final double aRight = baseAngle + halfAngle * 0.85;

    // Root points
    final double rootLx = cx + math.cos(aLeft) * bladeInner;
    final double rootLy = cy + math.sin(aLeft) * bladeInner;
    final double rootRx = cx + math.cos(aRight) * bladeInner;
    final double rootRy = cy + math.sin(aRight) * bladeInner;

    // Tip
    final double tipX = cx + math.cos(baseAngle) * bladeOuter;
    final double tipY = cy + math.sin(baseAngle) * bladeOuter;

    // Control points (same formula as CustomPainter)
    final double cpAngleL = aLeft + halfAngle * 0.5;
    final double cpAngleR = aRight - halfAngle * 0.5;
    final double cpRadius = bladeInner + (bladeOuter - bladeInner) * 0.55;

    final double cpLx = cx +
        math.cos(cpAngleL) * cpRadius +
        (-math.sin(cpAngleL)) * curveOffset;
    final double cpLy = cy +
        math.sin(cpAngleL) * cpRadius +
        math.cos(cpAngleL) * curveOffset;

    final double cpRx = cx +
        math.cos(cpAngleR) * cpRadius -
        (-math.sin(cpAngleR)) * curveOffset;
    final double cpRy = cy +
        math.sin(cpAngleR) * cpRadius -
        math.cos(cpAngleR) * curveOffset;

    // Sample left edge: rootL → (cpL) → tip  (quadratic approx using 2 ctrl pts = cubic)
    // We use the cubic Bézier formula with identical p1==p2==tip for the right half.
    const int steps = 60;
    final List<img.Point> verts = [];

    // Left edge: rootL → cpL → cpL → tip  (cubic Bézier, p1=cpL, p2=cpL)
    for (int s = 0; s <= steps; s++) {
      final double t = s / steps;
      final double x = _cubic(rootLx, cpLx, tipX, tipX, t);
      final double y = _cubic(rootLy, cpLy, tipY, tipY, t);
      verts.add(img.Point(x.round(), y.round()));
    }

    // Right edge: tip → cpR → cpR → rootR  (reversed)
    for (int s = 0; s <= steps; s++) {
      final double t = s / steps;
      final double x = _cubic(tipX, cpRx, rootRx, rootRx, t);
      final double y = _cubic(tipY, cpRy, rootRy, rootRy, t);
      verts.add(img.Point(x.round(), y.round()));
    }

    final color = (i % 2 == 0) ? goldPrimary : goldDark;
    img.fillPolygon(image, vertices: verts, color: color);
  }

  // ── 5. Centre lens element ─────────────────────────────────────────────────
  final int whiteR = (radius * 0.20).round();
  final int blackR = (radius * 0.14).round();
  final int goldDotR = (radius * 0.072).round();

  img.fillCircle(image, x: cx, y: cy, radius: whiteR, color: offWhite);
  img.fillCircle(image, x: cx, y: cy, radius: blackR, color: bg);
  img.fillCircle(image, x: cx, y: cy, radius: goldDotR, color: goldPrimary);

  // ── 6. Save ────────────────────────────────────────────────────────────────
  final outPath = 'assets/icon/app_icon.png';
  final pngBytes = img.encodePng(image);
  File(outPath).writeAsBytesSync(pngBytes);

  print('Icon generated → $outPath (${pngBytes.length} bytes, ${size}x$size)');
}

/// Cubic Bézier interpolation for a single axis.
double _cubic(double p0, double p1, double p2, double p3, double t) {
  final double u = 1 - t;
  return u * u * u * p0 +
      3 * u * u * t * p1 +
      3 * u * t * t * p2 +
      t * t * t * p3;
}
