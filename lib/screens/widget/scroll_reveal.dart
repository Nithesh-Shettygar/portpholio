// lib/screens/widget/scroll_reveal.dart
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';

// ─────────────────────────────────────────────────────────────────────────────
//  OnVisible – fires [onVisible] ONCE when the widget scrolls into view.
//  Finds the nearest vertical Scrollable by itself (no controller needed).
//  Waits for [defaultGate] (set it to LoadingScreen.finished in main()).
// ─────────────────────────────────────────────────────────────────────────────
class OnVisible extends StatefulWidget {
  /// Global gate: nothing reveals until this is true (e.g. loader finished).
  static ValueListenable<bool>? defaultGate;

  final Widget child;
  final VoidCallback onVisible;

  /// Fraction of viewport height; fires when the widget's top passes it.
  final double threshold;
  final ValueListenable<bool>? gate;

  const OnVisible({
    super.key,
    required this.child,
    required this.onVisible,
    this.threshold = 0.9,
    this.gate,
  });

  @override
  State<OnVisible> createState() => _OnVisibleState();
}

class _OnVisibleState extends State<OnVisible> {
  ScrollPosition? _pos;
  ValueListenable<bool>? _gate;
  bool _fired = false;

  @override
  void initState() {
    super.initState();
    _gate = widget.gate ?? OnVisible.defaultGate;
    _gate?.addListener(_check);
    _later();
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    final p = Scrollable.maybeOf(context, axis: Axis.vertical)?.position;
    if (p != _pos) {
      _pos?.removeListener(_check);
      _pos = p;
      _pos?.addListener(_check);
    }
    _later();
  }

  void _later() =>
      WidgetsBinding.instance.addPostFrameCallback((_) => _check());

  void _check() {
    if (_fired || !mounted) return;
    if (_gate != null && !_gate!.value) return;
    final ro = context.findRenderObject();
    if (ro is! RenderBox || !ro.attached || !ro.hasSize) return;

    final viewH = MediaQuery.sizeOf(context).height;
    final top = ro.localToGlobal(Offset.zero).dy;
    final bottom = top + ro.size.height;

    if (_pos == null || (top < viewH * widget.threshold && bottom > 0)) {
      _fired = true;
      _pos?.removeListener(_check);
      _gate?.removeListener(_check);
      widget.onVisible();
    }
  }

  @override
  void dispose() {
    _pos?.removeListener(_check);
    _gate?.removeListener(_check);
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => widget.child;
}

// ─────────────────────────────────────────────────────────────────────────────
//  RevealText – masked "rise up" text reveal, word by word (or char by char).
//  * fit: true   → every line is scaled down to fit (never overflows)
//  * fit: false  → wraps like normal text; a word wider than the box is
//                  scaled down instead of overflowing.
// ─────────────────────────────────────────────────────────────────────────────
enum RevealUnit { word, char }

class RevealText extends StatefulWidget {
  final String text;
  final TextStyle? style;
  final TextAlign textAlign;
  final Duration delay;
  final Duration stagger;
  final Duration duration;
  final bool fit;
  final RevealUnit unit; // char only applies when fit == true
  final double threshold;

  const RevealText(
    this.text, {
    super.key,
    this.style,
    this.textAlign = TextAlign.start,
    this.delay = Duration.zero,
    this.stagger = const Duration(milliseconds: 60),
    this.duration = const Duration(milliseconds: 850),
    this.fit = false,
    this.unit = RevealUnit.word,
    this.threshold = 0.9,
  });

  @override
  State<RevealText> createState() => _RevealTextState();
}

class _RevealTextState extends State<RevealText>
    with SingleTickerProviderStateMixin {
  late final AnimationController _c = AnimationController(vsync: this);
  int _totalMs = 1;

  bool get _charMode => widget.fit && widget.unit == RevealUnit.char;

  List<List<String>> _tokens() => widget.text
      .split('\n')
      .map((l) => _charMode
          ? l.split('')
          : l.split(RegExp(r'\s+')).where((w) => w.isNotEmpty).toList())
      .toList();

  void _sync() {
    final n = _tokens().fold<int>(0, (a, l) => a + l.length);
    _totalMs = widget.delay.inMilliseconds +
        widget.stagger.inMilliseconds * (n > 0 ? n - 1 : 0) +
        widget.duration.inMilliseconds;
    if (_totalMs < 1) _totalMs = 1;
    _c.duration = Duration(milliseconds: _totalMs);
  }

  @override
  void initState() {
    super.initState();
    _sync();
  }

  @override
  void didUpdateWidget(RevealText old) {
    super.didUpdateWidget(old);
    if (old.text != widget.text ||
        old.stagger != widget.stagger ||
        old.delay != widget.delay) {
      _sync();
    }
  }

  @override
  void dispose() {
    _c.dispose();
    super.dispose();
  }

  void _play() {
    if (!mounted) return;
    if (MediaQuery.disableAnimationsOf(context)) {
      _c.value = 1;
    } else {
      _c.forward();
    }
  }

  @override
  Widget build(BuildContext context) {
    final style = DefaultTextStyle.of(context).style.merge(widget.style);
    final gap =
        MediaQuery.textScalerOf(context).scale(style.fontSize ?? 14) * 0.28;

    final a = widget.textAlign;
    final isCenter = a == TextAlign.center;
    final isEnd = a == TextAlign.right || a == TextAlign.end;
    final cross = isCenter
        ? CrossAxisAlignment.center
        : isEnd
            ? CrossAxisAlignment.end
            : CrossAxisAlignment.start;
    final wrapAlign = isCenter
        ? WrapAlignment.center
        : isEnd
            ? WrapAlignment.end
            : WrapAlignment.start;
    final boxAlign = isCenter
        ? Alignment.center
        : isEnd
            ? Alignment.centerRight
            : Alignment.centerLeft;

    Widget body(double maxW) {
      var i = 0;
      Widget unit(String s) {
        final start = widget.delay.inMilliseconds +
            widget.stagger.inMilliseconds * i++;
        final end = start + widget.duration.inMilliseconds;
        Widget t = Text(s, style: style, softWrap: false);
        if (maxW.isFinite) {
          t = ConstrainedBox(
            constraints: BoxConstraints(maxWidth: maxW),
            child: FittedBox(fit: BoxFit.scaleDown, child: t),
          );
        }
        return _Unit(
          anim: _c,
          interval: Interval(
            (start / _totalMs).clamp(0.0, 1.0).toDouble(),
            (end / _totalMs).clamp(0.0, 1.0).toDouble(),
            curve: Curves.easeOutCubic,
          ),
          child: t,
        );
      }

      final lines = _tokens().map<Widget>((toks) {
        if (widget.fit) {
          final row = <Widget>[];
          for (var k = 0; k < toks.length; k++) {
            if (k > 0 && !_charMode) row.add(SizedBox(width: gap));
            row.add(unit(toks[k]));
          }
          return FittedBox(
            fit: BoxFit.scaleDown,
            alignment: boxAlign,
            child: Row(mainAxisSize: MainAxisSize.min, children: row),
          );
        }
        return Wrap(
          spacing: gap,
          alignment: wrapAlign,
          children: [for (final w in toks) unit(w)],
        );
      }).toList();

      return Column(
        crossAxisAlignment: cross,
        mainAxisSize: MainAxisSize.min,
        children: lines,
      );
    }

    final Widget content = widget.fit
        ? body(double.infinity)
        : LayoutBuilder(
            builder: (_, box) =>
                body(box.hasBoundedWidth ? box.maxWidth : double.infinity),
          );

    return Semantics(
      label: widget.text.replaceAll('\n', ' '),
      excludeSemantics: true,
      child: OnVisible(
        threshold: widget.threshold,
        onVisible: _play,
        child: content,
      ),
    );
  }
}

class _Unit extends StatelessWidget {
  final Animation<double> anim;
  final Interval interval;
  final Widget child;

  const _Unit({
    required this.anim,
    required this.interval,
    required this.child,
  });

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: anim,
      child: child,
      builder: (_, c) {
        final t = interval.transform(anim.value);
        return ClipRect(
          clipper: const _PadClipper(),
          child: Opacity(
            opacity: t,
            child: FractionalTranslation(
              translation: Offset(0, (1 - t) * 1.1),
              child: c,
            ),
          ),
        );
      },
    );
  }
}

class _PadClipper extends CustomClipper<Rect> {
  const _PadClipper();
  @override
  Rect getClip(Size s) =>
      Rect.fromLTRB(-10, -s.height * 0.12, s.width + 10, s.height * 1.04);
  @override
  bool shouldReclip(covariant CustomClipper<Rect> old) => false;
}

// ─────────────────────────────────────────────────────────────────────────────
//  RevealBox – fade + slide-up for any widget (buttons, cards, rows…).
// ─────────────────────────────────────────────────────────────────────────────
class RevealBox extends StatefulWidget {
  final Widget child;
  final Duration delay;
  final Duration duration;
  final double dy;
  final double threshold;

  const RevealBox({
    super.key,
    required this.child,
    this.delay = Duration.zero,
    this.duration = const Duration(milliseconds: 900),
    this.dy = 36,
    this.threshold = 0.92,
  });

  @override
  State<RevealBox> createState() => _RevealBoxState();
}

class _RevealBoxState extends State<RevealBox>
    with SingleTickerProviderStateMixin {
  late final AnimationController _c = AnimationController(
    vsync: this,
    duration: widget.delay + widget.duration,
  );

  Interval get _iv {
    final total = (widget.delay + widget.duration).inMilliseconds;
    return Interval(
      total == 0 ? 0 : widget.delay.inMilliseconds / total,
      1,
      curve: Curves.easeOutCubic,
    );
  }

  @override
  void dispose() {
    _c.dispose();
    super.dispose();
  }

  void _play() {
    if (!mounted) return;
    MediaQuery.disableAnimationsOf(context) ? _c.value = 1 : _c.forward();
  }

  @override
  Widget build(BuildContext context) {
    final iv = _iv;
    return OnVisible(
      threshold: widget.threshold,
      onVisible: _play,
      child: AnimatedBuilder(
        animation: _c,
        child: widget.child,
        builder: (_, c) {
          final t = iv.transform(_c.value);
          return Opacity(
            opacity: t,
            child: Transform.translate(
              offset: Offset(0, (1 - t) * widget.dy),
              child: c,
            ),
          );
        },
      ),
    );
  }
}