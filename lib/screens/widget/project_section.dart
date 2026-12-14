// screens/widget/project_section.dart
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter/scheduler.dart';
import 'dart:math' as math;
import 'dart:ui' as ui;
import 'premium_project_card.dart';
import 'skills_popup_content.dart';
import '../../utils/color.dart';

class ProjectSection extends StatefulWidget {
  final double screenHeight;
  final double screenWidth;
  final ScrollController scrollController;

  const ProjectSection({
    super.key,
    required this.screenHeight,
    required this.screenWidth,
    required this.scrollController,
  });

  @override
  State<ProjectSection> createState() => _ProjectSectionState();
}

class _ProjectSectionState extends State<ProjectSection>
    with TickerProviderStateMixin {
  int selectedCategoryIndex = 0; // 0: UI/UX (8), 1: Software (7), 2: Hardware (11)
  late AnimationController _slideTransitionController;
  late Animation<double> _slideAnimation;

  /// Ring spin position 0..1, ticked at ~20Hz and paused while scrolling.
  /// A 60fps AnimationController doubles the rebuild cost for a ring this
  /// slow — 20fps cuts spin work by two thirds with no visible difference
  /// on a 28s rotation.
  final ValueNotifier<double> _spin = ValueNotifier<double>(0);
  late Ticker _spinTicker;
  int _lastSpinMs = 0;

  int _previousCategoryIndex = 0;

  bool _precacheDone = false;

  /// Which ring card (0..7) is hovered, or -1. Shared by every slice of a
  /// card so the whole curved card highlights together.
  final ValueNotifier<int> _hoveredCard = ValueNotifier<int>(-1);

  @override
  void initState() {
    super.initState();
    // Ticker-driven spin, quantized to ~30fps (see _onSpinTick).
    _spinTicker = createTicker(_onSpinTick)..start();

    // Controller to manage left/right slide entry & exit when category changes
    _slideTransitionController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 600),
    );

    _slideAnimation = CurvedAnimation(
      parent: _slideTransitionController,
      curve: Curves.easeInOutCubic,
    );

    // Start fully transitioned in
    _slideTransitionController.value = 1.0;
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    // Decode the big background images once, up front — otherwise the first
    // scroll into this section hitches on image decoding.
    if (!_precacheDone) {
      _precacheDone = true;
      precacheImage(
        const AssetImage('assets/images/black leather.jpg'),
        context,
      );
      precacheImage(const AssetImage('assets/images/4.png'), context);
    }
  }

  /// Advances [_spin] at most every 50ms (~20fps). One full turn per 28s.
  /// Skipped while the user is scrolling: scroll events already rebuild the
  /// ring every frame, so ticking on top doubles the per-frame cost and
  /// starves the scroll thread. The value derives from wall-clock time, so
  /// the spin resumes with no jump when scrolling stops.
  void _onSpinTick(Duration elapsed) {
    final int ms = elapsed.inMilliseconds;
    if (ms - _lastSpinMs < 50) return;
    _lastSpinMs = ms;
    final sc = widget.scrollController;
    if (sc.hasClients) {
      try {
        if (sc.position.isScrollingNotifier.value) return;
      } catch (_) {
        // Position not attached yet — fall through and spin.
      }
    }
    _spin.value = (ms / 28000.0) % 1.0;
  }

  @override
  void dispose() {
    _spinTicker.dispose();
    _spin.dispose();
    _slideTransitionController.dispose();
    _hoveredCard.dispose();
    super.dispose();
  }

  void _handleCategoryChange(int newIndex) {
    if (newIndex != selectedCategoryIndex) {
      setState(() {
        _previousCategoryIndex = selectedCategoryIndex;
        selectedCategoryIndex = newIndex;
      });
      // Trigger slide transition animation
      _slideTransitionController.forward(from: 0.0);
    }
  }

  @override
  Widget build(BuildContext context) {
    return SliverPersistentHeader(
      pinned: true,
      delegate: ProjectSectionDelegate(
        screenHeight: widget.screenHeight,
        screenWidth: widget.screenWidth,
        scrollController: widget.scrollController,
        selectedCategoryIndex: selectedCategoryIndex,
        previousCategoryIndex: _previousCategoryIndex,
        loopAnimation: _spin,
        slideAnimation: _slideAnimation,
        hoveredCard: _hoveredCard,
        onCategoryChanged: _handleCategoryChange,
      ),
    );
  }
}

class ProjectSectionDelegate extends SliverPersistentHeaderDelegate {
  final double screenHeight;
  final double screenWidth;
  final ScrollController scrollController;
  final int selectedCategoryIndex;
  final int previousCategoryIndex;
  // ValueListenable driven at ~30Hz (not a 60fps AnimationController).
  final ValueListenable<double> loopAnimation;
  final Animation<double> slideAnimation;
  final ValueNotifier<int> hoveredCard;
  final ValueChanged<int> onCategoryChanged;

  ProjectSectionDelegate({
    required this.screenHeight,
    required this.screenWidth,
    required this.scrollController,
    required this.selectedCategoryIndex,
    required this.previousCategoryIndex,
    required this.loopAnimation,
    required this.slideAnimation,
    required this.hoveredCard,
    required this.onCategoryChanged,
  });

  // ─── Ring settings ─────────────────────────────────────────────────────────
  // Card count comes from ProjectData.countFor(category): 8 UI/UX,
  // 7 software, 11 hardware — the ring adapts its radius/scale to the count.
  // Fewer slices = far less work per frame (was 12, then 6/4). Each slice
  // repaints a full card face, so 5/3 cuts slice paints ~20% — still smooth
  // because the ring spins slowly.
  static int _slicesFor(bool isMobile) => isMobile ? 3 : 5;
  // Buckets a 0..1 scroll progress into fine steps. Consecutive scroll
  // frames usually land in the same bucket → identical layout values →
  // raster-cache hit instead of a repaint — while the motion still looks
  // continuous. Used for the ambient background/strip animations.
  static double _q(double v) => (v * 48.0).round() / 48.0;
  static const double _tilt = 0.35; // radians; front of ring dips toward you

  @override
  Widget build(
    BuildContext context,
    double shrinkOffset,
    bool overlapsContent,
  ) {
    final int activeCount = ProjectData.countFor(selectedCategoryIndex);
    final int previousCount = ProjectData.countFor(previousCategoryIndex);

    // Built once per delegate build and re-used by every slice of a card.
    // NOTE: no per-card RepaintBoundary here — each face is painted once per
    // slice anyway, so extra boundaries only added layer overhead. The whole
    // ring has a single RepaintBoundary in _buildCardsContainer.
    final List<Widget> activeCards = List.generate(
      activeCount,
      (index) => _RingCardFace(
        index: index,
        ringId: index,
        categoryIndex: selectedCategoryIndex,
        hoveredCard: hoveredCard,
      ),
    );

    final List<Widget> previousCards = List.generate(
      previousCount,
      (index) => _RingCardFace(
        index: index,
        ringId: index,
        categoryIndex: previousCategoryIndex,
        hoveredCard: hoveredCard,
      ),
    );

    // Split builders: the outer one reacts ONLY to scroll / category-slide,
    // so background / title / menu / popup don't repaint on every spin tick.
    // The inner one reacts ONLY to the loop spin and repaints just the ring.
    // This is the main scroll-jank fix: previously everything rebuilt 60x/sec.
    return AnimatedBuilder(
      animation: Listenable.merge([scrollController, slideAnimation]),
      builder: (context, child) {
        double offset = scrollController.hasClients
            ? scrollController.offset
            : 0.0;
        final bool isMobile = screenWidth <= 800;

        double startAt = screenHeight * 2;

        double progress = ((offset - startAt) / screenHeight).clamp(0.0, 4.5);
        double bgShiftProgress = ((progress - 0.5) / 0.4).clamp(0.0, 1.0);
        double stripSlideProgress = ((progress - 0.7) / 0.4).clamp(0.0, 1.0);
        double rawDrop = ((progress - 0.5) / 0.3).clamp(0.0, 1.0);
        double rawSplit = ((progress - 1.1) / 0.4).clamp(0.0, 1.0);
        double growProgress = ((progress - 2.5) / 1.0).clamp(0.0, 1.0);
        double slideUpProgress = ((progress - 3.5) / 1.0).clamp(0.0, 1.0);

        double titleXOffset = ui.lerpDouble(
          (screenWidth / 2) - 150,
          60.0,
          Curves.easeInOutCubic.transform(rawSplit),
        )!;
        double titleOpacity = ui.lerpDouble(
          1.0,
          0.0,
          (growProgress - 0.8).clamp(0.0, 1.0) / 0.2,
        )!;
        double finalYOffset =
            ui.lerpDouble(
              screenHeight,
              0,
              Curves.fastOutSlowIn.transform(growProgress),
            )! +
            (-screenHeight * slideUpProgress);
        double currentWidth = ui.lerpDouble(
          screenWidth * 1,
          screenWidth,
          growProgress,
        )!;
        double currentRadius = ui.lerpDouble(40.0, 0.0, growProgress)!;
        double cardOpacity = (1.0 - growProgress).clamp(0.0, 1.0);
        double dropStartY = -screenHeight * 0.35;

        // Rectangle/Menu opacity: always visible until the skills popup covers it
        double rectOpacity = 1.0;
        if (growProgress > 0.3) {
          rectOpacity = (1.0 - ((growProgress - 0.3) / 0.3).clamp(0.0, 1.0));
        }

        double slideValue = slideAnimation.value;
        double outgoingXShift = -screenWidth * slideValue;
        double incomingXShift = screenWidth * (1.0 - slideValue);

        // Scroll-only glow behind the ring (no per-spin repaint).
        final double sForGlow = Curves.easeInOutCubic.transform(rawSplit);
        final bool showRing =
            cardOpacity > 0.01 && rawDrop > 0 && slideUpProgress < 1.0;

        return IgnorePointer(
          ignoring: slideUpProgress >= 1.0,
          child: Container(
            height: screenHeight,
            color: AppColors.black.withOpacity(
              (1.0 - slideUpProgress).clamp(0.0, 1.0),
            ),
            child: Stack(
              alignment: Alignment.center,
              children: [
                // 1. Background Layer (scroll-driven only, cached)
                if (cardOpacity > 0.01)
                  _buildBackgroundLayer(
                    cardOpacity: cardOpacity,
                    bgShiftProgress: bgShiftProgress,
                    stripSlideProgress: stripSlideProgress,
                    screenWidth: screenWidth,
                    isMobile: isMobile,
                  ),

                // 2. Title
                if (titleOpacity > 0.01)
                  _buildTitle(
                    titleXOffset: titleXOffset,
                    titleOpacity: titleOpacity,
                    isMobile: isMobile,
                  ),

                // 3. Scroll-driven glow — kept OUTSIDE the spin builder: it
                // depends on scroll only, so rebuilding it on every spin
                // tick was pure waste.
                if (showRing && sForGlow > 0.02)
                  _buildRingGlow(s: sForGlow, isMobile: isMobile),

                // 4. Ring layers — spin-driven only.
                if (showRing)
                  AnimatedBuilder(
                    animation: loopAnimation,
                    builder: (context, _) {
                      // Carousel spin: loopAnimation (0..1) -> one full turn.
                      final double spinAngle =
                          loopAnimation.value * math.pi * 2;

                      Widget buildRingLayer(
                        List<Widget> cards,
                        double xShift,
                        double layerOpacity,
                      ) {
                        if (layerOpacity <= 0.01) {
                          return const SizedBox.shrink();
                        }
                        final Widget ring = _buildCardsContainer(
                          cardOpacity: cardOpacity * layerOpacity,
                          rawSplit: rawSplit,
                          rawDrop: rawDrop,
                          dropStartY: dropStartY,
                          spinAngle: spinAngle,
                          isMobile: isMobile,
                          cachedCards: cards,
                          cardCount: cards.length,
                        );
                        if (xShift == 0 && layerOpacity >= 0.999) return ring;
                        return Transform.translate(
                          offset: Offset(xShift, 0),
                          child: layerOpacity >= 0.999
                              ? ring
                              : Opacity(opacity: layerOpacity, child: ring),
                        );
                      }

                      if (slideValue < 1.0) {
                        return Stack(
                          alignment: Alignment.center,
                          children: [
                            buildRingLayer(
                              previousCards,
                              outgoingXShift,
                              (1.0 - slideValue).clamp(0.0, 1.0),
                            ),
                            buildRingLayer(
                              activeCards,
                              incomingXShift,
                              slideValue.clamp(0.0, 1.0),
                            ),
                          ],
                        );
                      }
                      return buildRingLayer(activeCards, 0, 1.0);
                    },
                  ),

                // 5. Permanent Project Rectangles Menu (Always on screen)
                if (rectOpacity > 0.01)
                  _buildProjectRectangles(
                    rectOpacity: rectOpacity,
                    screenWidth: screenWidth,
                    isMobile: isMobile,
                  ),

                // 6. Skills Popup
                if (growProgress > 0)
                  _buildSkillsPopup(
                    growProgress: growProgress,
                    slideUpProgress: slideUpProgress,
                    finalYOffset: finalYOffset,
                    currentWidth: currentWidth,
                    currentRadius: currentRadius,
                    screenHeight: screenHeight,
                  ),
              ],
            ),
          ),
        );
      },
    );
  }

  // ─── Background Layer ──────────────────────────────────────────────────────
  // Original entrance animation restored: the leather shifts right while the
  // face strip slides in from the left. Progress is quantized (_q) so most
  // scroll frames reuse the cached raster instead of repainting the images.
  Widget _buildBackgroundLayer({
    required double cardOpacity,
    required double bgShiftProgress,
    required double stripSlideProgress,
    required double screenWidth,
    required bool isMobile,
  }) {
    final double o = (cardOpacity * 0.7).clamp(0.0, 1.0);
    if (o <= 0.01) return const SizedBox.shrink();
    final double widthFactor = ui.lerpDouble(
      1.0,
      0.88,
      Curves.easeInOut.transform(_q(bgShiftProgress)),
    )!;
    final double stripLeft = ui.lerpDouble(
      -screenWidth * 0.12,
      0,
      Curves.easeOutCubic.transform(_q(stripSlideProgress)),
    )!;
    final Widget layer = Stack(
      children: [
        Align(
          alignment: Alignment.centerRight,
          child: FractionallySizedBox(
            widthFactor: widthFactor,
            heightFactor: 1.0,
            child: Image.asset(
              'assets/images/black leather.jpg',
              fit: BoxFit.cover,
              filterQuality: FilterQuality.low,
              gaplessPlayback: true,
              excludeFromSemantics: true,
            ),
          ),
        ),
        Positioned(
          left: stripLeft,
          top: 0,
          bottom: 0,
          width: screenWidth * 0.12,
          child: isMobile
              ? Container(color: AppColors.orange)
              : RepaintBoundary(
                  child: ColorFiltered(
                    colorFilter: const ColorFilter.matrix(<double>[
                      0.299,
                      0.587,
                      0.114,
                      0,
                      0,
                      0.299,
                      0.587,
                      0.114,
                      0,
                      0,
                      0.299,
                      0.587,
                      0.114,
                      0,
                      0,
                      0,
                      0,
                      0,
                      1,
                      0,
                    ]),
                    child: Image.asset(
                      'assets/images/4.png',
                      fit: BoxFit.cover,
                      filterQuality: FilterQuality.low,
                      gaplessPlayback: true,
                      excludeFromSemantics: true,
                    ),
                  ),
                ),
        ),
      ],
    );
    return Positioned.fill(
      child: RepaintBoundary(
        child: o >= 0.999 ? layer : Opacity(opacity: o, child: layer),
      ),
    );
  }

  // ─── Project Rectangles Menu ───────────────────────────────────────────────
  Widget _buildProjectRectangles({
    required double rectOpacity,
    required double screenWidth,
    required bool isMobile,
  }) {
    final labels = ProjectData.categoryLabels;

    // Mobile: compact buttons in a row along the bottom
    if (isMobile) {
      final w = (screenWidth - 32 - 24) / labels.length;
      return Positioned(
        left: 16,
        right: 16,
        bottom: 28,
        child: Opacity(
          opacity: rectOpacity,
          child: Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: List.generate(labels.length, (index) {
              return _ProjectRectangleCard(
                width: w,
                height: 56,
                fontSize: 8,
                letterSpacing: 1,
                label: labels[index],
                categoryIndex: index,
                isSelected: selectedCategoryIndex == index,
                onTap: () => onCategoryChanged(index),
              );
            }),
          ),
        ),
      );
    }

    // Desktop: vertical column on the right
    return Positioned(
      right: 40,
      top: 0,
      bottom: 0,
      child: Opacity(
        opacity: rectOpacity,
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: List.generate(labels.length, (index) {
            return Padding(
              padding: EdgeInsets.only(
                bottom: index == labels.length - 1 ? 0 : 14,
              ),
              child: _ProjectRectangleCard(
                width: 280,
                height: 100,
                fontSize: 13,
                label: labels[index],
                categoryIndex: index,
                isSelected: selectedCategoryIndex == index,
                onTap: () => onCategoryChanged(index),
              ),
            );
          }),
        ),
      ),
    );
  }

  // ─── Title ──────────────────────────────────────────────────────────────────
  Widget _buildTitle({
    required double titleXOffset,
    required double titleOpacity,
    required bool isMobile,
  }) {
    if (isMobile) {
      return Positioned(
        top: 64,
        left: 0,
        right: 0,
        child: Opacity(
          opacity: titleOpacity,
          child: const Text(
            "PROJECTS",
            textAlign: TextAlign.center,
            style: TextStyle(
              fontSize: 34,
              fontFamily: 'selznick',
              fontWeight: FontWeight.normal,
              color: AppColors.white,
              letterSpacing: 6,
            ),
          ),
        ),
      );
    }

    return Positioned(
      top: 50,
      right: titleXOffset,
      child: Opacity(
        opacity: titleOpacity,
        child: const Text(
          "PROJECTS",
          style: TextStyle(
            fontSize: 64,
            fontFamily: 'selznick',
            fontWeight: FontWeight.normal,
            color: AppColors.white,
            letterSpacing: 10,
          ),
        ),
      ),
    );
  }

  // ─── 3D CURVED CARD RING ───────────────────────────────────────────────────
  // Scroll-driven intro:
  //   1. rawDrop  – the cards arrive as ONE flat stack in the centre.
  //   2. rawSplit – the stack fans out around a circle while every card bends
  //                 from flat into a curved panel, until the ring closes
  //                 edge to edge (no gaps).
  //   3. the closed ring keeps rotating.
  // Each curved card is drawn as thin vertical slices placed along an arc.
  Widget _buildCardsContainer({
    required double cardOpacity,
    required double rawSplit,
    required double rawDrop,
    required double dropStartY,
    required double spinAngle,
    required bool isMobile,
    required List<Widget> cachedCards,
    required int cardCount,
  }) {
    final double dropEase = Curves.easeOutCubic.transform(rawDrop);

    // s: 0 = one flat stack, 1 = finished circle.
    final double s = Curves.easeInOutCubic.transform(rawSplit);
    // Cards start bending a little after they start moving.
    final double bend = Curves.easeInOut.transform(
      ((s - 0.25) / 0.75).clamp(0.0, 1.0),
    );

    // Must match the size the lightweight ring card draws itself at.
    final double cardW = isMobile ? 168 : 300;
    final double cardH = isMobile ? 108 : 190;

    // Fewer slices on mobile — the biggest single perf win (was 12 always).
    final int k = _slicesFor(isMobile);
    final double cardAngle = 2 * math.pi / cardCount;

    // Radius at which the curved cards meet edge to edge.
    final double fullRadius = cardW * cardCount / (2 * math.pi);

    // Ring size adapts to the screen so it stays centred and clear of the
    // category buttons on the right.
    final double cardScale = isMobile
        ? (screenWidth * 0.78 / (2 * fullRadius)).clamp(0.4, 0.9)
        : (math.min(screenWidth * 0.42, screenHeight * 0.85) / (2 * fullRadius))
              .clamp(0.5, 1.0);

    final double perspective = 0.2 / (fullRadius * cardScale);
    final double tilt = _tilt * s;
    final double ringRadius = fullRadius * s;
    final double curvature = bend / fullRadius; // 0 = flat card

    // Each slice shows one vertical strip of the card; a tiny overlap hides
    // hairline seams between strips.
    final double step = cardW / k;
    final double sliceW = step * 1.02;
    final double denom = k - 1.02;

    final slices = <_RingSlice>[];
    for (var i = 0; i < cardCount; i++) {
      // Spread + spin both start from zero, so the stack is perfectly still
      // and facing you until it opens.
      final double cardTheta = (i * cardAngle + spinAngle) * s;
      final bool away = math.cos(cardTheta) < 0; // card is on the far side
      // Keeps the deck order (card 1 on top) while stacked.
      final double stackZ = (1 - s) * i * 3.0;

      for (var j = 0; j < k; j++) {
        // Distance of this strip from the card's centre, along the card.
        final double arc = (j + 0.5 - k / 2) * step;

        double beta = 0; // how far this strip has turned around the arc
        double lx = arc; // strip position inside the card's own frame
        double lz = 0;
        if (curvature > 1e-6) {
          beta = arc * curvature;
          lx = math.sin(beta) / curvature;
          lz = (1 - math.cos(beta)) / curvature; // bends toward ring centre
        }

        final Matrix4 m = Matrix4.identity()
          ..setEntry(3, 2, perspective)
          ..rotateX(tilt)
          ..scale(cardScale)
          ..rotateY(-cardTheta) // face outward
          ..translate(0.0, 0.0, -ringRadius + stackZ) // card centre on ring
          ..translate(lx, 0.0, lz) // strip along the bent card
          ..rotateY(-beta)
          ..rotateY(away ? math.pi : 0.0); // keep far-side text readable

        slices.add(
          _RingSlice(
            card: i,
            // Seen from behind, the strip order along the arc is reversed.
            contentIndex: away ? k - 1 - j : j,
            matrix: m,
            depth: m.getTranslation().z, // bigger = farther from you
          ),
        );
      }
    }

    // Paint far slices first, near slices last.
    slices.sort((a, b) => b.depth.compareTo(a.depth));

    Widget sliceWidget(_RingSlice sl) {
      return Transform(
        transform: sl.matrix,
        alignment: Alignment.center,
        // No per-slice dimming: every ColorFiltered/Opacity wrapper
        // is a saveLayer, and with ~40 slices that killed scrolling.
        // Back cards stay full-bright (more readable, much faster).
        child: SizedBox(
          width: sliceW,
          height: cardH,
          child: ClipRect(
            child: OverflowBox(
              alignment: Alignment(2 * sl.contentIndex / denom - 1, 0),
              minWidth: cardW,
              maxWidth: cardW,
              minHeight: cardH,
              maxHeight: cardH,
              child: cachedCards[sl.card],
            ),
          ),
        ),
      );
    }

    // The big radial glow lives in a scroll-only layer (_buildRingGlow), so
    // it isn't rebuilt by the spin ticker. The ring itself is isolated in a
    // RepaintBoundary so the spin doesn't repaint the bg.
    final Widget ringStack = SizedBox.expand(
      child: Stack(
        alignment: Alignment.center,
        clipBehavior: Clip.none,
        children: [for (final sl in slices) sliceWidget(sl)],
      ),
    );

    final Widget centered = Transform.translate(
      // Centred on screen.
      offset: Offset(0, (isMobile ? -30 : -20) + (1 - dropEase) * dropStartY),
      child: Transform.scale(
        scale: 0.85 + 0.15 * dropEase,
        child: RepaintBoundary(child: ringStack),
      ),
    );

    final double o = (cardOpacity * dropEase).clamp(0.0, 1.0);
    if (o <= 0.01) return const SizedBox.shrink();
    if (o >= 0.999) return centered;
    return Opacity(opacity: o, child: centered);
  }

  /// Scroll-driven glow behind the ring. Built by the OUTER (scroll-only)
  /// builder, so it repaints on scroll — not on every spin tick.
  Widget _buildRingGlow({required double s, required bool isMobile}) {
    final double cardW = isMobile ? 168 : 300;
    final double fullRadius =
        cardW * ProjectData.countFor(selectedCategoryIndex) / (2 * math.pi);
    final double cardScale = isMobile
        ? (screenWidth * 0.78 / (2 * fullRadius)).clamp(0.4, 0.9)
        : (math.min(screenWidth * 0.42, screenHeight * 0.85) / (2 * fullRadius))
              .clamp(0.5, 1.0);
    final double glowSize = fullRadius * cardScale * 2.6;
    return RepaintBoundary(
      child: IgnorePointer(
        child: Opacity(
          opacity: _q(s.clamp(0.0, 1.0)),
          child: Transform.translate(
            offset: Offset(0, glowSize * 0.06),
            child: Transform(
              alignment: Alignment.center,
              transform: Matrix4.diagonal3Values(1.0, 0.5, 1.0),
              child: Container(
                width: glowSize,
                height: glowSize,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  gradient: RadialGradient(
                    colors: [
                      AppColors.orange.withOpacity(0.20),
                      AppColors.orange.withOpacity(0.06),
                      AppColors.transparent,
                    ],
                    stops: const [0.0, 0.55, 1.0],
                  ),
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }

  // ─── Skills Popup ──────────────────────────────────────────────────────────
  Widget _buildSkillsPopup({
    required double growProgress,
    required double slideUpProgress,
    required double finalYOffset,
    required double currentWidth,
    required double currentRadius,
    required double screenHeight,
  }) {
    return Transform.translate(
      offset: Offset(0, finalYOffset),
      child: Container(
        width: currentWidth,
        height: screenHeight,
        decoration: BoxDecoration(
          color: AppColors.orange,
          borderRadius: BorderRadius.circular(currentRadius),
        ),
        child: ClipRRect(
          borderRadius: BorderRadius.circular(currentRadius),
          child: SkillsPopupContent(progress: growProgress),
        ),
      ),
    );
  }

  @override
  double get maxExtent => screenHeight;
  @override
  double get minExtent => screenHeight;
  @override
  bool shouldRebuild(covariant ProjectSectionDelegate oldDelegate) {
    return oldDelegate.selectedCategoryIndex != selectedCategoryIndex ||
        oldDelegate.previousCategoryIndex != previousCategoryIndex ||
        oldDelegate.screenWidth != screenWidth ||
        oldDelegate.screenHeight != screenHeight ||
        oldDelegate.hoveredCard != hoveredCard ||
        oldDelegate.slideAnimation.value != slideAnimation.value;
  }
}

// ─── One vertical strip of a curved ring card ────────────────────────────────
class _RingSlice {
  final int card; // which ring card (0..7)
  final int contentIndex; // which vertical strip of the card to show
  final Matrix4 matrix;
  final double depth; // distance from the viewer (bigger = farther)

  const _RingSlice({
    required this.card,
    required this.contentIndex,
    required this.matrix,
    required this.depth,
  });
}

// ─── Card used inside the ring ───────────────────────────────────────────────
// LIGHTWEIGHT face: the old version embedded a full PremiumProjectCard
// (double ClipPath, 3 gradients, glass sheens, shadows, AnimatedContainer)
// and it was painted ~40-90x per frame — the main source of lag.
// This version is one Container + one border + plain Texts: same layout,
// same tap targets, ~5x cheaper to paint. Hover is still shared through
// [hoveredCard] so the whole curved card highlights together.
class _RingCardFace extends StatelessWidget {
  final int index;
  final int ringId;
  final int categoryIndex;
  final ValueNotifier<int> hoveredCard;

  const _RingCardFace({
    required this.index,
    required this.ringId,
    required this.categoryIndex,
    required this.hoveredCard,
  });

  static const Color _orange = AppColors.orange;

  Color _bg() {
    switch (categoryIndex) {
      case 1: // SOFTWARE
        return _orange;
      case 2: // HARDWARE
        return AppColors.white;
      default: // UI/UX
        return AppColors.black;
    }
  }

  Color _border() {
    switch (categoryIndex) {
      case 1:
        return AppColors.white;
      case 2:
        return _orange;
      default:
        return AppColors.white;
    }
  }

  Color _text() {
    switch (categoryIndex) {
      case 1:
      case 2:
        return AppColors.black;
      default:
        return _orange;
    }
  }

  @override
  Widget build(BuildContext context) {
    final bool isMobile = MediaQuery.of(context).size.width <= 800;
    final double cardWidth = isMobile ? 168 : 300;
    final double cardHeight = isMobile ? 108 : 190;
    final double titleFontSize = isMobile ? 17 : 26;
    final String title = ProjectData.title(categoryIndex, index);
    final String number = (index + 1).toString().padLeft(2, '0');
    final Color bg = _bg();
    final Color text = _text();

    return MouseRegion(
      cursor: SystemMouseCursors.click,
      onEnter: (_) => hoveredCard.value = ringId,
      onExit: (_) {
        if (hoveredCard.value == ringId) hoveredCard.value = -1;
      },
      child: GestureDetector(
        behavior: HitTestBehavior.opaque,
        onTap: () =>
            openProjectDetail(context, category: categoryIndex, index: index),
        child: ValueListenableBuilder<int>(
          valueListenable: hoveredCard,
          builder: (context, hovered, _) {
            // Hover = orange border only. No BoxShadow/gradient swap here:
            // shadows on ~40 slices/frame were a major jank source.
            final bool isHovered = hovered == ringId;
            return Container(
              width: cardWidth,
              height: cardHeight,
              decoration: BoxDecoration(
                color: bg,
                border: Border.all(
                  color: isHovered ? _orange : _border(),
                  width: isMobile ? 6 : 10,
                ),
                borderRadius: BorderRadius.circular(isMobile ? 14 : 20),
              ),
              padding: EdgeInsets.fromLTRB(
                isMobile ? 10 : 16,
                isMobile ? 8 : 12,
                isMobile ? 10 : 16,
                isMobile ? 8 : 12,
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Text(
                        number,
                        style: TextStyle(
                          fontFamily: 'selznick',
                          fontSize: isMobile ? 12 : 15,
                          fontWeight: FontWeight.normal,
                          letterSpacing: 2,
                          color: text.withOpacity(0.55),
                        ),
                      ),
                      const Spacer(),
                      Container(
                        width: isMobile ? 7 : 9,
                        height: isMobile ? 7 : 9,
                        decoration: BoxDecoration(
                          shape: BoxShape.circle,
                          color: isHovered ? _orange : text.withOpacity(0.5),
                        ),
                      ),
                    ],
                  ),
                  Expanded(
                    child: Center(
                      child: Text(
                        title,
                        textAlign: TextAlign.center,
                        maxLines: 2,
                        overflow: TextOverflow.ellipsis,
                        style: TextStyle(
                          fontFamily: 'Yellowtail',
                          fontSize: titleFontSize,
                          fontWeight: FontWeight.normal,
                          letterSpacing: 0.5,
                          color: text,
                          height: 1.15,
                        ),
                      ),
                    ),
                  ),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.end,
                    children: [
                      Text(
                        'OPEN',
                        style: TextStyle(
                          fontFamily: 'League Spartan',
                          fontSize: isMobile ? 8 : 10,
                          fontWeight: FontWeight.w800,
                          letterSpacing: 3,
                          color: text.withOpacity(isHovered ? 0.9 : 0.45),
                        ),
                      ),
                      const SizedBox(width: 5),
                      Icon(
                        Icons.arrow_outward,
                        size: isMobile ? 10 : 12,
                        color: text.withOpacity(isHovered ? 0.9 : 0.45),
                      ),
                    ],
                  ),
                ],
              ),
            );
          },
        ),
      ),
    );
  }
}

// ─── Dedicated Stateful Widget for Menu Cards ─────────────────────────────────
class _ProjectRectangleCard extends StatefulWidget {
  final double width;
  final double height;
  final String label;
  final int categoryIndex;
  final bool isSelected;
  final VoidCallback onTap;
  final double fontSize;
  final double letterSpacing;

  const _ProjectRectangleCard({
    required this.width,
    required this.height,
    required this.label,
    required this.categoryIndex,
    required this.isSelected,
    required this.onTap,
    this.fontSize = 16,
    this.letterSpacing = 2.5,
  });

  @override
  State<_ProjectRectangleCard> createState() => _ProjectRectangleCardState();
}

class _ProjectRectangleCardState extends State<_ProjectRectangleCard> {
  bool isHovered = false;

  @override
  Widget build(BuildContext context) {
    Color bgColor;
    Color textColor;

    if (widget.isSelected) {
      bgColor = AppColors.white;
      textColor = AppColors.black;
    } else if (isHovered) {
      bgColor = AppColors.orange;
      textColor = AppColors.white;
    } else {
      bgColor = AppColors.black;
      textColor = AppColors.white;
    }

    return MouseRegion(
      cursor: SystemMouseCursors.click,
      onEnter: (_) => setState(() => isHovered = true),
      onExit: (_) => setState(() => isHovered = false),
      child: GestureDetector(
        onTap: widget.onTap,
        child: Transform(
          transform: Matrix4.skewX(-0.3),
          alignment: Alignment.center,
          child: AnimatedContainer(
            duration: const Duration(milliseconds: 200),
            width: widget.width,
            height: widget.height,
            decoration: BoxDecoration(
              color: bgColor,
              borderRadius: BorderRadius.circular(0),
              boxShadow: widget.isSelected
                  ? [
                      BoxShadow(
                        color: AppColors.white.withOpacity(0.3),
                        blurRadius: 12,
                        spreadRadius: 1,
                      ),
                    ]
                  : [],
            ),
            child: Center(
              child: Transform(
                transform: Matrix4.skewX(0.3),
                alignment: Alignment.center,
                child: Text(
                  widget.label,
                  textAlign: TextAlign.center,
                  style: TextStyle(
                    fontFamily: 'selznick',
                    color: textColor,
                    fontSize: widget.fontSize,
                    fontWeight: FontWeight.normal,
                    letterSpacing: widget.letterSpacing,
                  ),
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
