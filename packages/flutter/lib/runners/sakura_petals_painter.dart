import 'dart:math' as math;
import 'package:flutter/material.dart';
import '../effect_paint_util.dart';

class SakuraPetalsPainter extends CustomPainter {
  SakuraPetalsPainter({required this.state, required this.started, required Listenable repaint}) : super(repaint: repaint);
  final SakuraPetalsState state;
  final bool started;
  @override
  void paint(Canvas canvas, Size size) {
    if (!started) return;
    state.resize(size);
    state.tick(canvas);
  }
  @override
  bool shouldRepaint(covariant SakuraPetalsPainter oldDelegate) => true;
}

class SakuraPetalsState {
  SakuraPetalsState(Map<String, Object?> params) { reload(params); }
  Size _size = Size.zero;
  var _density = 30;
  late double _speed;
  late double _sizeBase;
  late Color _color;
  final _petals = <_SakuraPetal>[];

  void reload(Map<String, Object?> params) {
    _density = (params['density'] as num?)?.toInt() ?? 30;
    _speed = (params['speed'] as num?)?.toDouble() ?? 2.0;
    _sizeBase = (params['size'] as num?)?.toDouble() ?? 12.0;
    _color = effectParseColor((params['color'] as String?) ?? '#ffb3c6');
    _petals.clear();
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
    _petals.clear();
    for (int i = 0; i < _density; i++) {
      final s = i * 2.618;
      _petals.add(_spawnPetal(s, effectRand01(s + 8) * -_size.height));
    }
  }

  _SakuraPetal _spawnPetal(double seed, double startY) {
    return _SakuraPetal(
      x: effectRand01(seed) * _size.width,
      y: startY,
      size: effectRand01(seed + 1) * (_sizeBase - 4) + 6.0,
      speed: effectRand01(seed + 2) * _speed + 1.0,
      swaySpeed: effectRand01(seed + 3) * 0.03 + 0.015,
      swayRange: effectRand01(seed + 4) * 20.0 + 8.0,
      swayOffset: effectRand01(seed + 5) * math.pi * 2,
      opacity: effectRand01(seed + 6) * 0.4 + 0.5,
      rotation: effectRand01(seed + 7) * math.pi * 2,
      spin: (effectRand01(seed + 8) - 0.5) * 0.02,
    );
  }

  void tick(Canvas canvas) {
    if (_size.width <= 0 || _size.height <= 0) return;
    if (_petals.isEmpty) _respawn();

    final paint = Paint()..style = PaintingStyle.fill;
    final w = _size.width;
    final h = _size.height;

    for (final p in _petals) {
      p.y += p.speed;
      p.swayOffset += p.swaySpeed;
      p.rotation += p.spin;
      final x = p.x + math.sin(p.swayOffset) * p.swayRange;

      final scaleX = (math.sin(p.swayOffset) * 0.5 + 0.8) * p.size;
      final scaleY = p.size;

      paint.color = _color.withValues(alpha: p.opacity);

      canvas.save();
      canvas.translate(x, p.y);
      canvas.rotate(p.rotation);

      final path = Path();
      path.addOval(Rect.fromCenter(center: const Offset(0, 0), width: scaleX * 2, height: scaleY * 2));
      path.moveTo(-scaleX, -scaleY);
      path.quadraticBezierTo(0, -scaleY * 0.5, scaleX, -scaleY);
      path.lineTo(scaleX * 0.7, scaleY);
      path.lineTo(-scaleX * 0.7, scaleY);
      path.close();

      canvas.drawPath(path, paint);
      canvas.restore();

      if (p.y > h + 20) {
        p.x = effectRand01(p.x + p.rotation) * w;
        p.y = -20;
        p.speed = effectRand01(p.y + p.speed) * _speed + 1.0;
      }
    }
  }
}

class _SakuraPetal {
  _SakuraPetal({
    required this.x, required this.y, required this.size, required this.speed,
    required this.swaySpeed, required this.swayRange, required this.swayOffset,
    required this.opacity, required this.rotation, required this.spin,
  });
  double x, y;
  final double size;
  double speed;
  final double swaySpeed;
  final double swayRange;
  double swayOffset;
  final double opacity;
  double rotation;
  final double spin;
}

class SakuraPetalsOverlay extends StatefulWidget {
  const SakuraPetalsOverlay({super.key, required this.params});
  final Map<String, Object?> params;
  @override
  State<SakuraPetalsOverlay> createState() => _SakuraPetalsOverlayState();
}

class _SakuraPetalsOverlayState extends State<SakuraPetalsOverlay> with SingleTickerProviderStateMixin {
  late final SakuraPetalsState _sim = SakuraPetalsState(widget.params);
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
  void didUpdateWidget(covariant SakuraPetalsOverlay oldWidget) {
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
          painter: SakuraPetalsPainter(state: _sim, started: _started, repaint: _controller),
          isComplex: true,
          willChange: true,
        ),
      ),
    ),
  );
}
