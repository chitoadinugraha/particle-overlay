import 'package:flutter/material.dart';
import '../effect_paint_util.dart';

class ThunderstormPainter extends CustomPainter {
  ThunderstormPainter({required this.state, required this.started, required Listenable repaint}) : super(repaint: repaint);
  final ThunderstormState state;
  final bool started;
  @override
  void paint(Canvas canvas, Size size) {
    if (!started) return;
    state.resize(size);
    state.tick(canvas);
  }
  @override
  bool shouldRepaint(covariant ThunderstormPainter oldDelegate) => true;
}

class ThunderstormState {
  ThunderstormState(Map<String, Object?> params) { reload(params); }
  Size _size = Size.zero;
  var _density = 100;
  late double _speed;
  late double _dropScale;
  late Color _color;
  final _drops = <_RainDrop>[];

  bool _flashActive = false;
  double _flashTimer = 0.0;
  final _lightningPoints = <Offset>[];
  double _seed = 0.0;

  void reload(Map<String, Object?> params) {
    _density = (params['density'] as num?)?.toInt() ?? 100;
    _speed = (params['speed'] as num?)?.toDouble() ?? 15.0;
    _dropScale = (params['size'] as num?)?.toDouble() ?? 2.5;
    _color = effectParseColor((params['color'] as String?) ?? '#7faec6');
    _drops.clear();
    _flashActive = false;
    _lightningPoints.clear();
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
    _drops.clear();
    for (int i = 0; i < _density; i++) {
      final s = i * 2.718;
      _drops.add(_RainDrop(
        x: effectRand01(s) * _size.width,
        y: effectRand01(s + 1) * -_size.height,
        length: effectRand01(s + 2) * 15.0 + 10.0,
        speed: effectRand01(s + 3) * _speed + _speed * 0.7,
        opacity: effectRand01(s + 4) * 0.35 + 0.15,
      ));
    }
  }

  void _generateLightning() {
    _lightningPoints.clear();
    if (_size.width <= 0) return;
    _seed += 2.456;
    double curX = effectRand01(_seed) * _size.width;
    double curY = 0.0;
    _lightningPoints.add(Offset(curX, curY));

    while (curY < _size.height) {
      _seed += 1.15;
      final dx = (effectRand01(_seed) - 0.5) * 60.0;
      final dy = effectRand01(_seed + 1) * 35.0 + 15.0;
      curX += dx;
      curY += dy;
      _lightningPoints.add(Offset(curX, curY));
    }
  }

  void tick(Canvas canvas) {
    if (_size.width <= 0 || _size.height <= 0) return;
    if (_drops.isEmpty) _respawn();

    // Flash logic
    if (_flashActive) {
      _flashTimer -= 1.0;
      if (_flashTimer <= 0.0) {
        _flashActive = false;
        _lightningPoints.clear();
      }
    } else {
      _seed += 1.34;
      if (effectRand01(_seed) < 0.005) {
        _flashActive = true;
        _flashTimer = (effectRand01(_seed + 1.0) * 8.0).floorToDouble() + 4.0;
        _generateLightning();
      }
    }

    final w = _size.width;
    final h = _size.height;

    // Draw ambient flash background
    if (_flashActive) {
      _seed += 0.88;
      final flashOpacity = (effectRand01(_seed) * 0.15 + 0.05);
      final paintBg = Paint()..color = Colors.white.withValues(alpha: flashOpacity);
      canvas.drawRect(Rect.fromLTWH(0, 0, w, h), paintBg);
    }

    // Draw lightning line
    if (_flashActive && _lightningPoints.length > 1) {
      final paintLightning = Paint()
        ..color = const Color(0xFFE8F5E9).withValues(alpha: 0.9)
        ..strokeWidth = 2.5
        ..strokeCap = StrokeCap.round
        ..style = PaintingStyle.stroke;
      final path = Path();
      path.moveTo(_lightningPoints[0].dx, _lightningPoints[0].dy);
      for (int i = 1; i < _lightningPoints.length; i++) {
        path.lineTo(_lightningPoints[i].dx, _lightningPoints[i].dy);
      }
      canvas.drawPath(path, paintLightning);
    }

    // Draw rain
    final paintRain = Paint()
      ..strokeWidth = 1.0 + _dropScale * 0.5;
    for (final drop in _drops) {
      paintRain.color = _color.withValues(alpha: drop.opacity);
      canvas.drawLine(
        Offset(drop.x, drop.y),
        Offset(drop.x - 2.5, drop.y + drop.length),
        paintRain,
      );
      drop.y += drop.speed;
      drop.x -= 0.15;

      if (drop.y > h + 10) {
        drop.x = effectRand01(drop.x + drop.y) * w;
        drop.y = -20;
        drop.speed = effectRand01(drop.length) * _speed + _speed * 0.7;
      }
    }
  }
}

class _RainDrop {
  _RainDrop({
    required this.x, required this.y, required this.length, required this.speed,
    required this.opacity,
  });
  double x, y;
  final double length;
  double speed;
  final double opacity;
}

class ThunderstormOverlay extends StatefulWidget {
  const ThunderstormOverlay({super.key, required this.params});
  final Map<String, Object?> params;
  @override
  State<ThunderstormOverlay> createState() => _ThunderstormOverlayState();
}

class _ThunderstormOverlayState extends State<ThunderstormOverlay> with SingleTickerProviderStateMixin {
  late final ThunderstormState _sim = ThunderstormState(widget.params);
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
  void didUpdateWidget(covariant ThunderstormOverlay oldWidget) {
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
          painter: ThunderstormPainter(state: _sim, started: _started, repaint: _controller),
          isComplex: true,
          willChange: true,
        ),
      ),
    ),
  );
}
