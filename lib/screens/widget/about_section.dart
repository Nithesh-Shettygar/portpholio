import 'package:flutter/material.dart';
import 'dart:math' as math;
import 'scroll_reveal.dart';
import '../../utils/resume_opener.dart';
import '../../utils/color.dart';

// ══════════════════════════════════════════════════════════════════════════════
//  ABOUT SECTION  —  full-width orange panel
//
//  What changed vs. the previous version:
//   • No more Spacer() splitting the layout into "top" and "bottom" with a hole
//     in the middle. Everything is now ONE column, vertically centred, with a
//     consistent rhythm, so the section reads as a single composition.
//   • Statement is bigger and is the hero of the panel.
//   • New "What I do" strip (3 columns, hairline dividers) fills the dead space
//     with real information instead of decoration.
//   • Content block is capped at 980px and centred vertically; on short or
//     narrow screens the whole thing scales down instead of overflowing.
// ══════════════════════════════════════════════════════════════════════════════

const _kOrange = AppColors.orange;

/// Share of the screen width kept free on the right (desktop) so the floating
/// sunglasses graphic never sits on top of the text.
const double _kRightReserve = 0.22;

/// Max width of the text column on desktop.
const double _kContentMax = 980;

class AboutSection extends StatefulWidget {
  final double screenHeight;
  final double screenWidth;

  const AboutSection({
    super.key,
    required this.screenHeight,
    required this.screenWidth,
  });

  @override
  State<AboutSection> createState() => _AboutSectionState();
}

class _AboutSectionState extends State<AboutSection>
    with TickerProviderStateMixin {
  late AnimationController _revealCtrl;
  late AnimationController _floatCtrl;

  bool _hasRevealed = false;

  @override
  void initState() {
    super.initState();

    _revealCtrl = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 1200),
    );

    _floatCtrl = AnimationController(
      vsync: this,
      duration: const Duration(seconds: 5),
    )..repeat(reverse: true);
  }

  /// Called once, when the section scrolls into view.
  void _start() {
    if (_hasRevealed || !mounted) return;
    _hasRevealed = true;
    _revealCtrl.forward();
  }

  @override
  void dispose() {
    _revealCtrl.dispose();
    _floatCtrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final bool isMobile = widget.screenWidth <= 800;

    return OnVisible(
      threshold: 0.8,
      onVisible: _start,
      child: SizedBox(
        height: widget.screenHeight,
        child: _OrangePanel(
          revealCtrl: _revealCtrl,
          floatCtrl: _floatCtrl,
          isMobile: isMobile,
        ),
      ),
    );
  }
}

// ══════════════════════════════════════════════════════════════════════════════
//  ORANGE PANEL (CONTENT)
// ══════════════════════════════════════════════════════════════════════════════
class _OrangePanel extends StatelessWidget {
  final AnimationController revealCtrl;
  final AnimationController floatCtrl;
  final bool isMobile;

  const _OrangePanel({
    required this.revealCtrl,
    required this.floatCtrl,
    required this.isMobile,
  });

  @override
  Widget build(BuildContext context) {
    final size = MediaQuery.sizeOf(context);

    final double leftPad = isMobile ? 24 : 80;
    final double rightPad =
        isMobile ? 24 : math.max(80, size.width * _kRightReserve);
    final double verticalPad = isMobile ? 24 : 48;

    const button = _GhostButton(label: 'VIEW RESUME');

    final content = Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      mainAxisSize: MainAxisSize.min,
      children: [
        // ── Title ───────────────────────────────────────────────────────────
        RevealText(
          'ABOUT ME.',
          fit: true,
          unit: RevealUnit.char,
          stagger: const Duration(milliseconds: 55),
          style: TextStyle(
            fontFamily: 'selznick',
            fontSize: isMobile ? 40 : 72,
            fontWeight: FontWeight.normal,
            color: AppColors.white,
            height: 0.9,
            letterSpacing: 0,
          ),
        ),

        SizedBox(height: isMobile ? 16 : 22),

        // ── Eyebrow ─────────────────────────────────────────────────────────
        _RevealItem(
          controller: revealCtrl,
          delay: 0.15,
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              Transform.rotate(
                angle: math.pi / 4,
                child: Container(width: 7, height: 7, color: AppColors.white),
              ),
              const SizedBox(width: 12),
              Text(
                'A BIT ABOUT ME',
                style: TextStyle(
                  fontFamily: 'League Spartan',
                  fontSize: 12,
                  letterSpacing: 3.5,
                  fontWeight: FontWeight.w600,
                  color: AppColors.white.withOpacity(0.8),
                ),
              ),
              const SizedBox(width: 16),
              Container(
                width: isMobile ? 40 : 90,
                height: 1,
                color: AppColors.white.withOpacity(0.35),
              ),
            ],
          ),
        ),

        SizedBox(height: isMobile ? 14 : 18),

        // ── Statement (fills in word by word while scrolling) ───────────────
        ConstrainedBox(
          constraints: BoxConstraints(
            maxWidth: isMobile ? double.infinity : _kContentMax,
          ),
          child: _StatementText(isMobile: isMobile),
        ),

        SizedBox(height: isMobile ? 22 : 36),

        // ── What I do ───────────────────────────────────────────────────────
        _RevealItem(
          controller: revealCtrl,
          delay: 0.40,
          child: ConstrainedBox(
            constraints: BoxConstraints(
              maxWidth: isMobile ? double.infinity : _kContentMax,
            ),
            child: _FocusStrip(isMobile: isMobile),
          ),
        ),

        SizedBox(height: isMobile ? 22 : 32),

        // ── CTA ─────────────────────────────────────────────────────────────
        _RevealItem(controller: revealCtrl, delay: 0.55, child: button),
      ],
    );

    return Container(
      color: _kOrange,
      child: Stack(
        children: [
          // Background texture
          Positioned.fill(
            child: AnimatedBuilder(
              animation: floatCtrl,
              builder: (_, __) => CustomPaint(
                painter: _OrangeTexturePainter(phase: floatCtrl.value),
              ),
            ),
          ),

          // Large decorative "N" watermark
          Positioned(
            right: -30,
            bottom: isMobile ? -40 : -80,
            child: AnimatedBuilder(
              animation: floatCtrl,
              builder: (_, __) => Transform.translate(
                offset: Offset(0, floatCtrl.value * 12),
                child: Text(
                  'N',
                  style: TextStyle(
                    fontFamily: 'selznick',
                    fontSize: isMobile ? 320 : 500,
                    fontWeight: FontWeight.normal,
                    color: AppColors.white.withOpacity(0.04),
                    height: 1,
                  ),
                ),
              ),
            ),
          ),

          // Diagonal accent line
          Positioned.fill(child: CustomPaint(painter: _DiagonalLinePainter())),

          // Main content — always vertically centred; scales down (never
          // overflows) when the window is short or narrow.
          Positioned.fill(
            child: Padding(
              padding: EdgeInsets.fromLTRB(
                leftPad,
                verticalPad,
                rightPad,
                verticalPad,
              ),
              child: LayoutBuilder(
                builder: (context, box) => FittedBox(
                  fit: BoxFit.scaleDown,
                  alignment: Alignment.centerLeft,
                  child: SizedBox(width: box.maxWidth, child: content),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

// ══════════════════════════════════════════════════════════════════════════════
//  SMALL COMPONENTS
// ══════════════════════════════════════════════════════════════════════════════

/// Slides and fades in from below with a delay
class _RevealItem extends StatelessWidget {
  final AnimationController controller;
  final double delay;
  final Widget child;

  const _RevealItem({
    required this.controller,
    required this.delay,
    required this.child,
  });

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: controller,
      builder: (_, __) {
        final raw = ((controller.value - delay) / (1.0 - delay)).clamp(
          0.0,
          1.0,
        );
        final t = Curves.easeOutCubic.transform(raw);
        return Opacity(
          opacity: t,
          child: Transform.translate(
            offset: Offset(0, (1 - t) * 30),
            child: child,
          ),
        );
      },
    );
  }
}

// ── "What I do" strip ─────────────────────────────────────────────────────────
// Three columns separated by hairlines (not three identical cards) so it reads
// as part of the text column. Edit the titles in _items.
class _FocusStrip extends StatelessWidget {
  final bool isMobile;
  const _FocusStrip({required this.isMobile});

  static const _items = [
    (icon: Icons.dashboard_customize_rounded, title: 'UI / UX'),
    (icon: Icons.grid_view_rounded, title: 'Design system'),
    (icon: Icons.code_rounded, title: 'Front-end development'),
  ];

  @override
  Widget build(BuildContext context) {
    final line = AppColors.white.withOpacity(0.3);

    Widget item(int i) {
      final it = _items[i];
      return Row(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.center,
        children: [
          Container(
            width: 38,
            height: 38,
            decoration: const BoxDecoration(
              color: AppColors.black,
              shape: BoxShape.circle,
            ),
            child: Icon(it.icon, size: 18, color: AppColors.white),
          ),
          const SizedBox(width: 14),
          Flexible(
            child: Text(
              it.title,
              maxLines: 1,
              softWrap: !isMobile ? false : true,
              style: const TextStyle(
                fontFamily: 'League Spartan',
                fontSize: 18,
                fontWeight: FontWeight.w600,
                color: AppColors.white,
                letterSpacing: 0.4,
              ),
            ),
          ),
        ],
      );
    }

    if (isMobile) {
      return Container(
        padding: const EdgeInsets.only(top: 18),
        decoration: BoxDecoration(border: Border(top: BorderSide(color: line))),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            for (var i = 0; i < _items.length; i++) ...[
              item(i),
              if (i != _items.length - 1) const SizedBox(height: 16),
            ],
          ],
        ),
      );
    }

    return Container(
      padding: const EdgeInsets.only(top: 24),
      decoration: BoxDecoration(border: Border(top: BorderSide(color: line))),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        crossAxisAlignment: CrossAxisAlignment.center,
        children: [
          for (var i = 0; i < _items.length; i++) ...[
            item(i),
            if (i != _items.length - 1)
              Container(width: 1, height: 38, color: line),
          ],
        ],
      ),
    );
  }
}

// ── Ghost button ──────────────────────────────────────────────────────────────
class _GhostButton extends StatefulWidget {
  final String label;
  const _GhostButton({required this.label});
  @override
  State<_GhostButton> createState() => _GhostButtonState();
}

class _GhostButtonState extends State<_GhostButton> {
  bool _hovered = false;

  @override
  Widget build(BuildContext context) {
    return MouseRegion(
      cursor: SystemMouseCursors.none, // custom thread cursor draws the ring
      onEnter: (_) => setState(() => _hovered = true),
      onExit: (_) => setState(() => _hovered = false),
      child: GestureDetector(
        onTap: () => openResumePdf(context),
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 220),
          padding: const EdgeInsets.symmetric(horizontal: 32, vertical: 16),
          decoration: BoxDecoration(
            color: _hovered ? AppColors.white : AppColors.black,
            border: Border.all(
              color: _hovered ? AppColors.white : AppColors.black,
              width: 1.5,
            ),
            borderRadius: BorderRadius.circular(30),
            boxShadow: _hovered
                ? [
                    const BoxShadow(
                      color: AppColors.black45,
                      blurRadius: 18,
                      offset: Offset(0, 8),
                    ),
                  ]
                : null,
          ),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(
                widget.label,
                style: TextStyle(
                  fontFamily: 'League Spartan',
                  fontSize: 12,
                  letterSpacing: 3,
                  fontWeight: FontWeight.normal,
                  color: _hovered ? AppColors.black : AppColors.white,
                ),
              ),
              const SizedBox(width: 10),
              Transform.translate(
                offset: Offset(_hovered ? 6 : 0, 0),
                child: Icon(
                  Icons.arrow_forward_rounded,
                  size: 16,
                  color: _hovered ? AppColors.black : AppColors.white,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

// ── Scroll-fill statement: words fill in while scrolling.
class _StatementText extends StatefulWidget {
  final bool isMobile;

  const _StatementText({required this.isMobile});

  @override
  State<_StatementText> createState() => _StatementTextState();
}

class _StatementTextState extends State<_StatementText> {
  final GlobalKey _key = GlobalKey();
  ScrollPosition? _pos;
  double _progress = 0;

  static const _words = [
    'I',
    'believe',
    'great',
    'work',
    'needs',
    'focus.',
    'I',
    'design',
    'intuitive',
    'user',
    'journeys',
    'and',
    'turn',
    'them',
    'into',
    'fast,',
    'responsive,',
    'high-quality',
    'digital',
    'experiences.',
  ];

  // Accent words pop in black on the orange panel.
  static const _accent = {5, 8, 9, 10, 15, 16};

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    final next = Scrollable.maybeOf(context)?.position;
    if (next != _pos) {
      _pos?.removeListener(_update);
      _pos = next;
      _pos?.addListener(_update);
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (mounted) _update();
      });
    }
  }

  @override
  void dispose() {
    _pos?.removeListener(_update);
    super.dispose();
  }

  void _update() {
    if (!mounted) return;
    final ctx = _key.currentContext;
    final pos = _pos;
    if (ctx == null || pos == null || !pos.hasPixels) return;
    final box = ctx.findRenderObject() as RenderBox?;
    if (box == null || !box.attached) return;
    final y = box.localToGlobal(Offset.zero).dy;
    final vh = MediaQuery.sizeOf(context).height;
    // 0 while the text is still below the fold, 1 once it has travelled up to
    // ~40% of the viewport height (so it is always complete when the section
    // is fully in view).
    final p = ((vh * 0.95 - y) / (vh * 0.55)).clamp(0.0, 1.0);
    if ((p - _progress).abs() > 0.002) setState(() => _progress = p);
  }

  @override
  Widget build(BuildContext context) {
    // Letter-by-letter reveal: every character starts fully INVISIBLE and
    // fades in as the user scrolls, like a wave travelling through the text.
    final total = _words.fold<int>(0, (sum, w) => sum + w.length);
    const soft = 8.0; // how many letters are mid-fade at the same moment
    final progress = _progress * (total + soft);

    final baseStyle = TextStyle(
      fontFamily: 'Yellowtail',
      fontSize: widget.isMobile ? 28 : 52,
      fontWeight: FontWeight.normal,
      height: 1.25,
      letterSpacing: 0.6,
    );

    int offset = 0;
    final words = <Widget>[];
    for (var w = 0; w < _words.length; w++) {
      final word = _words[w];
      final Color base = _accent.contains(w) ? AppColors.black : AppColors.white;

      // One Text.rich per word (not per letter) so the script font keeps its
      // joins/kerning and words never break across lines.
      final spans = <InlineSpan>[];
      for (var c = 0; c < word.length; c++) {
        final t = Curves.easeOut.transform(
          ((progress - (offset + c)) / soft).clamp(0.0, 1.0),
        );
        spans.add(
          TextSpan(text: word[c], style: TextStyle(color: base.withOpacity(t))),
        );
      }
      offset += word.length;
      words.add(Text.rich(TextSpan(style: baseStyle, children: spans)));
    }

    return Container(
      key: _key,
      width: double.infinity,
      child: Wrap(
        alignment: WrapAlignment.start,
        spacing: widget.isMobile ? 8 : 14,
        runSpacing: widget.isMobile ? 2 : 4,
        children: words,
      ),
    );
  }
}

// ══════════════════════════════════════════════════════════════════════════════
//  PAINTERS
// ══════════════════════════════════════════════════════════════════════════════

class _OrangeTexturePainter extends CustomPainter {
  final double phase;
  _OrangeTexturePainter({required this.phase});

  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = 0.5
      ..color = AppColors.white.withOpacity(0.05);

    for (int row = 0; row < 12; row++) {
      final y0 = row * (size.height / 11);
      final path = Path();
      path.moveTo(0, y0);
      for (double x = 0; x <= size.width; x += 4) {
        final y =
            y0 +
            math.sin(
                  (x / size.width) * 4 * math.pi + phase * math.pi * 2 + row,
                ) *
                14;
        path.lineTo(x, y);
      }
      canvas.drawPath(path, paint);
    }
  }

  @override
  bool shouldRepaint(_OrangeTexturePainter old) => old.phase != phase;
}

class _DiagonalLinePainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..color = AppColors.white.withOpacity(0.06)
      ..strokeWidth = 1;
    canvas.drawLine(
      Offset(size.width * 0.55, 0),
      Offset(size.width, size.height * 0.45),
      paint,
    );
    canvas.drawLine(
      Offset(size.width * 0.60, 0),
      Offset(size.width, size.height * 0.38),
      Paint()
        ..color = AppColors.white.withOpacity(0.03)
        ..strokeWidth = 0.5,
    );
  }

  @override
  bool shouldRepaint(_) => false;
}