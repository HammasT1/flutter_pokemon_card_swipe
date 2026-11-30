import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:flutter/scheduler.dart';

/// Animated background particles that match a Pokémon's types.
///
/// Dual types share the particles between them. The particles only move while
/// [isActive] is true, and stay still when the device asks for reduced motion.
class TypeParticles extends StatefulWidget {
  final List<String> types;
  final bool isActive;
  final int count;

  const TypeParticles({
    super.key,
    required this.types,
    required this.isActive,
    this.count = 28,
  });

  @override
  State<TypeParticles> createState() => _TypeParticlesState();
}

class _TypeParticlesState extends State<TypeParticles>
    with SingleTickerProviderStateMixin {
  // LiquidSwipe recreates page states during a swipe. Keeping the time here
  // lets the particles continue from the same frame instead of jumping.
  static final Map<String, double> _savedTimes = {};

  late final Ticker _ticker;
  late final ValueNotifier<double> _time;
  late List<_Particle> _particles;
  Duration _lastElapsed = Duration.zero;

  String get _timeKey => widget.types.join('/');

  @override
  void initState() {
    super.initState();
    _time = ValueNotifier(_savedTimes[_timeKey] ?? 0);
    _particles = _createParticles();
    _ticker = createTicker(_onTick);
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    _updateTicker();
  }

  @override
  void didUpdateWidget(covariant TypeParticles oldWidget) {
    super.didUpdateWidget(oldWidget);
    final typesChanged = oldWidget.types.join('/') != _timeKey;
    if (typesChanged || oldWidget.count != widget.count) {
      _particles = _createParticles();
    }
    if (typesChanged) {
      _time.value = _savedTimes[_timeKey] ?? 0;
    }
    _updateTicker();
  }

  @override
  void dispose() {
    _ticker.dispose();
    _time.dispose();
    super.dispose();
  }

  void _updateTicker() {
    final shouldRun =
        widget.isActive && !MediaQuery.disableAnimationsOf(context);
    if (shouldRun && !_ticker.isActive) {
      _lastElapsed = Duration.zero;
      _ticker.start();
    } else if (!shouldRun && _ticker.isActive) {
      _ticker.stop();
    }
  }

  void _onTick(Duration elapsed) {
    final delta = elapsed - _lastElapsed;
    _lastElapsed = elapsed;
    _time.value += delta.inMicroseconds / Duration.microsecondsPerSecond;
    _savedTimes[_timeKey] = _time.value;
  }

  List<_Particle> _createParticles() {
    // A fixed seed gives a recreated page the same particles.
    final random = math.Random(7);
    final types = widget.types.isEmpty ? const [''] : widget.types;
    return List.generate(
      widget.count,
      (index) => _Particle(
        style: _ParticleStyle.forType(types[index % types.length]),
        x: random.nextDouble(),
        y: random.nextDouble(),
        phase: random.nextDouble(),
        scale: 0.6 + random.nextDouble() * 0.8,
        speed: 0.75 + random.nextDouble() * 0.5,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return IgnorePointer(
      child: RepaintBoundary(
        child: CustomPaint(
          painter: _ParticlePainter(particles: _particles, time: _time),
          size: Size.infinite,
        ),
      ),
    );
  }
}

enum _ParticleStyle {
  spark(cycleSeconds: 1.8),
  ember(cycleSeconds: 5),
  bubble(cycleSeconds: 7),
  leaf(cycleSeconds: 9),
  poison(cycleSeconds: 7),
  glow(cycleSeconds: 8);

  /// How long a particle of average speed lives before it starts again.
  final double cycleSeconds;

  const _ParticleStyle({required this.cycleSeconds});

  static _ParticleStyle forType(String type) => switch (type) {
        "Electric" => spark,
        "Fire" => ember,
        "Water" => bubble,
        "Grass" => leaf,
        "Poison" => poison,
        _ => glow,
      };
}

class _Particle {
  final _ParticleStyle style;

  /// Starting position, as a fraction of the available space.
  final double x;
  final double y;

  /// Offset into the cycle, so particles don't all move together.
  final double phase;
  final double scale;
  final double speed;

  const _Particle({
    required this.style,
    required this.x,
    required this.y,
    required this.phase,
    required this.scale,
    required this.speed,
  });
}

class _ParticlePainter extends CustomPainter {
  final List<_Particle> particles;
  final ValueNotifier<double> time;

  _ParticlePainter({required this.particles, required this.time})
      : super(repaint: time);

  static final Path _boltPath = Path()
    ..moveTo(2, -12)
    ..lineTo(-6, 2)
    ..lineTo(-1, 2)
    ..lineTo(-3, 12)
    ..lineTo(6, -3)
    ..lineTo(1, -3)
    ..close();

  static final Path _leafPath = Path()
    ..moveTo(0, -11)
    ..quadraticBezierTo(9, -2, 0, 11)
    ..quadraticBezierTo(-9, -2, 0, -11)
    ..close();

  final Paint _fill = Paint();
  final Paint _stroke = Paint()
    ..style = PaintingStyle.stroke
    ..strokeCap = StrokeCap.round
    ..strokeJoin = StrokeJoin.round;

  @override
  void paint(Canvas canvas, Size size) {
    if (size.isEmpty) return;

    canvas.save();
    canvas.clipRect(Offset.zero & size);
    for (final particle in particles) {
      final cycles =
          time.value * particle.speed / particle.style.cycleSeconds +
              particle.phase;
      final cycle = cycles.floor();
      final progress = cycles - cycle;

      canvas.save();
      switch (particle.style) {
        case _ParticleStyle.spark:
          _paintSpark(canvas, size, particle, cycle, progress);
        case _ParticleStyle.ember:
          _paintEmber(canvas, size, particle, progress);
        case _ParticleStyle.bubble:
          _paintBubble(canvas, size, particle, progress);
        case _ParticleStyle.leaf:
          _paintLeaf(canvas, size, particle, progress);
        case _ParticleStyle.poison:
          _paintPoison(canvas, size, particle, progress);
        case _ParticleStyle.glow:
          _paintGlow(canvas, size, particle, progress);
      }
      canvas.restore();
    }
    canvas.restore();
  }

  /// Fades in at the start of a cycle and out at the end.
  double _fade(double progress) =>
      math.min(1.0, math.sin(progress * math.pi) * 2).clamp(0.0, 1.0);

  /// Side-to-side movement, in logical pixels.
  double _sway(_Particle particle, double progress, double distance) =>
      math.sin((progress * 2 + particle.phase) * 2 * math.pi) * distance;

  /// Moves from below the bottom edge to above the top edge.
  double _riseY(Size size, double progress) =>
      size.height + 30 - progress * (size.height + 60);

  /// A lightning bolt that flashes, then reappears somewhere else.
  void _paintSpark(
    Canvas canvas,
    Size size,
    _Particle particle,
    int cycle,
    double progress,
  ) {
    // Visible for the first 60% of the cycle, with a gentle flicker.
    if (progress > 0.6) return;
    final life = progress / 0.6;
    final flicker = 0.8 + 0.2 * math.sin(life * 6 * math.pi);
    final opacity = _fade(life) * flicker;

    final x = (particle.x + cycle * 0.618) % 1;
    final y = (particle.y + cycle * 0.382) % 1;
    canvas.translate(x * size.width, y * size.height);
    canvas.rotate((particle.phase - 0.5) * 1.2);
    canvas.scale(particle.scale * (0.9 + 0.3 * life));

    _stroke
      ..color = const Color(0xFFFF8F00).withValues(alpha: opacity * 0.8)
      ..strokeWidth = 3;
    canvas.drawPath(_boltPath, _stroke);
    _fill.color = Colors.white.withValues(alpha: opacity);
    canvas.drawPath(_boltPath, _fill);
  }

  /// A glowing ember that rises and shrinks as it burns out.
  void _paintEmber(
    Canvas canvas,
    Size size,
    _Particle particle,
    double progress,
  ) {
    final opacity = _fade(progress);
    final radius = 5 * particle.scale * (1 - progress * 0.6);
    canvas.translate(
      particle.x * size.width + _sway(particle, progress, 14),
      _riseY(size, progress),
    );

    _fill.color = const Color(0xFFFFAB40).withValues(alpha: opacity * 0.25);
    canvas.drawCircle(Offset.zero, radius * 2.4, _fill);
    _fill.color = const Color(0xFFFFCA28).withValues(alpha: opacity * 0.8);
    canvas.drawCircle(Offset.zero, radius, _fill);
    _fill.color = const Color(0xFFFFF8E1).withValues(alpha: opacity);
    canvas.drawCircle(Offset.zero, radius * 0.45, _fill);
  }

  /// A clear bubble that wobbles on its way up.
  void _paintBubble(
    Canvas canvas,
    Size size,
    _Particle particle,
    double progress,
  ) {
    final opacity = _fade(progress);
    final radius = 11 * particle.scale;
    final wobble = _sway(particle, progress * 2, 0.06);
    canvas.translate(
      particle.x * size.width + _sway(particle, progress, 16),
      _riseY(size, progress),
    );
    canvas.scale(1 + wobble, 1 - wobble);

    _fill.color = Colors.white.withValues(alpha: opacity * 0.18);
    canvas.drawCircle(Offset.zero, radius, _fill);
    _stroke
      ..color = Colors.white.withValues(alpha: opacity * 0.75)
      ..strokeWidth = 1.5;
    canvas.drawCircle(Offset.zero, radius, _stroke);
    _fill.color = Colors.white.withValues(alpha: opacity * 0.9);
    canvas.drawCircle(
      Offset(-radius * 0.35, -radius * 0.35),
      radius * 0.2,
      _fill,
    );
  }

  /// A leaf that sways and turns as it falls.
  void _paintLeaf(
    Canvas canvas,
    Size size,
    _Particle particle,
    double progress,
  ) {
    final opacity = _fade(progress);
    canvas.translate(
      particle.x * size.width + _sway(particle, progress, 28),
      progress * (size.height + 60) - 30,
    );
    canvas.rotate((particle.phase + progress) * 2 * math.pi);
    canvas.scale(particle.scale);

    _fill.color = const Color(0xFFDCEDC8).withValues(alpha: opacity * 0.9);
    canvas.drawPath(_leafPath, _fill);
    _stroke
      ..color = const Color(0xFF2E7D32).withValues(alpha: opacity * 0.8)
      ..strokeWidth = 1.2;
    canvas.drawLine(const Offset(0, -7), const Offset(0, 13), _stroke);
  }

  /// A solid purple bubble that grows as it rises.
  void _paintPoison(
    Canvas canvas,
    Size size,
    _Particle particle,
    double progress,
  ) {
    final opacity = _fade(progress);
    final radius = 8 * particle.scale * (0.6 + progress * 0.6);
    canvas.translate(
      particle.x * size.width + _sway(particle, progress, 12),
      _riseY(size, progress),
    );

    _fill.color = const Color(0xFF8E24AA).withValues(alpha: opacity * 0.65);
    canvas.drawCircle(Offset.zero, radius, _fill);
    _fill.color = const Color(0xFFF3E5F5).withValues(alpha: opacity * 0.8);
    canvas.drawCircle(
      Offset(-radius * 0.3, -radius * 0.3),
      radius * 0.22,
      _fill,
    );
  }

  /// A soft light, used for types without their own effect.
  void _paintGlow(
    Canvas canvas,
    Size size,
    _Particle particle,
    double progress,
  ) {
    final opacity = _fade(progress);
    final radius = 4 * particle.scale;
    canvas.translate(
      particle.x * size.width + _sway(particle, progress, 10),
      _riseY(size, progress),
    );

    _fill.color = Colors.white.withValues(alpha: opacity * 0.2);
    canvas.drawCircle(Offset.zero, radius * 2.2, _fill);
    _fill.color = Colors.white.withValues(alpha: opacity * 0.8);
    canvas.drawCircle(Offset.zero, radius, _fill);
  }

  @override
  bool shouldRepaint(covariant _ParticlePainter oldDelegate) =>
      oldDelegate.particles != particles || oldDelegate.time != time;
}
