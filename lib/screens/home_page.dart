import 'package:flutter/material.dart';
import 'package:nithesh/loading_page.dart';
import 'dart:async';
import 'dart:math' as math;
import 'dart:ui';

// Custom Widget Imports (Ensure these files exist in your project)
import 'package:nithesh/screens/widget/hero_section.dart';
import 'package:nithesh/screens/widget/about_section.dart';
import 'package:nithesh/screens/widget/premium_project_card.dart';
import 'package:nithesh/screens/widget/skills_popup_content.dart';
import 'package:nithesh/screens/widget/experience.dart';
import 'package:nithesh/screens/widget/contact_section.dart';
import 'package:nithesh/screens/widget/custom_nav_bar.dart';
import 'package:nithesh/screens/widget/gallery_section.dart';
import 'package:nithesh/screens/widget/project_section.dart';
import 'package:nithesh/utils/color.dart';

class LandingPage extends StatefulWidget {
  const LandingPage({super.key});

  @override
  State<LandingPage> createState() => _LandingPageState();
}

class _LandingPageState extends State<LandingPage>
    with TickerProviderStateMixin {
  /// Floating glasses only on 14-inch-and-above class screens.
  /// Viewport width is the proxy available in Flutter: 1440 logical px
  /// covers 14" laptops at normal scaling, while phones and tablets
  /// (max ~1366px landscape) never get the glasses.
  static const double _kGlassesMinWidth = 1440;

  late ScrollController _scrollController;
  int _currentNavIndex = 0;
  bool _isLoading = true;

  // ─── Section keys ───────────────────────────────────────────────────────────
  final GlobalKey _aboutKey = GlobalKey();
  final GlobalKey _projectKey = GlobalKey();
  final GlobalKey _experienceKey = GlobalKey();
  final GlobalKey _galleryKey = GlobalKey();
  final GlobalKey _contactKey = GlobalKey();

  // ─── Loader state ───────────────────────────────────────────────────────────
  bool _showMain = false; // real page is built underneath the loader on reveal
  final Completer<void> _imagesReady = Completer<void>();

  // ─── Assets that must be decoded before the hero is revealed ────────────────
  static const List<String> _criticalAssets = [
    'assets/images/glass.png',
    'assets/images/black leather.jpg',
    'assets/images/4.png',
    'assets/images/nithesh1.png',
    'assets/images/eye.png',
  ];

  // ─── Lifecycle ───────────────────────────────────────────────────────────────

  @override
  void initState() {
    super.initState();
    _scrollController = ScrollController();
    _scrollController.addListener(_onScroll);

    WidgetsBinding.instance.addPostFrameCallback((_) => _precacheAssets());
  }

  Future<void> _precacheAssets() async {
    // Glasses never render below 14"-class widths — don't block the
    // loader on decoding them there.
    final bool showGlasses =
        MediaQuery.of(context).size.width >= _kGlassesMinWidth;
    final futures = _criticalAssets
        .where((path) => showGlasses || path != 'assets/images/glass.png')
        .map((path) async {
      try {
        await precacheImage(AssetImage(path), context);
      } catch (_) {
        // Silently skip assets that fail
      }
    });

    await Future.wait(futures);

    if (!_imagesReady.isCompleted) {
      _imagesReady.complete();
    }
  }

  @override
  void dispose() {
    _scrollController.removeListener(_onScroll);
    _scrollController.dispose();
    super.dispose();
  }

  // ─── Scroll helpers ──────────────────────────────────────────────────────────

  void _onScroll() {
    if (!_scrollController.hasClients) return;

    double offset = _scrollController.offset;
    double screenHeight = MediaQuery.of(context).size.height;

    int newIndex = 0;
    if (offset < screenHeight * 0.5)
      newIndex = 0;
    else if (offset < screenHeight * 1.8)
      newIndex = 1;
    else if (offset < screenHeight * 4.0)
      newIndex = 2;
    else if (offset < screenHeight * 6.0)
      newIndex = 3;
    else if (offset < screenHeight * 7.0)
      newIndex = 4;
    else if (offset < screenHeight * 8.0)
      newIndex = 5;
    else
      newIndex = 6;

    if (newIndex != _currentNavIndex) {
      setState(() => _currentNavIndex = newIndex);
    }
  }

  void _scrollTo(double offset) {
    if (!_scrollController.hasClients) return;
    _scrollController.animateTo(
      offset,
      duration: const Duration(milliseconds: 1000),
      curve: Curves.easeInOutCubic,
    );
  }

  void _scrollToSection(GlobalKey key, {double offsetAdjustment = 0}) {
    final targetOffset = _offsetForKey(key);
    if (targetOffset == null || !_scrollController.hasClients) return;

    final correctedOffset = (targetOffset + offsetAdjustment).clamp(
      0.0,
      _scrollController.position.maxScrollExtent,
    );
    _scrollTo(correctedOffset);
  }

  double? _offsetForKey(GlobalKey key) {
    final targetContext = key.currentContext;
    if (targetContext == null || !_scrollController.hasClients) return null;
    final renderObject = targetContext.findRenderObject();
    if (renderObject is! RenderBox) return null;
    final yInViewport = renderObject.localToGlobal(Offset.zero).dy;
    return _scrollController.offset + yInViewport;
  }

  void _scrollToSkills(double screenHeight) {
    const double skillsPopupOffsetScreens = 3.3;

    final projectOffset = _offsetForKey(_projectKey);
    if (projectOffset == null || !_scrollController.hasClients) {
      _scrollTo(screenHeight * (2 + skillsPopupOffsetScreens));
      return;
    }

    final skillsOffset =
        (projectOffset + (screenHeight * skillsPopupOffsetScreens)).clamp(
          0.0,
          _scrollController.position.maxScrollExtent,
        );
    _scrollTo(skillsOffset);
  }

  // ─── Build ───────────────────────────────────────────────────────────────────

  @override
  Widget build(BuildContext context) {
    return Stack(
      children: [
        // KEYS ARE IMPORTANT: without them Flutter re-uses the loader's state
        // for the main page when _showMain flips, and the name is written twice.
        if (_showMain)
          Positioned.fill(
            key: const ValueKey('main-page'),
            child: _buildMain(),
          ),
        if (_isLoading)
          Positioned.fill(
            key: const ValueKey('loader'),
            child: LoadingScreen(
              ready: _imagesReady.future,
              onReveal: () {
                if (mounted) setState(() => _showMain = true);
              },
              onComplete: () {
                if (mounted) setState(() => _isLoading = false);
              },
            ),
          ),
      ],
    );
  }

  Widget _buildMain() {
    double screenHeight = MediaQuery.of(context).size.height;
    double screenWidth = MediaQuery.of(context).size.width;
    final bool showGlasses = screenWidth >= _kGlassesMinWidth;
    final double gallerySectionHeight = screenHeight * 1.1;

    return Scaffold(
      backgroundColor: AppColors.white,
      body: Stack(
        children: [
          // 1. CONTENT LAYER
          //    (the custom cursor now lives globally in main.dart)
          CustomScrollView(
            controller: _scrollController,
            physics: const BouncingScrollPhysics(
              parent: AlwaysScrollableScrollPhysics(),
            ),
            slivers: [
              SliverToBoxAdapter(
                child: HeroSection(
                  screenHeight: screenHeight,
                  screenWidth: screenWidth,
                ),
              ),
              SliverToBoxAdapter(
                child: KeyedSubtree(
                  key: _aboutKey,
                  child: AboutSection(
                    screenHeight: screenHeight,
                    screenWidth: screenWidth,
                  ),
                ),
              ),
              SliverToBoxAdapter(child: SizedBox(key: _projectKey, height: 1)),
              ProjectSection(
                screenHeight: screenHeight,
                screenWidth: screenWidth,
                scrollController: _scrollController,
              ),
              SliverToBoxAdapter(child: SizedBox(height: screenHeight * 3.5)),
              SliverToBoxAdapter(
                child: KeyedSubtree(
                  key: _experienceKey,
                  child: ExperienceSection(screenWidth: screenWidth),
                ),
              ),
              SliverToBoxAdapter(
                child: SizedBox(
                  key: _galleryKey,
                  height: gallerySectionHeight,
                  child: GallerySection(
                    screenHeight: gallerySectionHeight,
                    screenWidth: screenWidth,
                  ),
                ),
              ),
              // CONTACT is the last section — footer. Page stops here.
              // No trailing space after it.
              SliverToBoxAdapter(
                child: KeyedSubtree(
                  key: _contactKey,
                  child: ContactSection(
                    screenWidth: screenWidth,
                    screenHeight: screenHeight,
                  ),
                ),
              ),
            ],
          ),

          // 2. FLOATING GLASSES ANIMATION (14" screens and above only)
          //    Hidden until the curtains start opening, then fades in with the hero.
          if (showGlasses)
            ValueListenableBuilder<bool>(
              valueListenable: LoadingScreen.revealing,
              builder: (context, loaderDone, child) => AnimatedOpacity(
                opacity: loaderDone ? 1.0 : 0.0,
                duration: const Duration(milliseconds: 1400),
                curve: const Interval(0.3, 1.0, curve: Curves.easeOut),
                child: child,
              ),
              child: AnimatedBuilder(
                animation: _scrollController,
                child: const RepaintBoundary(child: HeroSpecsImage()),
                builder: (context, child) {
                  double offset = _scrollController.hasClients
                      ? _scrollController.offset
                      : 0.0;
                  double totalProgress = (offset / (screenHeight * 4)).clamp(
                    0.0,
                    1.0,
                  );
                  if (offset < 0) return const SizedBox.shrink();

                  // Black & white while over the orange About section,
                  // smoothly back to full color for Projects.
                  double greyIn = ((offset - screenHeight * 0.7) /
                          (screenHeight * 0.4))
                      .clamp(0.0, 1.0);
                  double greyOut = ((offset - screenHeight * 1.7) /
                          (screenHeight * 0.4))
                      .clamp(0.0, 1.0);
                  double greyT = Curves.easeInOut.transform(greyIn) *
                      (1 - Curves.easeInOut.transform(greyOut));

                  double startAt = screenHeight * 2;
                  double projectProgress = ((offset - startAt) / screenHeight)
                      .clamp(0.0, 4.5);
                  double growProgress = ((projectProgress - 2.5) / 1.0).clamp(
                    0.0,
                    1.0,
                  );
                  double expProgress = ((projectProgress - 3.5) / 1.0).clamp(
                    0.0,
                    1.0,
                  );

                  double phaseAbout = 1.0 / 4.0;
                  double phaseProjectsStart = 2.0 / 4.0;
                  double phaseGlassMovesLeft = 2.5 / 4.0;

                  double rotation, horizontalAlign, verticalAlign, glassWidth;
                  double glassOpacity = 1.0;

                  // --- BASE LOGIC ---
                  if (totalProgress < phaseAbout) {
                    double p = totalProgress / phaseAbout;
                    double ease = Curves.easeInOutCubic.transform(p);
                    rotation = lerpDouble(
                      -7 * (math.pi / 180),
                      math.pi / 2,
                      ease,
                    )!;
                    horizontalAlign = lerpDouble(0.0, 1.0, ease)!;
                    verticalAlign = lerpDouble(-0.22, 0.0, ease)!;
                    glassWidth = lerpDouble(240, 500, ease)!;
                  } else if (totalProgress < phaseProjectsStart) {
                    double p =
                        (totalProgress - phaseAbout) /
                        (phaseProjectsStart - phaseAbout);
                    double ease = Curves.easeInOutCubic.transform(p);
                    rotation = lerpDouble(math.pi / 2, 0.0, ease)!;
                    horizontalAlign = lerpDouble(1.0, 0.0, ease)!;
                    verticalAlign = lerpDouble(0.0, -0.08, ease)!;
                    glassWidth = lerpDouble(500, 900, ease)!;
                  } else if (totalProgress < phaseGlassMovesLeft) {
                    double p =
                        (totalProgress - phaseProjectsStart) /
                        (phaseGlassMovesLeft - phaseProjectsStart);
                    double ease = Curves.easeInOutCubic.transform(p);
                    rotation = lerpDouble(0.0, -math.pi / 2, ease)!;
                    horizontalAlign = lerpDouble(0.0, -1.4, ease)!;
                    verticalAlign = lerpDouble(-0.08, 0.0, ease)!;
                    glassWidth = lerpDouble(900, 600, ease)!;
                  } else if (growProgress < 0.5) {
                    double exitProgress = (growProgress / 0.5);
                    double ease = Curves.easeInOutCubic.transform(exitProgress);
                    rotation = -math.pi / 2;
                    horizontalAlign = lerpDouble(-1.4, -3.0, ease)!;
                    verticalAlign = 0.0;
                    glassWidth = 600;
                  } else if (expProgress == 0) {
                    double enterProgress = ((growProgress - 0.5) / 0.5);
                    double ease = Curves.easeInOutCubic.transform(
                      enterProgress,
                    );
                    rotation = lerpDouble(
                      -math.pi / 2,
                      -20 * (math.pi / 180),
                      ease,
                    )!;
                    horizontalAlign = lerpDouble(3.0, -0.2, ease)!;
                    verticalAlign = lerpDouble(0.0, -0.5, ease)!;
                    glassWidth = lerpDouble(300, 200, ease)!;
                  } else {
                    double bounceEase = Curves.bounceOut.transform(expProgress);
                    double smoothEase = Curves.easeInOutCubic.transform(
                      expProgress,
                    );
                    rotation = lerpDouble(
                      -20 * (math.pi / 180),
                      4 * math.pi,
                      smoothEase,
                    )!;
                    horizontalAlign = lerpDouble(-0.2, 0.85, smoothEase)!;
                    verticalAlign = lerpDouble(-0.5, 0.0, bounceEase)!;
                    glassWidth = lerpDouble(260, 620, bounceEase)!;
                  }

                  // --- GALLERY OVERRIDE ---
                  if (offset > screenHeight * 6.8 &&
                      offset <= screenHeight * 8.0) {
                    double galleryTransition =
                        ((offset - screenHeight * 6.8) / (screenHeight * 1.0))
                            .clamp(0.0, 1.0);
                    double ease = Curves.easeInOutCubic.transform(
                      galleryTransition,
                    );
                    rotation = lerpDouble(rotation, math.pi / 2, ease)!;
                    horizontalAlign = lerpDouble(horizontalAlign, -1.19, ease)!;
                    verticalAlign = lerpDouble(verticalAlign, 0.0, ease)!;
                    glassWidth = lerpDouble(glassWidth, 500, ease)!;
                  }

                  // --- CONTACT: glasses settle flat over the contact section.
                  if (offset > screenHeight * 8.0) {
                    double contactTransition =
                        ((offset - screenHeight * 8.0) / (screenHeight * 0.5))
                            .clamp(0.0, 1.0);
                    double ease = Curves.easeInOutCubic.transform(
                      contactTransition,
                    );

                    rotation = lerpDouble(math.pi / 2, 0.0, ease)!;
                    horizontalAlign = lerpDouble(-1.19, 0.0, ease)!;
                    verticalAlign = lerpDouble(0.0, -0.55, ease)!;
                    glassWidth = lerpDouble(500, 900, ease)!;
                  }

                  // --- FINAL EXIT: footer stays, only glass moves out.
                  //     Same flat angle, no rotation. Slides to the right
                  //     and out. Driven by distance to the bottom so it is
                  //     fully out exactly when the page stops on contact.
                  if (offset > screenHeight * 8.5) {
                    double exitTransition;
                    if (_scrollController.hasClients &&
                        _scrollController.position.maxScrollExtent > 0) {
                      final double maxScroll =
                          _scrollController.position.maxScrollExtent;
                      final double remaining =
                          (maxScroll - offset).clamp(0.0, double.infinity);
                      const double exitRangeFactor = 0.6;
                      exitTransition = (1.0 -
                              (remaining / (screenHeight * exitRangeFactor))
                                  .clamp(0.0, 1.0))
                          .clamp(0.0, 1.0);
                    } else {
                      exitTransition =
                          ((offset - screenHeight * 8.5) / (screenHeight * 0.6))
                              .clamp(0.0, 1.0);
                    }
                    double exitEase = Curves.easeInCubic.transform(
                      exitTransition,
                    );

                    // Lock flat angle, no rotation.
                    rotation = 0.0;
                    glassWidth = 900;
                    // Stay vertically over footer, slide right and fully out.
                    verticalAlign = -0.55;
                    horizontalAlign = lerpDouble(0.0, 3.5, exitEase)!;
                    // Fade out as it leaves so nothing lingers on screen.
                    glassOpacity = (1.0 - exitTransition).clamp(0.0, 1.0);
                  }

                  const greyM = <double>[
                    0.2126, 0.7152, 0.0722, 0, 0,
                    0.2126, 0.7152, 0.0722, 0, 0,
                    0.2126, 0.7152, 0.0722, 0, 0,
                    0, 0, 0, 1, 0,
                  ];
                  const idM = <double>[
                    1, 0, 0, 0, 0,
                    0, 1, 0, 0, 0,
                    0, 0, 1, 0, 0,
                    0, 0, 0, 1, 0,
                  ];
                  final Widget glassChild = greyT <= 0.001
                      ? child!
                      : ColorFiltered(
                          colorFilter: ColorFilter.matrix(
                            List<double>.generate(
                              20,
                              (i) => idM[i] + (greyM[i] - idM[i]) * greyT,
                            ),
                          ),
                          child: child,
                        );

                  if (glassOpacity <= 0.01) return const SizedBox.shrink();
                  return IgnorePointer(
                    child: Opacity(
                      opacity: glassOpacity,
                      child: Align(
                        alignment: Alignment(horizontalAlign, verticalAlign),
                        child: SizedBox(
                          width: glassWidth,
                          child: Transform.rotate(
                            angle: rotation,
                            child: glassChild,
                          ),
                        ),
                      ),
                    ),
                  );
                },
              ),
            ),

          // 3. NAVIGATION
          if (screenWidth > 600)
            Positioned(
              top: 0,
              bottom: 0,
              right: 0,
              child: Container(
                width: 80,
                alignment: Alignment.center,
                child: CustomNavBar(
                  currentIndex: _currentNavIndex,
                  onHomeTap: () => _scrollTo(0),
                  onAboutTap: () => _scrollToSection(_aboutKey),
                  onProjectsTap: () => _scrollToSection(_projectKey),
                  onSkillsTap: () => _scrollToSkills(screenHeight),
                  onExperienceTap: () => _scrollToSection(_experienceKey),
                  onGalleryTap: () => _scrollToSection(_galleryKey),
                  onContactTap: () => _scrollToSection(_contactKey),
                ),
              ),
            ),
        ],
      ),
    );
  }
}

// ─── PROJECT SECTION DELEGATE ───────────────────────────────────────────────

class HeroSpecsImage extends StatelessWidget {
  const HeroSpecsImage({super.key});
  @override
  Widget build(BuildContext context) {
    return Image.asset(
      'assets/images/glass.png',
      fit: BoxFit.contain,
      errorBuilder: (c, e, s) =>
          const Icon(Icons.remove_red_eye, size: 100, color: AppColors.orange),
    );
  }
}