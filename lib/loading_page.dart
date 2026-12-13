import 'dart:math' as math;
import 'dart:ui' as ui;
import 'package:flutter/material.dart';
import 'package:nithesh/utils/color.dart';

/// Flow:
///  1. Black screen – the orange thread writes "NITHESH" once.
///  2. The name holds for a beat. Then the thread is PULLED from the right
///     side: the needle end is tugged to the right and the whole thread
///     follows its own path – the letters unstitch one after another
///     (N first … last H last) – until the full thread has been pulled
///     out of the screen on the right.
///  3. The pulled thread leaves a glowing crack on the middle line.
///  4. The screen breaks along the crack: top half flies UP, bottom half
///     flies DOWN, and the home page is underneath.
///
///  - [ready]      completes when your assets are decoded
///  - [onReveal]   build the real page underneath (called while the name holds)
///  - [onComplete] loader is fully gone, remove it
class LoadingScreen extends StatefulWidget {
  final Future<void> ready;
  final VoidCallback onReveal;
  final VoidCallback onComplete;

  const LoadingScreen({
    super.key,
    required this.ready,
    required this.onReveal,
    required this.onComplete,
  });

  /// Becomes true once the loader has completely finished (both halves gone).
  /// The hero section waits for this before playing its reveal animation.
  static final ValueNotifier<bool> finished = ValueNotifier<bool>(false);

  @override
  State<LoadingScreen> createState() => _LoadingScreenState();
}

class _LoadingScreenState extends State<LoadingScreen>
    with TickerProviderStateMixin {
  late final AnimationController _write; // thread writes the name
  late final AnimationController _pull; // thread is pulled out to the right
  late final AnimationController _split; // screen breaks, halves fly away
  late final AnimationController _pulse; // soft glow breathing

  bool _writeDone = false;
  bool _isReady = false;
  bool _started = false; // guard: sequence only ever runs once
  bool _splitting = false;

  @override
  void initState() {
    super.initState();

    _write = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 3200),
    );
    // How long the whole thread takes to be pulled out (make bigger = slower)
    _pull = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 2400),
    );
    _split = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 1000),
    );
    _pulse = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 1400),
    )..repeat(reverse: true);

    _write.addStatusListener((s) {
      if (s == AnimationStatus.completed) {
        _writeDone = true;
        _tryStart();
      }
    });
    _write.forward();

    widget.ready.whenComplete(() {
      _isReady = true;
      _tryStart();
    });
  }

  Future<void> _tryStart() async {
    if (!mounted || !_writeDone || !_isReady || _started) return;
    _started = true;

    // Build the real page underneath now, while the finished name sits
    // still, so the heavy first build never stutters a moving animation.
    widget.onReveal();
    await Future.delayed(const Duration(milliseconds: 500));
    if (!mounted) return;

    await _pull.forward(); // thread pulled out to the right
    if (!mounted) return;

    _pulse.stop();
    setState(() => _splitting = true);

    await _split.forward(); // top half up, bottom half down
    LoadingScreen.finished.value = true; // hero reveal starts now
    if (mounted) widget.onComplete();
  }

  @override
  void dispose() {
    _write.dispose();
    _pull.dispose();
    _split.dispose();
    _pulse.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    // ── break phase ──
    if (_splitting) {
      return AnimatedBuilder(
        animation: _split,
        builder: (context, _) => IgnorePointer(
          ignoring: _split.value > 0.1,
          child: CustomPaint(
            size: Size.infinite,
            painter: _SplitPainter(t: _split.value),
          ),
        ),
      );
    }

    // ── thread phase ──
    return AnimatedBuilder(
      animation: Listenable.merge([_write, _pull, _pulse]),
      builder: (context, _) {
        return ColoredBox(
          color: AppColors.black,
          child: CustomPaint(
            size: Size.infinite,
            painter: _ThreadPainter(
              write: _write.value,
              pull: _pull.value,
              pulse: _pulse.value,
            ),
          ),
        );
      },
    );
  }
}

// ═════════════════════════════════════════════════════════════════════════════
//  SPLIT PAINTER  (black screen breaks on the middle line)
// ═════════════════════════════════════════════════════════════════════════════

class _SplitPainter extends CustomPainter {
  final double t;

  _SplitPainter({required this.t});

  static const Color _glow = AppColors.orange;

  @override
  void paint(Canvas canvas, Size size) {
    final w = size.width;
    final half = size.height / 2;

    final e = Curves.easeInCubic.transform(t);
    final shift = (half + 16) * e;
    final fade = (1.0 - t).clamp(0.0, 1.0);

    final black = Paint()
      ..color = AppColors.black
      ..isAntiAlias = false;
    final edge = Paint()
      ..color = _glow.withOpacity(0.95 * fade)
      ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 3);

    // TOP half → moves up
    canvas.save();
    canvas.translate(0, -shift);
    canvas.drawRect(Rect.fromLTWH(0, 0, w, half + 0.5), black);
    canvas.drawRect(Rect.fromLTWH(0, half - 2, w, 2), edge);
    canvas.restore();

    // BOTTOM half → moves down
    canvas.save();
    canvas.translate(0, shift);
    canvas.drawRect(Rect.fromLTWH(0, half, w, half + 1), black);
    canvas.drawRect(Rect.fromLTWH(0, half, w, 2), edge);
    canvas.restore();
  }

  @override
  bool shouldRepaint(_SplitPainter old) => old.t != t;
}

// ═════════════════════════════════════════════════════════════════════════════
//  THREAD PAINTER
//
//  The thread is ONE path:  [ the name ]──────────────► (off the right edge)
//                            0        nameLen                       extLen
//
//  write : the thread is drawn from 0 → nameLen (the name is written).
//  pull  : the thread is a rope of fixed length nameLen. Its head is pulled
//          along the path to the right, so its tail follows the SAME path:
//          the letters unstitch in order and the whole thread is dragged
//          out through the right edge. Nothing is ever straightened.
// ═════════════════════════════════════════════════════════════════════════════

class _Geo {
  final Size size;
  final ui.PathMetric metric; // name + straight run-out to the right
  final double nameLen; // length of just the name
  final double extLen; // length of name + run-out
  final Offset last; // where the name ends (needle point)
  final double sw; // stroke width

  _Geo(this.size, this.metric, this.nameLen, this.extLen, this.last, this.sw);
}

class _ThreadPainter extends CustomPainter {
  final double write;
  final double pull;
  final double pulse;

  _ThreadPainter({
    required this.write,
    required this.pull,
    required this.pulse,
  });

  static const Color _thread = AppColors.orange;
  static const Color _glow = AppColors.orange;
  static const Color _highlight = AppColors.orange;
  static const Color _tip = AppColors.white;

  static const double _nameW = 435;
  static const double _nameH = 100;

  static const List<Offset> _base = [
    // N
    Offset(0, 100), Offset(0, 0), Offset(55, 100), Offset(55, 0),
    // I
    Offset(105, 0), Offset(90, 0), Offset(90, 100), Offset(75, 100),
    Offset(105, 100),
    // T
    Offset(150, 100), Offset(150, 0), Offset(125, 0), Offset(175, 0),
    // H
    Offset(195, 0), Offset(195, 100), Offset(195, 50), Offset(245, 50),
    Offset(245, 0), Offset(245, 100),
    // E
    Offset(305, 100), Offset(265, 100), Offset(265, 50), Offset(295, 50),
    Offset(265, 50), Offset(265, 0), Offset(305, 0),
    // S
    Offset(365, 0), Offset(325, 0), Offset(325, 50), Offset(365, 50),
    Offset(365, 100), Offset(325, 100),
    // H (ends in the middle of the last stem)
    Offset(385, 100), Offset(385, 0), Offset(385, 50), Offset(435, 50),
    Offset(435, 0), Offset(435, 100), Offset(435, 50),
  ];

  static final List<Offset> _pts = () {
    final rnd = math.Random(11);
    return _base
        .map(
          (p) => Offset(
            p.dx + (rnd.nextDouble() - 0.5) * 1.8,
            p.dy + (rnd.nextDouble() - 0.5) * 1.8,
          ),
        )
        .toList();
  }();

  // Geometry is computed once per screen size, not every frame.
  static _Geo? _geo;

  static Path _rounded(List<Offset> p, double r) {
    final path = Path()..moveTo(p.first.dx, p.first.dy);
    for (int i = 1; i < p.length - 1; i++) {
      final prev = p[i - 1], cur = p[i], next = p[i + 1];
      final v1 = prev - cur, v2 = next - cur;
      final d1 = v1.distance, d2 = v2.distance;
      if (d1 < 0.001 || d2 < 0.001) {
        path.lineTo(cur.dx, cur.dy);
        continue;
      }
      final u1 = v1 / d1, u2 = v2 / d2;
      final dot = u1.dx * u2.dx + u1.dy * u2.dy;
      if (dot > 0.95) {
        path.lineTo(cur.dx, cur.dy);
        continue;
      }
      final rr = math.min(r, math.min(d1, d2) / 2);
      final a = cur + u1 * rr;
      final b = cur + u2 * rr;
      path.lineTo(a.dx, a.dy);
      path.quadraticBezierTo(cur.dx, cur.dy, b.dx, b.dy);
    }
    path.lineTo(p.last.dx, p.last.dy);
    return path;
  }

  static _Geo _geometry(Size size) {
    final cached = _geo;
    if (cached != null && cached.size == size) return cached;

    final w = size.width, h = size.height;
    final s = math.min(w * 0.78 / _nameW, h * 0.36 / _nameH);
    final ox = (w - _nameW * s) / 2;
    final oy = (h - _nameH * s) / 2;

    final screenPts =
        _pts.map((p) => Offset(ox + p.dx * s, oy + p.dy * s)).toList();
    final sw = (s * 2.0).clamp(3.0, 7.0);
    final last = screenPts.last;

    // just the name → its length
    final nameLen = _rounded(screenPts, 6 * s).computeMetrics().first.length;

    // name + a straight run-out that continues to the right, past the edge
    final extPath = _rounded(screenPts, 6 * s)..lineTo(w + 60, last.dy);
    final metric = extPath.computeMetrics().first;

    return _geo = _Geo(size, metric, nameLen, metric.length, last, sw);
  }

  /// Glow + shadow + body + highlight for any path.
  void _drawThread(Canvas canvas, Path seg, double sw) {
    Paint stroke(double width, Color color) => Paint()
      ..style = PaintingStyle.stroke
      ..strokeCap = StrokeCap.round
      ..strokeJoin = StrokeJoin.round
      ..strokeWidth = width
      ..color = color;

    canvas.drawPath(
      seg,
      stroke(sw * 3.2, _glow.withOpacity(0.22 + 0.12 * pulse))
        ..maskFilter = MaskFilter.blur(BlurStyle.normal, sw * 2.6),
    );
    canvas.drawPath(
      seg.shift(Offset(sw * 0.25, sw * 0.4)),
      stroke(sw, AppColors.black.withOpacity(0.35))
        ..maskFilter = MaskFilter.blur(BlurStyle.normal, sw * 0.4),
    );
    canvas.drawPath(seg, stroke(sw, _thread));
    canvas.drawPath(
      seg.shift(Offset(-sw * 0.18, -sw * 0.18)),
      stroke(sw * 0.32, _highlight.withOpacity(0.7)),
    );
  }

  void _drawTip(Canvas canvas, Offset pos, double sw) {
    canvas.drawCircle(
      pos,
      sw * 1.8,
      Paint()
        ..color = _glow.withOpacity(0.6 + 0.25 * pulse)
        ..maskFilter = MaskFilter.blur(BlurStyle.normal, sw * 1.4),
    );
    canvas.drawCircle(pos, sw * 0.6, Paint()..color = _tip);
  }

  @override
  void paint(Canvas canvas, Size size) {
    final w = size.width, h = size.height;
    final cy = h / 2;
    final g = _geometry(size);
    final sw = g.sw;
    final nameLen = g.nameLen;

    // ── 1) WRITING the name ────────────────────────────────────────────────
    if (pull <= 0) {
      final wp = ((write - 0.06) / 0.94).clamp(0.0, 1.0);
      final end = nameLen * Curves.easeInOut.transform(wp);
      if (end < 0.5) return;

      _drawThread(canvas, g.metric.extractPath(0, end), sw);

      if (end < nameLen - 1) {
        final tan = g.metric.getTangentForOffset(end);
        if (tan != null) _drawTip(canvas, tan.position, sw);
      }
      return;
    }

    // ── 2) PULLING the thread out to the right ─────────────────────────────
    // Total distance the rope must travel so its TAIL leaves the right edge.
    final dMax = nameLen + (w + 40 - g.last.dx);
    // starts with a slow tug, then the thread runs out faster and faster
    final d = Curves.easeIn.transform(pull) * dMax;

    final tail = d; // tail of the rope, still following the letters
    final head = math.min(nameLen + d, g.extLen); // needle end, pulled right

    // how far the tail has travelled along the run-out (0 → 1)
    final f = ((d - nameLen) / (dMax - nameLen)).clamp(0.0, 1.0);

    // the crack the thread leaves behind: grows out from where the name ended
    if (f > 0) {
      final left = ui.lerpDouble(g.last.dx, 0, f)!;
      final right = g.last.dx + (d - nameLen);
      canvas.drawRect(
        Rect.fromLTRB(left, cy - 2, right, cy + 2),
        Paint()
          ..color = _glow.withOpacity(0.95 * (f * 4).clamp(0.0, 1.0))
          ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 3),
      );
    }

    // the thread itself (skip once the tail is out of the screen)
    final tailOnScreen = d <= nameLen || g.last.dx + (d - nameLen) < w + sw * 4;
    if (tailOnScreen && head > tail) {
      _drawThread(canvas, g.metric.extractPath(tail, head), sw);

      // glowing needle end while it is being tugged to the right
      final headTan = g.metric.getTangentForOffset(head);
      if (headTan != null && headTan.position.dx < w + sw * 2) {
        _drawTip(canvas, headTan.position, sw);
      }
    }
  }

  @override
  bool shouldRepaint(_ThreadPainter old) =>
      old.write != write || old.pull != pull || old.pulse != pulse;
}