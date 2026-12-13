// screens/widget/interactive_tilt.dart
//
// Shared micro-interactions used across the site:
//
//  * [TiltCard] — reference-style 3D tilt: follows the pointer with
//    perspective rotation, lifts slightly, and sweeps a soft glare
//    across the surface (desktop only).
//  * [TiltOnHover] — subtle tilt + lift without glare (small targets).
//  * [ScrollParallax] — gentle vertical drift driven by the section's
//    position in the viewport. Scroll-driven only, compositor-cheap
//    (a plain translate), so it adds no paint cost while idle.
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import '../../utils/color.dart';

/// Subtle 3D tilt on hover.
///
/// Tracks the pointer inside the child's bounds and rotates a few degrees
/// toward it, easing back flat on exit. Wrapped in an [AnimatedContainer]
/// so every pose change interpolates smoothly instead of snapping.
class TiltOnHover extends StatefulWidget {
  final Widget child;

  /// Max rotation per axis in radians. 0.07 ≈ 4°. Keep small.
  final double maxTilt;

  /// Scale while hovered. 1.02 reads as a gentle lift.
  final double hoverScale;

  final Duration duration;

  const TiltOnHover({
    super.key,
    required this.child,
    this.maxTilt = 0.07,
    this.hoverScale = 1.02,
    this.duration = const Duration(milliseconds: 180),
  });

  @override
  State<TiltOnHover> createState() => _TiltOnHoverState();
}

class _TiltOnHoverState extends State<TiltOnHover> {
  double _rx = 0.0;
  double _ry = 0.0;
  double _scale = 1.0;

  void _onEnter(_) {
    setState(() => _scale = widget.hoverScale);
  }

  void _onHover(PointerHoverEvent event) {
    final size = context.size;
    if (size == null || size.width <= 0 || size.height <= 0) return;
    final nx =
        ((event.localPosition.dx / size.width) - 0.5).clamp(-0.5, 0.5) * 2.0;
    final ny =
        ((event.localPosition.dy / size.height) - 0.5).clamp(-0.5, 0.5) * 2.0;
    setState(() {
      _ry = nx * widget.maxTilt;
      _rx = -ny * widget.maxTilt;
    });
  }

  void _onExit(_) {
    setState(() {
      _rx = 0.0;
      _ry = 0.0;
      _scale = 1.0;
    });
  }

  @override
  Widget build(BuildContext context) {
    final matrix = Matrix4.identity()
      ..setEntry(3, 2, 0.0012)
      ..rotateX(_rx)
      ..rotateY(_ry)
      ..scale(_scale);
    return MouseRegion(
      onEnter: _onEnter,
      onHover: _onHover,
      onExit: _onExit,
      child: AnimatedContainer(
        duration: widget.duration,
        curve: Curves.easeOutCubic,
        transform: matrix,
        transformAlignment: Alignment.center,
        child: widget.child,
      ),
    );
  }
}

/// Reference-style 3D tilt card (the effect from the reference video).
///
/// Follows the pointer with perspective rotation, lifts with a small scale,
/// and sweeps a soft glare across the surface — the classic "3D card hover".
/// Transform + opacity only (compositor-driven), so it holds 60fps even
/// inside scrolling lists. Mouse-only: on touch it renders flat.
class TiltCard extends StatefulWidget {
  final Widget child;

  /// Max rotation per axis in radians. 0.20 ≈ 11°. Reference-style cards
  /// sit around 10–14°.
  final double maxTilt;

  /// Scale while hovered. 1.04 reads as a gentle lift.
  final double hoverScale;

  /// Perspective distance in logical pixels. Smaller = more dramatic.
  final double perspective;

  final Duration duration;

  /// Must match the child's corner radius so the glare clips cleanly.
  final double borderRadius;

  /// Sweep a soft light across the surface while hovered.
  final bool glare;

  /// Peak glare brightness. Keep 0.10–0.22.
  final double glareOpacity;

  final MouseCursor cursor;

  const TiltCard({
    super.key,
    required this.child,
    this.maxTilt = 0.18,
    this.hoverScale = 1.04,
    this.perspective = 900,
    this.duration = const Duration(milliseconds: 160),
    this.borderRadius = 20,
    this.glare = true,
    this.glareOpacity = 0.20,
    this.cursor = MouseCursor.defer,
  });

  @override
  State<TiltCard> createState() => _TiltCardState();
}

class _TiltCardState extends State<TiltCard> {
  bool _hover = false;
  double _nx = 0.0; // -1 left … 1 right
  double _ny = 0.0; // -1 top … 1 bottom

  void _enter(_) => setState(() => _hover = true);

  void _update(PointerHoverEvent e) {
    final size = context.size;
    if (size == null || size.width <= 0 || size.height <= 0) return;
    setState(() {
      _nx = ((e.localPosition.dx / size.width) - 0.5).clamp(-0.5, 0.5) * 2.0;
      _ny = ((e.localPosition.dy / size.height) - 0.5).clamp(-0.5, 0.5) * 2.0;
    });
  }

  void _exit(_) => setState(() {
    _hover = false;
    _nx = 0.0;
    _ny = 0.0;
  });

  @override
  Widget build(BuildContext context) {
    final m = Matrix4.identity()
      ..setEntry(3, 2, 1 / widget.perspective)
      ..rotateX(-_ny * widget.maxTilt)
      ..rotateY(_nx * widget.maxTilt);
    if (_hover) m.scale(widget.hoverScale);
    return MouseRegion(
      cursor: widget.cursor,
      onEnter: _enter,
      onHover: _update,
      onExit: _exit,
      child: AnimatedContainer(
        duration: widget.duration,
        curve: Curves.easeOutCubic,
        transform: m,
        transformAlignment: Alignment.center,
        child: Stack(
          children: [
            widget.child,
            if (widget.glare)
              Positioned.fill(
                child: IgnorePointer(
                  child: AnimatedOpacity(
                    duration: const Duration(milliseconds: 200),
                    opacity: _hover ? 1.0 : 0.0,
                    child: ClipRRect(
                      borderRadius: BorderRadius.circular(
                        widget.borderRadius,
                      ),
                      child: Container(
                        decoration: BoxDecoration(
                          gradient: RadialGradient(
                            center: Alignment(_nx * 0.9, _ny * 0.9),
                            radius: 1.4,
                            colors: [
                              AppColors.white.withOpacity(
                                widget.glareOpacity,
                              ),
                              AppColors.white.withOpacity(0.0),
                            ],
                            stops: const [0.0, 0.55],
                          ),
                        ),
                        child: Container(
                          decoration: BoxDecoration(
                            gradient: LinearGradient(
                              begin: Alignment(-1.0 + _nx * 0.4, -1.0),
                              end: Alignment(1.0 + _nx * 0.4, 1.0),
                              colors: [
                                AppColors.white.withOpacity(0.10),
                                AppColors.white.withOpacity(0.0),
                                AppColors.black.withOpacity(0.08),
                              ],
                              stops: const [0.0, 0.45, 1.0],
                            ),
                          ),
                        ),
                      ),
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

/// Gentle vertical parallax driven by scroll.
///
/// Measures this widget's position in the viewport on every scroll frame
/// and drifts it by ±[shift] pixels (up when entering, settling as it
/// centers). Only a compositor translate — no repaint, no layout — and it
/// rebuilds only while its own offset actually changes.
class ScrollParallax extends StatefulWidget {
  final Widget child;

  /// Peak drift in logical pixels. 16–28 reads as depth without motion
  /// sickness. Keep small.
  final double shift;

  const ScrollParallax({super.key, required this.child, this.shift = 22.0});

  @override
  State<ScrollParallax> createState() => _ScrollParallaxState();
}

class _ScrollParallaxState extends State<ScrollParallax> {
  ScrollPosition? _pos;
  double _dy = 0.0;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    final p = Scrollable.maybeOf(context, axis: Axis.vertical)?.position;
    if (p != _pos) {
      _pos?.removeListener(_tick);
      _pos = p;
      _pos?.addListener(_tick);
      _tick();
    }
  }

  void _tick() {
    if (!mounted) return;
    final ro = context.findRenderObject();
    if (ro is! RenderBox || !ro.attached || !ro.hasSize) return;
    final viewH = MediaQuery.sizeOf(context).height;
    if (viewH <= 0) return;
    final top = ro.localToGlobal(Offset.zero).dy;
    final progress =
        ((viewH - top) / (viewH + ro.size.height)).clamp(0.0, 1.0);
    final dy = (0.5 - progress) * 2.0 * widget.shift;
    if ((dy - _dy).abs() > 0.25) {
      setState(() => _dy = dy);
    }
  }

  @override
  void dispose() {
    _pos?.removeListener(_tick);
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    if (_dy == 0.0) return widget.child;
    return Transform.translate(
      offset: Offset(0, _dy),
      child: widget.child,
    );
  }
}
