import 'package:flutter/material.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:font_awesome_flutter/font_awesome_flutter.dart';
import 'dart:math' as math;
import 'interactive_tilt.dart';
import '../../utils/color.dart';

// ── Brand colours (hover glow) ───────────────────────────────────────────────
const _cFlutter = Color(0xFF42A5F5);
const _cDart = Color(0xFF29B6F6);
const _cPython = Color(0xFFFFD43B);
const _cJs = Color(0xFFF7DF1E);
const _cReact = Color(0xFF61DAFB);
const _cCpp = Color(0xFF659AD2);
const _cHtml = Color(0xFFE34F26);
const _cCss = Color(0xFF2965F1);
const _cMysql = Color(0xFF00A5C8);
const _cArduino = Color(0xFF00979D);
const _cFigma = Color(0xFFF24E1E);
const _cCanva = Color(0xFF00C4CC);

class SkillsPopupContent extends StatelessWidget {
  final double progress;

  const SkillsPopupContent({super.key, required this.progress});

  @override
  Widget build(BuildContext context) {
    final size = MediaQuery.of(context).size;
    final isMobile = size.width <= 800;

    // Global opacity for the header and background dots
    double contentOpacity = math
        .max(0, (progress - 0.3) / 0.7)
        .toDouble()
        .clamp(0.0, 1.0);

    final header = Opacity(
      opacity: contentOpacity,
      child: Column(
        children: [
          Text(
            "SKILLS",
            style: TextStyle(
              fontSize: isMobile ? 34 : 52,
              fontWeight: FontWeight.normal,
              color: AppColors.white,
              letterSpacing: isMobile ? 8 : 12,
              fontFamily: 'selznick',
            ),
          ),
          const SizedBox(height: 10),
          Container(height: 2, width: 60, color: AppColors.white24),
        ],
      ),
    );

    final cards = <Widget>[
      _EntranceAnimation(
        delay: 0.4,
        progress: progress,
        child: _HoverAnimatedCard(
          title: "SOFTWARE DEVELOPMENT",
          baseAngle: -5 * (math.pi / 180),
          skills: const [
            _SkillTile(
              title: "FLUTTER",
              logo: "assets/icons/skills/flutter.svg",
              brand: _cFlutter,
            ),
            _SkillTile(
              title: "DART",
              logo: "assets/icons/skills/dart.svg",
              brand: _cDart,
            ),
            _SkillTile(
              title: "PYTHON",
              logo: "assets/icons/skills/python.svg",
              brand: _cPython,
            ),
            _SkillTile(
              title: "JAVASCRIPT",
              logo: "assets/icons/skills/javascript.svg",
              brand: _cJs,
            ),
            _SkillTile(
              title: "REACT",
              logo: "assets/icons/skills/react.svg",
              brand: _cReact,
            ),
            _SkillTile(
              title: "HTML5",
              logo: "assets/icons/skills/html5.svg",
              brand: _cHtml,
            ),
            _SkillTile(
              title: "CSS3",
              brandLogo: FontAwesomeIcons.css3,
              brand: _cCss,
            ),
            _SkillTile(
              title: "MYSQL",
              logo: "assets/icons/skills/mysql.svg",
              brand: _cMysql,
            ),
          ],
        ),
      ),
      _EntranceAnimation(
        delay: 0.55,
        progress: progress,
        child: _HoverAnimatedCard(
          title: "EMBEDDED & IOT SYSTEMS",
          baseAngle: 3 * (math.pi / 180),
          skills: const [
            _SkillTile(
              title: "C++",
              logo: "assets/icons/skills/cplusplus.svg",
              brand: _cCpp,
            ),
            _SkillTile(
              title: "ARDUINO IDE",
              logo: "assets/icons/skills/arduino.svg",
              brand: _cArduino,
            ),
            _SkillTile(
              title: "IOT",
              icon: Icons.sensors_rounded,
              brand: AppColors.orange,
            ),
          ],
        ),
      ),
      _EntranceAnimation(
        delay: 0.7,
        progress: progress,
        child: _HoverAnimatedCard(
          title: "DESIGN & PROTOTYPING",
          baseAngle: -7 * (math.pi / 180),
          skills: const [
            _SkillTile(
              title: "UI/UX",
              icon: Icons.design_services_rounded,
              brand: AppColors.orange,
            ),
            _SkillTile(
              title: "FIGMA",
              logo: "assets/icons/skills/figma.svg",
              brand: _cFigma,
            ),
            _SkillTile(
              title: "CANVA",
              logo: "assets/icons/skills/canva.svg",
              brand: _cCanva,
            ),
          ],
        ),
      ),
    ];

    // ───────────────────────── MOBILE ─────────────────────────
    if (isMobile) {
      const double hPad = 16;
      return Stack(
        children: [
          Positioned.fill(child: _WaveBackdrop(opacity: contentOpacity)),
          Positioned.fill(
            child: SafeArea(
              child: Padding(
                padding: const EdgeInsets.symmetric(
                  horizontal: hPad,
                  vertical: 16,
                ),
                child: FittedBox(
                  fit: BoxFit.scaleDown,
                  child: SizedBox(
                    width: size.width - hPad * 2,
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        header,
                        const SizedBox(height: 20),
                        for (int i = 0; i < cards.length; i++) ...[
                          cards[i],
                          if (i != cards.length - 1) const SizedBox(height: 14),
                        ],
                      ],
                    ),
                  ),
                ),
              ),
            ),
          ),
        ],
      );
    }

    // ───────────────────────── DESKTOP ─────────────────────────
    return Stack(
      children: [
        Positioned.fill(child: _WaveBackdrop(opacity: contentOpacity)),
        Center(
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 40),
            child: SingleChildScrollView(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  header,
                  const SizedBox(height: 56),
                  Wrap(
                    spacing: 56,
                    runSpacing: 50,
                    alignment: WrapAlignment.center,
                    children: cards,
                  ),
                ],
              ),
            ),
          ),
        ),
      ],
    );
  }
}

// --- Entrance Animation Wrapper ---
class _EntranceAnimation extends StatelessWidget {
  final Widget child;
  final double delay;
  final double progress;

  const _EntranceAnimation({
    required this.child,
    required this.delay,
    required this.progress,
  });

  @override
  Widget build(BuildContext context) {
    double localProgress = math
        .max(0, (progress - delay) / 0.3)
        .toDouble()
        .clamp(0.0, 1.0);

    double curve = Curves.easeOutBack.transform(localProgress);

    return Opacity(
      opacity: localProgress,
      child: Transform.translate(
        offset: Offset(0, 100 * (1 - curve)),
        child: child,
      ),
    );
  }
}

// ══════════════════════════════════════════════════════════════════════════════
//  CATEGORY CARD
// ══════════════════════════════════════════════════════════════════════════════
class _HoverAnimatedCard extends StatefulWidget {
  final String title;
  final List<_SkillTile> skills;
  final double baseAngle;

  const _HoverAnimatedCard({
    required this.title,
    required this.skills,
    required this.baseAngle,
  });

  @override
  State<_HoverAnimatedCard> createState() => _HoverAnimatedCardState();
}

class _HoverAnimatedCardState extends State<_HoverAnimatedCard> {
  bool _isHovered = false;

  @override
  Widget build(BuildContext context) {
    final isMobile = MediaQuery.of(context).size.width <= 800;
    final radius = isMobile ? 24.0 : 32.0;

    final decoration = BoxDecoration(
      color: AppColors.black,
      borderRadius: BorderRadius.circular(radius),
      border: Border.all(color: AppColors.white, width: 1.5),
      boxShadow: const [
        BoxShadow(
          color: AppColors.black54,
          blurRadius: 20,
          offset: Offset(0, 10),
        ),
      ],
    );

    // ── Mobile: full-width, height wraps the content ───────────────────────
    if (isMobile) {
      return Container(
        width: double.infinity,
        decoration: decoration,
        padding: const EdgeInsets.fromLTRB(18, 18, 18, 20),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              widget.title,
              style: const TextStyle(
                color: AppColors.white,
                fontSize: 18,
                fontWeight: FontWeight.normal,
                letterSpacing: 2,
                fontFamily: 'selznick',
              ),
            ),
            const SizedBox(height: 18),
            SizedBox(
              width: double.infinity,
              child: Wrap(
                spacing: 14,
                runSpacing: 16,
                alignment: WrapAlignment.center,
                children: widget.skills,
              ),
            ),
          ],
        ),
      );
    }

    // ── Desktop ────────────────────────────────────────────────────────────
    return MouseRegion(
      onEnter: (_) => setState(() => _isHovered = true),
      onExit: (_) => setState(() => _isHovered = false),
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 400),
        curve: Curves.easeOutCubic,
        transformAlignment: Alignment.center,
        transform: Matrix4.identity()
          ..rotateZ(_isHovered ? 0.0 : widget.baseAngle)
          ..scale(_isHovered ? 1.05 : 1.0),
        child: TiltCard(
          // 3D tilt that follows the pointer + soft glare sweep.
          maxTilt: 0.22,
          hoverScale: 1.04,
          borderRadius: 32,
          glare: true,
          child: Container(
            width: 360,
            height: 440,
            decoration: decoration,
            child: Padding(
              padding: const EdgeInsets.all(30),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  SizedBox(
                    height: 56,
                    width: double.infinity,
                    child: Text(
                      widget.title,
                      style: const TextStyle(
                        color: AppColors.white,
                        fontSize: 22,
                        height: 1.15,
                        fontWeight: FontWeight.normal,
                        letterSpacing: 1.5,
                        fontFamily: 'selznick',
                      ),
                    ),
                  ),
                  Expanded(
                    child: Center(
                      child: Wrap(
                        spacing: 18,
                        runSpacing: 24,
                        alignment: WrapAlignment.center,
                        children: widget.skills,
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}

// ══════════════════════════════════════════════════════════════════════════════
//  SKILL TILE  – orange icon in an orange-bordered circle,
//                real brand colours (+ glow) on hover
// ══════════════════════════════════════════════════════════════════════════════
class _SkillTile extends StatefulWidget {
  final String title;
  final String? logo; // SVG asset
  final FaIconData? brandLogo; // FontAwesome brand icon
  final IconData? icon; // Material icon for concepts with no logo
  final Color brand; // real brand colour shown on hover

  const _SkillTile({
    required this.title,
    required this.brand,
    this.logo,
    this.brandLogo,
    this.icon,
  });

  @override
  State<_SkillTile> createState() => _SkillTileState();
}

class _SkillTileState extends State<_SkillTile> {
  bool _hover = false;

  static const _kOrange = AppColors.orange;

  @override
  Widget build(BuildContext context) {
    final isMobile = MediaQuery.of(context).size.width <= 800;
    final double circle = isMobile ? 58 : 64;
    final double logoSize = isMobile ? 26 : 30;

    // On touch devices there is no hover, so always show real colours there.
    final bool real = _hover || isMobile;

    final Widget mark;
    if (widget.logo != null) {
      mark = SvgPicture.asset(
        widget.logo!,
        width: logoSize,
        height: logoSize,
        colorFilter: real
            ? null // real logo colours
            : const ColorFilter.mode(_kOrange, BlendMode.srcIn),
      );
    } else if (widget.brandLogo != null) {
      mark = FaIcon(
        widget.brandLogo!,
        size: logoSize,
        color: real ? AppColors.cssBlue : _kOrange,
      );
    } else {
      mark = Icon(widget.icon, size: logoSize + 2, color: _kOrange);
    }

    return MouseRegion(
      cursor: SystemMouseCursors.click,
      onEnter: (_) => setState(() => _hover = true),
      onExit: (_) => setState(() => _hover = false),
      child: AnimatedScale(
        scale: _hover ? 1.1 : 1.0,
        duration: const Duration(milliseconds: 200),
        curve: Curves.easeOutCubic,
        child: SizedBox(
          width: isMobile ? 76 : 86,
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              AnimatedContainer(
                duration: const Duration(milliseconds: 250),
                curve: Curves.easeOutCubic,
                width: circle,
                height: circle,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  color: _hover
                      ? AppColors.white.withOpacity(0.06)
                      : AppColors.transparent,
                  border: Border.all(
                    color: _hover ? _kOrange : _kOrange.withOpacity(0.6),
                    width: 2,
                  ),
                  boxShadow: _hover
                      ? [
                          BoxShadow(
                            color: widget.brand.withOpacity(0.35),
                            blurRadius: 18,
                            spreadRadius: 1,
                          ),
                        ]
                      : null,
                ),
                child: Center(child: mark),
              ),
              const SizedBox(height: 9),
              Text(
                widget.title,
                textAlign: TextAlign.center,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: TextStyle(
                  fontFamily: 'League Spartan',
                  fontSize: 10,
                  letterSpacing: 1.2,
                  color: _hover ? AppColors.white : _kOrange,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _StaticDotPainter extends CustomPainter {
  final double globalOpacity;
  _StaticDotPainter({required this.globalOpacity});

  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..color = AppColors.white.withOpacity(0.05 * globalOpacity);
    final rng = math.Random(42);
    for (int i = 0; i < 40; i++) {
      canvas.drawCircle(
        Offset(rng.nextDouble() * size.width, rng.nextDouble() * size.height),
        0.8,
        paint,
      );
    }
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}

// ══════════════════════════════════════════════════════════════════════════════
//  WAVE BACKDROP  – slow flowing contour waves + soft layered swells + dots
// ══════════════════════════════════════════════════════════════════════════════
class _WaveBackdrop extends StatefulWidget {
  final double opacity;
  const _WaveBackdrop({required this.opacity});

  @override
  State<_WaveBackdrop> createState() => _WaveBackdropState();
}

class _WaveBackdropState extends State<_WaveBackdrop>
    with SingleTickerProviderStateMixin {
  late final AnimationController _c = AnimationController(
    vsync: this,
    duration: const Duration(seconds: 16),
  )..repeat();

  @override
  void dispose() {
    _c.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return IgnorePointer(
      child: RepaintBoundary(
        child: Stack(
          children: [
            Positioned.fill(
              child: AnimatedBuilder(
                animation: _c,
                builder: (_, __) => CustomPaint(
                  painter: _WavePainter(_c.value, widget.opacity),
                ),
              ),
            ),
            Positioned.fill(
              child: CustomPaint(
                painter: _StaticDotPainter(globalOpacity: widget.opacity),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _WavePainter extends CustomPainter {
  final double t; // 0..1, loops seamlessly
  final double opacity;
  _WavePainter(this.t, this.opacity);

  static const int _lines = 18;

  @override
  void paint(Canvas canvas, Size size) {
    if (opacity <= 0 || size.isEmpty) return;
    final w = size.width;
    final h = size.height;
    final phase = t * 2 * math.pi;

    double wave(double x, int i, double amp) {
      final k = x / w * 2 * math.pi;
      return math.sin(k * 1.5 + phase + i * 0.32) * amp +
          math.sin(k * 3 - phase * 2 + i * 0.18) * amp * 0.35;
    }

    // Soft filled swells at the bottom
    for (int layer = 0; layer < 3; layer++) {
      final base = h * (0.80 + layer * 0.07);
      final path = Path()..moveTo(0, h);
      for (double x = 0; x <= w + 8; x += 8) {
        path.lineTo(x, base + wave(x, layer * 6, 16 + layer * 6));
      }
      path
        ..lineTo(w, h)
        ..close();
      canvas.drawPath(
        path,
        Paint()
          ..color = AppColors.black.withOpacity(0.035 * (layer + 1) * opacity),
      );
    }

    // Flowing contour lines across the middle of the section
    for (int i = 0; i < _lines; i++) {
      final f = i / (_lines - 1);
      final base = h * (0.18 + 0.62 * f);
      final amp = 16 + 26 * math.sin(f * math.pi); // biggest in the centre
      final path = Path();
      for (double x = 0; x <= w + 8; x += 8) {
        final y = base + wave(x, i, amp);
        if (x == 0) {
          path.moveTo(x, y);
        } else {
          path.lineTo(x, y);
        }
      }
      final highlight = i % 4 == 0;
      canvas.drawPath(
        path,
        Paint()
          ..style = PaintingStyle.stroke
          ..strokeWidth = highlight ? 1.6 : 1.1
          ..strokeCap = StrokeCap.round
          ..color = (highlight ? AppColors.white : AppColors.black)
              .withOpacity((highlight ? 0.22 : 0.09) * opacity),
      );
    }
  }

  @override
  bool shouldRepaint(covariant _WavePainter old) =>
      old.t != t || old.opacity != opacity;
}