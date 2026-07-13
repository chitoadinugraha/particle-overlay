import 'package:flutter/material.dart';
import '../effect_paint_util.dart';

class MatrixRainPainter extends CustomPainter {
  MatrixRainPainter({required this.state, required this.started, required Listenable repaint}) : super(repaint: repaint);
  final MatrixRainState state;
  final bool started;
  @override
  void paint(Canvas canvas, Size size) {
    if (!started) return;
    state.resize(size);
    state.tick(canvas);
  }
  @override
  bool shouldRepaint(covariant MatrixRainPainter oldDelegate) => true;
}

class MatrixRainState {
  MatrixRainState(Map<String, Object?> params) { reload(params); }
  Size _size = Size.zero;
  var _density = 25; // number of columns
  late double _speed;
  late double _fontSize;
  late Color _color;
  final _cols = <_MatrixColumn>[];
  double _seed = 0.0;

  static const _alphabet = '0123456789ABCDEFGHIJKLMNOPQRSTUVWXYZ';
  final _glyphCache = <String, TextPainter>{};

  void reload(Map<String, Object?> params) {
    _density = (params['density'] as num?)?.toInt() ?? 25;
    _speed = (params['speed'] as num?)?.toDouble() ?? 6.0;
    _fontSize = (params['fontSize'] as num?)?.toDouble() ?? 14.0;
    _color = effectParseColor((params['color'] as String?) ?? '#00ff41');
    _cols.clear();
    _glyphCache.clear();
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
    _cols.clear();
    final step = (_size.width / _density).clamp(12.0, 999.0);
    for (int i = 0; i < _density; i++) {
      final s = i * 4.98 + 1.23;
      _cols.add(_MatrixColumn(
        x: i * step + (effectRand01(s) - 0.5) * 5.0,
        y: effectRand01(s + 1.0) * -_size.height,
        speed: effectRand01(s + 2.0) * _speed + _speed * 0.5 + 2.0,
        ticksSinceLastChar: 0.0,
        trails: [],
      ));
    }
  }

  TextPainter _getGlyphPainter(String char, Color color) {
    final key = '$char-${_fontSize.toInt()}-${color.toARGB32()}';
    return _glyphCache.putIfAbsent(key, () => effectGlyphPainter(
      text: char,
      size: _fontSize,
      color: color,
    ));
  }

  String _randomChar() {
    _seed += 0.777;
    final idx = (effectRand01(_seed) * _alphabet.length).floor().clamp(0, _alphabet.length - 1);
    return _alphabet[idx];
  }

  void tick(Canvas canvas) {
    if (_size.width <= 0 || _size.height <= 0) return;
    if (_cols.isEmpty) _respawn();
    final h = _size.height;

    for (final col in _cols) {
      col.y += col.speed;
      col.ticksSinceLastChar += 1.0;

      if (col.ticksSinceLastChar > 1.8) {
        col.trails.add(_TrailChar(
          y: col.y,
          char: _randomChar(),
          opacity: 1.0,
        ));
        col.ticksSinceLastChar = 0.0;
      }

      // Draw trails
      for (int i = 0; i < col.trails.length;) {
        final t = col.trails[i];
        t.opacity -= 0.02;

        if (t.opacity <= 0.0) {
          col.trails.removeAt(i);
        } else {
          final painter = _getGlyphPainter(t.char, _color.withValues(alpha: t.opacity));
          painter.paint(canvas, Offset(col.x - painter.width / 2, t.y - painter.height / 2));
          i++;
        }
      }

      // Draw head char in bright white
      final headChar = _randomChar();
      final headPainter = _getGlyphPainter(headChar, Colors.white);
      headPainter.paint(canvas, Offset(col.x - headPainter.width / 2, col.y - headPainter.height / 2));

      if (col.y > h + 100.0) {
        col.y = effectRand01(col.x + col.speed) * -100.0;
        col.speed = effectRand01(col.y) * _speed + _speed * 0.5 + 2.0;
        col.trails.clear();
      }
    }
  }
}

class _TrailChar {
  _TrailChar({required this.y, required this.char, required this.opacity});
  final double y;
  final String char;
  double opacity;
}

class _MatrixColumn {
  _MatrixColumn({required this.x, required this.y, required this.speed, required this.ticksSinceLastChar, required this.trails});
  final double x;
  double y;
  double speed;
  double ticksSinceLastChar;
  final List<_TrailChar> trails;
}

class MatrixRainOverlay extends StatefulWidget {
  const MatrixRainOverlay({super.key, required this.params});
  final Map<String, Object?> params;
  @override
  State<MatrixRainOverlay> createState() => _MatrixRainOverlayState();
}

class _MatrixRainOverlayState extends State<MatrixRainOverlay> with SingleTickerProviderStateMixin {
  late final MatrixRainState _sim = MatrixRainState(widget.params);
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
  void didUpdateWidget(covariant MatrixRainOverlay oldWidget) {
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
          painter: MatrixRainPainter(state: _sim, started: _started, repaint: _controller),
          isComplex: true,
          willChange: true,
        ),
      ),
    ),
  );
}
