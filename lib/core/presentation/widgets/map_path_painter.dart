import 'package:flutter/material.dart';

/// Jalur "jejak kaki" bertitik yang menghubungkan pos-pos di peta.
///
/// [points] adalah titik pusat setiap pos (koordinat yang sama dipakai
/// untuk menaruh gelembung pos dan avatar, jadi jalur selalu pas).
/// Ruas sebelum [completedSegments] digambar terang (sudah dilewati),
/// sisanya lebih pudar.
class MapPathPainter extends CustomPainter {
  final List<Offset> points;
  final int completedSegments;

  MapPathPainter({
    required this.points,
    required this.completedSegments,
  });

  static const double _dotSpacing = 18;

  @override
  void paint(Canvas canvas, Size size) {
    if (points.length < 2) return;

    final roadPaint = Paint()
      ..color = const Color(0x33FFFFFF)
      ..style = PaintingStyle.stroke
      ..strokeWidth = 26
      ..strokeCap = StrokeCap.round;
    final doneDot = Paint()..color = Colors.white;
    final todoDot = Paint()..color = Colors.white.withValues(alpha: 0.55);

    for (int i = 0; i < points.length - 1; i++) {
      final start = points[i];
      final end = points[i + 1];
      final control = Offset((start.dx + end.dx) / 2, start.dy + (end.dy - start.dy) * 0.15);
      final segment = Path()
        ..moveTo(start.dx, start.dy)
        ..quadraticBezierTo(control.dx, control.dy, end.dx, end.dy);

      // "Jalan setapak" lebar dan lembut di bawah titik-titik.
      canvas.drawPath(segment, roadPaint);

      final done = i < completedSegments;
      final paint = done ? doneDot : todoDot;
      final radius = done ? 5.0 : 4.0;
      for (final metric in segment.computeMetrics()) {
        for (double d = 0; d < metric.length; d += _dotSpacing) {
          final tangent = metric.getTangentForOffset(d);
          if (tangent != null) canvas.drawCircle(tangent.position, radius, paint);
        }
      }
    }
  }

  @override
  bool shouldRepaint(covariant MapPathPainter oldDelegate) {
    if (oldDelegate.completedSegments != completedSegments) return true;
    if (oldDelegate.points.length != points.length) return true;
    for (int i = 0; i < points.length; i++) {
      if (oldDelegate.points[i] != points[i]) return true;
    }
    return false;
  }
}
