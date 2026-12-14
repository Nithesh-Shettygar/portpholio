import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'interactive_tilt.dart';
import 'scroll_reveal.dart';
import '../../utils/color.dart';

// ─── Data ───────────────────────────────────────────────────────────────────

const List<String> kTitles = [
  'SIH Internal Hackathon Winners 2026',
  'Kalasiri State Level Variety Show - 2nd Runner Up',
  'Kalasiri Drawing Competition - Runner Up',
  'Best Achiever - College Day 2024',
  'Hack Summit Hackathon 2nd Runner Up - PA College Mangalore 2025',
  'Smart India Hackathon 2025 Finalist - Ahmedabad, Gujarat',
  'IBM ICE Hackathon Participant - Auro University, Surat 2026',
  'National Level IBM ICE Hackathon Runner Up - GLA University UP',
  'Digital Poster Making Runner Up - Vivekananda College Puttur 2025',
  'SIH Internal Hackathon 2nd Runner Up 2025',
  'Ardour Newsletter Secretary 2024-25 - YIASCM',
  'Digital Campus Hack Sprint Winners - Google Cloud x YSET x Yenepoya University',
  'Joshiyana 15.0 Digital Art Winner 2026 - SJEC Vamanjoor',
];

// Titles pinned to filenames so adding/removing photos never shifts captions.
const Map<String, String> kGalleryTitles = {
  '001.jpg': 'SIH Internal Hackathon Winners 2026',
  '003.jpg': 'Kalasiri State Level Variety Show - 2nd Runner Up',
  '004.jpg': 'Kalasiri Drawing Competition - Runner Up',
  '005.jpg': 'Best Achiever - College Day 2024',
  '006.jpg': 'Hack Summit Hackathon 2nd Runner Up - PA College Mangalore 2025',
  '007.jpg': 'Smart India Hackathon 2025 Finalist - Ahmedabad, Gujarat',
  '008.jpg': 'IBM ICE Hackathon Participant - Auro University, Surat 2026',
  '009.jpg': 'National Level IBM ICE Hackathon Runner Up - GLA University UP',
  '010.jpg': 'Digital Poster Making Runner Up - Vivekananda College Puttur 2025',
  '011.jpg': 'SIH Internal Hackathon 2nd Runner Up 2025',
  '012.jpg': 'Ardour Newsletter Secretary 2024-25 - YIASCM',
  '021.jpg':
      'Digital Campus Hack Sprint Winners - Google Cloud x YSET x Yenepoya University',
  '022.jpg': 'Joshiyana 15.0 Digital Art Winner 2026 - SJEC Vamanjoor',
};

String _titleForFile(String assetPath, int index) {
  final file = assetPath.split('/').last;
  return kGalleryTitles[file] ??
      (index < kTitles.length ? kTitles[index] : 'Frame ${index + 1}');
}

// Unified Orange Accent
const Color kOrangeAccent = AppColors.orange;

// Gallery images are discovered at runtime from the bundled assets, so the
// section always shows exactly how many photos exist in assets/gallery/ —
// no hardcoded count, no extra empty frames.
List<Map<String, String>> _fallbackGalleryImages() {
  final files = kGalleryTitles.keys.toList()..sort();
  return List.generate(files.length, (i) {
    final path = 'assets/gallery/${files[i]}';
    return {
      'thumb': path,
      'full': path,
      'title': kGalleryTitles[files[i]]!,
      'index': i.toString(),
    };
  });
}

Future<List<Map<String, String>>> loadGalleryImages() async {
  try {
    final manifest = await AssetManifest.loadFromAssetBundle(rootBundle);
    final assets = manifest.listAssets();
    final gallery = assets
        .where(
          (p) =>
              p.startsWith('assets/gallery/') &&
              (p.endsWith('.jpg') ||
                  p.endsWith('.jpeg') ||
                  p.endsWith('.png') ||
                  p.endsWith('.webp')),
        )
        .toList()
      ..sort();
    if (gallery.isEmpty) return _fallbackGalleryImages();
    return List.generate(
      gallery.length,
      (i) => {
        'thumb': gallery[i],
        'full': gallery[i],
        'title': _titleForFile(gallery[i], i),
        'index': i.toString(),
      },
    );
  } catch (_) {
    return _fallbackGalleryImages();
  }
}

// ─── Gallery Section ────────────────────────────────────────────────────────

class GallerySection extends StatefulWidget {
  final double screenHeight;
  final double screenWidth;

  const GallerySection({
    super.key,
    required this.screenHeight,
    required this.screenWidth,
  });

  @override
  State<GallerySection> createState() => _GallerySectionState();
}

class _GallerySectionState extends State<GallerySection> {
  List<Map<String, String>> _images = [];
  bool _ready = false;

  @override
  void initState() {
    super.initState();
    _loadGallery();
  }

  Future<void> _loadGallery() async {
    final imgs = await loadGalleryImages();
    if (!mounted) return;
    setState(() {
      _images = imgs;
      _ready = true;
    });
  }

  void _openLightbox(BuildContext context, int index) {
    if (_images.isEmpty) return;
    final safeIndex = index % _images.length;
    Navigator.of(context).push(
      PageRouteBuilder(
        opaque: false,
        barrierColor: AppColors.black.withOpacity(0.95),
        transitionDuration: const Duration(milliseconds: 400),
        reverseTransitionDuration: const Duration(milliseconds: 300),
        pageBuilder: (_, anim, __) => FadeTransition(
          opacity: anim,
          child: LightboxScreen(images: _images, initialIndex: safeIndex),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    bool isMobile = widget.screenWidth <= 800;

    // Applying Selznick globally via Theme for this section
    return Theme(
      data: Theme.of(context).copyWith(
        textTheme: Theme.of(context).textTheme.apply(fontFamily: 'selznick'),
      ),
      child: Container(
        height: widget.screenHeight,
        color: AppColors.black,
        child: !_ready
            ? const Center(
                child: SizedBox(
                  width: 28,
                  height: 28,
                  child: CircularProgressIndicator(
                    strokeWidth: 2,
                    color: kOrangeAccent,
                  ),
                ),
              )
            : isMobile
            ? _buildMobileLayout(context)
            : _buildDesktopLayout(context),
      ),
    );
  }

  Widget _buildMobileLayout(BuildContext context) {
    return Column(
      children: [
        SizedBox(
          height: widget.screenHeight * 0.35,
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 30, vertical: 40),
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                RevealBox(
                  dy: 12,
                  child: Container(width: 30, height: 2, color: kOrangeAccent),
                ),
                const SizedBox(height: 15),
                const RevealText(
                  'GALLERY',
                  fit: true,
                  unit: RevealUnit.char,
                  stagger: Duration(milliseconds: 60),
                  style: TextStyle(
                    fontSize: 36,
                    fontWeight: FontWeight.normal,
                    color: AppColors.white,
                    fontFamily: 'selznick',
                  ),
                ),
                const SizedBox(height: 15),
                Flexible(
                  child: RevealText(
                    'Visual storytelling of awards and achievements through photography and design',
                    delay: const Duration(milliseconds: 250),
                    stagger: const Duration(milliseconds: 40),
                    style: TextStyle(
                      fontSize: 20,
                      color: AppColors.white.withOpacity(0.9),
                      height: 1.4,
                      fontFamily: 'Yellowtail',
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
        Expanded(
          child: Row(
            children: [
              Expanded(child: _buildColumn(0, false, 50000.0, context)),
              Expanded(child: _buildColumn(1, true, 50400.0, context)),
            ],
          ),
        ),
      ],
    );
  }

  Widget _buildDesktopLayout(BuildContext context) {
    return Row(
      children: [
        Expanded(
          flex: 4,
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 60),
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                RevealBox(
                  dy: 12,
                  child: Container(width: 40, height: 2, color: kOrangeAccent),
                ),
                const SizedBox(height: 40),
                ScrollParallax(
                  shift: 18,
                  child: const RevealText(
                    'Gallery',
                    fit: true,
                    unit: RevealUnit.char,
                    stagger: Duration(milliseconds: 70),
                    style: TextStyle(
                      fontSize: 100,
                      fontWeight: FontWeight.normal,
                      color: AppColors.white,
                      height: 0.95,
                      fontFamily: 'selznick',
                    ),
                  ),
                ),
                const SizedBox(height: 60),
                RevealText(
                  'A curated collection of awards and achievements, frames moving in a continuous loop. Explore the moments captured through the lens.',
                  delay: const Duration(milliseconds: 300),
                  stagger: const Duration(milliseconds: 28),
                  style: TextStyle(
                    fontSize: 22,
                    height: 1.5,
                    color: AppColors.white.withOpacity(0.9),
                    fontFamily: 'Yellowtail',
                  ),
                ),
              ],
            ),
          ),
        ),
        Expanded(
          flex: 6,
          child: Padding(
            padding: const EdgeInsets.only(right: 24, top: 24, bottom: 24),
            child: ClipRRect(
              borderRadius: BorderRadius.circular(24),
              child: Stack(
                children: [
                  Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Expanded(child: _buildColumn(0, false, 50000.0, context)),
                      const SizedBox(width: 16),
                      Expanded(child: _buildColumn(1, true, 50400.0, context)),
                      const SizedBox(width: 16),
                      Expanded(child: _buildColumn(2, false, 50800.0, context)),
                      const SizedBox(width: 16),
                      Expanded(child: _buildColumn(3, true, 51200.0, context)),
                    ],
                  ),
                  _buildGradientOverlay(
                    Alignment.topCenter,
                    Alignment.bottomCenter,
                  ),
                  _buildGradientOverlay(
                    Alignment.bottomCenter,
                    Alignment.topCenter,
                  ),
                ],
              ),
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildColumn(
    int colIdx,
    bool reverse,
    double offset,
    BuildContext context,
  ) {
    if (_images.isEmpty) return const SizedBox.shrink();
    return AutoScrollingGalleryColumn(
      images: _images,
      reverse: reverse,
      initialOffset: offset,
      onTap: (idx) => _openLightbox(context, idx),
    );
  }

  Widget _buildGradientOverlay(Alignment begin, Alignment end) {
    return Positioned(
      top: begin == Alignment.topCenter ? 0 : null,
      bottom: begin == Alignment.bottomCenter ? 0 : null,
      left: 0,
      right: 0,
      child: Container(
        height: 120,
        decoration: BoxDecoration(
          gradient: LinearGradient(
            begin: begin,
            end: end,
            colors: [
              AppColors.black,
              AppColors.black.withOpacity(0),
            ],
          ),
        ),
      ),
    );
  }
}

// ─── Infinite Auto-Scrolling Column ─────────────────────────────────────────

class AutoScrollingGalleryColumn extends StatefulWidget {
  final List<Map<String, String>> images;
  final bool reverse;
  final double initialOffset;
  final Function(int) onTap;

  const AutoScrollingGalleryColumn({
    super.key,
    required this.images,
    required this.reverse,
    required this.initialOffset,
    required this.onTap,
  });

  @override
  State<AutoScrollingGalleryColumn> createState() =>
      _AutoScrollingGalleryColumnState();
}

class _AutoScrollingGalleryColumnState extends State<AutoScrollingGalleryColumn>
    with SingleTickerProviderStateMixin {
  late ScrollController _scrollCtrl;
  late AnimationController _autoScrollAnim;
  late double _scrollOffset;

  @override
  void initState() {
    super.initState();
    _scrollOffset = widget.initialOffset;
    _scrollCtrl = ScrollController(initialScrollOffset: _scrollOffset);
    _autoScrollAnim =
        AnimationController(vsync: this, duration: const Duration(seconds: 1))
          ..addListener(() {
            if (!_scrollCtrl.hasClients) return;
            _scrollOffset += widget.reverse ? -1.0 : 1.0;
            _scrollCtrl.jumpTo(_scrollOffset);
          })
          ..repeat();
  }

  @override
  void dispose() {
    _autoScrollAnim.dispose();
    _scrollCtrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    if (widget.images.isEmpty) return const SizedBox.shrink();
    return ListView.builder(
      controller: _scrollCtrl,
      physics: const NeverScrollableScrollPhysics(),
      itemBuilder: (context, index) {
        final realIndex = index % widget.images.length;
        return GalleryItem(
          image: widget.images[realIndex],
          index: realIndex,
          onTap: () => widget.onTap(realIndex),
        );
      },
    );
  }
}

// ─── Gallery Item Frame ─────────────────────────────────────────────────────

class GalleryItem extends StatefulWidget {
  final Map<String, String> image;
  final int index;
  final VoidCallback onTap;

  const GalleryItem({
    super.key,
    required this.image,
    required this.index,
    required this.onTap,
  });

  @override
  State<GalleryItem> createState() => _GalleryItemState();
}

class _GalleryItemState extends State<GalleryItem> {
  bool _isHovered = false;

  @override
  Widget build(BuildContext context) {
    return MouseRegion(
      cursor: SystemMouseCursors.none, // custom thread cursor draws the ring
      onEnter: (_) => setState(() => _isHovered = true),
      onExit: (_) => setState(() => _isHovered = false),
      child: GestureDetector(
        onTap: widget.onTap,
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 12),
          child: AspectRatio(
            aspectRatio: 0.75,
            child: AnimatedContainer(
              duration: const Duration(milliseconds: 250),
              curve: Curves.easeOut,
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(20),
                border: Border.all(
                  color: _isHovered
                      ? kOrangeAccent
                      : AppColors.white.withOpacity(0.16),
                  width: _isHovered ? 2 : 1.5,
                ),
                boxShadow: [
                  BoxShadow(
                    color: AppColors.black.withOpacity(0.55),
                    blurRadius: 24,
                    offset: const Offset(0, 12),
                  ),
                  if (_isHovered)
                    BoxShadow(
                      color: kOrangeAccent.withOpacity(0.35),
                      blurRadius: 28,
                      spreadRadius: -6,
                      offset: const Offset(0, 8),
                    ),
                ],
              ),
              child: ClipRRect(
                borderRadius: BorderRadius.circular(18),
                child: Stack(
                  fit: StackFit.expand,
                  children: [
                    AnimatedScale(
                      scale: _isHovered ? 1.06 : 1.0,
                      duration: const Duration(milliseconds: 350),
                      curve: Curves.easeOut,
                      child: Image.asset(
                        widget.image['thumb']!,
                        fit: BoxFit.cover,
                        // Decode small: strip tiles are tiny, full-res decode
                        // is the main cause of scroll jank.
                        cacheWidth: 500,
                        errorBuilder: (context, error, stackTrace) =>
                            const _ShimmerBox(),
                      ),
                    ),
                    const DecoratedBox(
                      decoration: BoxDecoration(
                        gradient: LinearGradient(
                          begin: Alignment.topCenter,
                          end: Alignment.bottomCenter,
                          stops: [0.45, 1.0],
                          colors: [AppColors.transparent, Color(0xEB000000)],
                        ),
                      ),
                    ),
                    Positioned(
                      top: 12,
                      left: 12,
                      child: Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 10,
                          vertical: 4,
                        ),
                        decoration: BoxDecoration(
                          color: AppColors.black.withOpacity(0.55),
                          borderRadius: BorderRadius.circular(20),
                          border: Border.all(
                            color: AppColors.white.withOpacity(0.25),
                          ),
                        ),
                        child: Text(
                          '0${widget.index + 1}',
                          style: const TextStyle(
                            fontSize: 11,
                            color: AppColors.white,
                            letterSpacing: 1.5,
                            fontFamily: 'selznick',
                          ),
                        ),
                      ),
                    ),
                    Positioned(
                      bottom: 14,
                      left: 14,
                      right: 14,
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Container(
                            width: 24,
                            height: 2.5,
                            decoration: BoxDecoration(
                              color: kOrangeAccent,
                              borderRadius: BorderRadius.circular(2),
                            ),
                          ),
                          const SizedBox(height: 6),
                          // Title scales with the card width, so it always
                          // stays small and tidy inside the card.
                          LayoutBuilder(
                            builder: (context, c) {
                              final double fs =
                                  (c.maxWidth * 0.095).clamp(11.0, 16.0)
                                      .toDouble();
                              return Text(
                                widget.image['title']!,
                                maxLines: 2,
                                overflow: TextOverflow.ellipsis,
                                style: TextStyle(
                                  fontSize: fs,
                                  fontWeight: FontWeight.normal,
                                  color: AppColors.white,
                                  height: 1.2,
                                  fontFamily: 'Yellowtail',
                                  shadows: const [
                                    Shadow(
                                      color: AppColors.black87,
                                      blurRadius: 6,
                                      offset: Offset(0, 1),
                                    ),
                                  ],
                                ),
                              );
                            },
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

// ─── Gallery Fullscreen View ──────────────────────────────────────────────
//
// Fullscreen popup opened from any gallery image: a clean, card-free wall
// of photos. Images are arranged in a balanced masonry (greedy shortest
// column) at their original aspect ratios — no frames, borders, overlays,
// cropping or tap-to-zoom. The wall scrolls vertically and adapts to
// screen width (2 / 3 / 4 columns). Esc closes.

class LightboxScreen extends StatefulWidget {
  final List<Map<String, String>> images;
  final int initialIndex;

  const LightboxScreen({
    super.key,
    required this.images,
    required this.initialIndex,
  });

  @override
  State<LightboxScreen> createState() => _LightboxScreenState();
}

class _LightboxScreenState extends State<LightboxScreen> {
  late final FocusNode _focus;
  int? _enlarged;
  final Map<int, double> _aspects = {};
  final List<({ImageStream stream, ImageStreamListener listener})> _subs = [];

  // Fallback aspect ratios (w/h) until each image's real size loads.
  static const Map<int, double> _fallbackAspects = {
    0: 1.51,
    1: 1.50,
    2: 0.99,
    3: 1.50,
    4: 1.50,
    5: 1.78,
    6: 0.75,
    7: 1.33,
    8: 1.78,
    9: 0.56,
    10: 1.78,
    11: 1.24,
    12: 1.33,
    13: 0.75,
    14: 1.78,
    15: 0.75,
    16: 1.0,
    17: 2.0,
    18: 0.71,
    19: 1.5,
  };

  double _aspectOf(int i) =>
      (_aspects[i] ?? _fallbackAspects[i] ?? 1.5).clamp(0.5, 2.2);

  // Resolve each asset's intrinsic size so every photo keeps its original
  // shape when arranged (landscape = wide, portrait = tall). All results
  // are applied in a single setState so opening the popup does not rebuild
  // the whole wall once per image, which was the main source of jank.
  void _loadAspects() {
    final pending = <Future<void>>[];
    for (var i = 0; i < widget.images.length; i++) {
      final done = Completer<void>();
      pending.add(done.future);
      final stream = AssetImage(
        widget.images[i]['full']!,
      ).resolve(const ImageConfiguration());
      final listener = ImageStreamListener(
        (info, _) {
          _aspects[i] = (info.image.width / info.image.height).clamp(0.5, 2.2);
          if (!done.isCompleted) done.complete();
        },
        onError: (_, __) {
          if (!done.isCompleted) done.complete();
        },
      );
      _subs.add((stream: stream, listener: listener));
      stream.addListener(listener);
    }
    Future.wait(pending).then((_) {
      if (mounted) setState(() {});
    });
  }

  @override
  void initState() {
    super.initState();
    _focus = FocusNode();
    _loadAspects();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) _focus.requestFocus();
    });
  }

  @override
  void dispose() {
    for (final sub in _subs) {
      sub.stream.removeListener(sub.listener);
    }
    _focus.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return KeyboardListener(
      focusNode: _focus,
      autofocus: true,
      onKeyEvent: (e) {
        if (e is! KeyDownEvent) return;
        if (e.logicalKey == LogicalKeyboardKey.escape) {
          if (_enlarged != null) {
            setState(() => _enlarged = null);
          } else {
            Navigator.pop(context);
          }
        }
        if (_enlarged != null &&
            e.logicalKey == LogicalKeyboardKey.arrowRight) {
          setState(() => _enlarged = (_enlarged! + 1) % widget.images.length);
        }
        if (_enlarged != null && e.logicalKey == LogicalKeyboardKey.arrowLeft) {
          setState(
            () => _enlarged =
                (_enlarged! - 1 + widget.images.length) % widget.images.length,
          );
        }
      },
      child: Scaffold(
        backgroundColor: const Color(0xF20A0A0A),
        body: Stack(
          children: [
            SafeArea(
              child: Padding(
                padding: const EdgeInsets.fromLTRB(16, 12, 16, 16),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    Row(
                      children: [
                        const Icon(
                          Icons.grid_view_rounded,
                          color: kOrangeAccent,
                          size: 18,
                        ),
                        const SizedBox(width: 8),
                        const Text(
                          'GALLERY',
                          style: TextStyle(
                            color: AppColors.white,
                            fontFamily: 'selznick',
                            fontSize: 13,
                            letterSpacing: 2,
                          ),
                        ),
                        const Spacer(),
                        Text(
                          '${widget.images.length} frames',
                          style: const TextStyle(
                            color: kOrangeAccent,
                            fontFamily: 'selznick',
                            fontSize: 14,
                          ),
                        ),
                        const SizedBox(width: 12),
                        IconButton(
                          tooltip: 'Close (Esc)',
                          icon: const Icon(Icons.close, color: AppColors.white),
                          onPressed: () => Navigator.pop(context),
                        ),
                      ],
                    ),
                    const SizedBox(height: 8),
                    Expanded(child: _buildMasonry()),
                  ],
                ),
              ),
            ),
            if (_enlarged != null)
              _EnlargedView(
                image: widget.images[_enlarged!],
                aspect: _aspectOf(_enlarged!),
                onClose: () => setState(() => _enlarged = null),
                onPrev: () => setState(
                  () => _enlarged =
                      (_enlarged! - 1 + widget.images.length) %
                      widget.images.length,
                ),
                onNext: () => setState(
                  () => _enlarged = (_enlarged! + 1) % widget.images.length,
                ),
              ),
          ],
        ),
      ),
    );
  }

  // Plain, card-free masonry: images only — no frames, borders, overlays
  // or tap zoom. Each photo is laid out at its own aspect ratio inside an
  // equal-width column; images are greedily assigned to the shortest
  // column so the columns stay balanced and neat. The whole wall scrolls.
  Widget _buildMasonry() {
    return LayoutBuilder(
      builder: (context, constraints) {
        final width = constraints.maxWidth;
        // Responsive column count: 2 on phones, 3 on tablets, 4 on desktop.
        final cols = width < 620
            ? 2
            : width < 1000
            ? 3
            : 4;
        final gap = (width * 0.012).clamp(4.0, 10.0).toDouble();
        final colW = (width - gap * (cols - 1)) / cols;

        final heights = [
          for (var i = 0; i < widget.images.length; i++) colW / _aspectOf(i),
        ];
        final columns = List<List<int>>.generate(cols, (_) => []);
        final colH = List<double>.filled(cols, 0);
        for (var i = 0; i < heights.length; i++) {
          var c = 0;
          for (var k = 1; k < cols; k++) {
            if (colH[k] < colH[c]) c = k;
          }
          columns[c].add(i);
          colH[c] += heights[i] + gap;
        }
        var totalHeight = 0.0;
        for (final h in colH) {
          if (h > totalHeight) totalHeight = h;
        }
        totalHeight = totalHeight > 0 ? totalHeight - gap : 0.0;

        return SingleChildScrollView(
          child: SizedBox(
            height: totalHeight,
            width: width,
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                for (var c = 0; c < cols; c++) ...[
                  if (c > 0) SizedBox(width: gap),
                  SizedBox(
                    width: colW,
                    child: Column(
                      children: [
                        for (var k = 0; k < columns[c].length; k++) ...[
                          if (k > 0) SizedBox(height: gap),
                          _buildPhoto(
                            columns[c][k],
                            colW,
                            heights[columns[c][k]],
                          ),
                        ],
                      ],
                    ),
                  ),
                ],
              ],
            ),
          ),
        );
      },
    );
  }

  // A bare photo with its name at the bottom-left. The slot matches the
  // image's own aspect ratio, so it fills the slot exactly — no cropping,
  // no stretching, no letterbox. Images decode at display size (cacheWidth)
  // instead of full resolution, and each photo repaints independently, so
  // scrolling stays smooth.
  Widget _buildPhoto(int i, double width, double height) {
    final cacheW = (width * MediaQuery.devicePixelRatioOf(context)).round();
    return GestureDetector(
      onTap: () => setState(() => _enlarged = i),
      child: Semantics(
        button: true,
        label: 'Enlarge ${widget.images[i]['title']!}',
        child: RepaintBoundary(
          child: SizedBox(
            width: width,
            height: height,
            child: Stack(
              fit: StackFit.expand,
              children: [
                Image.asset(
                  widget.images[i]['full']!,
                  width: width,
                  height: height,
                  fit: BoxFit.fill,
                  gaplessPlayback: true,
                  cacheWidth: cacheW < 1 ? 1 : cacheW,
                  errorBuilder: (_, __, ___) => const _ShimmerBox(),
                ),
                Positioned(
                  left: 8,
                  bottom: 8,
                  child: Text(
                    widget.images[i]['title']!,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: const TextStyle(
                      fontSize: 13,
                      color: AppColors.white,
                      fontFamily: 'selznick',
                      shadows: [
                        Shadow(
                          color: Color(0xDD000000),
                          blurRadius: 6,
                          offset: Offset(0, 1),
                        ),
                      ],
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

// Smooth tap-to-enlarge overlay: dims the wall, then the photo scales and
// fades in at its full size (aspect-preserved, never cropped). Tap outside,
// the photo, or press Esc to close; use the arrows to step through photos.
class _EnlargedView extends StatefulWidget {
  final Map<String, String> image;
  final double aspect;
  final VoidCallback onClose;
  final VoidCallback onPrev;
  final VoidCallback onNext;

  const _EnlargedView({
    required this.image,
    required this.aspect,
    required this.onClose,
    required this.onPrev,
    required this.onNext,
  });

  @override
  State<_EnlargedView> createState() => _EnlargedViewState();
}

class _EnlargedViewState extends State<_EnlargedView>
    with SingleTickerProviderStateMixin {
  late final AnimationController _ctrl;

  @override
  void initState() {
    super.initState();
    _ctrl = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 350),
    )..forward();
  }

  @override
  void dispose() {
    _ctrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final size = MediaQuery.sizeOf(context);
    final maxW = size.width - 32;
    final maxH = size.height - 150;
    var w = maxW;
    var h = w / widget.aspect;
    if (h > maxH) {
      h = maxH;
      w = h * widget.aspect;
    }
    final cacheW = (w * MediaQuery.devicePixelRatioOf(context)).round();
    return Positioned.fill(
      child: GestureDetector(
        onTap: widget.onClose,
        child: AnimatedBuilder(
          animation: _ctrl,
          builder: (context, _) {
            final t = Curves.easeOutCubic.transform(_ctrl.value);
            return Opacity(
              opacity: t,
              child: Container(
                color: AppColors.black.withValues(alpha: 0.88 * t),
                child: Stack(
                  alignment: Alignment.center,
                  children: [
                    Transform.scale(
                      scale: 0.85 + 0.15 * t,
                      child: GestureDetector(
                        onTap: widget.onClose,
                        child: SizedBox(
                          width: w,
                          height: h,
                          child: Stack(
                            fit: StackFit.expand,
                            children: [
                              Image.asset(
                                widget.image['full']!,
                                width: w,
                                height: h,
                                fit: BoxFit.contain,
                                gaplessPlayback: true,
                                cacheWidth: cacheW < 1
                                    ? 1
                                    : (cacheW > 1600 ? 1600 : cacheW),
                                errorBuilder: (_, __, ___) =>
                                    const _ShimmerBox(),
                              ),
                              Positioned(
                                left: 10,
                                bottom: 10,
                                child: Text(
                                  widget.image['title']!,
                                  maxLines: 1,
                                  overflow: TextOverflow.ellipsis,
                                  style: const TextStyle(
                                    fontSize: 16,
                                    color: AppColors.white,
                                    fontFamily: 'selznick',
                                    shadows: [
                                      Shadow(
                                        color: Color(0xDD000000),
                                        blurRadius: 6,
                                        offset: Offset(0, 1),
                                      ),
                                    ],
                                  ),
                                ),
                              ),
                            ],
                          ),
                        ),
                      ),
                    ),
                    Positioned(
                      right: 16,
                      top: 16,
                      child: IconButton(
                        tooltip: 'Close (Esc)',
                        icon: const Icon(Icons.close, color: AppColors.white),
                        onPressed: widget.onClose,
                      ),
                    ),
                    Positioned.fill(
                      child: Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          IconButton(
                            tooltip: 'Previous',
                            icon: const Icon(
                              Icons.chevron_left,
                              color: AppColors.white,
                              size: 36,
                            ),
                            onPressed: widget.onPrev,
                          ),
                          IconButton(
                            tooltip: 'Next',
                            icon: const Icon(
                              Icons.chevron_right,
                              color: AppColors.white,
                              size: 36,
                            ),
                            onPressed: widget.onNext,
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
            );
          },
        ),
      ),
    );
  }
}

class _ShimmerBox extends StatelessWidget {
  const _ShimmerBox();
  @override
  Widget build(BuildContext context) {
    return Container(color: AppColors.black);
  }
}