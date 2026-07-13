import 'dart:math' as math;
import 'package:flutter/material.dart';
import '../effect_paint_util.dart';

class SnowFallPainter extends CustomPainter {
  SnowFallPainter({required this.state, required this.started, required Listenable repaint}) : super(repaint: repaint);
  final SnowFallState state;
  final bool started;
  @override
  void paint(Canvas canvas, Size size) {
    if (!started) return;
    state.resize(size);
    state.tick(canvas);
  }
  @override
  bool shouldRepaint(covariant SnowFallPainter oldDelegate) => true;
}

class SnowFallState {
  SnowFallState(Map<String, Object?> params) { reload(params); }
  Size _size = Size.zero;
  var _density = 60;
  late double _speed;
  late double _sizeBase;
  late Color _color;
  final _flakes = <_Flake>[];

  void reload(Map<String, Object?> params) {
    _density = (params['density'] as num?)?.toInt() ?? 60;
    _speed = (params['speed'] as num?)?.toDouble() ?? 1.5;
    _sizeBase = (params['size'] as num?)?.toDouble() ?? 4.0;
    _color = effectParseColor((params['color'] as String?) ?? '#ffffff');
    _flakes.clear();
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
    _flakes.clear();
    for (int i = 0; i < _density; i++) {
      final seed = i * 2.33;
      _flakes.add(_spawnFlake(seed));
    }
  }

  _Flake _spawnFlake(double seed) {
    return _Flake(
      x: effectRand01(seed) * _size.width,
      y: effectRand01(seed + 1) * -_size.height,
      r: effectRand01(seed + 2) * _sizeBase + 1.5,
      speed: effectRand01(seed + 3) * _speed + 0.5,
      swaySpeed: effectRand01(seed + 4) * 0.03 + 0.01,
      swayRange: effectRand01(seed + 5) * 15.0 + 5.0,
      swayOffset: effectRand01(seed + 6) * math.pi * 2,
      opacity: effectRand01(seed + 7) * 0.5 + 0.3,
    );
  }

  void tick(Canvas canvas) {
    if (_size.width <= 0 || _size.height <= 0) return;
    if (_flakes.isEmpty) _respawn();
    final paint = Paint()..style = PaintingStyle.fill;
    final w = _size.width;
    final h = _size.height;
    for (final flake in _flakes) {
      flake.y += flake.speed;
      flake.swayOffset += flake.swaySpeed;
      final x = flake.x + math.sin(flake.swayOffset) * flake.swayRange;
      paint.color = _color.withValues(alpha: flake.opacity);
      canvas.drawCircle(Offset(x, flake.y), flake.r, paint);

      if (flake.y > h + 20) {
        flake.x = effectRand01(flake.x + flake.swayOffset) * w;
        flake.y = -20;
        flake.speed = effectRand01(flake.y + flake.speed) * _speed + 0.5;
      }
    }
  }
}

class _Flake {
  _Flake({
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

class SnowFallOverlay extends StatefulWidget {
  const SnowFallOverlay({super.key, required this.params});
  final Map<String, Object?> params;
  @override
  State<SnowFallOverlay> createState() => _SnowFallOverlayState();
}

class _SnowFallOverlayState extends State<SnowFallOverlay> with SingleTickerProviderStateMixin {
  late final SnowFallState _sim = SnowFallState(widget.params);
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
  void didUpdateWidget(covariant SnowFallOverlay oldWidget) {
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
          painter: SnowFallPainter(state: _sim, started: _started, repaint: _controller),
          isComplex: true,
          willChange: true,
        ),
      ),
    ),
  );
}
