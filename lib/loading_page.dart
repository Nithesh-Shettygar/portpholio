import 'dart:math' as math;
import 'dart:ui';
import 'package:flutter/material.dart';

void main() => runApp(const MaterialApp(home: SmoothRopeScreen()));

class SmoothRopeScreen extends StatefulWidget {
  const SmoothRopeScreen({super.key});

  @override
  _SmoothRopeScreenState createState() => _SmoothRopeScreenState();
}

class _SmoothRopeScreenState extends State<SmoothRopeScreen> with SingleTickerProviderStateMixin {
  late AnimationController _controller;
  late Animation<double> _smoothAnimation;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      vsync: this,
      duration: const Duration(seconds: 6),
    )..repeat(reverse: true);

    // Using easeInOutCubic makes the start and end of the writing 
    // feel much more natural and less "digital."
    _smoothAnimation = CurvedAnimation(
      parent: _controller,
      curve: Curves.easeInOutCubic,
    );
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFF1A1A1A),
      body: Center(
        child: AnimatedBuilder(
          animation: _smoothAnimation,
          builder: (context, child) {
            return CustomPaint(
              painter: SmoothRopePainter(_smoothAnimation.value),
              size: const Size(400, 200),
            );
          },
        ),
      ),
    );
  }
}

class SmoothRopePainter extends CustomPainter {
  final double progress;
  final math.Random _rnd = math.Random(42); 

  SmoothRopePainter(this.progress);

  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..color = const Color(0xFFE5DCCB) // Rope Beige
      ..strokeWidth = 5.0
      ..style = PaintingStyle.stroke
      ..strokeCap = StrokeCap.round
      ..strokeJoin = StrokeJoin.round;

    final List<Offset> skeleton = [
      // N
      const Offset(20, 80), const Offset(20, 30), const Offset(50, 80), const Offset(50, 30),
      // I
      const Offset(65, 30), const Offset(85, 30), const Offset(75, 30), const Offset(75, 80), const Offset(65, 80), const Offset(85, 80),
      // T
      const Offset(100, 30), const Offset(130, 30), const Offset(115, 30), const Offset(115, 80),
      // H
      const Offset(145, 30), const Offset(145, 80), const Offset(145, 55), const Offset(170, 55), const Offset(170, 30), const Offset(170, 80),
      // E
      const Offset(205, 30), const Offset(185, 30), const Offset(185, 55), const Offset(200, 55), const Offset(185, 55), const Offset(185, 80), const Offset(205, 80),
      // S
      const Offset(235, 30), const Offset(215, 35), const Offset(215, 55), const Offset(235, 60), const Offset(235, 80), const Offset(215, 80),
      // H
      const Offset(250, 30), const Offset(250, 80), const Offset(250, 55), const Offset(275, 55), const Offset(275, 30), const Offset(275, 80),
    ];

    List<Offset> wobblyPoints = [];
    for (int i = 0; i < skeleton.length; i++) {
      double jitterX = (_rnd.nextDouble() - 0.5) * 4.0;
      double jitterY = (_rnd.nextDouble() - 0.5) * 6.0;
      wobblyPoints.add(Offset(skeleton[i].dx + jitterX, skeleton[i].dy + jitterY));
    }

    Path ropePath = Path();
    
    // Smooth drawing logic
    double totalSegments = (wobblyPoints.length - 1).toDouble();
    double currentSegmentFloat = progress * totalSegments;
    int fullSegments = currentSegmentFloat.floor();
    double partialSegment = currentSegmentFloat - fullSegments;

    if (wobblyPoints.isNotEmpty) {
      ropePath.moveTo(wobblyPoints[0].dx, wobblyPoints[0].dy);
      
      for (int i = 0; i < fullSegments; i++) {
        var p0 = wobblyPoints[i];
        var p1 = wobblyPoints[i + 1];
        var xc = (p0.dx + p1.dx) / 2;
        var yc = (p0.dy + p1.dy) / 2;
        ropePath.quadraticBezierTo(p0.dx, p0.dy, xc, yc);
      }

      // Draw the "active" leading edge of the rope smoothly
      if (fullSegments < wobblyPoints.length - 1) {
        var pStart = wobblyPoints[fullSegments];
        var pEnd = wobblyPoints[fullSegments + 1];
        
        double currentX = lerpDouble(pStart.dx, pEnd.dx, partialSegment)!;
        double currentY = lerpDouble(pStart.dy, pEnd.dy, partialSegment)!;
        
        ropePath.lineTo(currentX, currentY);
      }
    }

    // Add a dark "depth" path underneath
    canvas.drawPath(ropePath.shift(const Offset(2, 3)), Paint()
      ..color = Colors.black45
      ..strokeWidth = 5.0
      ..style = PaintingStyle.stroke
      ..strokeCap = StrokeCap.round);

    canvas.drawPath(ropePath, paint);
  }

  @override
  bool shouldRepaint(SmoothRopePainter old) => true;
}