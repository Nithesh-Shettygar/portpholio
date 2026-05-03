import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

// ─── Data ───────────────────────────────────────────────────────────────────

const List<String> kTitles = [
  'Whispers of Light', 'Golden Hour', 'Urban Decay', 'Solitude',
  'Fractured Dreams', 'Neon Pulse', 'Still Waters', 'Dust & Shadow',
  'Chromatic Shift', 'The Void',
];

// Unified Orange Accent
const Color kOrangeAccent = Color(0xFFF26A1B);

List<Map<String, String>> get kImages => List.generate(10, (i) => {
      'thumb': 'assets/gallery/$i.jpg',
      'full': 'assets/gallery/$i.jpg',
      'title': kTitles[i],
      'index': i.toString(),
    });

// ─── Gallery Section ────────────────────────────────────────────────────────

class GallerySection extends StatelessWidget {
  final double screenHeight;
  final double screenWidth;

  const GallerySection({super.key, required this.screenHeight, required this.screenWidth});

  void _openLightbox(BuildContext context, int index) {
    Navigator.of(context).push(
      PageRouteBuilder(
        opaque: false,
        barrierColor: Colors.black.withOpacity(0.95),
        transitionDuration: const Duration(milliseconds: 400),
        reverseTransitionDuration: const Duration(milliseconds: 300),
        pageBuilder: (_, anim, __) => FadeTransition(
          opacity: anim,
          child: LightboxScreen(images: kImages, initialIndex: index),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    bool isMobile = screenWidth <= 800;

    // Applying Gondens globally via Theme for this section
    return Theme(
      data: Theme.of(context).copyWith(
        textTheme: Theme.of(context).textTheme.apply(fontFamily: 'gondens'),
      ),
      child: Container(
        height: screenHeight,
        color: const Color(0xFF0A0A0A),
        child: isMobile ? _buildMobileLayout(context) : _buildDesktopLayout(context),
      ),
    );
  }

  Widget _buildMobileLayout(BuildContext context) {
    return Column(
      children: [
        SizedBox(
          height: screenHeight * 0.35,
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 30, vertical: 40),
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Container(width: 30, height: 2, color: kOrangeAccent),
                const SizedBox(height: 15),
                const Text(
                  'GALLERY',
                  style: TextStyle(fontSize: 36, fontWeight: FontWeight.bold, color: Colors.white, fontFamily: 'gondens'),
                ),
                const SizedBox(height: 15),
                Text(
                  'Visual storytelling through photography and design',
                  style: TextStyle(fontSize: 14, color: Colors.white.withOpacity(0.7), height: 1.5, fontFamily: 'gondens'),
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
                Container(width: 40, height: 2, color: kOrangeAccent),
                const SizedBox(height: 40),
                const Text(
                  'Gallery',
                  style: TextStyle(fontSize: 100, fontWeight: FontWeight.w900, color: Colors.white, height: 0.95, fontFamily: 'gondens'),
                ),
                const SizedBox(height: 60),
                Text(
                  'A curated collection of frames moving in a continuous loop. Explore the moments captured through the lens.',
                  style: TextStyle(fontSize: 15, height: 1.8, color: Colors.white.withOpacity(0.7), fontFamily: 'gondens'),
                ),
              ],
            ),
          ),
        ),
        Expanded(
          flex: 6,
          child: ClipRect(
            child: Transform.rotate(
              angle: 45 * 3.14159 / 180,
              child: Stack(
                children: [
                  Row(
                    children: [
                      Expanded(child: _buildColumn(0, false, 50000.0, context)),
                      Expanded(child: _buildColumn(1, true, 50400.0, context)),
                      Expanded(child: _buildColumn(2, false, 50800.0, context)),
                      Expanded(child: _buildColumn(3, true, 51200.0, context)),
                    ],
                  ),
                  _buildGradientOverlay(Alignment.topCenter, Alignment.bottomCenter),
                  _buildGradientOverlay(Alignment.bottomCenter, Alignment.topCenter),
                ],
              ),
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildColumn(int colIdx, bool reverse, double offset, BuildContext context) {
    return AutoScrollingGalleryColumn(
      images: kImages,
      reverse: reverse,
      initialOffset: offset,
      onTap: (idx) => _openLightbox(context, idx),
    );
  }

  Widget _buildGradientOverlay(Alignment begin, Alignment end) {
    return Positioned(
      top: begin == Alignment.topCenter ? 0 : null,
      bottom: begin == Alignment.bottomCenter ? 0 : null,
      left: 0, right: 0,
      child: Container(
        height: 120,
        decoration: BoxDecoration(
          gradient: LinearGradient(begin: begin, end: end, colors: [
            const Color(0xFF0A0A0A),
            const Color(0xFF0A0A0A).withOpacity(0),
          ]),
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
    super.key, required this.images, required this.reverse, required this.initialOffset, required this.onTap,
  });

  @override
  State<AutoScrollingGalleryColumn> createState() => _AutoScrollingGalleryColumnState();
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
    _autoScrollAnim = AnimationController(vsync: this, duration: const Duration(seconds: 1))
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
    return ListView.builder(
      controller: _scrollCtrl,
      // REMOVED MANUAL SCROLLING HERE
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

  const GalleryItem({super.key, required this.image, required this.index, required this.onTap});

  @override
  State<GalleryItem> createState() => _GalleryItemState();
}

class _GalleryItemState extends State<GalleryItem> {
  bool _isHovered = false;

  @override
  Widget build(BuildContext context) {
    return MouseRegion(
      cursor: SystemMouseCursors.click,
      onEnter: (_) => setState(() => _isHovered = true),
      onExit: (_) => setState(() => _isHovered = false),
      child: GestureDetector(
        onTap: widget.onTap,
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 20),
          child: AspectRatio(
            aspectRatio: 0.70,
            child: AnimatedContainer(
              duration: const Duration(milliseconds: 300),
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(16),
                // BORDER IS NOW ALWAYS ORANGE
                border: Border.all(
                  color: _isHovered ? kOrangeAccent : kOrangeAccent.withOpacity(0.4), 
                  width: 3
                ),
                boxShadow: [
                  if (_isHovered) 
                    BoxShadow(color: kOrangeAccent.withOpacity(0.3), blurRadius: 30, spreadRadius: -5)
                ],
              ),
              child: ClipRRect(
                borderRadius: BorderRadius.circular(13),
                child: Stack(
                  fit: StackFit.expand,
                  children: [
                    AnimatedScale(
                      scale: _isHovered ? 1.08 : 1.0,
                      duration: const Duration(milliseconds: 400),
                      child: Image.asset(
                        widget.image['thumb']!,
                        fit: BoxFit.cover,
                        errorBuilder: (context, error, stackTrace) => const _ShimmerBox(),
                      ),
                    ),
                    const DecoratedBox(
                      decoration: BoxDecoration(
                        gradient: LinearGradient(
                          begin: Alignment.topCenter, end: Alignment.bottomCenter,
                          stops: [0.5, 1.0], colors: [Colors.transparent, Color(0xEE000000)],
                        ),
                      ),
                    ),
                    Positioned(
                      bottom: 16, left: 12, right: 12,
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            widget.image['title']!,
                            style: const TextStyle(
                              fontSize: 18, 
                              fontWeight: FontWeight.w900, 
                              color: Colors.white,
                              fontFamily: 'gondens'
                            ),
                          ),
                          const SizedBox(height: 4),
                          Text(
                            'FRAME 0${widget.index + 1}',
                            style: TextStyle(
                              fontSize: 9, 
                              fontWeight: FontWeight.bold, 
                              color: _isHovered ? kOrangeAccent : Colors.white54,
                              fontFamily: 'gondens'
                            ),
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

// ─── Lightbox Screen ────────────────────────────────────────────────────────

class LightboxScreen extends StatefulWidget {
  final List<Map<String, String>> images;
  final int initialIndex;

  const LightboxScreen({super.key, required this.images, required this.initialIndex});

  @override
  State<LightboxScreen> createState() => _LightboxScreenState();
}

class _LightboxScreenState extends State<LightboxScreen> with SingleTickerProviderStateMixin {
  late int _current;
  late final PageController _pageCtrl;
  late final ScrollController _stripCtrl;
  late final AnimationController _captionCtrl;

  @override
  void initState() {
    super.initState();
    _current = widget.initialIndex;
    _pageCtrl = PageController(initialPage: _current);
    _stripCtrl = ScrollController();
    _captionCtrl = AnimationController(vsync: this, duration: const Duration(milliseconds: 300))..forward();
    WidgetsBinding.instance.addPostFrameCallback((_) => _scrollStrip(_current));
  }

  void _scrollStrip(int idx) {
    if (!_stripCtrl.hasClients) return;
    final offset = idx * 56.0 - (MediaQuery.of(context).size.width / 2) + 25;
    _stripCtrl.animateTo(offset.clamp(0.0, _stripCtrl.position.maxScrollExtent),
        duration: const Duration(milliseconds: 300), curve: Curves.easeOut);
  }

  void _goTo(int idx) {
    if (idx == _current) return;
    _captionCtrl.reverse().then((_) {
      if (!mounted) return;
      setState(() => _current = idx);
      _pageCtrl.animateToPage(idx, duration: const Duration(milliseconds: 400), curve: Curves.easeInOutCubic);
      _scrollStrip(idx);
      _captionCtrl.forward();
    });
  }

  @override
  void dispose() {
    _pageCtrl.dispose(); _stripCtrl.dispose(); _captionCtrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return KeyboardListener(
      focusNode: FocusNode()..requestFocus(),
      onKeyEvent: (e) {
        if (e is! KeyDownEvent) return;
        if (e.logicalKey == LogicalKeyboardKey.escape) Navigator.pop(context);
        if (e.logicalKey == LogicalKeyboardKey.arrowRight && _current < widget.images.length - 1) _goTo(_current + 1);
        if (e.logicalKey == LogicalKeyboardKey.arrowLeft && _current > 0) _goTo(_current - 1);
      },
      child: Scaffold(
        backgroundColor: Colors.transparent,
        appBar: AppBar(
          backgroundColor: Colors.transparent,
          leading: IconButton(
            icon: const Icon(Icons.close, color: Colors.white),
            onPressed: () => Navigator.pop(context),
          ),
        ),
        body: Column(
          children: [
            Expanded(
              child: PageView.builder(
                controller: _pageCtrl,
                onPageChanged: (i) { setState(() => _current = i); _scrollStrip(i); },
                itemCount: widget.images.length,
                itemBuilder: (_, i) => InteractiveViewer(
                  child: Image.asset(widget.images[i]['full']!, fit: BoxFit.contain),
                ),
              ),
            ),
            Padding(
              padding: const EdgeInsets.all(40),
              child: Row(
                children: [
                  Text(
                    widget.images[_current]['title']!, 
                    style: const TextStyle(fontSize: 32, color: Colors.white, fontWeight: FontWeight.bold, fontFamily: 'gondens')
                  ),
                  const Spacer(),
                  Text(
                    '${(_current + 1).toString().padLeft(2, '0')} / ${widget.images.length}', 
                    style: const TextStyle(color: kOrangeAccent, fontFamily: 'gondens')
                  ),
                ],
              ),
            ),
            SizedBox(
              height: 60,
              child: ListView.separated(
                controller: _stripCtrl,
                scrollDirection: Axis.horizontal,
                padding: const EdgeInsets.symmetric(horizontal: 40),
                itemCount: widget.images.length,
                separatorBuilder: (_, __) => const SizedBox(width: 8),
                itemBuilder: (_, i) => GestureDetector(
                  onTap: () => _goTo(i),
                  child: Opacity(
                    opacity: i == _current ? 1.0 : 0.3,
                    child: ClipRRect(
                      borderRadius: BorderRadius.circular(8),
                      child: Image.asset(widget.images[i]['thumb']!, width: 50, height: 50, fit: BoxFit.cover),
                    ),
                  ),
                ),
              ),
            ),
            const SizedBox(height: 40),
          ],
        ),
      ),
    );
  }
}

class _ShimmerBox extends StatelessWidget {
  const _ShimmerBox();
  @override
  Widget build(BuildContext context) {
    return Container(color: const Color(0xFF1A1A1A));
  }
}