import 'dart:math' as math;
import 'package:flutter/material.dart';
import '../effect_paint_util.dart';

class AutumnLeavesPainter extends CustomPainter {
  AutumnLeavesPainter({required this.state, required this.started, required Listenable repaint}) : super(repaint: repaint);
  final AutumnLeavesState state;
  final bool started;
  @override
  void paint(Canvas canvas, Size size) {
    if (!started) return;
    state.resize(size);
    state.tick(canvas);
  }
  @override
  bool shouldRepaint(covariant AutumnLeavesPainter oldDelegate) => true;
}

class AutumnLeavesState {
  AutumnLeavesState(Map<String, Object?> params) { reload(params); }
  Size _size = Size.zero;
  var _density = 20;
  late double _speed;
  late double _sizeBase;
  final _leaves = <_Leaf>[];

  static const _leafColors = [
    Color(0xFFD35400), // deep orange
    Color(0xFFE67E22), // orange
    Color(0xFFF1C40F), // yellow
    Color(0xFFC0392B), // red
  ];

  void reload(Map<String, Object?> params) {
    _density = (params['density'] as num?)?.toInt() ?? 20;
    _speed = (params['speed'] as num?)?.toDouble() ?? 1.5;
    _sizeBase = (params['size'] as num?)?.toDouble() ?? 14.0;
    _leaves.clear();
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
    _leaves.clear();
    for (int i = 0; i < _density; i++) {
      final s = i * 2.87;
      _leaves.add(_spawnLeaf(s, effectRand01(s + 8) * -_size.height));
    }
  }

  _Leaf _spawnLeaf(double seed, double startY) {
    final colorIdx = (effectRand01(seed) * _leafColors.length).floor().clamp(0, _leafColors.length - 1);
    return _Leaf(
      x: effectRand01(seed + 1) * _size.width,
      y: startY,
      size: effectRand01(seed + 2) * (_sizeBase - 4) + 6.0,
      speed: effectRand01(seed + 3) * _speed + 0.8,
      swaySpeed: effectRand01(seed + 4) * 0.02 + 0.01,
      swayRange: effectRand01(seed + 5) * 18.0 + 6.0,
      swayOffset: effectRand01(seed + 6) * math.pi * 2,
      opacity: effectRand01(seed + 7) * 0.4 + 0.55,
      rotation: effectRand01(seed + 8) * math.pi * 2,
      spin: (effectRand01(seed + 9) - 0.5) * 0.015,
      color: _leafColors[colorIdx],
    );
  }

  void tick(Canvas canvas) {
    if (_size.width <= 0 || _size.height <= 0) return;
    if (_leaves.isEmpty) _respawn();

    final paint = Paint();
    final w = _size.width;
    final h = _size.height;

    for (final leaf in _leaves) {
      leaf.y += leaf.speed;
      leaf.swayOffset += leaf.swaySpeed;
      leaf.rotation += leaf.spin;
      final x = leaf.x + math.sin(leaf.swayOffset) * leaf.swayRange;

      canvas.save();
      canvas.translate(x, leaf.y);
      canvas.rotate(leaf.rotation);

      // Draw leaf body (ellipse)
      paint.style = PaintingStyle.fill;
      paint.color = leaf.color.withValues(alpha: leaf.opacity);
      canvas.drawOval(Rect.fromCenter(center: const Offset(0, 0), width: leaf.size * 2, height: leaf.size * 1.2), paint);

      // Draw leaf stem
      paint.style = PaintingStyle.stroke;
      paint.strokeWidth = 1.5;
      final pathStem = Path();
      pathStem.moveTo(-leaf.size, -leaf.size * 0.6);
      pathStem.quadraticBezierTo(-leaf.size * 1.5, -leaf.size * 1.2, -leaf.size * 1.8, -leaf.size * 1.5);
      canvas.drawPath(pathStem, paint);

      canvas.restore();

      if (leaf.y > h + 20) {
        leaf.x = effectRand01(leaf.x + leaf.rotation) * w;
        leaf.y = -20;
        leaf.speed = effectRand01(leaf.y + leaf.speed) * _speed + 0.8;
      }
    }
  }
}

class _Leaf {
  _Leaf({
    required this.x, required this.y, required this.size, required this.speed,
    required this.swaySpeed, required this.swayRange, required this.swayOffset,
    required this.opacity, required this.rotation, required this.spin,
    required this.color,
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
  final Color color;
}

class AutumnLeavesOverlay extends StatefulWidget {
  const AutumnLeavesOverlay({super.key, required this.params});
  final Map<String, Object?> params;
  @override
  State<AutumnLeavesOverlay> createState() => _AutumnLeavesOverlayState();
}

class _AutumnLeavesOverlayState extends State<AutumnLeavesOverlay> with SingleTickerProviderStateMixin {
  late final AutumnLeavesState _sim = AutumnLeavesState(widget.params);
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
  void didUpdateWidget(covariant AutumnLeavesOverlay oldWidget) {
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
          painter: AutumnLeavesPainter(state: _sim, started: _started, repaint: _controller),
          isComplex: true,
          willChange: true,
        ),
      ),
    ),
  );
}
