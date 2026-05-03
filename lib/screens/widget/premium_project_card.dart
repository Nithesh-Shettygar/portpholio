import 'package:flutter/material.dart';
import 'dart:ui';
import 'package:video_player/video_player.dart';

class PremiumProjectCard extends StatefulWidget {
  final int index;
  const PremiumProjectCard({super.key, required this.index});

  @override
  State<PremiumProjectCard> createState() => _PremiumProjectCardState();
}

class _PremiumProjectCardState extends State<PremiumProjectCard> {
  bool isHovered = false;

  // Data Lists
  final List<String> projectNames = [
    "Project\nNexus", "Nuro\nScoler", "Yenixa\n2025", "Yenixa\n2026",
    "NOVA\nGLASS", "ZENITH\nXR", "PULSE\nAR", "NEXUS\nPRO",
  ];

  final List<String> projectDescriptions = [
    "A next-generation flight tracking and aerodynamics visualization dashboard.",
    "A dark-mode exclusive fin-tech dashboard prioritizing user privacy.",
    "E-commerce platform for high-end optical gear with 3D rendering.",
    "Solar energy management system interface tracking output.",
    "Smart-glass OS interface prototype focusing on minimal eye-strain.",
    "Extended Reality spatial computing environment for architects.",
    "Augmented reality fitness application tracking biometrics.",
    "Professional networking hub for creatives with secure messaging.",
  ];

  final List<List<String>> techStacks = [
    ["Flutter", "WebGL"], ["React", "Node.js"], ["Flutter", "Three.js"], ["Vue.js", "AWS"],
    ["Flutter", "C++"], ["Unity", "C#"], ["Swift", "ARKit"], ["Flutter", "Supabase"],
  ];

  final List<bool> videoIsLandscape = [true, true, false, true, false, true, false, true];

  // --- POPUP DIALOG LOGIC ---
  void _showProjectDetails(BuildContext context) {
    final title = projectNames[widget.index % projectNames.length].replaceAll('\n', ' ');
    final description = projectDescriptions[widget.index % projectDescriptions.length];
    final tags = techStacks[widget.index % techStacks.length];
    final isLandscape = videoIsLandscape[widget.index % videoIsLandscape.length];
    final String videoPath = 'assets/videos/${widget.index % projectNames.length}.mp4';

    showGeneralDialog(
      context: context,
      barrierColor: Colors.black87,
      barrierDismissible: true,
      barrierLabel: 'Dismiss',
      transitionDuration: const Duration(milliseconds: 400),
      pageBuilder: (context, animation, secondaryAnimation) {
        final screenWidth = MediaQuery.of(context).size.width;
        final dialogWidth = isLandscape ? 560.0 : 340.0;
        final maxDialogWidth = screenWidth * 0.92;

        return Center(
          child: Material(
            color: Colors.transparent,
            child: Container(
              width: maxDialogWidth < dialogWidth ? maxDialogWidth : dialogWidth,
              padding: const EdgeInsets.all(32),
              decoration: BoxDecoration(
                color: const Color(0xFF0A0A0A),
                borderRadius: BorderRadius.circular(24),
                border: Border.all(color: const Color(0xFFF26A1B).withOpacity(0.5), width: 2),
                boxShadow: [
                  BoxShadow(
                    color: const Color(0xFFF26A1B).withOpacity(0.2),
                    blurRadius: 50,
                    spreadRadius: -10,
                  ),
                ],
              ),
              child: SingleChildScrollView(
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Expanded(
                          child: Text(
                            title.toUpperCase(),
                            style: const TextStyle(
                              fontFamily: 'gondens',
                              fontSize: 32,
                              color: Colors.white,
                              letterSpacing: 2,
                            ),
                          ),
                        ),
                        IconButton(
                          onPressed: () => Navigator.of(context).pop(),
                          icon: const Icon(Icons.close, color: Colors.white54),
                        ),
                      ],
                    ),
                    const SizedBox(height: 20),
                    ClipRRect(
                      borderRadius: BorderRadius.circular(20),
                      child: AspectRatio(
                        aspectRatio: isLandscape ? 16 / 9 : 9 / 16,
                        child: _ProjectVideoPlayer(assetPath: videoPath),
                      ),
                    ),
                    const SizedBox(height: 30),
                    const Text(
                      "OVERVIEW",
                      style: TextStyle(fontFamily: 'gondens', color: Color(0xFFF26A1B), fontSize: 14, letterSpacing: 2),
                    ),
                    const SizedBox(height: 10),
                    Text(
                      description,
                      style: TextStyle(color: Colors.white.withOpacity(0.7), fontSize: 14, height: 1.5),
                    ),
                    const SizedBox(height: 25),
                    Wrap(
                      spacing: 10,
                      runSpacing: 10,
                      children: tags.map((tag) => Container(
                        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                        decoration: BoxDecoration(
                          color: Colors.white.withOpacity(0.05),
                          borderRadius: BorderRadius.circular(50),
                          border: Border.all(color: Colors.white10),
                        ),
                        child: Text(tag, style: const TextStyle(color: Colors.white, fontSize: 11)),
                      )).toList(),
                    ),
                  ],
                ),
              ),
            ),
          ),
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    final bool isMobile = MediaQuery.of(context).size.width <= 800;
    
    // Previous Card UI Values
    final double cardWidth = isMobile ? 128 : 200;
    final double cardHeight = isMobile ? 172 : 260;
    final double borderWidth = isMobile ? 6 : 10;
    final double titleFontSize = isMobile ? 13 : 18;

    return MouseRegion(
      onEnter: (_) => setState(() => isHovered = true),
      onExit: (_) => setState(() => isHovered = false),
      cursor: SystemMouseCursors.click,
      child: GestureDetector(
        onTap: () => _showProjectDetails(context),
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 250),
          curve: Curves.easeOutCubic,
          width: cardWidth,
          height: cardHeight,
          transform: Matrix4.identity()
            ..scale(isMobile ? 1.0 : (isHovered ? 1.05 : 1.0)),
          transformAlignment: Alignment.center,
          decoration: BoxDecoration(
            // Previous Gradient Style
            gradient: const LinearGradient(
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
              colors: [
                Color(0xFF111111),
                Color(0xFF0B0B0B),
                Color(0xFF050505),
                Color(0xFF000000),
              ],
            ),
            borderRadius: BorderRadius.circular(20),
            // Previous Border Style
            border: Border.all(color: Colors.white, width: borderWidth),
          ),
          child: ClipRRect(
            borderRadius: BorderRadius.circular(16),
            child: Stack(
              alignment: Alignment.center,
              children: [
                // Internal Hover Overlay
                Positioned.fill(
                  child: Container(
                    decoration: BoxDecoration(
                      gradient: LinearGradient(
                        begin: Alignment.topLeft,
                        end: Alignment.bottomRight,
                        stops: const [0.0, 0.35, 0.7, 1.0],
                        colors: [
                          Colors.black.withOpacity(isHovered ? 0.15 : 0.08),
                          Colors.black.withOpacity(isHovered ? 0.08 : 0.04),
                          Colors.transparent,
                          Colors.black.withOpacity(isHovered ? 0.25 : 0.15),
                        ],
                      ),
                    ),
                  ),
                ),
                // Project Title
                Align(
                  alignment: Alignment.topCenter,
                  child: Padding(
                    padding: EdgeInsets.fromLTRB(
                      isMobile ? 10 : 16,
                      isMobile ? 12 : 18,
                      isMobile ? 10 : 16,
                      0,
                    ),
                    child: Text(
                      projectNames[widget.index % projectNames.length].replaceAll('\n', ' '),
                      textAlign: TextAlign.center,
                      style: TextStyle(
                        fontFamily: 'gondens', // Applied custom font
                        fontSize: titleFontSize,
                        fontWeight: FontWeight.w900,
                        letterSpacing: isMobile ? 1.2 : 2,
                        color: const Color(0xFFF26A1B), // Orange color from logic
                        height: 1.1,
                      ),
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

// Custom Video Player Component
class _ProjectVideoPlayer extends StatefulWidget {
  final String assetPath;
  const _ProjectVideoPlayer({required this.assetPath});

  @override
  State<_ProjectVideoPlayer> createState() => _ProjectVideoPlayerState();
}

class _ProjectVideoPlayerState extends State<_ProjectVideoPlayer> {
  late VideoPlayerController _controller;
  bool _initialized = false;

  @override
  void initState() {
    super.initState();
    _controller = VideoPlayerController.asset(widget.assetPath)
      ..initialize().then((_) {
        if (mounted) {
          setState(() => _initialized = true);
          _controller.setLooping(true);
          _controller.setVolume(0);
          _controller.play();
        }
      });
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return _initialized
        ? VideoPlayer(_controller)
        : const Center(child: CircularProgressIndicator(color: Color(0xFFF26A1B)));
  }
}