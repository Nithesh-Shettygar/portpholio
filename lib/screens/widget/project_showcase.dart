// screens/widget/project_showcase.dart
//
// SHOWCASE v2 — "The Marquee"
//   • 3D coverflow of posters. The centre poster plays live (video) or drifts
//     (ken-burns photo); neighbours fold away in perspective.
//   • Title is set huge and breaks word-by-word into the scene.
//   • Cursor spotlight + parallax inside the poster, ghost word that slides
//     with the page, ambient colour that changes per project.
//   • Tap the centre poster -> full-screen cinema. Esc / arrows / wheel / drag.
//
// Drop-in: same entry point `openShowcase(...)` and same dependencies.

import 'dart:math' as math;

import 'package:flutter/foundation.dart';
import 'package:flutter/gestures.dart' show PointerScrollEvent;
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:font_awesome_flutter/font_awesome_flutter.dart';
import 'package:url_launcher/url_launcher.dart';

import '../../utils/color.dart';
import 'premium_project_card.dart' show ProjectData;

const Color _orange = AppColors.orange;
const Color _ink = Color(0xFF050505);

const List<String> _labels = ['UI/UX', 'SOFTWARE', 'HARDWARE'];
const List<String> _ghost = ['DESIGN', 'BUILD', 'CONNECT'];
const List<String> _kinds = [
  'UI / UX case study',
  'Software project',
  'Hardware · Robotics',
];

// ─────────────────────────────────────────────────────────────────────────────
// ENTRY POINT
// ─────────────────────────────────────────────────────────────────────────────

void openShowcase(
  BuildContext context, {
  required int category,
  required int index,
  bool replace = false,
}) {
  final route = PageRouteBuilder<void>(
    opaque: true,
    transitionDuration: const Duration(milliseconds: 600),
    reverseTransitionDuration: const Duration(milliseconds: 350),
    pageBuilder: (_, __, ___) =>
        ProjectShowcasePage(category: category, index: index),
    transitionsBuilder: (_, a, __, child) {
      final c = CurvedAnimation(parent: a, curve: Curves.easeOutQuart);
      return FadeTransition(
        opacity: c,
        child: ScaleTransition(
          scale: Tween<double>(begin: 1.06, end: 1).animate(c),
          child: child,
        ),
      );
    },
  );
  final nav = Navigator.of(context, rootNavigator: true);
  replace ? nav.pushReplacement(route) : nav.push(route);
}

Future<void> _openGithub(BuildContext context) async {
  final ok = await launchUrl(
    Uri.parse(ProjectData.githubUrl),
    mode: LaunchMode.externalApplication,
  );
  if (!ok && context.mounted) {
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(content: Text('Could not open GitHub.')),
    );
  }
}

Color _tint(int cat, int i) =>
    HSLColor.fromAHSL(1, 12.0 + ((i * 7 + cat * 11) % 34), 0.9, 0.34).toColor();

// ─────────────────────────────────────────────────────────────────────────────
// PAGE
// ─────────────────────────────────────────────────────────────────────────────

class ProjectShowcasePage extends StatefulWidget {
  final int category;
  final int index;
  const ProjectShowcasePage({super.key, this.category = 0, this.index = 0});

  @override
  State<ProjectShowcasePage> createState() => _ProjectShowcasePageState();
}

class _ProjectShowcasePageState extends State<ProjectShowcasePage> {
  late int _cat = widget.category.clamp(0, 2);
  late int _idx = widget.index.clamp(
    0,
    ProjectData.countFor(widget.category.clamp(0, 2)) - 1,
  );
  PageController? _pc;
  double _vf = 0.6;

  final ValueNotifier<double> _page = ValueNotifier<double>(0);
  final ValueNotifier<Offset> _ptr = ValueNotifier<Offset>(const Offset(.6, .4));
  final FocusNode _focus = FocusNode();
  int _lastWheel = 0;

  int get _n => ProjectData.countFor(_cat);

  PageController _controller(double vf) {
    if (_pc == null || _vf != vf) {
      _pc?.dispose();
      _vf = vf;
      _pc = PageController(viewportFraction: vf, initialPage: _idx)
        ..addListener(() {
          final c = _pc!;
          _page.value = (c.hasClients && c.position.haveDimensions)
              ? (c.page ?? _idx.toDouble())
              : _idx.toDouble();
        });
      _page.value = _idx.toDouble();
    }
    return _pc!;
  }

  @override
  void dispose() {
    _pc?.dispose();
    _page.dispose();
    _ptr.dispose();
    _focus.dispose();
    super.dispose();
  }

  void _jump(int i) {
    final t = ((i % _n) + _n) % _n;
    _pc?.animateToPage(
      t,
      duration: const Duration(milliseconds: 750),
      curve: Curves.easeOutQuart,
    );
  }

  void _setCat(int c) {
    if (c == _cat) return;
    setState(() {
      _cat = c;
      _idx = 0;
    });
    if (_pc?.hasClients ?? false) _pc!.jumpToPage(0);
    _page.value = 0;
  }

  KeyEventResult _onKey(FocusNode node, KeyEvent e) {
    if (e is! KeyDownEvent) return KeyEventResult.ignored;
    final k = e.logicalKey;
    if (k == LogicalKeyboardKey.arrowRight) {
      _jump(_idx + 1);
    } else if (k == LogicalKeyboardKey.arrowLeft) {
      _jump(_idx - 1);
    } else if (k == LogicalKeyboardKey.enter || k == LogicalKeyboardKey.space) {
      _cinema();
    } else if (k == LogicalKeyboardKey.escape) {
      Navigator.of(context).maybePop();
    } else {
      return KeyEventResult.ignored;
    }
    return KeyEventResult.handled;
  }

  void _cinema() {
    Navigator.of(context, rootNavigator: true).push(
      PageRouteBuilder<void>(
        opaque: true,
        transitionDuration: const Duration(milliseconds: 500),
        pageBuilder: (_, __, ___) => _CinemaPage(category: _cat, index: _idx),
        transitionsBuilder: (_, a, __, c) => FadeTransition(opacity: a, child: c),
      ),
    );
  }

  void _onWheel(PointerScrollEvent e) {
    final now = DateTime.now().millisecondsSinceEpoch;
    if (now - _lastWheel < 520) return;
    final d = e.scrollDelta.dx.abs() > e.scrollDelta.dy.abs()
        ? e.scrollDelta.dx
        : e.scrollDelta.dy;
    if (d.abs() < 8) return;
    _lastWheel = now;
    _jump(_idx + (d > 0 ? 1 : -1));
  }

  @override
  Widget build(BuildContext context) {
    final size = MediaQuery.sizeOf(context);
    final bool wide = size.width > 980;
    final pc = _controller(wide ? 0.58 : 0.8);

    final stage = Listener(
      onPointerSignal: (s) {
        if (s is PointerScrollEvent) _onWheel(s);
      },
      child: PageView.builder(
        controller: pc,
        itemCount: _n,
        clipBehavior: Clip.none,
        onPageChanged: (i) => setState(() => _idx = i),
        itemBuilder: (_, i) => AnimatedBuilder(
          animation: _page,
          builder: (_, __) => _CoverflowItem(
            category: _cat,
            index: i,
            delta: i - _page.value,
            current: i == _idx,
            pointer: _ptr,
            onTap: () => i == _idx ? _cinema() : _jump(i),
          ),
        ),
      ),
    );

    final info = _Info(
      key: ValueKey('info-$_cat-$_idx'),
      category: _cat,
      index: _idx,
      wide: wide,
      onWatch: _cinema,
      onNext: () => _jump(_idx + 1),
    );

    return Focus(
      focusNode: _focus,
      autofocus: true,
      onKeyEvent: _onKey,
      child: MouseRegion(
        onHover: (e) => _ptr.value = Offset(
          (e.position.dx / size.width).clamp(0.0, 1.0),
          (e.position.dy / size.height).clamp(0.0, 1.0),
        ),
        child: Scaffold(
          backgroundColor: _ink,
          body: Stack(
            children: [
              Positioned.fill(
                child: _Ambient(
                  page: _page,
                  pointer: _ptr,
                  category: _cat,
                ),
              ),
              SafeArea(
                child: Stack(
                  children: [
                    if (wide) ...[
                      Positioned(
                        left: size.width * 0.36,
                        right: 0,
                        top: 84,
                        bottom: 96,
                        child: stage,
                      ),
                      Positioned(
                        left: 56,
                        width: size.width * 0.33,
                        top: 84,
                        bottom: 96,
                        child: Align(
                          alignment: Alignment.centerLeft,
                          child: SingleChildScrollView(
                            child: AnimatedSwitcher(
                              duration: const Duration(milliseconds: 250),
                              child: info,
                            ),
                          ),
                        ),
                      ),
                    ] else
                      Positioned.fill(
                        top: 118,
                        bottom: 70,
                        child: Column(
                          children: [
                            SizedBox(height: size.height * 0.34, child: stage),
                            Expanded(
                              child: SingleChildScrollView(
                                padding:
                                    const EdgeInsets.fromLTRB(22, 18, 22, 10),
                                child: AnimatedSwitcher(
                                  duration: const Duration(milliseconds: 250),
                                  child: info,
                                ),
                              ),
                            ),
                          ],
                        ),
                      ),
                    Positioned(
                      left: 0,
                      right: 0,
                      top: 0,
                      child: _TopBar(
                        wide: wide,
                        category: _cat,
                        onCat: _setCat,
                        onBack: () => Navigator.of(context).pop(),
                      ),
                    ),
                    Positioned(
                      left: 0,
                      right: 0,
                      bottom: 0,
                      child: _Timeline(
                        count: _n,
                        page: _page,
                        wide: wide,
                        category: _cat,
                        onJump: _jump,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

// ─────────────────────────────────────────────────────────────────────────────
// AMBIENT BACKGROUND
// ─────────────────────────────────────────────────────────────────────────────

class _Ambient extends StatelessWidget {
  final ValueListenable<double> page;
  final ValueListenable<Offset> pointer;
  final int category;
  const _Ambient({
    required this.page,
    required this.pointer,
    required this.category,
  });

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (_, c) {
        final w = c.maxWidth;
        final h = c.maxHeight;
        return Stack(
          children: [
            Positioned.fill(
              child: ValueListenableBuilder<double>(
                valueListenable: page,
                builder: (_, p, __) {
                  final i0 = p.floor();
                  final t = p - i0;
                  final a = _tint(category, i0);
                  final b = _tint(category, i0 + 1);
                  final col = Color.lerp(a, b, t)!;
                  return DecoratedBox(
                    decoration: BoxDecoration(
                      gradient: RadialGradient(
                        center: const Alignment(0.55, -0.1),
                        radius: 1.15,
                        colors: [col.withOpacity(0.55), _ink],
                        stops: const [0.0, 0.75],
                      ),
                    ),
                  );
                },
              ),
            ),
            const Positioned.fill(
              child: RepaintBoundary(child: CustomPaint(painter: _GridPainter())),
            ),
            // ghost word slides sideways as the pages move
            Positioned.fill(
              child: IgnorePointer(
                child: ValueListenableBuilder<double>(
                  valueListenable: page,
                  builder: (_, p, __) => OverflowBox(
                    maxWidth: double.infinity,
                    alignment: Alignment.bottomLeft,
                    child: Transform.translate(
                      offset: Offset(-p * 170 + 30, h * 0.04),
                      child: Text(
                        '${_ghost[category]}  ${_ghost[category]}  ${_ghost[category]}',
                        maxLines: 1,
                        softWrap: false,
                        style: TextStyle(
                          fontFamily: 'selznick',
                          fontSize: (w * 0.22).clamp(140.0, 340.0),
                          letterSpacing: 14,
                          height: 1,
                          foreground: Paint()
                            ..style = PaintingStyle.stroke
                            ..strokeWidth = 1.2
                            ..color = AppColors.white.withOpacity(0.07),
                        ),
                      ),
                    ),
                  ),
                ),
              ),
            ),
            Positioned.fill(
              child: IgnorePointer(
                child: ValueListenableBuilder<Offset>(
                  valueListenable: pointer,
                  builder: (_, p, __) => TweenAnimationBuilder<Offset>(
                    tween: Tween<Offset>(end: Offset(p.dx * w, p.dy * h)),
                    duration: const Duration(milliseconds: 650),
                    curve: Curves.easeOutCubic,
                    builder: (_, v, __) =>
                        CustomPaint(painter: _SpotPainter(v)),
                  ),
                ),
              ),
            ),
          ],
        );
      },
    );
  }
}

class _GridPainter extends CustomPainter {
  const _GridPainter();
  @override
  void paint(Canvas canvas, Size s) {
    final p = Paint()..color = AppColors.white.withOpacity(0.05);
    for (double y = 15; y < s.height; y += 30) {
      for (double x = 15; x < s.width; x += 30) {
        canvas.drawCircle(Offset(x, y), 0.9, p);
      }
    }
  }

  @override
  bool shouldRepaint(covariant CustomPainter o) => false;
}

class _SpotPainter extends CustomPainter {
  final Offset c;
  _SpotPainter(this.c);
  @override
  void paint(Canvas canvas, Size s) {
    final r = Rect.fromCircle(center: c, radius: 460);
    canvas.drawRect(
      Offset.zero & s,
      Paint()
        ..shader = RadialGradient(
          colors: [
            _orange.withOpacity(0.16),
            _orange.withOpacity(0.04),
            AppColors.transparent,
          ],
          stops: const [0, .5, 1],
        ).createShader(r),
    );
  }

  @override
  bool shouldRepaint(covariant _SpotPainter o) => o.c != c;
}

// ─────────────────────────────────────────────────────────────────────────────
// TOP BAR
// ─────────────────────────────────────────────────────────────────────────────

class _TopBar extends StatelessWidget {
  final bool wide;
  final int category;
  final ValueChanged<int> onCat;
  final VoidCallback onBack;
  const _TopBar({
    required this.wide,
    required this.category,
    required this.onCat,
    required this.onBack,
  });

  @override
  Widget build(BuildContext context) {
    final tabs = FittedBox(
      fit: BoxFit.scaleDown,
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          for (int i = 0; i < _labels.length; i++) ...[
            _CatTab(
              label: _labels[i],
              selected: i == category,
              compact: !wide,
              onTap: () => onCat(i),
            ),
            if (i < _labels.length - 1) const SizedBox(width: 10),
          ],
        ],
      ),
    );
    return Padding(
      padding: EdgeInsets.fromLTRB(wide ? 40 : 14, 14, wide ? 40 : 14, 0),
      child: wide
          ? Row(
              children: [
                _Round(icon: Icons.arrow_back, onTap: onBack),
                const SizedBox(width: 20),
                const Text(
                  'Selected work',
                  style: TextStyle(
                    fontFamily: 'League Spartan',
                    fontSize: 15,
                    fontWeight: FontWeight.w700,
                    letterSpacing: 1,
                    color: AppColors.white54,
                  ),
                ),
                Expanded(child: Center(child: tabs)),
                _Round(icon: Icons.close, onTap: onBack),
              ],
            )
          : Column(
              children: [
                Row(
                  children: [
                    _Round(icon: Icons.arrow_back, onTap: onBack, size: 40),
                    const Spacer(),
                    _Round(icon: Icons.close, onTap: onBack, size: 40),
                  ],
                ),
                const SizedBox(height: 10),
                tabs,
              ],
            ),
    );
  }
}

class _CatTab extends StatefulWidget {
  final String label;
  final bool selected;
  final bool compact;
  final VoidCallback onTap;
  const _CatTab({
    required this.label,
    required this.selected,
    required this.compact,
    required this.onTap,
  });
  @override
  State<_CatTab> createState() => _CatTabState();
}

class _CatTabState extends State<_CatTab> {
  bool _h = false;
  @override
  Widget build(BuildContext context) {
    final sel = widget.selected;
    return MouseRegion(
      cursor: SystemMouseCursors.click,
      onEnter: (_) => setState(() => _h = true),
      onExit: (_) => setState(() => _h = false),
      child: GestureDetector(
        onTap: widget.onTap,
        child: Transform(
          transform: Matrix4.skewX(-0.25),
          alignment: Alignment.center,
          child: AnimatedContainer(
            duration: const Duration(milliseconds: 280),
            curve: Curves.easeOutCubic,
            padding: EdgeInsets.symmetric(
              horizontal: widget.compact ? 16 : 28,
              vertical: widget.compact ? 10 : 12,
            ),
            decoration: BoxDecoration(
              color: sel
                  ? _orange
                  : (_h ? AppColors.white.withOpacity(.10) : AppColors.transparent),
              border: Border.all(color: sel ? _orange : AppColors.white24),
              boxShadow: sel
                  ? [BoxShadow(color: _orange.withOpacity(.5), blurRadius: 24)]
                  : [],
            ),
            child: Transform(
              transform: Matrix4.skewX(0.25),
              alignment: Alignment.center,
              child: Text(
                widget.label,
                style: TextStyle(
                  fontFamily: 'selznick',
                  fontSize: widget.compact ? 12 : 15,
                  letterSpacing: 1.8,
                  color: sel || _h ? AppColors.white : AppColors.white70,
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _Round extends StatefulWidget {
  final IconData icon;
  final VoidCallback onTap;
  final double size;
  const _Round({required this.icon, required this.onTap, this.size = 44});
  @override
  State<_Round> createState() => _RoundState();
}

class _RoundState extends State<_Round> {
  bool _h = false;
  @override
  Widget build(BuildContext context) {
    return MouseRegion(
      cursor: SystemMouseCursors.click,
      onEnter: (_) => setState(() => _h = true),
      onExit: (_) => setState(() => _h = false),
      child: GestureDetector(
        onTap: widget.onTap,
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 200),
          width: widget.size,
          height: widget.size,
          decoration: BoxDecoration(
            shape: BoxShape.circle,
            color: _h ? _orange : AppColors.white.withOpacity(.06),
            border: Border.all(color: _h ? _orange : AppColors.white24),
          ),
          child: Icon(widget.icon, size: 20, color: AppColors.white),
        ),
      ),
    );
  }
}

// ─────────────────────────────────────────────────────────────────────────────
// COVERFLOW
// ─────────────────────────────────────────────────────────────────────────────

class _CoverflowItem extends StatelessWidget {
  final int category;
  final int index;
  final double delta;
  final bool current;
  final ValueListenable<Offset> pointer;
  final VoidCallback onTap;

  const _CoverflowItem({
    required this.category,
    required this.index,
    required this.delta,
    required this.current,
    required this.pointer,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final d = delta.clamp(-2.5, 2.5);
    final a = d.abs();
    final focus = (1 - a).clamp(0.0, 1.0);

    return LayoutBuilder(
      builder: (_, c) {
        final w = c.maxWidth * 0.94;
        final h = math.min(w * 0.72, c.maxHeight * 0.94);
        final m = Matrix4.identity()
          ..setEntry(3, 2, 0.0011)
          ..rotateY(-d * 0.62)
          ..scale(1.0 - 0.16 * a.clamp(0.0, 1.0));
        return Center(
          child: Opacity(
            opacity: (1 - a * 0.38).clamp(0.0, 1.0),
            child: Transform(
              alignment: d >= 0 ? Alignment.centerRight : Alignment.centerLeft,
              transform: m,
              child: GestureDetector(
                onTap: onTap,
                child: MouseRegion(
                  cursor: SystemMouseCursors.click,
                  child: SizedBox(
                    width: w,
                    height: h,
                    child: _Poster(
                      category: category,
                      index: index,
                      focus: focus,
                      current: current,
                      pointer: pointer,
                    ),
                  ),
                ),
              ),
            ),
          ),
        );
      },
    );
  }
}

class _Poster extends StatelessWidget {
  final int category;
  final int index;
  final double focus;
  final bool current;
  final ValueListenable<Offset> pointer;
  const _Poster({
    required this.category,
    required this.index,
    required this.focus,
    required this.current,
    required this.pointer,
  });

  @override
  Widget build(BuildContext context) {
    final Widget media = _Photo(category: category, index: index, drift: current);
    final bool hasPhotos = ProjectData.hasRealPhotos(category, index);

    return Container(
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(26),
        boxShadow: [
          BoxShadow(
            color: _orange.withOpacity(0.30 * focus),
            blurRadius: 90,
            spreadRadius: -14,
          ),
          BoxShadow(
            color: AppColors.black.withOpacity(.75),
            blurRadius: 40,
            offset: const Offset(0, 26),
          ),
        ],
      ),
      child: ClipRRect(
        borderRadius: BorderRadius.circular(26),
        child: Stack(
          fit: StackFit.expand,
          children: [
            const ColoredBox(color: AppColors.black),
            // inner parallax follows the cursor on the live poster
            if (current)
              ValueListenableBuilder<Offset>(
                valueListenable: pointer,
                builder: (_, p, child) => Transform.translate(
                  offset: Offset((.5 - p.dx) * 26, (.5 - p.dy) * 16),
                  child: Transform.scale(scale: 1.08, child: child),
                ),
                child: media,
              )
            else
              media,
            // glass sheen
            IgnorePointer(
              child: DecoratedBox(
                decoration: BoxDecoration(
                  gradient: LinearGradient(
                    begin: Alignment.topLeft,
                    end: Alignment.bottomRight,
                    colors: [
                      AppColors.white.withOpacity(.14 * focus),
                      AppColors.transparent,
                      AppColors.black.withOpacity(.55),
                    ],
                    stops: const [0, .35, 1],
                  ),
                ),
              ),
            ),
            if (current)
              Positioned(
                left: 18,
                bottom: 16,
                child: _Chip(
                  icon: hasPhotos
                      ? Icons.photo_library_outlined
                      : Icons.image_outlined,
                  text: hasPhotos
                      ? 'Tap to open gallery'
                      : 'Images coming soon',
                ),
              ),
            IgnorePointer(
              child: AnimatedContainer(
                duration: const Duration(milliseconds: 400),
                decoration: BoxDecoration(
                  borderRadius: BorderRadius.circular(26),
                  border: Border.all(
                    color: current ? _orange : AppColors.white.withOpacity(.14),
                    width: current ? 2 : 1,
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _Chip extends StatelessWidget {
  final IconData icon;
  final String text;
  const _Chip({required this.icon, required this.text});
  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.fromLTRB(8, 6, 14, 6),
      decoration: BoxDecoration(
        color: AppColors.black.withOpacity(.55),
        borderRadius: BorderRadius.circular(50),
        border: Border.all(color: AppColors.white.withOpacity(.18)),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Container(
            width: 24,
            height: 24,
            decoration: const BoxDecoration(color: _orange, shape: BoxShape.circle),
            child: Icon(icon, size: 16, color: AppColors.white),
          ),
          const SizedBox(width: 9),
          Text(
            text,
            style: const TextStyle(
              fontFamily: 'League Spartan',
              fontWeight: FontWeight.w700,
              fontSize: 12,
              letterSpacing: .6,
              color: AppColors.white,
            ),
          ),
        ],
      ),
    );
  }
}

// ─────────────────────────────────────────────────────────────────────────────
// INFO — the title breaks into the scene word by word
// ─────────────────────────────────────────────────────────────────────────────

class _Rise extends StatelessWidget {
  final int delay;
  final double dy;
  final Widget child;
  const _Rise({required this.delay, required this.child, this.dy = 34});

  @override
  Widget build(BuildContext context) {
    final total = 750 + delay;
    return TweenAnimationBuilder<double>(
      tween: Tween<double>(begin: 0, end: 1),
      duration: Duration(milliseconds: total),
      curve: Interval(delay / total, 1, curve: Curves.easeOutExpo),
      builder: (_, v, c) => Opacity(
        opacity: v.clamp(0.0, 1.0),
        child: Transform.translate(offset: Offset(0, (1 - v) * dy), child: c),
      ),
      child: child,
    );
  }
}

class _Info extends StatelessWidget {
  final int category;
  final int index;
  final bool wide;
  final VoidCallback onWatch;
  final VoidCallback onNext;
  const _Info({
    super.key,
    required this.category,
    required this.index,
    required this.wide,
    required this.onWatch,
    required this.onNext,
  });

  @override
  Widget build(BuildContext context) {
    final title = ProjectData.title(category, index).toUpperCase();
    final words = title.split(' ');
    final tags = ProjectData.stack(category, index);
    final double fs = wide
        ? (title.length > 24 ? 46 : (title.length > 14 ? 60 : 78))
        : (title.length > 24 ? 30 : 38);

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      mainAxisSize: MainAxisSize.min,
      children: [
        _Rise(
          delay: 0,
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              Container(width: 34, height: 2, color: _orange),
              const SizedBox(width: 12),
              Text(
                _kinds[category],
                style: const TextStyle(
                  fontFamily: 'League Spartan',
                  fontWeight: FontWeight.w800,
                  fontSize: 14,
                  letterSpacing: 1.2,
                  color: _orange,
                ),
              ),
            ],
          ),
        ),
        SizedBox(height: wide ? 18 : 12),
        for (int i = 0; i < words.length; i++)
          _Rise(
            delay: 90 + i * 110,
            dy: 56,
            child: Text(
              words[i],
              style: TextStyle(
                fontFamily: 'selznick',
                fontSize: fs,
                height: 1.0,
                letterSpacing: 2,
                // alternate solid / outlined lines for a poster-like rhythm
                color: i.isOdd ? null : AppColors.white,
                foreground: i.isOdd
                    ? (Paint()
                      ..style = PaintingStyle.stroke
                      ..strokeWidth = 1.6
                      ..color = AppColors.white)
                    : null,
              ),
            ),
          ),
        SizedBox(height: wide ? 22 : 14),
        _Rise(
          delay: 300 + words.length * 60,
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 440),
            child: Text(
              ProjectData.description(category, index),
              style: TextStyle(
                fontFamily: 'League Spartan',
                fontSize: wide ? 17 : 15,
                height: 1.65,
                color: AppColors.white.withOpacity(.75),
              ),
            ),
          ),
        ),
        SizedBox(height: wide ? 22 : 16),
        Wrap(
          spacing: 8,
          runSpacing: 8,
          children: [
            for (int i = 0; i < tags.length; i++)
              _Rise(
                delay: 480 + i * 70,
                dy: 16,
                child: _Tag(tags[i]),
              ),
          ],
        ),
        SizedBox(height: wide ? 30 : 20),
        _Rise(
          delay: 700,
          child: Wrap(
            spacing: 12,
            runSpacing: 12,
            children: [
              _Pill(
                label: 'Open gallery',
                icon: const Icon(
                  Icons.photo_library_outlined,
                  size: 18,
                  color: AppColors.white,
                ),
                filled: true,
                onTap: onWatch,
              ),
              if (category == 1)
                _Pill(
                  label: 'View the code',
                  icon: const FaIcon(
                    FontAwesomeIcons.github,
                    size: 15,
                    color: AppColors.white,
                  ),
                  filled: false,
                  onTap: () => _openGithub(context),
                ),
              _Pill(
                label: 'Next project',
                icon: const Icon(
                  Icons.arrow_forward_rounded,
                  size: 18,
                  color: AppColors.white,
                ),
                filled: false,
                onTap: onNext,
              ),
            ],
          ),
        ),
      ],
    );
  }
}

class _Tag extends StatefulWidget {
  final String label;
  const _Tag(this.label);
  @override
  State<_Tag> createState() => _TagState();
}

class _TagState extends State<_Tag> {
  bool _h = false;
  @override
  Widget build(BuildContext context) {
    return MouseRegion(
      onEnter: (_) => setState(() => _h = true),
      onExit: (_) => setState(() => _h = false),
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 200),
        padding: const EdgeInsets.symmetric(horizontal: 15, vertical: 8),
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(50),
          color: _h ? _orange.withOpacity(.18) : AppColors.white.withOpacity(.05),
          border: Border.all(color: _h ? _orange : AppColors.white24),
        ),
        child: Text(
          widget.label,
          style: TextStyle(
            fontFamily: 'League Spartan',
            fontWeight: FontWeight.w700,
            fontSize: 12.5,
            color: _h ? AppColors.white : AppColors.white70,
          ),
        ),
      ),
    );
  }
}

class _Pill extends StatefulWidget {
  final String label;
  final Widget icon;
  final bool filled;
  final VoidCallback onTap;
  const _Pill({
    required this.label,
    required this.icon,
    required this.filled,
    required this.onTap,
  });
  @override
  State<_Pill> createState() => _PillState();
}

class _PillState extends State<_Pill> {
  bool _h = false;
  @override
  Widget build(BuildContext context) {
    return MouseRegion(
      cursor: SystemMouseCursors.click,
      onEnter: (_) => setState(() => _h = true),
      onExit: (_) => setState(() => _h = false),
      child: GestureDetector(
        onTap: widget.onTap,
        child: AnimatedScale(
          scale: _h ? 1.05 : 1,
          duration: const Duration(milliseconds: 180),
          child: AnimatedContainer(
            duration: const Duration(milliseconds: 200),
            padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 14),
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(50),
              color: widget.filled
                  ? (_h ? AppColors.white : _orange)
                  : (_h ? AppColors.white.withOpacity(.1) : AppColors.transparent),
              border: Border.all(
                color: widget.filled ? _orange : AppColors.white.withOpacity(.4),
              ),
              boxShadow: widget.filled
                  ? [BoxShadow(color: _orange.withOpacity(_h ? .6 : .32), blurRadius: 24)]
                  : [],
            ),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                Text(
                  widget.label,
                  style: TextStyle(
                    fontFamily: 'League Spartan',
                    fontWeight: FontWeight.w800,
                    fontSize: 14,
                    letterSpacing: .8,
                    color: widget.filled && _h ? AppColors.black : AppColors.white,
                  ),
                ),
                const SizedBox(width: 10),
                widget.icon,
              ],
            ),
          ),
        ),
      ),
    );
  }
}

// ─────────────────────────────────────────────────────────────────────────────
// TIMELINE — ticks that stretch as the pages pass under the playhead
// ─────────────────────────────────────────────────────────────────────────────

class _Timeline extends StatelessWidget {
  final int count;
  final ValueListenable<double> page;
  final bool wide;
  final int category;
  final ValueChanged<int> onJump;
  const _Timeline({
    required this.count,
    required this.page,
    required this.wide,
    required this.category,
    required this.onJump,
  });

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: EdgeInsets.fromLTRB(wide ? 56 : 18, 0, wide ? 56 : 18, 14),
      child: SizedBox(
        height: 64,
        child: ValueListenableBuilder<double>(
          valueListenable: page,
          builder: (_, p, __) => Row(
            crossAxisAlignment: CrossAxisAlignment.end,
            children: [
              if (wide)
                SizedBox(
                  width: 120,
                  child: Text.rich(
                    TextSpan(
                      children: [
                        TextSpan(
                          text: (p.round() + 1).toString().padLeft(2, '0'),
                          style: const TextStyle(
                            fontFamily: 'selznick',
                            fontSize: 34,
                            letterSpacing: 2,
                            color: AppColors.white,
                          ),
                        ),
                        TextSpan(
                          text: '  of ${count.toString().padLeft(2, '0')}',
                          style: const TextStyle(
                            fontFamily: 'League Spartan',
                            fontSize: 13,
                            color: AppColors.white54,
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              for (int i = 0; i < count; i++)
                Expanded(
                  child: GestureDetector(
                    behavior: HitTestBehavior.opaque,
                    onTap: () => onJump(i),
                    child: MouseRegion(
                      cursor: SystemMouseCursors.click,
                      child: Align(
                        alignment: Alignment.bottomCenter,
                        child: _tick((1 - (p - i).abs()).clamp(0.0, 1.0), i),
                      ),
                    ),
                  ),
                ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _tick(double f, int i) {
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        if (wide)
          Opacity(
            opacity: f,
            child: Padding(
              padding: const EdgeInsets.only(bottom: 6),
              child: Text(
                ProjectData.title(category, i),
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: const TextStyle(
                  fontFamily: 'League Spartan',
                  fontSize: 11.5,
                  fontWeight: FontWeight.w700,
                  color: AppColors.white,
                ),
              ),
            ),
          ),
        Container(
          width: 3 + 2 * f,
          height: 12 + 22 * f,
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(3),
            color: Color.lerp(AppColors.white24, _orange, f),
            boxShadow: f > .6
                ? [BoxShadow(color: _orange.withOpacity(.6), blurRadius: 12)]
                : [],
          ),
        ),
      ],
    );
  }
}

// ─────────────────────────────────────────────────────────────────────────────
// GALLERY — full-screen photo viewer (all sections use images)
// ─────────────────────────────────────────────────────────────────────────────

class _CinemaPage extends StatefulWidget {
  final int category;
  final int index;
  const _CinemaPage({required this.category, required this.index});
  @override
  State<_CinemaPage> createState() => _CinemaPageState();
}

class _CinemaPageState extends State<_CinemaPage> {
  final PageController _pc = PageController();
  late final List<String> _photos =
      ProjectData.photosFor(widget.category, widget.index);
  int _i = 0;

  @override
  void dispose() {
    _pc.dispose();
    super.dispose();
  }

  void _go(int d) {
    if (_photos.isEmpty) return;
    final t = (_i + d).clamp(0, _photos.length - 1);
    _pc.animateToPage(
      t,
      duration: const Duration(milliseconds: 600),
      curve: Curves.easeOutQuart,
    );
  }

  bool get _isEmpty => _photos.isEmpty;

  @override
  Widget build(BuildContext context) {
    return Focus(
      autofocus: true,
      onKeyEvent: (_, e) {
        if (e is! KeyDownEvent) return KeyEventResult.ignored;
        if (e.logicalKey == LogicalKeyboardKey.escape) {
          Navigator.of(context).maybePop();
        } else if (e.logicalKey == LogicalKeyboardKey.arrowRight) {
          _go(1);
        } else if (e.logicalKey == LogicalKeyboardKey.arrowLeft) {
          _go(-1);
        } else {
          return KeyEventResult.ignored;
        }
        return KeyEventResult.handled;
      },
      child: Scaffold(
        backgroundColor: AppColors.black,
        body: Stack(
          fit: StackFit.expand,
          children: [
            if (_isEmpty)
              _EmptySlot(category: widget.category, index: widget.index)
            else
              PageView.builder(
                controller: _pc,
                itemCount: _photos.length,
                onPageChanged: (i) => setState(() => _i = i),
                itemBuilder: (_, i) => _Photo(
                  category: widget.category,
                  index: widget.index,
                  path: _photos[i],
                  drift: i == _i,
                ),
              ),
            IgnorePointer(
              child: DecoratedBox(
                decoration: BoxDecoration(
                  gradient: LinearGradient(
                    begin: Alignment.topCenter,
                    end: Alignment.bottomCenter,
                    colors: [
                      AppColors.black.withOpacity(.75),
                      AppColors.transparent,
                      AppColors.black.withOpacity(.75),
                    ],
                    stops: const [0, .35, 1],
                  ),
                ),
              ),
            ),
            SafeArea(
              child: Padding(
                padding: const EdgeInsets.all(20),
                child: Column(
                  children: [
                    Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Expanded(
                          child: Text(
                            ProjectData.title(widget.category, widget.index),
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: const TextStyle(
                              fontFamily: 'selznick',
                              fontSize: 26,
                              letterSpacing: 2,
                              color: AppColors.white,
                            ),
                          ),
                        ),
                        _Round(
                          icon: Icons.close,
                          onTap: () => Navigator.of(context).pop(),
                        ),
                      ],
                    ),
                    const Spacer(),
                    Row(
                      children: [
                        if (!_isEmpty) ...[
                          _Round(icon: Icons.chevron_left, onTap: () => _go(-1)),
                          const SizedBox(width: 10),
                          _Round(icon: Icons.chevron_right, onTap: () => _go(1)),
                          const Spacer(),
                          for (int k = 0; k < _photos.length; k++)
                            AnimatedContainer(
                              duration: const Duration(milliseconds: 300),
                              margin: const EdgeInsets.only(left: 6),
                              width: k == _i ? 30 : 8,
                              height: 8,
                              decoration: BoxDecoration(
                                borderRadius: BorderRadius.circular(8),
                                color: k == _i ? _orange : AppColors.white24,
                              ),
                            ),
                        ] else
                          const _Chip(
                            icon: Icons.image_outlined,
                            text: 'Images coming soon',
                          ),
                      ],
                    ),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

// ─────────────────────────────────────────────────────────────────────────────
// MEDIA
// ─────────────────────────────────────────────────────────────────────────────

class _Photo extends StatefulWidget {
  final int category;
  final int index;
  final bool drift;
  final String? path;
  const _Photo({
    required this.category,
    required this.index,
    required this.drift,
    this.path,
  });
  @override
  State<_Photo> createState() => _PhotoState();
}

class _PhotoState extends State<_Photo> with SingleTickerProviderStateMixin {
  late final AnimationController _c = AnimationController(
    vsync: this,
    duration: const Duration(seconds: 14),
  );

  @override
  void initState() {
    super.initState();
    if (widget.drift) _c.repeat(reverse: true);
  }

  @override
  void didUpdateWidget(covariant _Photo old) {
    super.didUpdateWidget(old);
    if (widget.drift && !_c.isAnimating) {
      _c.repeat(reverse: true);
    } else if (!widget.drift) {
      _c.stop();
    }
  }

  @override
  void dispose() {
    _c.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final String? resolved =
        widget.path ?? ProjectData.coverPhoto(widget.category, widget.index);
    // Empty slot — no screenshot provided yet. Show gradient + pattern
    // so you can drop images in later without touching UI code.
    if (resolved == null) {
      return _EmptySlot(category: widget.category, index: widget.index);
    }
    final bool isGallery = widget.path != null;
    Widget errorFallback() {
      // No real photos -> empty slot, not random gallery art.
      if (!ProjectData.hasRealPhotos(widget.category, widget.index)) {
        return _EmptySlot(category: widget.category, index: widget.index);
      }
      return _Gen(category: widget.category, index: widget.index);
    }
    // ── Gallery (full-screen): fit by height/width so tall phone
    // screenshots are fully visible. Pinch to zoom, drag to pan.
    if (isGallery) {
      return Container(
        color: AppColors.black,
        alignment: Alignment.center,
        // Keep clear of title bar + bottom controls.
        padding: const EdgeInsets.fromLTRB(12, 86, 12, 92),
        child: InteractiveViewer(
          minScale: 1.0,
          maxScale: 4.0,
          clipBehavior: Clip.none,
          panEnabled: true,
          scaleEnabled: true,
          child: Center(
            child: Image.asset(
              resolved,
              fit: BoxFit.contain,
              alignment: Alignment.center,
              errorBuilder: (_, __, ___) => errorFallback(),
            ),
          ),
        ),
      );
    }
    // ── Poster (card): dimmed cover fills the frame, sharp contain
    // on top so vertical mobile shots are never cropped.
    return Container(
      color: AppColors.black,
      child: Stack(
        fit: StackFit.expand,
        children: [
          Image.asset(
            resolved,
            fit: BoxFit.cover,
            cacheWidth: 800,
            errorBuilder: (_, __, ___) => errorFallback(),
          ),
          Container(color: AppColors.black.withOpacity(0.55)),
          AnimatedBuilder(
            animation: _c,
            builder: (_, child) {
              final t = Curves.easeInOut.transform(_c.value);
              // Gentle drift only — no zoom so nothing gets cropped.
              return Transform.translate(
                offset: Offset(-8 * t, 4 * t),
                child: child,
              );
            },
            child: Center(
              child: Padding(
                padding: const EdgeInsets.all(10),
                child: Image.asset(
                  resolved,
                  fit: BoxFit.contain,
                  alignment: Alignment.center,
                  cacheWidth: 800,
                  errorBuilder: (_, __, ___) => errorFallback(),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _EmptySlot extends StatelessWidget {
  final int category;
  final int index;
  const _EmptySlot({required this.category, required this.index});
  @override
  Widget build(BuildContext context) => SizedBox.expand(
        child: CustomPaint(
          painter: _GenPainter(category, index),
          child: Center(
            child: Container(
              margin: const EdgeInsets.symmetric(horizontal: 32),
              padding: const EdgeInsets.symmetric(horizontal: 22, vertical: 18),
              decoration: BoxDecoration(
                color: AppColors.black.withOpacity(.55),
                borderRadius: BorderRadius.circular(18),
                border: Border.all(
                  color: _orange.withOpacity(.65),
                  width: 1.4,
                ),
              ),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Container(
                    width: 44,
                    height: 44,
                    decoration: BoxDecoration(
                      color: _orange.withOpacity(.16),
                      shape: BoxShape.circle,
                      border: Border.all(color: _orange, width: 1.4),
                    ),
                    child: const Icon(
                      Icons.add_photo_alternate_outlined,
                      color: _orange,
                      size: 24,
                    ),
                  ),
                  const SizedBox(height: 12),
                  Text(
                    ProjectData.title(category, index),
                    textAlign: TextAlign.center,
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                    style: const TextStyle(
                      fontFamily: 'League Spartan',
                      fontWeight: FontWeight.w800,
                      fontSize: 16,
                      letterSpacing: 1.2,
                      color: AppColors.white,
                    ),
                  ),
                  const SizedBox(height: 6),
                  const Text(
                    'IMAGE COMING SOON',
                    style: TextStyle(
                      fontFamily: 'League Spartan',
                      fontWeight: FontWeight.w700,
                      fontSize: 11,
                      letterSpacing: 3,
                      color: _orange,
                    ),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    category == 2
                        ? 'Add photos to assets/project/hardware/'
                        : category == 0
                            ? 'Add images to assets/project/uiux/'
                            : 'Add screenshots to assets/project/',
                    style: TextStyle(
                      fontFamily: 'League Spartan',
                      fontSize: 11,
                      letterSpacing: .6,
                      color: AppColors.white.withOpacity(.6),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      );
}

class _Gen extends StatelessWidget {
  final int category;
  final int index;
  const _Gen({required this.category, required this.index});
  @override
  Widget build(BuildContext context) => SizedBox.expand(
        child: CustomPaint(painter: _GenPainter(category, index)),
      );
}

class _GenPainter extends CustomPainter {
  final int cat;
  final int i;
  _GenPainter(this.cat, this.i);

  @override
  void paint(Canvas canvas, Size s) {
    final rect = Offset.zero & s;
    final tint = _tint(cat, i);
    const base = Color(0xFF0B0B0B);
    canvas.drawRect(
      rect,
      Paint()
        ..shader = LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [base, Color.lerp(base, tint, .55)!, tint],
          stops: const [0, .55, 1],
        ).createShader(rect),
    );
    final line = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1.2;
    switch ((i + cat * 3) % 3) {
      case 0:
        final c = Offset(s.width * .75, s.height * .85);
        for (int k = 1; k <= 9; k++) {
          line.color = AppColors.white.withOpacity(math.max(.03, .22 - k * .02));
          canvas.drawCircle(c, s.shortestSide * .14 * k, line);
        }
        break;
      case 1:
        line.color = AppColors.white.withOpacity(.14);
        for (double x = -s.height; x < s.width; x += 16) {
          canvas.drawLine(Offset(x, s.height), Offset(x + s.height * .6, 0), line);
        }
        break;
      default:
        for (int k = 0; k < 10; k++) {
          line.color = AppColors.white.withOpacity(.07 + .012 * k);
          final path = Path();
          for (double x = 0; x <= s.width; x += 6) {
            final y = s.height * (.22 + .065 * k) +
                math.sin(x / s.width * 3 * math.pi + k * .5) * s.height * .07;
            x == 0 ? path.moveTo(x, y) : path.lineTo(x, y);
          }
          canvas.drawPath(path, line);
        }
    }
    final tp = TextPainter(
      text: TextSpan(
        text: (i + 1).toString().padLeft(2, '0'),
        style: TextStyle(
          fontFamily: 'selznick',
          fontSize: s.height * .8,
          height: 1,
          foreground: Paint()
            ..style = PaintingStyle.stroke
            ..strokeWidth = 1.2
            ..color = AppColors.white.withOpacity(.25),
        ),
      ),
      textDirection: TextDirection.ltr,
    )..layout();
    tp.paint(canvas, Offset(s.width - tp.width + s.width * .04, s.height - tp.height * .86));
  }

  @override
  bool shouldRepaint(covariant _GenPainter o) => o.cat != cat || o.i != i;
}