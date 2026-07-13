import 'dart:math' as math;
import 'package:flutter/material.dart';
import '../effect_paint_util.dart';

class MoonlightPainter extends CustomPainter {
  MoonlightPainter({required this.state, required this.started, required Listenable repaint}) : super(repaint: repaint);
  final MoonlightState state;
  final bool started;
  @override
  void paint(Canvas canvas, Size size) {
    if (!started) return;
    state.resize(size);
    state.tick(canvas);
  }
  @override
  bool shouldRepaint(covariant MoonlightPainter oldDelegate) => true;
}

class MoonlightState {
  MoonlightState(Map<String, Object?> params) { reload(params); }
  Size _size = Size.zero;
  var _density = 30; // dust particles count
  late double _speed;
  late double _sizeBase;
  late Color _color;
  final _dust = <_DustParticle>[];

  void reload(Map<String, Object?> params) {
    _density = (params['density'] as num?)?.toInt() ?? 30;
    _speed = (params['speed'] as num?)?.toDouble() ?? 0.8;
    _sizeBase = (params['size'] as num?)?.toDouble() ?? 3.5;
    _color = effectParseColor((params['color'] as String?) ?? '#fffde6');
    _dust.clear();
    _respawn();
  }

  void resize(Size size) => effectSimResize(
    current: _size,
    next: size,
    onSize: (s) => _size = s,
    respawn: _respawn,
  );

  void _respawn() {
    if (_size.width <= 0 || _size.height <= 0) return;
    _dust.clear();
    for (int i = 0; i < _density; i++) {
      final s = i * 4.19;
      _dust.add(_spawnDust(s, effectRand01(s + 8) * _size.height));
    }
  }

  _DustParticle _spawnDust(double seed, double startY) {
    return _DustParticle(
      x: effectRand01(seed) * _size.width,
      y: startY,
      r: effectRand01(seed + 1) * _sizeBase + 1.0,
      speed: effectRand01(seed + 2) * _speed * 0.5 + _speed * 0.2,
      swaySpeed: effectRand01(seed + 3) * 0.02 + 0.01,
      swayRange: effectRand01(seed + 4) * 12.0 + 4.0,
      swayOffset: effectRand01(seed + 5) * math.pi * 2,
      opacity: effectRand01(seed + 6) * 0.35 + 0.15,
    );
  }

  void tick(Canvas canvas) {
    if (_size.width <= 0 || _size.height <= 0) return;
    if (_dust.isEmpty) _respawn();
    final w = _size.width;
    final h = _size.height;

    // Draw Moonlight Ambient radial glow
    final moonX = w * 0.8;
    final moonY = h * 0.25;
    final moonR = math.min(w, h) * 0.12;

    final paintGlow = Paint()
      ..shader = RadialGradient(
        colors: [
          const Color(0xFFFFFDE2).withValues(alpha: 0.16),
          const Color(0xFFE6F0FF).withValues(alpha: 0.08),
          const Color(0xFF96B4DC).withValues(alpha: 0.02),
          const Color(0x00000000),
        ],
        stops: const [0.0, 0.2, 0.6, 1.0],
      ).createShader(Rect.fromCircle(center: Offset(moonX, moonY), radius: moonR * 4.0));
    canvas.drawRect(Rect.fromLTWH(0, 0, w, h), paintGlow);

    // Draw crescent moon
    canvas.save();
    canvas.translate(moonX, moonY);
    canvas.rotate(-math.pi * 0.15);
    final paintMoon = Paint()
      ..color = const Color(0xFFFFFEE0).withValues(alpha: 0.65)
      ..style = PaintingStyle.fill;
    final pathMoon = Path();
    final R = moonR * 0.4;
    pathMoon.moveTo(0, -R);
    pathMoon.quadraticBezierTo(R * 1.1, 0, 0, R);
    pathMoon.quadraticBezierTo(R * 0.35, 0, 0, -R);
    pathMoon.close();
    canvas.drawPath(pathMoon, paintMoon);
    canvas.restore();

    // Draw dust particles
    final paintDust = Paint()..style = PaintingStyle.fill;
    for (final d in _dust) {
      d.y -= d.speed; // drift upwards
      d.swayOffset += d.swaySpeed;
      final x = d.x + math.sin(d.swayOffset) * d.swayRange;

      paintDust.color = _color.withValues(alpha: d.opacity);
      canvas.drawCircle(Offset(x, d.y), d.r, paintDust);

      if (d.y < -20) {
        d.x = effectRand01(d.x + d.y) * w;
        d.y = h + 20;
        d.speed = effectRand01(d.y + d.speed) * _speed * 0.5 + _speed * 0.2;
      }
    }
  }
}

class _DustParticle {
  _DustParticle({
    required this.x, required this.y, required this.r, required this.speed,
    required this.swaySpeed, required this.swayRange, required this.swayOffset,
    required this.opacity,
  });
  double x, y;
  final double r;
  double speed;
  final double swaySpeed;
  final double swayRange;
  double swayOffset;
  final double opacity;
}

class MoonlightOverlay extends StatefulWidget {
  const MoonlightOverlay({super.key, required this.params});
  final Map<String, Object?> params;
  @override
  State<MoonlightOverlay> createState() => _MoonlightOverlayState();
}

class _MoonlightOverlayState extends State<MoonlightOverlay> with SingleTickerProviderStateMixin {
  late final MoonlightState _sim = MoonlightState(widget.params);
  late final AnimationController _controller;
  bool _started = false;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(vsync: this, duration: const Duration(seconds: 1));
    Future.delayed(effectStartDelay, () {
      if (mounted) {
        setState(() => _started = true);
        _controller.repeat();
      }
    });
  }
  @override
  void didUpdateWidget(covariant MoonlightOverlay oldWidget) {
    super.didUpdateWidget(oldWidget);
    _sim.reload(widget.params);
  }
  @override
  void dispose() { _controller.dispose(); super.dispose(); }
  @override
  Widget build(BuildContext context) => Positioned.fill(
    child: ExcludeSemantics(
      child: RepaintBoundary(
        child: CustomPaint(
          painter: MoonlightPainter(state: _sim, started: _started, repaint: _controller),
          isComplex: true,
          willChange: true,
        ),
      ),
    ),
  );
}
