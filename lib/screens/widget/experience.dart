import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:nithesh/screens/widget/interactive_tilt.dart';
import 'package:url_launcher/url_launcher.dart';
import 'scroll_reveal.dart';
import '../../utils/color.dart';

const _kLinkedInPositionUrl =
    'https://www.linkedin.com/in/nitheshshettygar/edit/forms/position/2761249204/';

/// Share of the screen width kept free on the right (desktop) for the glasses.
const double _kRightReserve = 0.42;
const double _kCardMax = 780;

// ══════════════════════════════════════════════════════════════════════════════
//  EXPERIENCE SECTION  (timeline + spotlight card)
// ══════════════════════════════════════════════════════════════════════════════
class ExperienceSection extends StatelessWidget {
  final double screenWidth;
  final double? screenHeight;

  const ExperienceSection({
    super.key,
    required this.screenWidth,
    this.screenHeight,
  });

  @override
  Widget build(BuildContext context) {
    final bool isMobile = screenWidth <= 800;
    final double minHeight = screenHeight ?? MediaQuery.sizeOf(context).height;

    final double leftPad = isMobile ? 20 : 80;
    final double rightPad =
        isMobile ? 20 : math.max(80, screenWidth * _kRightReserve);
    final double verticalPad = isMobile ? 60 : 56;

    final content = Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        ScrollParallax(
          shift: 16,
          child: RevealText(
            'EXPERIENCE',
            fit: true,
            unit: RevealUnit.char,
            textAlign: TextAlign.left,
            stagger: const Duration(milliseconds: 45),
            style: TextStyle(
              fontSize: isMobile ? 34 : 60,
              fontFamily: 'selznick',
              fontWeight: FontWeight.normal,
              color: AppColors.white,
              letterSpacing: isMobile ? 8 : 14,
              height: 1,
            ),
          ),
        ),
        SizedBox(height: isMobile ? 28 : 40),

        // ── Timeline + card ──────────────────────────────────────────────
        ConstrainedBox(
          constraints: BoxConstraints(
            maxWidth: isMobile ? double.infinity : _kCardMax,
          ),
          child: Stack(
            children: [
              // Timeline rail
              Positioned(
                left: 0,
                top: 0,
                bottom: 0,
                width: 20,
                child: const _TimelineRail(),
              ),
              Padding(
                padding: EdgeInsets.only(left: isMobile ? 32 : 48),
                child: RevealBox(
                  delay: const Duration(milliseconds: 150),
                  dy: 40,
                  child: _SpotlightCard(
                    isMobile: isMobile,
                    child: _CardContent(isMobile: isMobile),
                  ),
                ),
              ),
            ],
          ),
        ),
      ],
    );
    if (isMobile) {
      return Container(
        color: AppColors.black,
        constraints: BoxConstraints(minHeight: minHeight),
        alignment: Alignment.centerLeft,
        padding: EdgeInsets.fromLTRB(
          leftPad,
          verticalPad,
          rightPad,
          verticalPad,
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Center(child: _PortraitBehindGlasses.compact()),
            const SizedBox(height: 28),
            content,
          ],
        ),
      );
    }
    return Container(
      color: AppColors.black,
      constraints: BoxConstraints(minHeight: minHeight),
      child: Stack(
        clipBehavior: Clip.none,
        children: [
          // Dotted eyes sit BEHIND the content so the card covers the left fade.
          const Positioned(
            right: 100,
            top: 0,
            bottom: 0,
            child: Center(child: _PortraitBehindGlasses()),
          ),
          Padding(
            padding: EdgeInsets.fromLTRB(
              leftPad,
              verticalPad,
              rightPad,
              verticalPad,
            ),
            child: Align(alignment: Alignment.centerLeft, child: content),
          ),
        ],
      ),
    );
  }
}

// ══════════════════════════════════════════════════════════════════════════════
//  PORTRAIT BEHIND GLASSES – dot-matrix eyes drawn in code (no image asset),
//  parked in the reserved right zone so the glasses overlay lands on the eyes.
// ══════════════════════════════════════════════════════════════════════════════
class _PortraitBehindGlasses extends StatelessWidget {
  final bool compact;
  const _PortraitBehindGlasses({this.compact = false});
  const _PortraitBehindGlasses.compact() : compact = true;

  @override
  Widget build(BuildContext context) {
    // The layout box stays the size of the face, so the glasses still land on
    // the eyes; OverflowBox lets the extra dots bleed out left and right.
    Widget expanded(double face, double h, double expand) {
      final total = _DotEyes.totalWidth(face, expand);
      return SizedBox(
        width: face,
        height: h,
        child: OverflowBox(
          minWidth: total,
          maxWidth: total,
          minHeight: h,
          maxHeight: h,
          child: _DotEyes(width: face, height: h, expand: expand),
        ),
      );
    }

    if (compact) {
      return expanded(280, _DotEyes.heightFor(280), 0.12);
    }

    final double width = (MediaQuery.sizeOf(context).width * 0.35).clamp(
      420.0,
      540.0,
    );
    return expanded(width, _DotEyes.heightFor(width), 0.9);
  }
}

// ══════════════════════════════════════════════════════════════════════════════
//  DOT-MATRIX EYES  – colour grid stored as hex (55 × 17 cells, row-major,
//  RRGGBB). Painted as halftone dots: brighter pixel = bigger dot.
// ══════════════════════════════════════════════════════════════════════════════
const int _kEyeCols = 55;
const int _kEyeRows = 17;
const String _kEyeCells =
    '6b5037be7f40dfb27eedbb81fbdcb1f1d0a5ead7beeacaaaeed0aaf3dbbbedc7a2eecba8ecbd8df5d9b8f5c38cf8d0a1e8ab70f1cba1f3af6ef7caa5fbc08cf9c799fbc495fcd1a8fecea2ffc386ffd5a5fbc284fbc790f0b686eeb689eaaf7dedbd92ecb887e5c6a4c2946dd7bda7be9875baa4928b725ea0958a81715e8f887e7e6b57aa9886bc9873dfbb93d19c68c69d73a66f37a8825b8e6033a0774d7e54284a463e6c4725c88440ecb87de5aa70b3977b8b694c6759496e5d4d7c6957816e5a81624977624a7e5d3c8a6d4db27746bb8858b37238ca8c51cc7929dd955dea9750f1ab6df8b174f4a664f49f5df59f56eeaa6bec8d42eaa86db87640ac7347a36a3c9b6d46896242775d46432f1c584b3b3930233839371e2424242b2d0f16172d3435191b1a282521221c125c4c3e8a633cc09061aa72389b6f3e8754218f612f85501c57422b937356dda86de4bd9992765e45494923292b2a343a212d3425333a1a262c263035151f231b1c18252625362515604837533117a6754a97511ac68a5bc6763be5a774eda268e89f6ada8954db915ad18653d98949ce8d578152317d593f412b1b47382d191610121718050c0d0b181d010e120b1b2105161c0f1f25031117112027071015112028000b0e0d181d222018836f5a947147a8885d94653396734a906534866d4f947249cb8d4c8a775e1a19150a13160007080a1011080e0d00090b00080b000001000000000000000203000000090b0a0f09003d25155424058349279a4b15b76733d37533ba5920a64d1d923e11b0602dac561a8b4c214a230c29150b0704000c0c0d000000000002000000000001000000070c0c080803261f1a291c10342b242a1d12322a2312130e1c1f1f0005031e1f1a4933159673467e51208a613087551f815c35b69875cb955a62625d1b1e1c222827322b214c443759442f5c48374435253c291b1f19121a110d0e0d0c0704021414130f090336261f230c00784d31773f1bb36d38c27542c6713fbb714c9e5933b87246974b1c824d2d562f1a3822162f190e251e1b1e130d2a1c170a0705221b1a21130b4e3a2d57382597755d98663fa7856b9c6d4694715673553a655443372a183f3b314c3b217d6a4f8662379e7e57895e308f724fbb9164d79f5878664f44311c755938966537c08447d18a4fbe7742a4693e8146216b391f3f1d1133160d1b08002c160d3c1807542e1b4d1600572812793812b4672fe18a4cee9964f8af8cf3b490e89965b05923864723451b064f29163114043319100100000c09080b0300251b18472f25775e567d4f377d482b743b179c6945a4622fb88156b47946a77a50865527715231523516685030835c2c8e673a86582087653ed3b48fd9af759f866aa07649bc9265d19157d1a47eaa6b3f673921804c339f715dbc9d90a87f7381635b32201a2c19160100003c20184d220c6a412b834624bc7e51f0a76efecea8fee6defef5f6fbd0b1cf7a4a7e4627482313472b1d2311081e1110140f0b56463f5c3b2b6e5e5d5d4945928c908f756d9c7e70875a3f7052424e2912926d539b6940cba686a67342a788647958308b714f86653e93764c926937967a56cca87bca904aaf7f4aae7235be7f3f9f63346835167a4123bc754a9e66467d624d705a4d7a635b493a3043281a4d2d2039180d361c130c0000441d0b4e2007ab5a27ea9050fcc79bfeece1fcecdefcd5b4c3673558230c1d07000f05011e0b033a231b3e22132b1d1621201c29343a06151b26363f0000000408062f1d0d5b412d60361d43281d301405744c30965e29a47545895824926d427a52238f6938794f1c8e6a3ee4c9a2ce9f60c7a274ac7742aa8561583827a07760a277604e3b2f252825060d1009151f263b4d05101a0004064f5157180a04472f2b6a35257d503b532815ab6e46f3aa71fedebcfffffffefffffcebd8d38d63743f2b29130d563d35533427281511150f107d8186b8c4d594a7be00000100000700040a0b11170d181b2b363e231f1c5e4d493e2e25372923734b289e754d9c71429c7a5190673a9f845e8a6334967751daa774d3994fb3824c9e632c5e3b1f5d341f533e300f07022f1f18a08d871623280400000000001e100a000000b3aeb1704f454e302b1200006f412da75828ba6935fbae70fedebbfefffffcefe4fcd4b0e68d509f52284d231279442f3c190e6c47458d4b3fba9083ccbbbcbac0d33c2e2b1b110e160c081b191870635b716765000002000407130c07432e244d260e8658338d56219e754296612892693b8e5c238a6338eed4b0daae74c8a67da772427c584239251a180e0c331713a66a58cba49ca38c872d2320100b084e3e3c816261b089879f6557b68a83a46a5ab08a7ec37a4cdfa270fed7b0fef0e0fffffffef7effcd4b0f3ab74cf8c5d9e5d358a5c4aa27161bb928da76d5ecca095c78a7bd9b6b6ba86809279785839318767648a58497a4b3f4d261c32252718100e563b3066391ca67a54a36b31c2a27aa7753fb38d61a6763fa38460f3d1a2e4aa63d9a264bf8143ae77468a58307c4d33924b2b9e5030a25230b66745ab6951be7e6bc88675c2755ac87b679a5a49a36a5a945034d18c63da8440f5b577fed2a5fef3e4fefffffbdcc2fbc293f09751de8d4fcf7e3ea6623783482f905c4f8e4f3c93513c863e27ac6d57ae5838b06750a75537ac654686381783442c602a134e2b1b532d16794d30985621c0814ac4813bd29b5ebb7b38bc89509c5d21aa7e4ff8dbb6f8ca8df3d1a8f0c08ae9b687daa675976f5a8f5235b46f4ac27b56bf714dcb7a54b36649a7664f733625874c377c3f2bca9b8ae19467f7cba7f9b171fcd5adffefd9fefffffefffffee3cfffd2b3f09553ecaf7be69c5ef0bd8fc67f57be9289c79f9ecba39f9c60508b51436e341f6f3f335c2411744634652e18683d2d4e25128560498d5937c29573ca8a56e4b587eab177edbf89dfa86bcc9d6ab37b42bf9d77f9cd99fcd093fcdfb4fcd096f9d2a7f0b884d2986ba65d349047237d38177e3416773013782e0d823b20944c2fba7d68d98a68f5b892f8ae71fcc08cf9a25efbcd9fffe9d3fefafcfefdfffed2b3fcb481f3924ae18c49e89049f8b67bf3a061dfa07bbe765ecf9990d99d8fd1958caa65519a67587c3e24754129813f208a523598592fb8794dc2753cdf9d67e69954f4b981f5b16af7c78de2974fd1955ab47130b2814ffbecd2fee6bcfef2d9fcf5dbfefae4feecccfce2c2f5d0add29b78cb9471c2886bc38a73c68870e1b2a1ecae8ff5cab6f9bd98ffe2c7f9c48cfbd1a8f8a461fce9cffff7f1fffffffffffffbd4b1fec69bed9d60df9d6ae29c60f3af7afcc690fcd2aaedb289e6bfaee2aaa2f5deebf9cbc1f7d7d0edc0aeeec9b8e9ae8deed2bfedb892f3caaaf4bf90fbd9b6fbcb98fbd7aafbce98fcdbb0eeb173dfb17bbc8143bc956af9e6c7feecc4fffde6fffff2fefff9fff9e0fef6e0ffe5c1fee1befcd7b6fbc09ff9c7adfecaadfbc7a8fec79cfedfc4fcc795ffdbb3f9b56ef5b277fbbd84fcefd9fffffffefffffefdfffed0a8fcb881f18c47e49b5bd77e3ceea66afbb97bfed1a1ffd5a7fcceaaf3ae8afbd5d0fed1c7ffe2deffdbcdfee5d9fed1b6ffe5d0fed5b4fee1c2fed4a7ffe9cdffd29fffdcaefcc986fed096f3b46ddba870bc7931aa7946f9e6ccfef3d3fefffffffffffffffffefffffffffffffdf1fef5e1ffefddfedfc8ffe6d5ffdcc1ffe6cdffe5c1fef0dbffe1b9ffe8caf7ad6bf5c7a4fcdcb8fcf6e9ffffffffffffffffffffe6d3fec295f49756edae78db8c50e5a775f4aa6dffdbb8ffe3bfffedd5fed9bcffe6d9fed2beffecebffebe6fffffffff3e9fffcf9ffebd6fffdf6ffebd0fff9e9ffe9c4ffebcdfed49efee2bbeeb16ee4b27bbf8546b78e64';

class _EyeGrid {
  static List<double>? _cache;

  static List<double> get _rgb {
    final c = _cache;
    if (c != null) return c;
    final out = List<double>.filled(_kEyeCols * _kEyeRows * 3, 0);
    for (int i = 0; i < _kEyeCols * _kEyeRows; i++) {
      final v = int.parse(_kEyeCells.substring(i * 6, i * 6 + 6), radix: 16);
      out[i * 3] = ((v >> 16) & 0xFF) / 255;
      out[i * 3 + 1] = ((v >> 8) & 0xFF) / 255;
      out[i * 3 + 2] = (v & 0xFF) / 255;
    }
    return _cache = out;
  }

  static List<double>? _avg;

  /// Average colour of the whole grid (used to melt the side zones).
  static List<double> get average {
    final a = _avg;
    if (a != null) return a;
    final d = _rgb;
    final n = _kEyeCols * _kEyeRows;
    double r = 0, g = 0, b = 0;
    for (int i = 0; i < n; i++) {
      r += d[i * 3];
      g += d[i * 3 + 1];
      b += d[i * 3 + 2];
    }
    return _avg = <double>[r / n, g / n, b / n];
  }

  /// Bilinear sample at (u, v) in 0..1. Returns [r, g, b] in 0..1.
  static List<double> sample(double u, double v) {
    final data = _rgb;
    final x = (u * _kEyeCols - 0.5).clamp(0.0, _kEyeCols - 1.0);
    final y = (v * _kEyeRows - 0.5).clamp(0.0, _kEyeRows - 1.0);
    final x0 = x.floor(), y0 = y.floor();
    final x1 = math.min(x0 + 1, _kEyeCols - 1);
    final y1 = math.min(y0 + 1, _kEyeRows - 1);
    final fx = x - x0, fy = y - y0;
    final res = <double>[0, 0, 0];
    for (int k = 0; k < 3; k++) {
      final a = data[(y0 * _kEyeCols + x0) * 3 + k];
      final b = data[(y0 * _kEyeCols + x1) * 3 + k];
      final c = data[(y1 * _kEyeCols + x0) * 3 + k];
      final d = data[(y1 * _kEyeCols + x1) * 3 + k];
      res[k] = (a * (1 - fx) + b * fx) * (1 - fy) + (c * (1 - fx) + d * fx) * fy;
    }
    return res;
  }
}

class _DotEyes extends StatefulWidget {
  /// Width of the face itself (the part that holds the eyes).
  final double width;

  /// Height of the single eye strip.
  final double height;

  /// Extra width added on EACH side, as a fraction of [width]. The dots there
  /// shrink away to nothing, so the image fades out into the screen.
  final double expand;

  const _DotEyes({
    required this.width,
    required this.height,
    this.expand = 0,
  });

  static int extraCols(double expand) =>
      (_DotEyesPainter._outCols * expand).round();

  static double totalWidth(double width, double expand) =>
      width *
      (_DotEyesPainter._outCols + 2 * extraCols(expand)) /
      _DotEyesPainter._outCols;

  /// Height of ONE eye strip at the given face width.
  static double heightFor(double width) =>
      width / _DotEyesPainter._outCols * _DotEyesPainter._stripRows;

  @override
  State<_DotEyes> createState() => _DotEyesState();
}

class _DotEyesState extends State<_DotEyes> with TickerProviderStateMixin {
  // endless wave
  late final AnimationController _c = AnimationController(
    vsync: this,
    duration: const Duration(seconds: 5),
  )..repeat();

  // one-time intro: dots pop in, then pull together into the picture.
  // Driven by scroll direction: scrolling down reveals, scrolling up hides.
  late final AnimationController _intro = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 800),
  );

  ScrollPosition? _pos;
  double _lastPixels = 0;
  bool _posHooked = false;

  bool _onScreen() {
    final ro = context.findRenderObject();
    if (ro is! RenderBox || !ro.attached || !ro.hasSize) return false;
    final pos = ro.localToGlobal(Offset.zero);
    final screen = MediaQuery.sizeOf(context);
    return pos.dy < screen.height * 0.8 &&
        pos.dy + ro.size.height > screen.height * 0.2 &&
        pos.dx < screen.width &&
        pos.dx + ro.size.width > 0;
  }

  @override
  void initState() {
    super.initState();
    // If the eyes are already in view on first paint, reveal once.
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) return;
      if (_onScreen() && _intro.isDismissed) _intro.forward();
    });
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    final newPos = Scrollable.maybeOf(context)?.position;
    if (newPos != _pos) {
      _pos?.removeListener(_onScroll);
      _pos = newPos;
      _posHooked = false;
      if (_pos != null) {
        _lastPixels = _pos!.pixels;
        _pos!.addListener(_onScroll);
        _posHooked = true;
      }
    }
  }

  void _onScroll() {
    if (!mounted || _pos == null) return;
    final cur = _pos!.pixels;
    final delta = cur - _lastPixels;
    if (delta.abs() < 2) return;
    _lastPixels = cur;
    if (delta > 0) {
      // Scrolling down -> appear (only when in view so it feels connected).
      if (_onScreen()) {
        if (!_intro.isCompleted && _intro.status != AnimationStatus.forward) {
          _intro.forward();
        }
      }
    } else {
      // Scrolling up -> vanish.
      if (!_intro.isDismissed && _intro.status != AnimationStatus.reverse) {
        _intro.reverse();
      }
    }
  }

  @override
  void dispose() {
    if (_posHooked) _pos?.removeListener(_onScroll);
    _c.dispose();
    _intro.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: _DotEyes.totalWidth(widget.width, widget.expand),
      height: widget.height,
      child: RepaintBoundary(
        child: AnimatedBuilder(
          animation: Listenable.merge([_c, _intro]),
          builder: (_, __) => CustomPaint(
            painter: _DotEyesPainter(
              _c.value,
              _DotEyes.extraCols(widget.expand),
              Curves.easeInOutCubic.transform(_intro.value),
            ),
          ),
        ),
      ),
    );
  }
}

class _DotEyesPainter extends CustomPainter {
  final double t; // 0..1 looping
  final int extra; // extra dot columns on each side
  final double intro; // 0 = nothing, 1 = finished picture
  _DotEyesPainter(this.t, this.extra, this.intro);

  /// Cheap deterministic 0..1 noise per dot.
  static double _hash(int a, int b, int seed) {
    int h = (a * 73856093) ^ (b * 19349663) ^ (seed * 83492791);
    h = (h ^ (h >> 13)) * 1274126177;
    h = h ^ (h >> 16);
    return (h & 0xFFFF) / 65535.0;
  }

  /// Dots across the width. Higher = finer halftone.
  static const int _outCols = 96;

  /// Dot rows that make up one eye strip.
  static const int _stripRows = 30;

  /// Rows at the top/bottom where the dots shrink away (soft edge, no shadow).
  static const int _edgeRows = 4;

  // Warm duotone ramp (shadow → mid → highlight) so even dark areas read as
  // orange-brown halftone instead of black holes.
  static const List<Color> _ramp = <Color>[
    Color(0xFF2A1208),
    Color(0xFF8A3C14),
    Color(0xFFE2702A),
    Color(0xFFFFDDB8),
  ];
  static const List<double> _rampStops = <double>[0.0, 0.38, 0.7, 1.0];

  static Color _rampAt(double x) {
    x = x.clamp(0.0, 1.0);
    for (int i = 0; i < _ramp.length - 1; i++) {
      if (x <= _rampStops[i + 1]) {
        final k = (x - _rampStops[i]) / (_rampStops[i + 1] - _rampStops[i]);
        return Color.lerp(_ramp[i], _ramp[i + 1], k)!;
      }
    }
    return _ramp.last;
  }

  /// Colour of the eye strip at a (fractional) strip row, 0.._stripRows.
  static List<double> _strip(double u, double row) =>
      _EyeGrid.sample(u, (row / _stripRows).clamp(0.0, 1.0));

  @override
  void paint(Canvas canvas, Size size) {
    final totalCols = _outCols + 2 * extra;
    final pitch = size.width / totalCols;
    final rows = _stripRows;
    final avg = _EyeGrid.average;
    final paint = Paint()..isAntiAlias = true;

    for (int r = 0; r < rows; r++) {
      // Soft top/bottom edge: dots shrink over the first/last few rows.
      final edge = math.min(r, rows - 1 - r) / _edgeRows;
      final edgeFade = edge >= 1 ? 1.0 : edge * edge * (3 - 2 * edge);
      final double vAll = (r + 0.5) / rows;

      for (int c = 0; c < totalCols; c++) {
        // u is 0..1 across the face; <0 and >1 lie in the faded side zones.
        final u = (c - extra + 0.5) / _outCols;

        List<double> px = _strip(u, r + 0.5);

        // Side zones: melt the stretched edge colours into the average skin
        // tone so no dark horizontal streaks run out to the screen edges.
        final double outside = u < 0 ? -u : (u > 1 ? u - 1 : 0.0);
        double fade = 1;
        if (extra > 0 && outside > 0) {
          final kk = (outside / (extra / _outCols)).clamp(0.0, 1.0);
          final melt = math.min(1.0, kk * 1.6);
          px = <double>[
            px[0] + (avg[0] - px[0]) * melt,
            px[1] + (avg[1] - px[1]) * melt,
            px[2] + (avg[2] - px[2]) * melt,
          ];
          final smooth = kk * kk * (3 - 2 * kk);
          fade = math.pow(1 - smooth, 1.3).toDouble();
        }

        final lum = 0.2126 * px[0] + 0.7152 * px[1] + 0.0722 * px[2];

        // Travelling wave (loops seamlessly).
        final phase = 2 * math.pi * (t - u * 1.6 - vAll * 0.9);
        final phase2 = 2 * math.pi * (2 * t + u * 3.1 + vAll * 2.0);
        final wave = math.sin(phase) + 0.3 * math.sin(phase2);
        final crest = (0.5 + 0.5 * math.sin(phase)).clamp(0.0, 1.0);

        final amp = pitch * 0.4;
        final dy = wave * amp;
        final dx = math.cos(phase) * amp * 0.35;

        // ── intro: dots pop in at random, then grow + fly into place ─────────
        double grow = 1; // 0 = tiny orange speck, 1 = final dot
        double scatterX = 0, scatterY = 0;
        if (intro < 1) {
          final h1 = _hash(r, c, 1);
          final appearAt = h1 * 0.5; // random pop-in moment
          if (intro <= appearAt) continue;
          // dots near the face centre settle first, edges last
          final dCenter = ((u - 0.5).abs() * 1.4 + (vAll - 0.5).abs()).clamp(0.0, 1.2);
          final start = appearAt + 0.06 + dCenter * 0.12;
          final x = ((intro - start) / 0.42).clamp(0.0, 1.0);
          grow = x * x * (3 - 2 * x);
          final spread = (1 - grow) * (1 - grow);
          scatterX = (_hash(r, c, 2) - 0.5) * pitch * 14 * spread;
          scatterY = (_hash(r, c, 3) - 0.5) * pitch * 14 * spread;
        }

        // Dot size: never vanishes in the shadows, grows with brightness.
        final base = 0.34 + 0.66 * math.pow(lum, 0.85).toDouble();
        final fullRadius = pitch * 0.5 * base * (0.94 + 0.2 * crest) * fade * edgeFade;
        final speck = pitch * 0.16 * fade * edgeFade;
        final radius = (speck + (fullRadius - speck) * grow).clamp(0.0, pitch * 0.55);
        if (radius < 0.35) continue;

        // Colour: source tinted into the brand orange ramp, glowing on crests.
        final src = Color.fromRGBO(
          (px[0] * 255).round(),
          (px[1] * 255).round(),
          (px[2] * 255).round(),
          1,
        );
        Color col = Color.lerp(src, _rampAt(math.pow(lum, 0.9).toDouble()), 0.6)!;
        col = Color.lerp(col, const Color(0xFFFFFFFF), 0.18 * crest * lum)!;
        // while arriving, dots are plain brand-orange specks
        col = Color.lerp(const Color(0xFFE2702A), col, grow)!;
        paint.color = col;

        canvas.drawCircle(
          Offset(
            (c + 0.5) * pitch + (dx * grow) + scatterX,
            (r + 0.5) * pitch + (dy * grow) + scatterY,
          ),
          radius,
          paint,
        );
      }
    }
  }

  @override
  bool shouldRepaint(covariant _DotEyesPainter old) =>
      old.t != t || old.extra != extra || old.intro != intro;
}

// ══════════════════════════════════════════════════════════════════════════════
//  TIMELINE RAIL  – glowing pulsing node + fading line
// ══════════════════════════════════════════════════════════════════════════════
class _TimelineRail extends StatefulWidget {
  const _TimelineRail();

  @override
  State<_TimelineRail> createState() => _TimelineRailState();
}

class _TimelineRailState extends State<_TimelineRail>
    with SingleTickerProviderStateMixin {
  late final AnimationController _c = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 1800),
  )..repeat();

  @override
  void dispose() {
    _c.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        const SizedBox(height: 46),
        SizedBox(
          width: 20,
          height: 20,
          child: AnimatedBuilder(
            animation: _c,
            builder: (_, __) {
              final t = Curves.easeOut.transform(_c.value);
              return Stack(
                alignment: Alignment.center,
                children: [
                  Container(
                    width: 10 + 10 * t,
                    height: 10 + 10 * t,
                    decoration: BoxDecoration(
                      shape: BoxShape.circle,
                      color: AppColors.orange.withOpacity(0.5 * (1 - t)),
                    ),
                  ),
                  Container(
                    width: 10,
                    height: 10,
                    decoration: BoxDecoration(
                      shape: BoxShape.circle,
                      color: AppColors.orange,
                      boxShadow: [
                        BoxShadow(
                          color: AppColors.orange.withOpacity(0.8),
                          blurRadius: 12,
                        ),
                      ],
                    ),
                  ),
                ],
              );
            },
          ),
        ),
        Expanded(
          child: Container(
            width: 2,
            margin: const EdgeInsets.only(top: 8),
            decoration: BoxDecoration(
              gradient: LinearGradient(
                begin: Alignment.topCenter,
                end: Alignment.bottomCenter,
                colors: [
                  AppColors.orange,
                  AppColors.orange.withOpacity(0),
                ],
              ),
            ),
          ),
        ),
      ],
    );
  }
}

// ══════════════════════════════════════════════════════════════════════════════
//  SPOTLIGHT CARD  – gradient border + glow that follows the cursor
// ══════════════════════════════════════════════════════════════════════════════
class _SpotlightCard extends StatefulWidget {
  final Widget child;
  final bool isMobile;
  const _SpotlightCard({required this.child, required this.isMobile});

  @override
  State<_SpotlightCard> createState() => _SpotlightCardState();
}

class _SpotlightCardState extends State<_SpotlightCard> {
  // Alignment (-1..1) of the glow; null = hidden.
  final ValueNotifier<Alignment?> _glow = ValueNotifier(null);

  @override
  void dispose() {
    _glow.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return RepaintBoundary(
      child: LayoutBuilder(
        builder: (context, box) {
          return MouseRegion(
            onHover: (e) {
              final w = box.maxWidth <= 0 ? 1 : box.maxWidth;
              final h = box.maxHeight.isFinite && box.maxHeight > 0
                  ? box.maxHeight
                  : 600.0;
              _glow.value = Alignment(
                (e.localPosition.dx / w) * 2 - 1,
                (e.localPosition.dy / h) * 2 - 1,
              );
            },
            onExit: (_) => _glow.value = null,
            child: Container(
              padding: const EdgeInsets.all(1.2),
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(24),
                gradient: LinearGradient(
                  begin: Alignment.topLeft,
                  end: Alignment.bottomRight,
                  colors: [
                    AppColors.orange.withOpacity(0.7),
                    AppColors.white.withOpacity(0.08),
                    AppColors.white.withOpacity(0.04),
                    AppColors.orange.withOpacity(0.25),
                  ],
                  stops: const [0, 0.35, 0.7, 1],
                ),
              ),
              child: ClipRRect(
                borderRadius: BorderRadius.circular(23),
                child: Stack(
                  children: [
                    Positioned.fill(
                      child: Container(color: const Color(0xFF0A0A0A)),
                    ),
                    // Ghost outlined word
                    if (!widget.isMobile)
                      Positioned(
                        right: -10,
                        bottom: -34,
                        child: IgnorePointer(
                          child: Text(
                            'NOW',
                            style: TextStyle(
                              fontFamily: 'selznick',
                              fontSize: 190,
                              height: 1,
                              foreground: Paint()
                                ..style = PaintingStyle.stroke
                                ..strokeWidth = 1.2
                                ..color = AppColors.white.withOpacity(0.07),
                            ),
                          ),
                        ),
                      ),
                    // Cursor glow
                    Positioned.fill(
                      child: IgnorePointer(
                        child: ValueListenableBuilder<Alignment?>(
                          valueListenable: _glow,
                          builder: (_, a, __) => AnimatedOpacity(
                            duration: const Duration(milliseconds: 250),
                            opacity: a == null ? 0 : 1,
                            child: DecoratedBox(
                              decoration: BoxDecoration(
                                gradient: RadialGradient(
                                  center: a ?? Alignment.center,
                                  radius: 0.75,
                                  colors: [
                                    AppColors.orange.withOpacity(0.16),
                                    AppColors.orange.withOpacity(0),
                                  ],
                                ),
                              ),
                            ),
                          ),
                        ),
                      ),
                    ),
                    Padding(
                      padding: EdgeInsets.symmetric(
                        horizontal: widget.isMobile ? 22 : 44,
                        vertical: widget.isMobile ? 26 : 38,
                      ),
                      child: widget.child,
                    ),
                  ],
                ),
              ),
            ),
          );
        },
      ),
    );
  }
}

// ══════════════════════════════════════════════════════════════════════════════
//  CARD CONTENT
// ══════════════════════════════════════════════════════════════════════════════
class _CardContent extends StatelessWidget {
  final bool isMobile;
  const _CardContent({required this.isMobile});

  static const _points = [
    ('Design', 'Intuitive, user-centric interfaces'),
    ('Build', 'Responsive, high-performance applications'),
    ('Bridge', 'Pure aesthetics meets strict engineering'),
  ];

  @override
  Widget build(BuildContext context) {
    final dim = AppColors.white.withOpacity(0.5);

    final status = Container(
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
      decoration: BoxDecoration(
        color: AppColors.orange.withOpacity(0.12),
        borderRadius: BorderRadius.circular(30),
        border: Border.all(color: AppColors.orange.withOpacity(0.45)),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Container(
            width: 8,
            height: 8,
            decoration: const BoxDecoration(
              color: AppColors.orange,
              shape: BoxShape.circle,
            ),
          ),
          const SizedBox(width: 10),
          const Text(
            'CURRENTLY WORKING',
            style: TextStyle(
              fontFamily: 'League Spartan',
              fontSize: 12,
              letterSpacing: 2.5,
              color: AppColors.white,
            ),
          ),
        ],
      ),
    );

    final dates = Text(
      'JUL 2025 — PRESENT',
      style: TextStyle(
        fontFamily: 'League Spartan',
        fontSize: 12,
        letterSpacing: 2.5,
        color: dim,
      ),
    );

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        RevealBox(
          delay: const Duration(milliseconds: 250),
          dy: 20,
          child: isMobile
              ? Wrap(
                  crossAxisAlignment: WrapCrossAlignment.center,
                  spacing: 16,
                  runSpacing: 12,
                  children: [status, dates],
                )
              : Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [status, dates],
                ),
        ),
        SizedBox(height: isMobile ? 22 : 30),

        RevealText(
          'UI/UX & Front-End\nEngineer.',
          delay: const Duration(milliseconds: 350),
          stagger: const Duration(milliseconds: 90),
          style: TextStyle(
            fontSize: isMobile ? 34 : 54,
            fontFamily: 'selznick',
            fontWeight: FontWeight.normal,
            color: AppColors.white,
            height: 1.1,
            letterSpacing: 1,
          ),
        ),
        const SizedBox(height: 14),

        RevealBox(
          delay: const Duration(milliseconds: 600),
          dy: 20,
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(
                'at  ',
                style: TextStyle(
                  fontFamily: 'League Spartan',
                  fontSize: isMobile ? 18 : 22,
                  color: AppColors.white.withOpacity(0.55),
                ),
              ),
              Flexible(child: _CompanyLink(isMobile: isMobile)),
            ],
          ),
        ),
        SizedBox(height: isMobile ? 24 : 30),

        // ── What I do (numbered, hoverable rows) ────────────────────────────
        for (int i = 0; i < _points.length; i++)
          RevealBox(
            delay: Duration(milliseconds: 800 + i * 120),
            dy: 20,
            child: _PointRow(
              index: i + 1,
              title: _points[i].$1,
              text: _points[i].$2,
              isMobile: isMobile,
              isLast: i == _points.length - 1,
            ),
          ),
      ],
    );
  }
}

// ── Numbered row with hover slide ─────────────────────────────────────────────
class _PointRow extends StatefulWidget {
  final int index;
  final String title;
  final String text;
  final bool isMobile;
  final bool isLast;

  const _PointRow({
    required this.index,
    required this.title,
    required this.text,
    required this.isMobile,
    required this.isLast,
  });

  @override
  State<_PointRow> createState() => _PointRowState();
}

class _PointRowState extends State<_PointRow> {
  bool _hover = false;

  @override
  Widget build(BuildContext context) {
    return MouseRegion(
      onEnter: (_) => setState(() => _hover = true),
      onExit: (_) => setState(() => _hover = false),
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 250),
        curve: Curves.easeOut,
        padding: EdgeInsets.only(
          top: 16,
          bottom: 16,
          left: _hover ? 12 : 0,
        ),
        decoration: BoxDecoration(
          border: Border(
            top: BorderSide(color: AppColors.white.withOpacity(0.1)),
            bottom: widget.isLast
                ? BorderSide(color: AppColors.white.withOpacity(0.1))
                : BorderSide.none,
          ),
        ),
        child: Row(
          children: [
            Text(
              widget.index.toString().padLeft(2, '0'),
              style: TextStyle(
                fontFamily: 'League Spartan',
                fontSize: 13,
                letterSpacing: 2,
                color: _hover
                    ? AppColors.orange
                    : AppColors.white.withOpacity(0.35),
              ),
            ),
            SizedBox(width: widget.isMobile ? 14 : 24),
            SizedBox(
              width: widget.isMobile ? 64 : 90,
              child: Text(
                widget.title.toUpperCase(),
                style: TextStyle(
                  fontFamily: 'League Spartan',
                  fontSize: 14,
                  letterSpacing: 2.5,
                  color: AppColors.white,
                ),
              ),
            ),
            Expanded(
              child: Text(
                widget.text,
                style: TextStyle(
                  fontFamily: 'League Spartan',
                  fontSize: widget.isMobile ? 14 : 16,
                  height: 1.4,
                  color: AppColors.white.withOpacity(_hover ? 0.95 : 0.65),
                ),
              ),
            ),
            AnimatedOpacity(
              duration: const Duration(milliseconds: 250),
              opacity: _hover ? 1 : 0,
              child: const Icon(
                Icons.arrow_outward_rounded,
                size: 18,
                color: AppColors.orange,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

// ── Company link ──────────────────────────────────────────────────────────────
class _CompanyLink extends StatefulWidget {
  final bool isMobile;
  const _CompanyLink({required this.isMobile});

  @override
  State<_CompanyLink> createState() => _CompanyLinkState();
}

class _CompanyLinkState extends State<_CompanyLink> {
  bool _hovered = false;

  Future<void> _open() async {
    final uri = Uri.parse(_kLinkedInPositionUrl);
    if (await canLaunchUrl(uri)) {
      await launchUrl(uri, mode: LaunchMode.externalApplication);
    }
  }

  @override
  Widget build(BuildContext context) {
    return MouseRegion(
      cursor: SystemMouseCursors.click,
      onEnter: (_) => setState(() => _hovered = true),
      onExit: (_) => setState(() => _hovered = false),
      child: GestureDetector(
        onTap: _open,
        child: Text(
          'Goran Apps',
          overflow: TextOverflow.ellipsis,
          style: TextStyle(
            fontFamily: 'League Spartan',
            fontSize: widget.isMobile ? 19 : 22,
            letterSpacing: 0.5,
            color: _hovered ? AppColors.white : AppColors.orange,
            decoration: TextDecoration.underline,
            decorationColor: AppColors.orange.withOpacity(0.5),
            decorationThickness: 1,
          ),
        ),
      ),
    );
  }
}