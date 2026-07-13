import 'dart:math' as math;

import 'package:flutter/material.dart';

import '../effect_paint_util.dart';

class FallingHeartsPainter extends CustomPainter {
  FallingHeartsPainter({
    required this.state,
    required this.started,
    required Listenable repaint,
  }) : super(repaint: repaint);

  final FallingHeartsState state;
  final bool started;

  @override
  void paint(Canvas canvas, Size size) {
    if (!started) return;
    state.resize(size);
    state.tick(canvas);
  }

  @override
  bool shouldRepaint(covariant FallingHeartsPainter oldDelegate) => true;
}

class FallingHeartsState {
  FallingHeartsState(Map<String, Object?> params) {
    reload(params);
  }

  Size _size = Size.zero;
  var _density = 35;
  late double _speed;
  late double _maxSize;
  late Color _color;
  final _hearts = <_Heart>[];

  void reload(Map<String, Object?> params) {
    _density = (params['density'] as num?)?.toInt() ?? 35;
    _speed = (params['speed'] as num?)?.toDouble() ?? 2.5;
    _maxSize = (params['size'] as num?)?.toDouble() ?? 22;
    _color = effectParseColor((params['color'] as String?) ?? '#ff6b81');
    _hearts.clear();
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
    _hearts
      ..clear()
      ..addAll(List.generate(_density, (i) => _spawnHeart(i, _maxSize)));
  }

  _Heart _spawnHeart(int i, double maxSize) {
    final seed = i * 1.618;
    final w = _size.width;
    final h = _size.height;
    return _Heart(
      x: effectRand01(seed) * w,
      y: effectRand01(seed + 1) * -h,
      size: effectRand01(seed + 2) * (maxSize - 8) + 10,
      speed: effectRand01(seed + 3) * _speed + 0.8,
      swaySpeed: effectRand01(seed + 4) * 0.02 + 0.01,
      swayRange: effectRand01(seed + 5) * 25 + 10,
      swayOffset: effectRand01(seed + 6) * math.pi * 2,
      opacity: effectRand01(seed + 7) * 0.5 + 0.45,
      rotation: effectRand01(seed + 8) * math.pi * 2,
      spin: (effectRand01(seed + 9) - 0.5) * 0.02,
    );
  }

  void tick(Canvas canvas) {
    if (_size.width <= 0 || _size.height <= 0) return;
    if (_hearts.isEmpty) _respawn();
    final w = _size.width;
    final h = _size.height;
    final paint = Paint()..style = PaintingStyle.fill;

    for (final heart in _hearts) {
      heart
        ..y += heart.speed
        ..swayOffset += heart.swaySpeed
        ..rotation += heart.spin;
      final x = heart.x + math.sin(heart.swayOffset) * heart.swayRange;
      
      paint.color = _color.withValues(alpha: heart.opacity);

      canvas.save();
      canvas.translate(x, heart.y);
      canvas.rotate(heart.rotation);

      final s = heart.size * 0.5;
      final path = Path();
      path.moveTo(0, -s * 0.3);
      path.cubicTo(-s * 0.8, -s * 1.0, -s * 1.6, -s * 0.2, 0, s * 0.9);
      path.cubicTo(s * 1.6, -s * 0.2, s * 0.8, -s * 1.0, 0, -s * 0.3);
      path.close();

      canvas.drawPath(path, paint);
      canvas.restore();

      if (heart.y > h + 20) {
        heart
          ..x = effectRand01(heart.x + heart.rotation) * w
          ..y = -20
          ..speed = effectRand01(heart.rotation) * _speed + 0.8;
      }
    }
  }
}

class _Heart {
  _Heart({
    required this.x,
    required this.y,
    required this.size,
    required this.speed,
    required this.swaySpeed,
    required this.swayRange,
    required this.swayOffset,
    required this.opacity,
    required this.rotation,
    required this.spin,
  });

  double x;
  double y;
  final double size;
  double speed;
  final double swaySpeed;
  final double swayRange;
  double swayOffset;
  final double opacity;
  double rotation;
  final double spin;
}

class FallingHeartsOverlay extends StatefulWidget {
  const FallingHeartsOverlay({super.key, required this.params});

  final Map<String, Object?> params;

  @override
  State<FallingHeartsOverlay> createState() => _FallingHeartsOverlayState();
}

class _FallingHeartsOverlayState extends State<FallingHeartsOverlay> with SingleTickerProviderStateMixin {
  late final FallingHeartsState _sim = FallingHeartsState(widget.params);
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
  void didUpdateWidget(covariant FallingHeartsOverlay oldWidget) {
    super.didUpdateWidget(oldWidget);
    _sim.reload(widget.params);
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => Positioned.fill(
        child: ExcludeSemantics(
          child: RepaintBoundary(
            child: CustomPaint(
              painter: FallingHeartsPainter(
                state: _sim,
                started: _started,
                repaint: _controller,
              ),
              isComplex: true,
              willChange: true,
            ),
          ),
        ),
      );
}
