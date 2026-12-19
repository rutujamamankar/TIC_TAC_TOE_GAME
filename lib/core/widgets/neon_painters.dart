import 'dart:math';
import 'package:flutter/material.dart';
import '../theme/app_theme.dart';

/// Helper to draw neon strokes with outer blur + bright inner core
void drawNeonPath(Canvas canvas, Path path, Color color, double strokeWidth) {
  final outerGlow = Paint()
    ..color = color.withValues(alpha: 0.65)
    ..style = PaintingStyle.stroke
    ..strokeWidth = strokeWidth * 2.4
    ..strokeCap = StrokeCap.round
    ..strokeJoin = StrokeJoin.round
    ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 10);

  final midGlow = Paint()
    ..color = color
    ..style = PaintingStyle.stroke
    ..strokeWidth = strokeWidth * 1.2
    ..strokeCap = StrokeCap.round
    ..strokeJoin = StrokeJoin.round;

  final innerCore = Paint()
    ..color = Colors.white.withValues(alpha: 0.92)
    ..style = PaintingStyle.stroke
    ..strokeWidth = strokeWidth * 0.42
    ..strokeCap = StrokeCap.round
    ..strokeJoin = StrokeJoin.round;

  canvas.drawPath(path, outerGlow);
  canvas.drawPath(path, midGlow);
  canvas.drawPath(path, innerCore);
}

/// Glowing Neon X Symbol
class NeonXPainter extends CustomPainter {
  final Color color;
  final double progress;
  final double strokeWidth;

  NeonXPainter({
    this.color = NeonColors.neonPink,
    this.progress = 1.0,
    this.strokeWidth = 6.0,
  });

  @override
  void paint(Canvas canvas, Size size) {
    final pad = size.width * 0.22;
    final w = size.width;
    final h = size.height;

    final path = Path();
    // First stroke (top-left to bottom-right)
    final p1 = (progress * 2).clamp(0.0, 1.0);
    if (p1 > 0) {
      path.moveTo(pad, pad);
      path.lineTo(pad + (w - 2 * pad) * p1, pad + (h - 2 * pad) * p1);
    }

    // Second stroke (top-right to bottom-left)
    final p2 = ((progress - 0.5) * 2).clamp(0.0, 1.0);
    if (p2 > 0) {
      path.moveTo(w - pad, pad);
      path.lineTo((w - pad) - (w - 2 * pad) * p2, pad + (h - 2 * pad) * p2);
    }

    drawNeonPath(canvas, path, color, strokeWidth);
  }

  @override
  bool shouldRepaint(covariant NeonXPainter old) =>
      old.progress != progress || old.color != color;
}

/// Glowing Neon O Symbol
class NeonOPainter extends CustomPainter {
  final Color color;
  final double progress;
  final double strokeWidth;

  NeonOPainter({
    this.color = NeonColors.neonCyan,
    this.progress = 1.0,
    this.strokeWidth = 6.0,
  });

  @override
  void paint(Canvas canvas, Size size) {
    final center = Offset(size.width / 2, size.height / 2);
    final radius = (size.width * 0.56) / 2;

    final path = Path()
      ..addArc(
        Rect.fromCircle(center: center, radius: radius),
        -pi / 2,
        2 * pi * progress,
      );

    drawNeonPath(canvas, path, color, strokeWidth);
  }

  @override
  bool shouldRepaint(covariant NeonOPainter old) =>
      old.progress != progress || old.color != color;
}

/// Animated Orbital Ring around the Splash XO Emblem
class SplashOrbitPainter extends CustomPainter {
  final double rotation;
  SplashOrbitPainter({required this.rotation});

  @override
  void paint(Canvas canvas, Size size) {
    final center = Offset(size.width / 2, size.height / 2);
    final outerRadius = size.width * 0.45;
    final innerRadius = size.width * 0.38;

    final cyanArc = Path()
      ..addArc(
        Rect.fromCircle(center: center, radius: outerRadius),
        rotation,
        pi * 0.85,
      )
      ..addArc(
        Rect.fromCircle(center: center, radius: innerRadius),
        -rotation * 1.4,
        pi * 0.65,
      );

    final pinkArc = Path()
      ..addArc(
        Rect.fromCircle(center: center, radius: outerRadius),
        rotation + pi,
        pi * 0.85,
      )
      ..addArc(
        Rect.fromCircle(center: center, radius: innerRadius),
        -rotation * 1.4 + pi,
        pi * 0.65,
      );

    drawNeonPath(canvas, cyanArc, NeonColors.neonCyan, 2.5);
    drawNeonPath(canvas, pinkArc, NeonColors.neonPink, 2.5);
  }

  @override
  bool shouldRepaint(covariant SplashOrbitPainter old) =>
      old.rotation != rotation;
}

/// Animated Laser Line across the 3 Winning Cells
class WinningLinePainter extends CustomPainter {
  final List<int> winningIndices;
  final double progress;
  final Color color;

  WinningLinePainter({
    required this.winningIndices,
    required this.progress,
    required this.color,
  });

  Offset _cellCenter(int index, Size size) {
    final cellW = size.width / 3;
    final cellH = size.height / 3;
    final row = index ~/ 3;
    final col = index % 3;
    return Offset(col * cellW + cellW / 2, row * cellH + cellH / 2);
  }

  @override
  void paint(Canvas canvas, Size size) {
    if (winningIndices.length < 3 || progress <= 0) return;

    final start = _cellCenter(winningIndices.first, size);
    final end = _cellCenter(winningIndices.last, size);
    final currentEnd = Offset.lerp(start, end, progress)!;

    final path = Path()
      ..moveTo(start.dx, start.dy)
      ..lineTo(currentEnd.dx, currentEnd.dy);

    drawNeonPath(canvas, path, color, 5.5);
  }

  @override
  bool shouldRepaint(covariant WinningLinePainter old) =>
      old.progress != progress || old.winningIndices != winningIndices;
}

/// Custom Neon Trophy for the Result Screen
class NeonTrophyPainter extends CustomPainter {
  final Color primaryColor;
  final Color secondaryColor;

  NeonTrophyPainter({
    this.primaryColor = NeonColors.neonCyan,
    this.secondaryColor = NeonColors.neonPink,
  });

  @override
  void paint(Canvas canvas, Size size) {
    final w = size.width;
    final h = size.height;

    final cupPath = Path()
      ..moveTo(w * 0.28, h * 0.18)
      ..lineTo(w * 0.72, h * 0.18)
      ..lineTo(w * 0.66, h * 0.50)
      ..quadraticBezierTo(w * 0.50, h * 0.64, w * 0.34, h * 0.50)
      ..close()
      // Stem & Base
      ..moveTo(w * 0.50, h * 0.58)
      ..lineTo(w * 0.50, h * 0.78)
      ..moveTo(w * 0.32, h * 0.78)
      ..lineTo(w * 0.68, h * 0.78)
      ..moveTo(w * 0.26, h * 0.86)
      ..lineTo(w * 0.74, h * 0.86);

    final handlesPath = Path()
      ..moveTo(w * 0.28, h * 0.24)
      ..quadraticBezierTo(w * 0.12, h * 0.24, w * 0.16, h * 0.40)
      ..quadraticBezierTo(w * 0.20, h * 0.48, w * 0.32, h * 0.45)
      ..moveTo(w * 0.72, h * 0.24)
      ..quadraticBezierTo(w * 0.88, h * 0.24, w * 0.84, h * 0.40)
      ..quadraticBezierTo(w * 0.80, h * 0.48, w * 0.68, h * 0.45);

    drawNeonPath(canvas, cupPath, primaryColor, 2.8);
    drawNeonPath(canvas, handlesPath, secondaryColor, 2.5);
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}

/// Custom Neon Player Icon
class NeonPlayerIconPainter extends CustomPainter {
  final Color color;
  NeonPlayerIconPainter({required this.color});

  @override
  void paint(Canvas canvas, Size size) {
    final w = size.width;
    final h = size.height;
    final path = Path()
      ..addOval(Rect.fromCircle(center: Offset(w * 0.5, h * 0.32), radius: w * 0.18))
      ..moveTo(w * 0.20, h * 0.84)
      ..quadraticBezierTo(w * 0.20, h * 0.58, w * 0.50, h * 0.58)
      ..quadraticBezierTo(w * 0.80, h * 0.58, w * 0.80, h * 0.84)
      ..close();

    drawNeonPath(canvas, path, color, 2.4);
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}

/// Custom Neon AI Microchip Icon
class NeonAiChipPainter extends CustomPainter {
  final Color color;
  NeonAiChipPainter({required this.color});

  @override
  void paint(Canvas canvas, Size size) {
    final w = size.width;
    final h = size.height;
    final path = Path()
      ..addRRect(RRect.fromRectAndRadius(
        Rect.fromLTWH(w * 0.24, h * 0.24, w * 0.52, h * 0.52),
        const Radius.circular(6),
      ))
      ..addRect(Rect.fromLTWH(w * 0.38, h * 0.38, w * 0.24, h * 0.24));

    // Pins on all 4 sides
    for (final ratio in [0.36, 0.50, 0.64]) {
      path
        ..moveTo(w * ratio, h * 0.12)
        ..lineTo(w * ratio, h * 0.24)
        ..moveTo(w * ratio, h * 0.76)
        ..lineTo(w * ratio, h * 0.88)
        ..moveTo(w * 0.12, h * ratio)
        ..lineTo(w * 0.24, h * ratio)
        ..moveTo(w * 0.76, h * ratio)
        ..lineTo(w * 0.88, h * ratio);
    }

    drawNeonPath(canvas, path, color, 2.2);
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}