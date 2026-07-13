import 'dart:math' as math;
import 'package:flutter/material.dart';
import '../effect_paint_util.dart';

class FireworksPainter extends CustomPainter {
  FireworksPainter({required this.state, required this.started, required Listenable repaint}) : super(repaint: repaint);
  final FireworksState state;
  final bool started;
  @override
  void paint(Canvas canvas, Size size) {
    if (!started) return;
    state.resize(size);
    state.tick(canvas);
  }
  @override
  bool shouldRepaint(covariant FireworksPainter oldDelegate) => true;
}

class FireworksState {
  FireworksState(Map<String, Object?> params) { reload(params); }
  Size _size = Size.zero;
  var _density = 40; // sparks per burst
  late double _speed; // burst frequency
  late double _sizeBase;
  late Color _color;
  final _sparks = <_Spark>[];
  int _frame = 0;
  double _seed = 0.0;

  static const _burstColors = [
    Color(0xFFFF6B81),
    Color(0xFF8AE2FF),
    Color(0xFFFFB347),
    Color(0xFFB388FF),
    Color(0xFF2ECC71),
    Color(0xFFFFD700),
  ];

  void reload(Map<String, Object?> params) {
    _density = (params['density'] as num?)?.toInt() ?? 40;
    _speed = (params['speed'] as num?)?.toDouble() ?? 1.5;
    _sizeBase = (params['size'] as num?)?.toDouble() ?? 3.5;
    _color = effectParseColor((params['color'] as String?) ?? '#ffb347');
    _sparks.clear();
    _frame = 0;
    _respawn();
  }

  void resize(Size size) => effectSimResize(
    current: _size,
    next: size,
    onSize: (s) => _size = s,
    respawn: _respawn,
  );

  void _respawn() {
    _sparks.clear();
  }

  void _spawnBurst() {
    if (_size.width <= 0 || _size.height <= 0) return;
    _seed += 1.879;
    final centerX = effectRand01(_seed) * (_size.width * 0.8) + _size.width * 0.1;
    final centerY = effectRand01(_seed + 1.0) * (_size.height * 0.5) + _size.height * 0.15;

    // Determine color
    Color burstColor = _color;
    if (_color.toARGB32() == 0xFFFFFFFF) {
      final colorIdx = (effectRand01(_seed + 2.0) * _burstColors.length).floor();
      burstColor = _burstColors[colorIdx];
    }

    for (int i = 0; i < _density; i++) {
      final angleSeed = i * 2.33 + _seed;
      final speedSeed = i * 3.77 + _seed;
      final angle = effectRand01(angleSeed) * math.pi * 2;
      final vel = effectRand01(speedSeed) * 4.5 + 1.5;

      _sparks.add(_Spark(
        x: centerX,
        y: centerY,
        vx: math.cos(angle) * vel,
        vy: math.sin(angle) * vel,
        size: effectRand01(angleSeed + 8) * _sizeBase + 1.0,
        opacity: 1.0,
        color: burstColor,
      ));
    }
  }

  void tick(Canvas canvas) {
    if (_size.width <= 0 || _size.height <= 0) return;

    // Update and draw sparks
    final paint = Paint()..style = PaintingStyle.fill;
    for (int i = 0; i < _sparks.length;) {
      final s = _sparks[i];
      s.x += s.vx;
      s.y += s.vy;
      s.vy += 0.04; // gravity
      s.opacity -= 0.015; // fade

      if (s.opacity <= 0.0) {
        _sparks.removeAt(i);
      } else {
        paint.color = s.color.withValues(alpha: s.opacity);
        canvas.drawCircle(Offset(s.x, s.y), s.size, paint);
        i++;
      }
    }

    _frame++;
    final interval = (60.0 / _speed).clamp(10.0, 180.0).round();
    if (_frame % interval == 0) {
      _spawnBurst();
    }
  }
}

class _Spark {
  _Spark({
    required this.x, required this.y, required this.vx, required this.vy,
    required this.size, required this.opacity, required this.color,
  });
  double x, y;
  double vx, vy;
  final double size;
  double opacity;
  final Color color;
}

class FireworksOverlay extends StatefulWidget {
  const FireworksOverlay({super.key, required this.params});
  final Map<String, Object?> params;
  @override
  State<FireworksOverlay> createState() => _FireworksOverlayState();
}

class _FireworksOverlayState extends State<FireworksOverlay> with SingleTickerProviderStateMixin {
  late final FireworksState _sim = FireworksState(widget.params);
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
  void didUpdateWidget(covariant FireworksOverlay oldWidget) {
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
          painter: FireworksPainter(state: _sim, started: _started, repaint: _controller),
          isComplex: true,
          willChange: true,
        ),
      ),
    ),
  );
}
