import 'dart:math';
import 'package:flutter/material.dart';
import 'package:flutter/scheduler.dart';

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

class _ArcReactorState extends State<ArcReactor>
    with SingleTickerProviderStateMixin {
  late final Ticker _ticker;
  Duration? _lastElapsed;
  double _phase = 0.0;
  double _currentSpeed = 1.0;

  @override
  void initState() {
    super.initState();
    _currentSpeed = _targetSpeed;
    _ticker = createTicker(_onTick)..start();
  }

  void _onTick(Duration elapsed) {
    final dt = _lastElapsed == null
        ? 0.016
        : ((elapsed - _lastElapsed!).inMicroseconds / 1000000.0)
            .clamp(0.0, 0.05);
    _lastElapsed = elapsed;

    _currentSpeed += (_targetSpeed - _currentSpeed) * (dt * 4.0).clamp(0.0, 1.0);

    setState(() {
      _phase += dt * 0.55 * _currentSpeed;
    });
  }

  @override
  void dispose() {
    _ticker.dispose();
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

  double get _targetSpeed {
    switch (widget.state) {
      case FridayState.idle:
        return 1.0;
      case FridayState.listening:
        return 1.85;
      case FridayState.thinking:
        return 2.7;
      case FridayState.speaking:
        return 1.5;
    }
  }

  @override
  Widget build(BuildContext context) {
    final isIdle = widget.state == FridayState.idle;
    final breath = (sin(_phase * 2.2) + 1.0) * 0.5;
    final pulse = isIdle ? (0.022 * breath) : (0.068 * breath);

    return GestureDetector(
      onTap: widget.onTap,
      child: SizedBox(
        width: widget.size,
        height: widget.size,
        child: CustomPaint(
          painter: _ReactorPainter(
            phase: _phase,
            pulse: pulse,
            breath: breath,
            color: _color,
            state: widget.state,
          ),
        ),
      ),
    );
  }
}

class _ReactorPainter extends CustomPainter {
  final double phase;
  final double pulse;
  final double breath;
  final Color color;
  final FridayState state;

  _ReactorPainter({
    required this.phase,
    required this.pulse,
    required this.breath,
    required this.color,
    required this.state,
  });

  bool get _active => state != FridayState.idle;

  @override
  void paint(Canvas canvas, Size size) {
    final center = size.center(Offset.zero);
    final baseRadius = size.width / 2.25;
    final radius = baseRadius * (1 + pulse);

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

    for (int w = 0; w < 2; w++) {
      final waveProgress = ((phase * 0.45) + (w * 0.5)) % 1.0;
      final waveRadius = radius * (0.28 + waveProgress * 0.76);
      final fade = sin(waveProgress * pi);
      final waveAlpha = fade * (_active ? 0.34 : 0.12);
      final wavePaint = Paint()
        ..color = color.withValues(alpha: waveAlpha.clamp(0.0, 1.0))
        ..style = PaintingStyle.stroke
        ..strokeWidth = _active ? 1.6 : 1.0;
      canvas.drawCircle(center, waveRadius, wavePaint);
    }

    _drawRadarTicks(
      canvas: canvas,
      center: center,
      radius: radius * 1.02,
      angleOffset: -phase * 0.35,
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

    _drawSegmentedRing(
        canvas, center, radius * 0.92, phase * 0.5, heavyArcPaint, 6, 0.55);
    _drawSegmentedRing(
        canvas, center, radius * 0.85, -phase * 0.8, thinArcPaint, 12, 0.65);
    _drawSegmentedRing(
        canvas, center, radius * 0.42, phase * 1.1, heavyArcPaint, 4, 0.60);

    final orbitPaint = Paint()
      ..color = color.withValues(alpha: _active ? 0.36 : 0.18)
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1.1;

    final particleGlowPaint = Paint()
      ..color = color.withValues(alpha: _active ? 0.55 : 0.30)
      ..style = PaintingStyle.fill;

    final particleCorePaint = Paint()
      ..color = Colors.white.withValues(alpha: _active ? 0.95 : 0.72)
      ..style = PaintingStyle.fill;

    const int orbitCount = 5;
    for (int i = 0; i < orbitCount; i++) {
      canvas.save();
      canvas.translate(center.dx, center.dy);
      final tilt = (i * pi / orbitCount) + (phase * (i.isEven ? 0.28 : -0.22));
      canvas.rotate(tilt);

      final rect = Rect.fromCenter(
        center: Offset.zero,
        width: radius * 1.66,
        height: radius * 1.66 * (0.26 + (i * 0.08)),
      );

      canvas.drawOval(rect, orbitPaint);

      final pAngle = (phase * (1.45 + i * 0.25)) + (i * 1.3);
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
      final angle = (phase * dir) + (i * (2 * pi / numSpikes));
      final innerR = radius * 0.33;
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
          color.withValues(alpha: _active ? 0.95 : 0.70),
          color.withValues(alpha: _active ? 0.28 : 0.10),
          Colors.transparent,
        ],
        stops: const [0.10, 0.38, 0.74, 1.0],
      ).createShader(Rect.fromCircle(center: center, radius: radius * 0.42));
    canvas.drawCircle(center, radius * 0.42, coreGlow);

    final outerCoreRim = Paint()
      ..color = Colors.white.withValues(alpha: 0.45 + (breath * 0.35))
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1.5;
    canvas.drawCircle(center, radius * (0.25 + breath * 0.025), outerCoreRim);

    final innerCoreRim = Paint()
      ..color = color.withValues(alpha: 0.55 + (breath * 0.30))
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1.1;
    canvas.drawCircle(center, radius * (0.16 - breath * 0.015), innerCoreRim);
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
      final p1 = Offset(
          center.dx + cos(angle) * inner, center.dy + sin(angle) * inner);
      final p2 = Offset(
          center.dx + cos(angle) * radius, center.dy + sin(angle) * radius);
      canvas.drawLine(p1, p2, isMajor ? majorPaint : minorPaint);
    }
  }

  @override
  bool shouldRepaint(covariant _ReactorPainter oldDelegate) => true;
}