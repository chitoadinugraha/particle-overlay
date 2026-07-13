import 'dart:math' as math;
import 'package:flutter/material.dart';
import '../effect_paint_util.dart';

class FloatingBubblesPainter extends CustomPainter {
  FloatingBubblesPainter({required this.state, required this.started, required Listenable repaint}) : super(repaint: repaint);
  final FloatingBubblesState state;
  final bool started;
  @override
  void paint(Canvas canvas, Size size) {
    if (!started) return;
    state.resize(size);
    state.tick(canvas);
  }
  @override
  bool shouldRepaint(covariant FloatingBubblesPainter oldDelegate) => true;
}

class FloatingBubblesState {
  FloatingBubblesState(Map<String, Object?> params) { reload(params); }
  Size _size = Size.zero;
  var _density = 25;
  late double _speed;
  late double _sizeBase;
  late Color _color;
  final _bubbles = <_Bubble>[];

  void reload(Map<String, Object?> params) {
    _density = (params['density'] as num?)?.toInt() ?? 25;
    _speed = (params['speed'] as num?)?.toDouble() ?? 1.2;
    _sizeBase = (params['size'] as num?)?.toDouble() ?? 16.0;
    _color = effectParseColor((params['color'] as String?) ?? '#aedbf0');
    _bubbles.clear();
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
    _bubbles.clear();
    for (int i = 0; i < _density; i++) {
      final seed = i * 3.14;
      _bubbles.add(_spawnBubble(seed, effectRand01(seed + 8) * _size.height));
    }
  }

  _Bubble _spawnBubble(double seed, double startY) {
    return _Bubble(
      x: effectRand01(seed) * _size.width,
      y: startY,
      r: effectRand01(seed + 1) * _sizeBase + 5.0,
      speed: effectRand01(seed + 2) * _speed + 0.4,
      wobbleSpeed: effectRand01(seed + 3) * 0.04 + 0.02,
      wobbleRange: effectRand01(seed + 4) * 10.0 + 3.0,
      wobbleOffset: effectRand01(seed + 5) * math.pi * 2,
      opacity: effectRand01(seed + 6) * 0.4 + 0.15,
    );
  }

  void tick(Canvas canvas) {
    if (_size.width <= 0 || _size.height <= 0) return;
    if (_bubbles.isEmpty) _respawn();
    final paintStroke = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1.0;
    final paintFill = Paint()..style = PaintingStyle.fill;
    final w = _size.width;
    final h = _size.height;

    for (final b in _bubbles) {
      b.y -= b.speed; // float up
      b.wobbleOffset += b.wobbleSpeed;
      final x = b.x + math.sin(b.wobbleOffset) * b.wobbleRange;

      // Draw bubble outline
      paintStroke.color = _color.withValues(alpha: b.opacity);
      canvas.drawCircle(Offset(x, b.y), b.r, paintStroke);

      // Draw highlight dot
      paintFill.color = Colors.white.withValues(alpha: b.opacity * 0.6);
      canvas.drawCircle(Offset(x - b.r * 0.3, b.y - b.r * 0.3), b.r * 0.15, paintFill);

      if (b.y < -b.r - 20) {
        b.x = effectRand01(b.x + b.y) * w;
        b.y = h + b.r + 20;
        b.speed = effectRand01(b.y + b.speed) * _speed + 0.4;
      }
    }
  }
}

class _Bubble {
  _Bubble({
    required this.x, required this.y, required this.r, required this.speed,
    required this.wobbleSpeed, required this.wobbleRange, required this.wobbleOffset,
    required this.opacity,
  });
  double x, y;
  final double r;
  double speed;
  final double wobbleSpeed;
  final double wobbleRange;
  double wobbleOffset;
  final double opacity;
}

class FloatingBubblesOverlay extends StatefulWidget {
  const FloatingBubblesOverlay({super.key, required this.params});
  final Map<String, Object?> params;
  @override
  State<FloatingBubblesOverlay> createState() => _FloatingBubblesOverlayState();
}

class _FloatingBubblesOverlayState extends State<FloatingBubblesOverlay> with SingleTickerProviderStateMixin {
  late final FloatingBubblesState _sim = FloatingBubblesState(widget.params);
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
  void didUpdateWidget(covariant FloatingBubblesOverlay oldWidget) {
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
          painter: FloatingBubblesPainter(state: _sim, started: _started, repaint: _controller),
          isComplex: true,
          willChange: true,
        ),
      ),
    ),
  );
}
