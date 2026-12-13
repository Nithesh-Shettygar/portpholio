// lib/screens/widget/thread_cursor.dart
//
// "Needle & Thread" cursor – matches your loader:
//   • a glowing needle-tip dot that leads
//   • an orange thread that trails behind it and follows with a soft lag
//   • over anything clickable the dot opens into a rotating STITCHED ring
//   • press = the ring/dot pinch in
//
// Works on every screen size: it only wakes up when a real MOUSE is used,
// so phones/tablets never run it. Clickable detection is automatic: any
// MouseRegion using SystemMouseCursors.none (see PATCHES.md) is "clickable".
import 'dart:math' as math;

import 'package:flutter/gestures.dart';
import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter/scheduler.dart';
import '../../utils/color.dart';

const Color _orange = AppColors.orange;
const Color _glow = AppColors.orange;
const Color _tipColor = AppColors.white;

class ThreadCursorOverlay extends StatefulWidget {
  final Widget child;
  const ThreadCursorOverlay({super.key, required this.child});

  @override
  State<ThreadCursorOverlay> createState() => _ThreadCursorOverlayState();
}

class _ThreadCursorOverlayState extends State<ThreadCursorOverlay>
    with SingleTickerProviderStateMixin {
  static const int _n = 16; // thread points

  final ValueNotifier<int> _repaint = ValueNotifier<int>(0);
  final List<Offset> _trail = List<Offset>.filled(_n, Offset.zero);
  late final Ticker _ticker;

  Offset _target = Offset.zero;
  bool _seen = false; // a real mouse has been used
  bool _inside = false;
  bool _pressed = false;
  bool _interactive = false; // over a clickable thing
  bool _sysHand = false; // a system hand is showing (e.g. IconButton)

  double _ring = 0, _press = 0, _vis = 0, _spin = 0;
  int _frame = 0;
  Duration _last = Duration.zero;

  @override
  void initState() {
    super.initState();
    _ticker = createTicker(_tick);
  }

  @override
  void dispose() {
    _ticker.dispose();
    _repaint.dispose();
    super.dispose();
  }

  // ── input ──────────────────────────────────────────────────────────────
  void _onPointer(PointerEvent e) {
    if (e.kind != PointerDeviceKind.mouse) return;
    _target = e.position;
    _inside = true;
    if (!_seen) {
      _seen = true;
      _trail.fillRange(0, _n, _target);
      if (!_ticker.isActive) _ticker.start();
    }
  }

  // 0 = normal, 1 = custom clickable, 2 = system hand
  int _probe() {
    final result = HitTestResult();
    WidgetsBinding.instance
        .hitTestInView(result, _target, View.of(context).viewId);
    var none = 0;
    for (final entry in result.path) {
      final t = entry.target;
      if (t is RenderMouseRegion) {
        final c = t.cursor;
        if (c == SystemMouseCursors.click) return 2;
        if (c == SystemMouseCursors.none) none++;
      }
    }
    return none > 1 ? 1 : 0; // 1 = the root region, >1 = a clickable one
  }

  // ── animation ──────────────────────────────────────────────────────────
  void _tick(Duration elapsed) {
    final dt =
        ((elapsed - _last).inMicroseconds / 1e6).clamp(0.0, 0.05).toDouble();
    _last = elapsed;
    double k(double base) => 1 - math.pow(1 - base, dt * 60).toDouble();

    var moved = 0.0;
    _trail[0] = _target;
    final kt = k(0.42);
    for (var i = 1; i < _n; i++) {
      final next = Offset.lerp(_trail[i], _trail[i - 1], kt)!;
      moved += (next - _trail[i]).distance;
      _trail[i] = next;
    }

    if (_inside && ++_frame % 3 == 0) {
      final p = _probe();
      _interactive = p == 1;
      _sysHand = p == 2;
    }

    final ringT = _interactive ? 1.0 : 0.0;
    final pressT = _pressed ? 1.0 : 0.0;
    final visT = (_inside && !_sysHand) ? 1.0 : 0.0;

    final dRing = ringT - _ring, dPress = pressT - _press, dVis = visT - _vis;
    _ring += dRing * k(0.16);
    _press += dPress * k(0.28);
    _vis += dVis * k(0.20);
    if (_ring > 0.01) _spin += dt * 1.1;

    if (moved > 0.05 ||
        _ring > 0.01 ||
        dRing.abs() > 0.002 ||
        dPress.abs() > 0.002 ||
        dVis.abs() > 0.002) {
      _repaint.value++;
    }
  }

  // ── build ──────────────────────────────────────────────────────────────
  @override
  Widget build(BuildContext context) {
    return MouseRegion(
      cursor: SystemMouseCursors.none,
      onEnter: (_) => _inside = _seen,
      onExit: (_) => _inside = false,
      child: Listener(
        behavior: HitTestBehavior.translucent,
        onPointerHover: _onPointer,
        onPointerMove: _onPointer,
        onPointerDown: (e) {
          _onPointer(e);
          if (e.kind == PointerDeviceKind.mouse) _pressed = true;
        },
        onPointerUp: (_) => _pressed = false,
        onPointerCancel: (_) => _pressed = false,
        child: Stack(
          alignment: Alignment.topLeft,
          fit: StackFit.expand,
          children: [
            widget.child,
            Positioned.fill(
              child: IgnorePointer(
                child: RepaintBoundary(
                  child: CustomPaint(painter: _CursorPainter(this)),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _CursorPainter extends CustomPainter {
  final _ThreadCursorOverlayState s;
  _CursorPainter(this.s) : super(repaint: s._repaint);

  static const _blur6 = MaskFilter.blur(BlurStyle.normal, 6);

  @override
  void paint(Canvas canvas, Size size) {
    if (!s._seen || s._vis < 0.01) return;
    final vis = s._vis, ring = s._ring, press = s._press;
    final t = s._trail;
    final head = t.first;

    // ── thread (tapered, fading) ──
    final shadow = Paint()..strokeCap = StrokeCap.round;
    final line = Paint()..strokeCap = StrokeCap.round;
    for (var i = 0; i < t.length - 1; i++) {
      final f = i / (t.length - 1);
      final w = (3.0 - 2.5 * f) * vis;
      final a = (1 - f) * 0.9 * vis;
      shadow
        ..strokeWidth = w + 1.4
        ..color = AppColors.black.withOpacity(a * 0.30);
      line
        ..strokeWidth = w
        ..color = _orange.withOpacity(a);
      canvas.drawLine(t[i], t[i + 1], shadow);
      canvas.drawLine(t[i], t[i + 1], line);
    }

    // ── glow ──
    canvas.drawCircle(
      head,
      10 * (1 - ring * 0.5),
      Paint()
        ..color = _glow.withOpacity(0.35 * vis)
        ..maskFilter = _blur6,
    );

    // ── stitched ring (clickable) ──
    if (ring > 0.01) {
      final c = t[1];
      final r = (13 + 13 * ring) * (1 - 0.22 * press);
      canvas.drawCircle(
        c,
        r,
        Paint()..color = _orange.withOpacity(0.14 * ring * vis),
      );
      const dashes = 10;
      const step = 2 * math.pi / dashes;
      final rect = Rect.fromCircle(center: c, radius: r);
      final back = Paint()
        ..style = PaintingStyle.stroke
        ..strokeCap = StrokeCap.round
        ..strokeWidth = 3.4
        ..color = AppColors.white.withOpacity(0.55 * ring * vis);
      final front = Paint()
        ..style = PaintingStyle.stroke
        ..strokeCap = StrokeCap.round
        ..strokeWidth = 1.8
        ..color = _orange.withOpacity(ring * vis);
      for (var k = 0; k < dashes; k++) {
        final a0 = s._spin + k * step;
        canvas.drawArc(rect, a0, step * 0.55, false, back);
        canvas.drawArc(rect, a0, step * 0.55, false, front);
      }
    }

    // ── needle tip ──
    final dotR = (5.0 - 2.0 * ring) * (1 - 0.35 * press);
    canvas.drawCircle(
        head, dotR + 1.6, Paint()..color = AppColors.white.withOpacity(vis));
    canvas.drawCircle(head, dotR, Paint()..color = _orange.withOpacity(vis));
    canvas.drawCircle(
        head, dotR * 0.38, Paint()..color = _tipColor.withOpacity(vis));
  }

  @override
  bool shouldRepaint(covariant CustomPainter old) => false;
}