import 'package:flutter/material.dart';
import '../effect_paint_util.dart';

class DriftingCloudsPainter extends CustomPainter {
  DriftingCloudsPainter({required this.state, required this.started, required Listenable repaint}) : super(repaint: repaint);
  final DriftingCloudsState state;
  final bool started;
  @override
  void paint(Canvas canvas, Size size) {
    if (!started) return;
    state.resize(size);
    state.tick(canvas);
  }
  @override
  bool shouldRepaint(covariant DriftingCloudsPainter oldDelegate) => true;
}

class DriftingCloudsState {
  DriftingCloudsState(Map<String, Object?> params) { reload(params); }
  Size _size = Size.zero;
  var _density = 4; // clouds count
  late double _speed;
  late double _opacity;
  late Color _color;
  final _clouds = <_Cloud>[];
  double _seed = 0.0;

  void reload(Map<String, Object?> params) {
    _density = (params['density'] as num?)?.toInt() ?? 4;
    _speed = (params['speed'] as num?)?.toDouble() ?? 0.4;
    _opacity = (params['opacity'] as num?)?.toDouble() ?? 0.15;
    _color = effectParseColor((params['color'] as String?) ?? '#ffffff');
    _clouds.clear();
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
    _clouds.clear();
    for (int i = 0; i < _density; i++) {
      final startX = effectRand01(i * 3.42) * (_size.width + 300.0) - 150.0;
      _clouds.add(_createCloud(i * 5.48, startX));
    }
  }

  _Cloud _createCloud(double seed, double startX) {
    final y = effectRand01(seed) * (_size.height * 0.4) + 40.0;
    final numCircles = (effectRand01(seed + 1.0) * 3.0).floor() + 4;
    final circles = <_CloudCircle>[];

    double currentDx = 0.0;
    for (int j = 0; j < numCircles; j++) {
      final circleSeed = seed + j * 2.33;
      final r = effectRand01(circleSeed) * 25.0 + 20.0;
      circles.add(_CloudCircle(
        dx: currentDx,
        dy: (effectRand01(circleSeed + 1.0) - 0.5) * 12.0,
        r: r,
      ));
      currentDx += r * 0.6;
    }

    return _Cloud(
      x: startX,
      y: y,
      w: currentDx + 40.0,
      speed: (effectRand01(seed + 2.0) * 0.4 + 0.8) * _speed,
      circles: circles,
    );
  }

  void tick(Canvas canvas) {
    if (_size.width <= 0 || _size.height <= 0) return;
    if (_clouds.isEmpty) _respawn();

    final paint = Paint()
      ..style = PaintingStyle.fill
      ..color = _color.withValues(alpha: _opacity);

    for (final cloud in _clouds) {
      cloud.x += cloud.speed;

      if (cloud.x > _size.width + 50.0) {
        _seed += 1.489;
        final newCloud = _createCloud(_seed, -cloud.w - 50.0);
        cloud.x = newCloud.x;
        cloud.y = newCloud.y;
        cloud.w = newCloud.w;
        cloud.speed = newCloud.speed;
        cloud.circles.clear();
        cloud.circles.addAll(newCloud.circles);
      }

      for (final c in cloud.circles) {
        canvas.drawCircle(Offset(cloud.x + c.dx, cloud.y + c.dy), c.r, paint);
      }
    }
  }
}

class _CloudCircle {
  _CloudCircle({required this.dx, required this.dy, required this.r});
  final double dx, dy, r;
}

class _Cloud {
  _Cloud({required this.x, required this.y, required this.w, required this.speed, required this.circles});
  double x, y, w, speed;
  final List<_CloudCircle> circles;
}

class DriftingCloudsOverlay extends StatefulWidget {
  const DriftingCloudsOverlay({super.key, required this.params});
  final Map<String, Object?> params;
  @override
  State<DriftingCloudsOverlay> createState() => _DriftingCloudsOverlayState();
}

class _DriftingCloudsOverlayState extends State<DriftingCloudsOverlay> with SingleTickerProviderStateMixin {
  late final DriftingCloudsState _sim = DriftingCloudsState(widget.params);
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
  void didUpdateWidget(covariant DriftingCloudsOverlay oldWidget) {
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
          painter: DriftingCloudsPainter(state: _sim, started: _started, repaint: _controller),
          isComplex: true,
          willChange: true,
        ),
      ),
    ),
  );
}
