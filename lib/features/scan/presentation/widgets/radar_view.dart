import 'dart:math' as math;

import 'package:flutter/material.dart';

import '../../../../app/theme.dart';
import '../../domain/signal_source.dart';

class RadarView extends StatelessWidget {
  final List<SignalSource> sources;
  final String? selectedId;
  final double maxMeters;
  final Animation<double> sweep;
  final ValueChanged<String> onSelect;

  const RadarView({
    super.key,
    required this.sources,
    required this.selectedId,
    required this.sweep,
    required this.onSelect,
    this.maxMeters = 20,
  });

  @override
  Widget build(BuildContext context) {
    return AspectRatio(
      aspectRatio: 1,
      child: AnimatedBuilder(
        animation: sweep,
        builder: (context, _) {
          return LayoutBuilder(
            builder: (context, constraints) {
              final size = math.min(constraints.maxWidth, constraints.maxHeight);
              return Center(
                child: SizedBox(
                  width: size,
                  height: size,
                  child: GestureDetector(
                    onTapUp: (details) => _handleTap(details.localPosition, size),
                    child: CustomPaint(
                      painter: _RadarPainter(
                        sources: sources,
                        selectedId: selectedId,
                        sweepTurns: sweep.value,
                        maxMeters: maxMeters,
                      ),
                    ),
                  ),
                ),
              );
            },
          );
        },
      ),
    );
  }

  void _handleTap(Offset local, double size) {
    final center = Offset(size / 2, size / 2);
    final radius = size / 2;
    // Find nearest blip within tap tolerance.
    String? bestId;
    double bestDist = 18; // px tolerance
    for (final s in sources) {
      final pos = _blipPosition(s, center, radius, maxMeters);
      final d = (pos - local).distance;
      if (d < bestDist) {
        bestDist = d;
        bestId = s.id;
      }
    }
    if (bestId != null) onSelect(bestId);
  }

  static Offset _blipPosition(
    SignalSource s,
    Offset center,
    double radius,
    double maxMeters,
  ) {
    final clamped = s.distanceMeters.clamp(0.0, maxMeters);
    final r = (clamped / maxMeters) * (radius * 0.9);
    final angle = _angleForId(s.id);
    return Offset(
      center.dx + math.cos(angle) * r,
      center.dy + math.sin(angle) * r,
    );
  }

  static double _angleForId(String id) {
    // Stable fake angle based on hash.
    int hash = 0;
    for (final code in id.codeUnits) {
      hash = (hash * 31 + code) & 0x7fffffff;
    }
    final normalized = (hash % 3600) / 3600.0;
    return normalized * math.pi * 2;
  }
}

class _RadarPainter extends CustomPainter {
  final List<SignalSource> sources;
  final String? selectedId;
  final double sweepTurns;
  final double maxMeters;

  _RadarPainter({
    required this.sources,
    required this.selectedId,
    required this.sweepTurns,
    required this.maxMeters,
  });

  @override
  void paint(Canvas canvas, Size size) {
    final center = Offset(size.width / 2, size.height / 2);
    final radius = size.width / 2;

    _drawBackground(canvas, center, radius);
    _drawGrid(canvas, center, radius);
    _drawSweep(canvas, center, radius);
    _drawBlips(canvas, center, radius);
    _drawCenter(canvas, center);
    _drawLabels(canvas, center, radius);
  }

  void _drawBackground(Canvas canvas, Offset center, double radius) {
    final bgPaint = Paint()
      ..shader = const RadialGradient(
        colors: [Color(0xFF0A1A22), Color(0xFF05090E), Color(0xFF020406)],
        stops: [0.0, 0.65, 1.0],
      ).createShader(Rect.fromCircle(center: center, radius: radius));
    canvas.drawCircle(center, radius, bgPaint);

    final rim = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = 2
      ..color = AppColors.neonCyan.withValues(alpha: 0.7);
    canvas.drawCircle(center, radius - 1, rim);

    final outerGlow = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = 6
      ..color = AppColors.neonCyan.withValues(alpha: 0.08)
      ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 6);
    canvas.drawCircle(center, radius - 2, outerGlow);
  }

  void _drawGrid(Canvas canvas, Offset center, double radius) {
    final ringPaint = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1
      ..color = AppColors.neonCyan.withValues(alpha: 0.18);
    final ringPaintStrong = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1
      ..color = AppColors.neonCyan.withValues(alpha: 0.28);

    for (int i = 1; i <= 4; i++) {
      final r = radius * 0.9 * (i / 4);
      canvas.drawCircle(center, r, i % 2 == 0 ? ringPaintStrong : ringPaint);
    }

    final linePaint = Paint()
      ..strokeWidth = 1
      ..color = AppColors.neonCyan.withValues(alpha: 0.12);
    canvas.drawLine(Offset(center.dx - radius, center.dy),
        Offset(center.dx + radius, center.dy), linePaint);
    canvas.drawLine(Offset(center.dx, center.dy - radius),
        Offset(center.dx, center.dy + radius), linePaint);

    // Diagonals
    final diag = Paint()
      ..strokeWidth = 1
      ..color = AppColors.neonCyan.withValues(alpha: 0.07);
    for (final a in [math.pi / 4, 3 * math.pi / 4]) {
      final dx = math.cos(a) * radius;
      final dy = math.sin(a) * radius;
      canvas.drawLine(
          Offset(center.dx - dx, center.dy - dy),
          Offset(center.dx + dx, center.dy + dy),
          diag);
    }
  }

  void _drawSweep(Canvas canvas, Offset center, double radius) {
    final sweepAngle = sweepTurns * math.pi * 2;
    final rect = Rect.fromCircle(center: center, radius: radius * 0.95);
    final gradient = SweepGradient(
      startAngle: sweepAngle - 0.6,
      endAngle: sweepAngle,
      colors: [
        Colors.transparent,
        AppColors.neonCyan.withValues(alpha: 0.0),
        AppColors.neonCyan.withValues(alpha: 0.12),
        AppColors.neonLime.withValues(alpha: 0.28),
      ],
      stops: const [0.0, 0.55, 0.85, 1.0],
      transform: GradientRotation(sweepAngle - 0.6),
    );
    final paint = Paint()..shader = gradient.createShader(rect);
    canvas.drawArc(rect, sweepAngle - 0.6, 0.6, true, paint);

    // Sweep line
    final lineEnd = Offset(
      center.dx + math.cos(sweepAngle) * radius * 0.95,
      center.dy + math.sin(sweepAngle) * radius * 0.95,
    );
    final linePaint = Paint()
      ..strokeWidth = 2
      ..color = AppColors.neonLime.withValues(alpha: 0.75)
      ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 2);
    canvas.drawLine(center, lineEnd, linePaint);
  }

  void _drawBlips(Canvas canvas, Offset center, double radius) {
    for (final s in sources) {
      final pos = RadarView._blipPosition(s, center, radius, maxMeters);
      final isSelected = s.id == selectedId;
      final color =
          s.kind == SignalKind.bluetooth ? AppColors.neonCyan : AppColors.neonMagenta;

      // Glow
      final glow = Paint()
        ..color = color.withValues(alpha: isSelected ? 0.35 : 0.18)
        ..maskFilter = MaskFilter.blur(BlurStyle.normal, isSelected ? 10 : 6);
      canvas.drawCircle(pos, isSelected ? 8 : 5, glow);

      // Core
      final core = Paint()..color = color.withValues(alpha: 0.95);
      canvas.drawCircle(pos, isSelected ? 4.5 : 3.2, core);

      // Selection ring
      if (isSelected) {
        final ring = Paint()
          ..style = PaintingStyle.stroke
          ..strokeWidth = 1.5
          ..color = AppColors.neonLime.withValues(alpha: 0.9);
        canvas.drawCircle(pos, 9, ring);
      }
    }
  }

  void _drawCenter(Canvas canvas, Offset center) {
    final glow = Paint()
      ..color = AppColors.neonLime.withValues(alpha: 0.25)
      ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 8);
    canvas.drawCircle(center, 8, glow);
    final dot = Paint()..color = AppColors.neonLime;
    canvas.drawCircle(center, 3.5, dot);
  }

  void _drawLabels(Canvas canvas, Offset center, double radius) {
    void tp(String text, Offset offset) {
      final painter = TextPainter(
        text: TextSpan(
          text: text,
          style: TextStyle(
            color: AppColors.neonCyan.withValues(alpha: 0.55),
            fontSize: 9,
            letterSpacing: 0.5,
          ),
        ),
        textDirection: TextDirection.ltr,
      )..layout();
      painter.paint(canvas, offset);
    }

    for (int i = 1; i <= 4; i++) {
      final meters = (maxMeters * i / 4).round();
      final r = radius * 0.9 * (i / 4);
      tp('${meters}m', Offset(center.dx + 4, center.dy - r - 12));
    }
  }

  @override
  bool shouldRepaint(covariant _RadarPainter oldDelegate) {
    return oldDelegate.sweepTurns != sweepTurns ||
        oldDelegate.sources != sources ||
        oldDelegate.selectedId != selectedId ||
        oldDelegate.maxMeters != maxMeters;
  }
}
