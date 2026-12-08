import 'dart:math';
import 'package:flutter/material.dart';

enum FridayState { idle, listening, thinking, speaking }

class ArcReactor extends StatefulWidget {
  final FridayState state;
  final double size;
  final VoidCallback? onTap;

  const ArcReactor({
    super.key,
    required this.state,
    this.size = 220,
    this.onTap,
  });

  @override
  State<ArcReactor> createState() => _ArcReactorState();
}

class _ArcReactorState extends State<ArcReactor> with TickerProviderStateMixin {
  late final AnimationController _rotationCtrl;
  late final AnimationController _pulseCtrl;
  late final AnimationController _waveCtrl;

  @override
  void initState() {
    super.initState();
    _rotationCtrl = AnimationController(
      vsync: this,
      duration: const Duration(seconds: 12),
    )..repeat();
    _pulseCtrl = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 1600),
    )..repeat(reverse: true);
    _waveCtrl = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 2200),
    )..repeat();
  }

  @override
  void dispose() {
    _rotationCtrl.dispose();
    _pulseCtrl.dispose();
    _waveCtrl.dispose();
    super.dispose();
  }

  Color get _color {
    switch (widget.state) {
      case FridayState.idle:
        return const Color(0xFF35E4E0);
      case FridayState.listening:
        return const Color(0xFF4DE8FF);
      case FridayState.thinking:
        return const Color(0xFFFFB84D);
      case FridayState.speaking:
        return const Color(0xFF6DFFB0);
    }
  }

  double get _speedMultiplier {
    switch (widget.state) {
      case FridayState.idle:
        return 1.0;
      case FridayState.listening:
        return 1.8;
      case FridayState.thinking:
        return 2.6;
      case FridayState.speaking:
        return 1.5;
    }
  }

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: widget.onTap,
      child: AnimatedBuilder(
        animation: Listenable.merge([_rotationCtrl, _pulseCtrl, _waveCtrl]),
        builder: (context, _) {
          final isIdle = widget.state == FridayState.idle;
          final pulse = isIdle
              ? (0.025 * _pulseCtrl.value)
              : (0.075 * _pulseCtrl.value);

          return SizedBox(
            width: widget.size,
            height: widget.size,
            child: CustomPaint(
              painter: _ReactorPainter(
                rotation: _rotationCtrl.value * 2 * pi,
                pulse: pulse,
                pulseRaw: _pulseCtrl.value,
                wave: _waveCtrl.value,
                speedMultiplier: _speedMultiplier,
                color: _color,
                state: widget.state,
              ),
            ),
          );
        },
      ),
    );
  }
}

class _ReactorPainter extends CustomPainter {
  final double rotation;
  final double pulse;
  final double pulseRaw;
  final double wave;
  final double speedMultiplier;
  final Color color;
  final FridayState state;

  _ReactorPainter({
    required this.rotation,
    required this.pulse,
    required this.pulseRaw,
    required this.wave,
    required this.speedMultiplier,
    required this.color,
    required this.state,
  });

  bool get _active => state != FridayState.idle;

  @override
  void paint(Canvas canvas, Size size) {
    final center = size.center(Offset.zero);
    final baseRadius = size.width / 2.25;
    final radius = baseRadius * (1 + pulse);
    final rot = rotation * speedMultiplier;


    final ambientGlow = Paint()
      ..shader = RadialGradient(
        colors: [
          color.withValues(alpha: _active ? 0.22 : 0.11),
          color.withValues(alpha: 0.03),
          Colors.transparent,
        ],
        stops: const [0.15, 0.6, 1.0],
      ).createShader(Rect.fromCircle(center: center, radius: radius * 1.1));
    canvas.drawCircle(center, radius * 1.08, ambientGlow);

    
    final waveRadius = radius * (0.32 + wave * 0.72);
    final waveAlpha = (1.0 - wave) * (_active ? 0.38 : 0.12);
    final wavePaint = Paint()
      ..color = color.withValues(alpha: waveAlpha.clamp(0.0, 1.0))
      ..style = PaintingStyle.stroke
      ..strokeWidth = _active ? 1.8 : 1.0;
    canvas.drawCircle(center, waveRadius, wavePaint);


    _drawRadarTicks(
      canvas: canvas,
      center: center,
      radius: radius * 1.02,
      angleOffset: -rot * 0.35,
      tickCount: 72,
    );

    
    final heavyArcPaint = Paint()
      ..color = color.withValues(alpha: _active ? 0.65 : 0.32)
      ..style = PaintingStyle.stroke
      ..strokeCap = StrokeCap.round
      ..strokeWidth = 2.4;

    final thinArcPaint = Paint()
      ..color = color.withValues(alpha: _active ? 0.42 : 0.20)
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1.0;

    _drawSegmentedRing(canvas, center, radius * 0.92, rot * 0.5, heavyArcPaint, 6, 0.55);
    _drawSegmentedRing(canvas, center, radius * 0.85, -rot * 0.8, thinArcPaint, 12, 0.65);
    _drawSegmentedRing(canvas, center, radius * 0.44, rot * 1.1, heavyArcPaint, 4, 0.60);

    
    final orbitPaint = Paint()
      ..color = color.withValues(alpha: _active ? 0.36 : 0.18)
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1.1;

    final particleGlowPaint = Paint()
      ..color = color.withValues(alpha: _active ? 0.55 : 0.30)
      ..style = PaintingStyle.fill;

    final particleCorePaint = Paint()
      ..color = Colors.white.withValues(alpha: _active ? 0.95 : 0.7)
      ..style = PaintingStyle.fill;

    const int orbitCount = 5;
    for (int i = 0; i < orbitCount; i++) {
      canvas.save();
      canvas.translate(center.dx, center.dy);
      final tilt = (i * pi / orbitCount) + (rot * (i.isEven ? 0.28 : -0.22));
      canvas.rotate(tilt);

      final rect = Rect.fromCenter(
        center: Offset.zero,
        width: radius * 1.66,
        height: radius * 1.66 * (0.26 + (i * 0.08)),
      );

      canvas.drawOval(rect, orbitPaint);

      
      final pAngle = (rot * (1.4 + i * 0.25)) + (i * 1.3);
      final nodeX = cos(pAngle) * (rect.width / 2);
      final nodeY = sin(pAngle) * (rect.height / 2);
      final nodePos = Offset(nodeX, nodeY);

      canvas.drawCircle(nodePos, _active ? 5.2 : 3.6, particleGlowPaint);
      canvas.drawCircle(nodePos, _active ? 2.2 : 1.5, particleCorePaint);

      canvas.restore();
    }

    
    final spokePaint = Paint()
      ..color = color.withValues(alpha: _active ? 0.5 : 0.22)
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1.2;

    final nodeTipPaint = Paint()
      ..color = color.withValues(alpha: _active ? 0.85 : 0.4)
      ..style = PaintingStyle.fill;

    const int numSpikes = 10;
    for (int i = 0; i < numSpikes; i++) {
      final dir = i.isEven ? 0.45 : -0.45;
      final angle = (rot * dir) + (i * (2 * pi / numSpikes));
      final innerR = radius * 0.34;
      final outerR = radius * (i.isEven ? 0.76 : 0.62);

      final start = Offset(
        center.dx + cos(angle) * innerR,
        center.dy + sin(angle) * innerR,
      );
      final end = Offset(
        center.dx + cos(angle) * outerR,
        center.dy + sin(angle) * outerR,
      );
      canvas.drawLine(start, end, spokePaint);
      canvas.drawCircle(end, 1.8, nodeTipPaint);
    }

    
    final coreGlow = Paint()
      ..shader = RadialGradient(
        colors: [
          Colors.white,
          color.withValues(alpha: _active ? 0.95 : 0.65),
          color.withValues(alpha: _active ? 0.25 : 0.08),
          Colors.transparent,
        ],
        stops: const [0.08, 0.35, 0.72, 1.0],
      ).createShader(Rect.fromCircle(center: center, radius: radius * 0.42));
    canvas.drawCircle(center, radius * 0.42, coreGlow);

    
    final coreRim = Paint()
      ..color = Colors.white.withValues(alpha: 0.5 + (pulseRaw * 0.35))
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1.4;
    canvas.drawCircle(center, radius * (0.24 + pulseRaw * 0.03), coreRim);

    
    _drawCoreTriangle(
      canvas: canvas,
      center: center,
      radius: radius * 0.21,
      angle: rot * 0.9,
      color: Colors.white.withValues(alpha: _active ? 0.85 : 0.55),
    );
  }

  void _drawSegmentedRing(
    Canvas canvas,
    Offset center,
    double radius,
    double angleOffset,
    Paint paint,
    int segments,
    double fillRatio,
  ) {
    final rect = Rect.fromCircle(center: center, radius: radius);
    final step = (2 * pi) / segments;
    final sweep = step * fillRatio;
    for (int i = 0; i < segments; i++) {
      canvas.drawArc(rect, angleOffset + (i * step), sweep, false, paint);
    }
  }

  void _drawRadarTicks({
    required Canvas canvas,
    required Offset center,
    required double radius,
    required double angleOffset,
    required int tickCount,
  }) {
    final majorPaint = Paint()
      ..color = color.withValues(alpha: _active ? 0.55 : 0.28)
      ..strokeWidth = 1.4;
    final minorPaint = Paint()
      ..color = color.withValues(alpha: _active ? 0.28 : 0.14)
      ..strokeWidth = 0.8;

    final step = (2 * pi) / tickCount;
    for (int i = 0; i < tickCount; i++) {
      final isMajor = i % 6 == 0;
      final angle = angleOffset + (i * step);
      final inner = radius - (isMajor ? 7.0 : 3.5);
      final p1 = Offset(center.dx + cos(angle) * inner, center.dy + sin(angle) * inner);
      final p2 = Offset(center.dx + cos(angle) * radius, center.dy + sin(angle) * radius);
      canvas.drawLine(p1, p2, isMajor ? majorPaint : minorPaint);
    }
  }

  void _drawCoreTriangle({
    required Canvas canvas,
    required Offset center,
    required double radius,
    required double angle,
    required Color color,
  }) {
    final path = Path();
    for (int i = 0; i < 3; i++) {
      final a = angle + (i * 2 * pi / 3) - (pi / 2);
      final pt = Offset(center.dx + cos(a) * radius, center.dy + sin(a) * radius);
      if (i == 0) {
        path.moveTo(pt.dx, pt.dy);
      } else {
        path.lineTo(pt.dx, pt.dy);
      }
    }
    path.close();

    final triPaint = Paint()
      ..color = color
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1.4;
    canvas.drawPath(path, triPaint);
  }

  @override
  bool shouldRepaint(covariant _ReactorPainter oldDelegate) => true;
}
