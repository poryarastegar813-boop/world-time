import 'dart:math' as math;
import 'package:material_ui/material_ui.dart';

/// Minimal radial clock-burst badge seen in the top-left of the Focus Clock screen.
class RadialDialLogo extends StatelessWidget {
  const RadialDialLogo({
    super.key,
    required this.backgroundColor,
    required this.markColor,
    this.size = 44,
    this.onTap,
    this.tooltip,
  });

  final Color backgroundColor;
  final Color markColor;
  final double size;
  final VoidCallback? onTap;
  final String? tooltip;

  @override
  Widget build(BuildContext context) {
    final badge = Container(
      width: size,
      height: size,
      decoration: BoxDecoration(
        color: backgroundColor,
        shape: BoxShape.circle,
      ),
      child: CustomPaint(
        painter: _RadialDialPainter(color: markColor),
      ),
    );

    if (onTap == null) return badge;
    final interactive = GestureDetector(
      onTap: onTap,
      behavior: HitTestBehavior.opaque,
      child: badge,
    );
    if (tooltip == null) return interactive;
    return Tooltip(message: tooltip!, child: interactive);
  }
}

class _RadialDialPainter extends CustomPainter {
  _RadialDialPainter({required this.color});

  final Color color;

  @override
  void paint(Canvas canvas, Size size) {
    final center = Offset(size.width / 2, size.height / 2);
    final inner = size.width * 0.16;
    final outer = size.width * 0.30;
    final stroke = Paint()
      ..color = color
      ..strokeWidth = size.width * 0.044
      ..strokeCap = StrokeCap.round;

    const count = 10;
    for (var i = 0; i < count; i++) {
      final angle = (i * 2 * math.pi / count) - math.pi / 2;
      if (i == 2) {
        // Subtle single dot accent at ~2 o'clock matching the iconic minimal mark.
        final dotR = (inner + outer) * 0.5;
        canvas.drawCircle(
          Offset(
            center.dx + math.cos(angle) * dotR,
            center.dy + math.sin(angle) * dotR,
          ),
          size.width * 0.036,
          Paint()..color = color,
        );
        continue;
      }
      final p1 = Offset(
        center.dx + math.cos(angle) * inner,
        center.dy + math.sin(angle) * inner,
      );
      final p2 = Offset(
        center.dx + math.cos(angle) * outer,
        center.dy + math.sin(angle) * outer,
      );
      canvas.drawLine(p1, p2, stroke);
    }
  }

  @override
  bool shouldRepaint(covariant _RadialDialPainter oldDelegate) =>
      oldDelegate.color != color;
}

/// Crisp warm yellow sun icon for daytime cards and solar duration row.
class SunDotIcon extends StatelessWidget {
  const SunDotIcon({
    super.key,
    required this.color,
    this.size = 16,
  });

  final Color color;
  final double size;

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: size,
      height: size,
      child: CustomPaint(painter: _SunPainter(color: color)),
    );
  }
}

class _SunPainter extends CustomPainter {
  _SunPainter({required this.color});

  final Color color;

  @override
  void paint(Canvas canvas, Size size) {
    final center = Offset(size.width / 2, size.height / 2);
    final coreR = size.width * 0.25;
    final inner = size.width * 0.36;
    final outer = size.width * 0.47;

    canvas.drawCircle(center, coreR, Paint()..color = color);

    final rayPaint = Paint()
      ..color = color
      ..strokeWidth = size.width * 0.085
      ..strokeCap = StrokeCap.round;

    for (var i = 0; i < 8; i++) {
      final a = i * math.pi / 4;
      canvas.drawLine(
        Offset(
          center.dx + math.cos(a) * inner,
          center.dy + math.sin(a) * inner,
        ),
        Offset(
          center.dx + math.cos(a) * outer,
          center.dy + math.sin(a) * outer,
        ),
        rayPaint,
      );
    }
  }

  @override
  bool shouldRepaint(covariant _SunPainter oldDelegate) =>
      oldDelegate.color != color;
}

/// Crisp minimal crescent moon icon for nighttime cards.
class CrescentMoonIcon extends StatelessWidget {
  const CrescentMoonIcon({
    super.key,
    required this.color,
    this.size = 16,
  });

  final Color color;
  final double size;

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: size,
      height: size,
      child: CustomPaint(painter: _MoonPainter(color: color)),
    );
  }
}

class _MoonPainter extends CustomPainter {
  _MoonPainter({required this.color});

  final Color color;

  @override
  void paint(Canvas canvas, Size size) {
    final c = Offset(size.width / 2, size.height / 2);
    final r = size.width * 0.40;
    final moon = Path()..addOval(Rect.fromCircle(center: c, radius: r));
    final cutout = Path()
      ..addOval(
        Rect.fromCircle(
          center: Offset(c.dx - r * 0.42, c.dy - r * 0.16),
          radius: r * 0.85,
        ),
      );
    final crescent = Path.combine(PathOperation.difference, moon, cutout);
    canvas.drawPath(crescent, Paint()..color = color);
  }

  @override
  bool shouldRepaint(covariant _MoonPainter oldDelegate) =>
      oldDelegate.color != color;
}
