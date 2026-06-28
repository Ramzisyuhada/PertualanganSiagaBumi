import 'dart:math' as math;
import 'package:flutter/material.dart';

/// Menggambar jalur petualangan berbentuk titik-titik (seperti jejak
/// langkah) yang menghubungkan setiap level secara zig-zag kiri-kanan,
/// dengan sedikit animasi "berjalan" lewat [animationValue].
class MapPathPainter extends CustomPainter {
  final int total;
  final double animationValue; // 0..1, looping, dipakai buat efek dash bergerak

  MapPathPainter({
    required this.total,
    required this.animationValue,
  });

  Offset _bubblePosition(int index, Size size) {
    const spacing = 170.0;
    final x = (index % 2 == 0) ? 86.0 : size.width - 86.0;
    final y = index * spacing + 110.0 + 39; // 39 = setengah tinggi bubble
    return Offset(x, y);
  }

  @override
  void paint(Canvas canvas, Size size) {
    if (total < 2) return;

    final pathPaint = Paint()
      ..color = Colors.white.withOpacity(0.85)
      ..style = PaintingStyle.stroke
      ..strokeWidth = 6
      ..strokeCap = StrokeCap.round;

    for (int i = 0; i < total - 1; i++) {
      final start = _bubblePosition(i, size);
      final end = _bubblePosition(i + 1, size);

      // Lengkungan lembut antar titik, bukan garis lurus kaku,
      // biar terasa seperti jalan setapak.
      final controlPoint = Offset(
        (start.dx + end.dx) / 2,
        (start.dy + end.dy) / 2,
      );

      final path = Path()
        ..moveTo(start.dx, start.dy)
        ..quadraticBezierTo(
          controlPoint.dx,
          start.dy + (end.dy - start.dy) * 0.4,
          end.dx,
          end.dy,
        );

      _drawDashedPath(canvas, path, pathPaint, animationValue);
    }
  }

  /// Menggambar [path] sebagai rangkaian titik bulat kecil (dot trail)
  /// dengan offset yang bergeser sesuai [progress], memberi kesan
  /// jalurnya "hidup"/berjalan pelan.
  void _drawDashedPath(Canvas canvas, Path path, Paint paint, double progress) {
    const dotSpacing = 16.0;
    const dotRadius = 3.5;

    final metrics = path.computeMetrics();
    final dotPaint = Paint()..color = paint.color;

    for (final metric in metrics) {
      final length = metric.length;
      final offset = progress * dotSpacing;
      double distance = offset % dotSpacing;

      while (distance < length) {
        final tangent = metric.getTangentForOffset(distance);
        if (tangent != null) {
          canvas.drawCircle(tangent.position, dotRadius, dotPaint);
        }
        distance += dotSpacing;
      }
    }
  }

  @override
  bool shouldRepaint(covariant MapPathPainter oldDelegate) =>
      oldDelegate.animationValue != animationValue ||
      oldDelegate.total != total;
}
