import 'package:flutter/material.dart';

import '../effect_paint_util.dart';

class RainShowerPainter extends CustomPainter {
  RainShowerPainter({
    required this.state,
    required this.started,
    required Listenable repaint,
  }) : super(repaint: repaint);

  final RainShowerState state;
  final bool started;

  @override
  void paint(Canvas canvas, Size size) {
    if (!started) return;
    state.resize(size);
    state.tick(canvas);
  }

  @override
  bool shouldRepaint(covariant RainShowerPainter oldDelegate) => true;
}

class RainShowerState {
  RainShowerState(Map<String, Object?> params) {
    reload(params);
  }

  Size _size = Size.zero;
  var _density = 80;
  late double _speed;
  late double _dropScale;
  late bool _hasSplash;
  late Color _color;
  late double _lineWidth;
  late double _lengthBase;
  final _drops = <_Drop>[];
  final _splashes = <_Splash>[];

  void reload(Map<String, Object?> params) {
    _density = (params['density'] as num?)?.toInt() ?? 80;
    _speed = (params['speed'] as num?)?.toDouble() ?? 14;
    _dropScale = (params['size'] as num?)?.toDouble() ?? 2.25;
    _hasSplash = params['splash'] as bool? ?? true;
    _color = effectParseColor((params['color'] as String?) ?? '#aedbf0');
    _lineWidth = 1.2 + _dropScale * 0.8;
    _lengthBase = 18 + _dropScale * 12;
    _splashes.clear();
    _drops.clear();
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
    _splashes.clear();
    _drops
      ..clear()
      ..addAll(List.generate(_density, _spawnDrop));
  }

  _Drop _spawnDrop(int i) {
    final seed = i * 2.718;
    final w = _size.width;
    final h = _size.height;
    return _Drop(
      x: effectRand01(seed) * w,
      y: effectRand01(seed + 1) * -h,
      length: effectRand01(seed + 2) * _lengthBase + _lengthBase * 0.6,
      speed: effectRand01(seed + 3) * _speed + _speed * 0.7,
      opacity: effectRand01(seed + 4) * 0.35 + 0.2,
    );
  }

  void tick(Canvas canvas) {
    if (_size.width <= 0 || _size.height <= 0) return;
    if (_drops.isEmpty) _respawn();
    final paint = Paint()
      ..strokeWidth = _lineWidth
      ..strokeCap = StrokeCap.round
      ..style = PaintingStyle.stroke;
    final w = _size.width;
    final h = _size.height;
    for (final drop in _drops) {
      paint.color = _color.withValues(alpha: drop.opacity);
      canvas.drawLine(
        Offset(drop.x, drop.y),
        Offset(drop.x - _dropScale * 1.5, drop.y + drop.length),
        paint,
      );
      drop
        ..y += drop.speed
        ..x -= 0.1;
      if (drop.y > h - 10) {
        if (_hasSplash && _splashes.length < 50) {
          _splashes.add(
            _Splash(
              x: drop.x,
              y: h - 5,
              radius: 1,
              maxRadius: effectRand01(drop.y) * (6 + _dropScale * 3) + 4 + _dropScale * 2,
              opacity: 0.5,
            ),
          );
        }
        drop
          ..y = effectRand01(drop.x) * -40
          ..x = effectRand01(drop.y) * w
          ..speed = effectRand01(drop.length) * _speed + _speed * 0.7;
      }
    }
    for (var i = 0; i < _splashes.length;) {
      final splash = _splashes[i];
      paint.color = _color.withValues(alpha: splash.opacity);
      canvas.drawOval(
        Rect.fromCenter(
          center: Offset(splash.x, splash.y),
          width: splash.radius * 2,
          height: splash.radius * 0.6,
        ),
        paint,
      );
      splash
        ..radius += 0.5
        ..opacity -= 0.03;
      if (splash.opacity <= 0 || splash.radius >= splash.maxRadius) {
        _splashes.removeAt(i);
      } else {
        i++;
      }
    }
  }
}

class _Drop {
  _Drop({
    required this.x,
    required this.y,
    required this.length,
    required this.speed,
    required this.opacity,
  });

  double x;
  double y;
  double length;
  double speed;
  double opacity;
}

class _Splash {
  _Splash({
    required this.x,
    required this.y,
    required this.radius,
    required this.maxRadius,
    required this.opacity,
  });

  final double x;
  final double y;
  double radius;
  final double maxRadius;
  double opacity;
}

class RainShowerOverlay extends StatefulWidget {
  const RainShowerOverlay({super.key, required this.params});

  final Map<String, Object?> params;

  @override
  State<RainShowerOverlay> createState() => _RainShowerOverlayState();
}

class _RainShowerOverlayState extends State<RainShowerOverlay> with SingleTickerProviderStateMixin {
  late final RainShowerState _sim = RainShowerState(widget.params);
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
  void didUpdateWidget(covariant RainShowerOverlay oldWidget) {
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
              painter: RainShowerPainter(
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
