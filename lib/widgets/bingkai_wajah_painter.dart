import 'dart:ui';
import 'package:flutter/material.dart';

/// Melukis overlay gelap semi-transparan dengan bingkai oval putus-putus di tengah
/// untuk memandu posisi wajah saat absensi kamera langsung.
class BingkaiWajahPainter extends CustomPainter {
  final Color warnaLatar;
  final Color warnaGaris;

  const BingkaiWajahPainter({
    this.warnaLatar = const Color(0xFF0F1A2C),
    this.warnaGaris = Colors.white,
  });

  @override
  void paint(Canvas canvas, Size size) {
    final rect = Offset.zero & size;

    final double ovalWidth = size.width * 0.64;
    final double ovalHeight = size.height * 0.74;
    final Rect ovalRect = Rect.fromCenter(
      center: Offset(size.width / 2, size.height / 2),
      width: ovalWidth,
      height: ovalHeight,
    );

    final Path backgroundPath = Path()..addRect(rect);
    final Path ovalPath = Path()..addOval(ovalRect);
    final Path overlayPath = Path.combine(
      PathOperation.difference,
      backgroundPath,
      ovalPath,
    );

    final Paint overlayPaint = Paint()
      ..color = warnaLatar.withValues(alpha: 0.66)
      ..style = PaintingStyle.fill;
    canvas.drawPath(overlayPath, overlayPaint);

    final Paint borderPaint = Paint()
      ..color = warnaGaris.withValues(alpha: 0.88)
      ..style = PaintingStyle.stroke
      ..strokeWidth = 2.8;

    _drawDashedPath(canvas, ovalPath, borderPaint, dashWidth: 8, dashSpace: 6);
  }

  void _drawDashedPath(
    Canvas canvas,
    Path path,
    Paint paint, {
    required double dashWidth,
    required double dashSpace,
  }) {
    for (final PathMetric metric in path.computeMetrics()) {
      double distance = 0.0;
      while (distance < metric.length) {
        final double length = distance + dashWidth > metric.length
            ? metric.length - distance
            : dashWidth;
        canvas.drawPath(metric.extractPath(distance, distance + length), paint);
        distance += dashWidth + dashSpace;
      }
    }
  }

  @override
  bool shouldRepaint(covariant BingkaiWajahPainter oldDelegate) =>
      oldDelegate.warnaLatar != warnaLatar ||
      oldDelegate.warnaGaris != warnaGaris;
}
