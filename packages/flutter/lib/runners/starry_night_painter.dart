import 'dart:math' as math;
import 'package:flutter/material.dart';
import '../effect_paint_util.dart';

class StarryNightPainter extends CustomPainter {
  StarryNightPainter({required this.state, required this.started, required Listenable repaint}) : super(repaint: repaint);
  final StarryNightState state;
  final bool started;
  @override
  void paint(Canvas canvas, Size size) {
    if (!started) return;
    state.resize(size);
    state.tick(canvas);
  }
  @override
  bool shouldRepaint(covariant StarryNightPainter oldDelegate) => true;
}

class StarryNightState {
  StarryNightState(Map<String, Object?> params) { reload(params); }
  Size _size = Size.zero;
  var _density = 50; // bg stars count
  late double _opacity;
  late Color _color;
  final _stars = <_Star>[];
  final _shootingStars = <_ShootingStar>[];
  double _seed = 0.0;

  void reload(Map<String, Object?> params) {
    _density = (params['density'] as num?)?.toInt() ?? 50;
    _opacity = (params['opacity'] as num?)?.toDouble() ?? 0.8;
    _color = effectParseColor((params['color'] as String?) ?? '#ffffff');
    _stars.clear();
    _shootingStars.clear();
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
    _stars.clear();
    _shootingStars.clear();
    for (int i = 0; i < _density; i++) {
      final s = i * 4.56;
      _stars.add(_Star(
        x: effectRand01(s) * _size.width,
        y: effectRand01(s + 1) * _size.height,
        r: effectRand01(s + 2) * 1.5 + 0.8,
        twinkleSpeed: effectRand01(s + 3) * 0.05 + 0.02,
        twinkleOffset: effectRand01(s + 4) * math.pi * 2,
      ));
    }
  }

  void _spawnShootingStar() {
    if (_size.width <= 0 || _size.height <= 0) return;
    _seed += 2.112;
    final startX = effectRand01(_seed) * _size.width;
    final startY = effectRand01(_seed + 1.0) * (_size.height * 0.4);
    final angle = math.pi * 0.15 + effectRand01(_seed + 2.0) * (math.pi * 0.15); // angle 27 to 54 deg
    final speed = effectRand01(_seed + 3.0) * 8.0 + 8.0;

    _shootingStars.add(_ShootingStar(
      x: startX,
      y: startY,
      vx: math.cos(angle) * speed,
      vy: math.sin(angle) * speed,
      opacity: 1.0,
    ));
  }

  void tick(Canvas canvas) {
    if (_size.width <= 0 || _size.height <= 0) return;
    if (_stars.isEmpty) _respawn();

    // Draw background stars
    final paintStar = Paint()..style = PaintingStyle.fill;
    for (final star in _stars) {
      star.twinkleOffset += star.twinkleSpeed;
      final opacityMod = (math.sin(star.twinkleOffset) * 0.4 + 0.6) * _opacity;
      paintStar.color = _color.withValues(alpha: opacityMod);
      canvas.drawCircle(Offset(star.x, star.y), star.r, paintStar);
    }

    // Update and draw shooting stars
    final paintShooting = Paint()
      ..strokeWidth = 1.5
      ..strokeCap = StrokeCap.round
      ..style = PaintingStyle.stroke;
    for (int i = 0; i < _shootingStars.length;) {
      final s = _shootingStars[i];
      s.x += s.vx;
      s.y += s.vy;
      s.opacity -= 0.025;

      if (s.opacity <= 0.0) {
        _shootingStars.removeAt(i);
      } else {
        paintShooting.color = Colors.white.withValues(alpha: s.opacity);
        canvas.drawLine(
          Offset(s.x, s.y),
          Offset(s.x - s.vx * 1.5, s.y - s.vy * 1.5),
          paintShooting,
        );
        i++;
      }
    }

    _seed += 1.48;
    if (effectRand01(_seed) < 0.015 && _shootingStars.length < 3) {
      _spawnShootingStar();
    }
  }
}

class _Star {
  _Star({required this.x, required this.y, required this.r, required this.twinkleSpeed, required this.twinkleOffset});
  final double x, y, r, twinkleSpeed;
  double twinkleOffset;
}

class _ShootingStar {
  _ShootingStar({required this.x, required this.y, required this.vx, required this.vy, required this.opacity});
  double x, y;
  final double vx, vy;
  double opacity;
}

class StarryNightOverlay extends StatefulWidget {
  const StarryNightOverlay({super.key, required this.params});
  final Map<String, Object?> params;
  @override
  State<StarryNightOverlay> createState() => _StarryNightOverlayState();
}

class _StarryNightOverlayState extends State<StarryNightOverlay> with SingleTickerProviderStateMixin {
  late final StarryNightState _sim = StarryNightState(widget.params);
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
  void didUpdateWidget(covariant StarryNightOverlay oldWidget) {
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
          painter: StarryNightPainter(state: _sim, started: _started, repaint: _controller),
          isComplex: true,
          willChange: true,
        ),
      ),
    ),
  );
}
