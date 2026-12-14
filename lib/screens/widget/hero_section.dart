import 'dart:ui';

import 'package:flutter/material.dart';
import 'dart:async';
import 'dart:math';

import 'package:nithesh/loading_page.dart';
import '../../utils/color.dart';

/// Blur → sharp reveal: starts blurred, transparent and slightly zoomed,
/// then settles into the normal, crisp look.
Widget _blurIn({
  required double t,
  required double maxBlur,
  required double slide,
  double zoom = 0.0,
  required Widget child,
}) {
  final sigma = (1 - t) * maxBlur;
  Widget w = Opacity(
    opacity: t.clamp(0.0, 1.0),
    child: Transform.translate(
      offset: Offset(0, (1 - t) * slide),
      child: zoom == 0.0
          ? child
          : Transform.scale(scale: 1 + zoom * (1 - t), child: child),
    ),
  );
  if (sigma < 0.05) return w; // fully sharp → no filter cost
  return ImageFiltered(
    imageFilter: ImageFilter.blur(sigmaX: sigma, sigmaY: sigma),
    child: w,
  );
}

class HeroSection extends StatefulWidget {
  final double screenHeight;
  final double screenWidth;

  const HeroSection({
    super.key,
    required this.screenHeight,
    required this.screenWidth,
  });

  @override
  State<HeroSection> createState() => _HeroSectionState();
}

class _HeroSectionState extends State<HeroSection>
    with TickerProviderStateMixin {
  late AnimationController _floatController;
  late Animation<double> _floatAnimation;
  late AnimationController _revealController;

  final Color _bgColor = AppColors.white;

  // Orange nudged toward yellow for the two background blobs.
  Color get _circleColor =>
      Color.lerp(AppColors.orange, const Color(0xFFFFC21A), 0.4)!;

  @override
  void initState() {
    super.initState();

    _floatController = AnimationController(
      vsync: this,
      duration: const Duration(seconds: 4),
    )..repeat(reverse: true);

    _floatAnimation = Tween<double>(begin: -15, end: 15).animate(
      CurvedAnimation(parent: _floatController, curve: Curves.easeInOutSine),
    );

    // Plays once, as soon as the loader's curtains START opening, so the hero
    // blooms in while the black is still clearing (no blank white gap).
    _revealController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 1500),
    );
    if (LoadingScreen.revealing.value) {
      _revealController.forward();
    } else {
      LoadingScreen.revealing.addListener(_onLoaderFinished);
    }
  }

  void _onLoaderFinished() {
    if (LoadingScreen.revealing.value && mounted) {
      LoadingScreen.revealing.removeListener(_onLoaderFinished);
      _revealController.forward();
    }
  }

  @override
  void dispose() {
    LoadingScreen.revealing.removeListener(_onLoaderFinished);
    _floatController.dispose();
    _revealController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    bool isMobile = widget.screenWidth <= 800;
    double circle1Size = isMobile ? 120 : 200;
    double circle2Size = isMobile ? 160 : 280;
    double titleSize = isMobile ? 120 : 350;
    double letterSpacing = isMobile ? 8 : 30;

    return Container(
      height: widget.screenHeight,
      width: double.infinity,
      color: _bgColor,
      child: AnimatedBuilder(
        animation: Listenable.merge([_floatAnimation, _revealController]),
        builder: (context, child) {
          final r = _revealController.value;
          final bgT = const Interval(0.0, 0.6, curve: Curves.easeOut)
              .transform(r);
          final nameT = const Interval(0.0, 0.75, curve: Curves.easeOutCubic)
              .transform(r);
          final imageT = const Interval(0.15, 1.0, curve: Curves.easeOutCubic)
              .transform(r);
          final servicesT =
              const Interval(0.55, 1.0, curve: Curves.linear).transform(r);

          return Stack(
            alignment: Alignment.center,
            children: [
              // --- ORANGE CIRCLE 1 ---
              Positioned(
                top: widget.screenHeight * 0.15,
                left: isMobile ? -60 : -30,
                child: Opacity(
                  opacity: bgT,
                  child: ImageFiltered(
                    imageFilter: ImageFilter.blur(sigmaX: 20, sigmaY: 20),
                    child: Container(
                      width: circle1Size,
                      height: circle1Size,
                      decoration: BoxDecoration(
                        color: _circleColor,
                        shape: BoxShape.circle,
                        boxShadow: [
                          BoxShadow(
                            color: _circleColor,
                            spreadRadius: 10,
                            blurRadius: 0,
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
              ),

              // --- ORANGE CIRCLE 2 ---
              Positioned(
                bottom: widget.screenHeight * 0.1,
                right: isMobile ? -80 : -50,
                child: Opacity(
                  opacity: bgT,
                  child: ImageFiltered(
                    imageFilter: ImageFilter.blur(sigmaX: 20, sigmaY: 20),
                    child: Container(
                      width: circle2Size,
                      height: circle2Size,
                      decoration: BoxDecoration(
                        color: _circleColor,
                        shape: BoxShape.circle,
                        boxShadow: [
                          BoxShadow(
                            color: _circleColor,
                            spreadRadius: 50,
                            blurRadius: 20,
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
              ),

              // 1. MOBILE COMPOSITION — title + photo in one column.
              // Title is centred; photo expands to fill leftover space.
              if (isMobile)
                Positioned.fill(
                  child: Column(
                    children: [
                      SizedBox(height: widget.screenHeight * 0.06),
                      Transform.translate(
                        offset: Offset(0, _floatAnimation.value * 0.5),
                        child: _blurIn(
                          t: nameT,
                          maxBlur: 24,
                          slide: 20,
                          zoom: 0.08,
                          child: Column(
                            mainAxisSize: MainAxisSize.min,
                            crossAxisAlignment: CrossAxisAlignment.center,
                            children: [
                              Stack(
                                clipBehavior: Clip.none,
                                children: [
                                  const Text(
                                    'NITHESH',
                                    textAlign: TextAlign.center,
                                    style: TextStyle(
                                      fontFamily: 'selznick',
                                      fontSize: 86,
                                      letterSpacing: 8,
                                      color: AppColors.black,
                                      fontWeight: FontWeight.w300,
                                    ),
                                  ),
                                  Positioned(
                                    top: 2,
                                    left: 4,
                                    child: Transform.rotate(
                                      angle: -0.1,
                                      child: Text(
                                        'I am',
                                        style: TextStyle(
                                          fontFamily: 'Yellowtail',
                                          fontSize: 30,
                                          color: AppColors.orange,
                                        ),
                                      ),
                                    ),
                                  ),
                                ],
                              ),
                              SizedBox(height: 8),
                              Text(
                                'UI/UX DESIGNER',
                                textAlign: TextAlign.center,
                                style: TextStyle(
                                  fontFamily: 'selznick',
                                  fontSize: 16,
                                  letterSpacing: 6,
                                  color: AppColors.orange,
                                  fontWeight: FontWeight.normal,
                                ),
                              ),
                            ],
                          ),
                        ),
                      ),
                      Expanded(
                        child: Align(
                          alignment: Alignment.bottomCenter,
                          child: Padding(
                            padding: const EdgeInsets.symmetric(horizontal: 16),
                            child: FittedBox(
                              fit: BoxFit.contain,
                              child: SizedBox(
                                width: widget.screenWidth * 0.92,
                                child: _blurIn(
                                  t: imageT,
                                  maxBlur: 26,
                                  slide: 60,
                                  child: const _HoverBWImage(
                                    imagePath: 'assets/images/nithesh.png',
                                  ),
                                ),
                              ),
                            ),
                          ),
                        ),
                      ),
                    ],
                  ),
                )
              else
                Transform.translate(
                  offset: Offset(0, _floatAnimation.value),
                  child: _blurIn(
                    t: nameT,
                    maxBlur: 30,
                    slide: 30,
                    zoom: 0.08,
                    child: Center(
                      child: FittedBox(
                        fit: BoxFit.contain,
                        clipBehavior: Clip.none,
                        child: Stack(
                          clipBehavior: Clip.none,
                          children: [
                            Text(
                              'NITHESH',
                              style: TextStyle(
                                fontFamily: 'selznick',
                                fontSize: titleSize,
                                letterSpacing: letterSpacing,
                                color: AppColors.black,
                                fontWeight: FontWeight.w300,
                              ),
                            ),
                            IgnorePointer(
                              child: Text(
                                'NITHESH',
                                style: TextStyle(
                                  fontFamily: 'selznick',
                                  fontSize: titleSize,
                                  letterSpacing: letterSpacing,
                                  fontWeight: FontWeight.w300,
                                  foreground: Paint()
                                    ..style = PaintingStyle.stroke
                                    ..strokeWidth = 0.4
                                    ..color = AppColors.black,
                                ),
                              ),
                            ),
                            Positioned(
                              top: 8,
                              left: 22,
                              child: Transform.rotate(
                                angle: -0.1,
                                child: Text(
                                  'I am',
                                  style: TextStyle(
                                    fontFamily: 'Yellowtail',
                                    fontSize: 64,
                                    color: AppColors.orange,
                                  ),
                                ),
                              ),
                            ),
                            // Topmost layer: overlaps the bottom edge of NITHESH.
                            Positioned(
                              bottom: titleSize * 0.16,
                              left: 12,
                              child: Text(
                                'UI/UX DESIGNER',
                                textAlign: TextAlign.left,
                                style: TextStyle(
                                  fontFamily: 'selznick',
                                  fontSize: titleSize * 0.08,
                                  letterSpacing: titleSize * 0.02,
                                  color: AppColors.orange,
                                  fontWeight: FontWeight.normal,
                                ),
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                  ),
                ),

              // 2. HERO IMAGE — desktop only
              // (mobile renders inside the combined column above).
              if (!isMobile)
                Transform.translate(
                  offset: const Offset(18, 0),
                  child: SizedBox(
                    width: widget.screenWidth * 0.55,
                    child: _blurIn(
                      t: imageT,
                      maxBlur: 26,
                      slide: 60,
                      child: const _HoverBWImage(
                        imagePath: 'assets/images/nithesh.png',
                      ),
                    ),
                  ),
                ),

              // 3. SERVICES (bottom right)
              Positioned(
                right: isMobile ? 14 : 100, // clears the side nav bar
                bottom: isMobile ? 14 : 22,
                child: _ServicesList(t: servicesT, isMobile: isMobile),
              ),
            ],
          );
        },
      ),
    );
  }
}

/// Bottom-right "What I do" card: frosted glass so it stays readable
/// on top of the orange blob and the photo.
class _ServicesList extends StatelessWidget {
  final double t; // 0 → 1 reveal progress
  final bool isMobile;

  const _ServicesList({required this.t, required this.isMobile});

  static const List<String> _services = [
    'Web Application Design',
    'Mobile Application Design',
    'Dashboard Design',
    'Design Systems',
    'UX Research & Prototyping',
  ];

  @override
  Widget build(BuildContext context) {
    final double width = isMobile ? 232 : 380;
    final double pad = isMobile ? 14 : 24;
    final double radius = isMobile ? 16 : 22;

    final cardT =
        const Interval(0.0, 0.5, curve: Curves.easeOutCubic).transform(t);

    return _blurIn(
      t: cardT,
      maxBlur: 12,
      slide: 24,
      child: ClipRRect(
        borderRadius: BorderRadius.circular(radius),
        child: BackdropFilter(
          filter: ImageFilter.blur(sigmaX: 16, sigmaY: 16),
          child: Container(
            width: width,
            padding: EdgeInsets.fromLTRB(pad, pad, pad, pad - 6),
            decoration: BoxDecoration(
              color: Colors.white.withOpacity(0.62),
              borderRadius: BorderRadius.circular(radius),
              border: Border.all(
                color: Colors.white.withOpacity(0.85),
                width: 1,
              ),
              boxShadow: [
                BoxShadow(
                  color: Colors.black.withOpacity(0.08),
                  blurRadius: 30,
                  offset: const Offset(0, 12),
                ),
              ],
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisSize: MainAxisSize.min,
              children: [
                Text(
                  'What I do',
                  style: TextStyle(
                    fontFamily: 'Yellowtail',
                    fontSize: isMobile ? 22 : 32,
                    height: 1,
                    color: AppColors.orange,
                  ),
                ),
                SizedBox(height: isMobile ? 8 : 14),
                for (int i = 0; i < _services.length; i++) _row(i),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _row(int i) {
    // Each row starts a little after the previous one.
    final start = 0.2 + i * 0.12;
    final end = (start + 0.4).clamp(0.0, 1.0);
    final localT =
        Interval(start, end, curve: Curves.easeOutCubic).transform(t);

    return _blurIn(
      t: localT,
      maxBlur: 8,
      slide: 14,
      child: _ServiceItem(
        label: _services[i],
        isMobile: isMobile,
        isLast: i == _services.length - 1,
      ),
    );
  }
}

class _ServiceItem extends StatefulWidget {
  final String label;
  final bool isMobile;
  final bool isLast;

  const _ServiceItem({
    required this.label,
    required this.isMobile,
    required this.isLast,
  });

  @override
  State<_ServiceItem> createState() => _ServiceItemState();
}

class _ServiceItemState extends State<_ServiceItem> {
  bool _hovered = false;

  @override
  Widget build(BuildContext context) {
    final bool m = widget.isMobile;
    final double fontSize = m ? 10.5 : 14;
    final double dot = m ? 6 : 7;

    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        MouseRegion(
          cursor: SystemMouseCursors.click,
          onEnter: (_) => setState(() => _hovered = true),
          onExit: (_) => setState(() => _hovered = false),
          child: AnimatedContainer(
            duration: const Duration(milliseconds: 250),
            curve: Curves.easeOut,
            padding: EdgeInsets.symmetric(
              horizontal: m ? 6 : 10,
              vertical: m ? 3 : 4,
            ),
            child: Row(
              children: [
                // Diamond bullet (square rotated 45°)
                SizedBox(
                  width: m ? 20 : 26,
                  child: Align(
                    alignment: Alignment.centerLeft,
                    child: Transform.rotate(
                      angle: pi / 4,
                      child: AnimatedContainer(
                        duration: const Duration(milliseconds: 250),
                        curve: Curves.easeOut,
                        width: dot,
                        height: dot,
                        color: AppColors.orange,
                      ),
                    ),
                  ),
                ),
                // Label
                Expanded(
                  child: AnimatedDefaultTextStyle(
                    duration: const Duration(milliseconds: 250),
                    style: TextStyle(
                      fontFamily: 'selznick',
                      fontSize: fontSize,
                      letterSpacing: m ? 1.2 : 2,
                      height: 1.25,
                      color: _hovered ? AppColors.orange : AppColors.black,
                    ),
                    maxLines: 1,
                    softWrap: false,
                    overflow: TextOverflow.visible,
                    child: Text(widget.label.toUpperCase()),
                  ),
                ),
              ],
            ),
          ),
        ),
      ],
    );
  }
}

/// Saturation matrix: full colour at t=0, full greyscale at t=1.
List<double> _bwMatrix(double t) {
  const g = [0.2126, 0.7152, 0.0722];
  final m = List<double>.filled(20, 0.0);
  for (int i = 0; i < 3; i++) {
    for (int j = 0; j < 3; j++) {
      m[i * 5 + j] = (i == j ? 1.0 - t : 0.0) + g[j] * t;
    }
  }
  m[18] = 1.0; // keep the alpha channel untouched
  return m;
}

/// Hover filter: the photo drains to black & white while the pointer is
/// over it and blooms back to colour on exit. Filter only — photo stays.
class _HoverBWImage extends StatefulWidget {
  final String imagePath;
  const _HoverBWImage({required this.imagePath});

  @override
  State<_HoverBWImage> createState() => _HoverBWImageState();
}

class _HoverBWImageState extends State<_HoverBWImage>
    with SingleTickerProviderStateMixin {
  late AnimationController _ctrl;

  @override
  void initState() {
    super.initState();
    _ctrl = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 350),
    );
  }

  @override
  void dispose() {
    _ctrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return MouseRegion(
      onEnter: (_) => _ctrl.forward(),
      onExit: (_) => _ctrl.reverse(),
      child: AnimatedBuilder(
        animation: _ctrl,
        builder: (context, _) {
          return ColorFiltered(
            colorFilter: ColorFilter.matrix(
              _bwMatrix(Curves.easeOut.transform(_ctrl.value)),
            ),
            child: GlitchImage(imagePath: widget.imagePath),
          );
        },
      ),
    );
  }
}

/// Applies a random, intermittent glitch effect to an image.
class GlitchImage extends StatefulWidget {
  final String imagePath;

  const GlitchImage({super.key, required this.imagePath});

  @override
  State<GlitchImage> createState() => _GlitchImageState();
}

class _GlitchImageState extends State<GlitchImage>
    with SingleTickerProviderStateMixin {
  late AnimationController _glitchController;
  Timer? _glitchTimer;
  final Random _random = Random();

  static const greyscaleMatrix = <double>[
    0.2126, 0.7152, 0.0722, 0, 0,
    0.2126, 0.7152, 0.0722, 0, 0,
    0.2126, 0.7152, 0.0722, 0, 0,
    0, 0, 0, 1, 0,
  ];

  @override
  void initState() {
    super.initState();
    _glitchController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 250),
    );
    _scheduleNextGlitch();
  }

  void _scheduleNextGlitch() {
    final int nextGlitchDelay = 2000 + _random.nextInt(3000);
    _glitchTimer = Timer(Duration(milliseconds: nextGlitchDelay), () {
      if (mounted) {
        _glitchController.forward(from: 0).then((_) => _scheduleNextGlitch());
      }
    });
  }

  @override
  void dispose() {
    _glitchTimer?.cancel();
    _glitchController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: _glitchController,
      builder: (context, child) {
        final Widget imageWidget = Image.asset(
          widget.imagePath,
          fit: BoxFit.contain,
        );

        if (!_glitchController.isAnimating) {
          return imageWidget;
        }

        final double mainOffsetX = (_random.nextDouble() - 0.5) * 15;
        final bool showGrayscale = _random.nextBool();

        final Widget currentGlitchView = showGrayscale
            ? ColorFiltered(
                colorFilter: const ColorFilter.matrix(greyscaleMatrix),
                child: imageWidget,
              )
            : imageWidget;

        return Transform.translate(
          offset: Offset(mainOffsetX, 0),
          child: Opacity(
            opacity: _random.nextDouble() > 0.9 ? 0.6 : 1.0,
            child: currentGlitchView,
          ),
        );
      },
    );
  }
}