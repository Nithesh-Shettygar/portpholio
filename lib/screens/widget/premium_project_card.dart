// screens/widget/premium_project_card.dart
//
// UPDATED: every project page now opens the new cinematic showcase
// (project_showcase.dart). The old grid / detail / dribbble pages were
// removed because nothing opens them any more.
import 'dart:math' as math;

import 'package:flutter/material.dart';
import '../../utils/color.dart';
import 'project_showcase.dart';

const Color _kOrange = AppColors.orange;

// ─────────────────────────────────────────────────────────────────────────────
// DATA
// ─────────────────────────────────────────────────────────────────────────────

class ProjectData {
  static const List<String> categoryLabels = [
    'UI / UX DESIGN',
    'DEVELOPED',
    'IOT',
  ];

  static const List<List<String>> names = [
    [
      "Project\nNexus",
      "Nuro\nScoler",
      "Yenixa\n2025",
      "Yenixa\n2026",
      "NOVA\nGLASS",
      "ZENITH\nXR",
      "PULSE\nAR",
      "NEXUS\nPRO",
    ],
    [
      "Crowd Management\nApplication",
      "Agriculture Management\nApplication",
      "Placement\nPro",
      "Barcode Shopping\nApplication",
      "College Management\nPortal",
      "VaidyaMithra\nMedical Kiosk",
      "Mail Handling\nSoftware",
      "Face Attendance\nSystem",
    ],
    [
      "Smart Home\nHub",
      "Weather\nStation",
      "Soil Moisture\nMonitor",
      "Air Quality\nSensor",
      "Smart Door\nLock",
      "Energy\nMeter",
      "Water Level\nController",
      "Pet Feeder\nBot",
    ],
  ];

  static const List<List<String>> descriptions = [
    [
      "A next-generation flight tracking and aerodynamics visualization dashboard.",
      "A dark-mode exclusive fin-tech dashboard prioritizing user privacy.",
      "E-commerce platform for high-end optical gear with 3D rendering.",
      "Solar energy management system interface tracking output.",
      "Smart-glass OS interface prototype focusing on minimal eye-strain.",
      "Extended Reality spatial computing environment for architects.",
      "Augmented reality fitness application tracking biometrics.",
      "Professional networking hub for creatives with secure messaging.",
    ],
    [
      "An application for managing crowds and coordinating related operations.",
      "An application for managing agriculture activities and information.",
      "A placement management project for handling placement activities.",
      "A shopping application that uses barcodes to identify products.",
      "A portal for college information and management.",
      "Medical kiosk software for recording patient case information.",
      "Software for handling and organizing email.",
      "A system for recording attendance using face recognition.",
    ],
    [
      "Central hub controlling lights, fans and appliances over Wi-Fi with schedules and voice control.",
      "Solar-powered station reporting temperature, humidity and rainfall to a live dashboard.",
      "Field sensor network tracking soil moisture and auto-triggering drip irrigation.",
      "Indoor air monitor tracking PM2.5, CO2 and VOCs with instant phone alerts.",
      "Keyless entry with fingerprint, RFID and remote unlock from your phone.",
      "Real-time power usage tracking per appliance with monthly insights.",
      "Automatic overhead-tank control with dry-run protection and level alerts.",
      "Scheduled pet feeding with portion control and a live camera feed.",
    ],
  ];

  static const List<List<List<String>>> techStacks = [
    [
      ["Flutter"],
      ["Flutter"],
      ["Flutter"],
      ["Flutter"],
      ["Flutter"],
      ["Flutter"],
      ["Flutter"],
      ["Flutter"],
    ],
    [
      ["Flutter", "Python"],
      ["HTML", "CSS", "JavaScript", "Python", "MongoDB"],
      ["Flutter", "Python", "MySQL"],
      ["Flutter", "Python", "MySQL"],
      ["HTML", "CSS", "JavaScript", "Python", "MySQL"],
      ["HTML", "CSS", "JavaScript", "Python", "MySQL"],
      ["React", "Python", "ML"],
      ["HTML", "CSS", "JavaScript", "Python", "MySQL"],
    ],
    [
      ["Flutter", "ESP32", "MQTT"],
      ["Arduino", "Flutter", "Firebase"],
      ["ESP8266", "Flutter", "MQTT"],
      ["ESP32", "Flutter", "Firebase"],
      ["Arduino", "Flutter", "Bluetooth"],
      ["ESP32", "Python", "MQTT"],
      ["Arduino", "Flutter", "GSM"],
      ["ESP32-CAM", "Flutter", "Firebase"],
    ],
  ];

  static const String githubUrl = 'https://github.com/Nithesh-Shettygar';
  static const List<String> uiUxVideos = [
    'assets/video/0.mp4',
    'assets/video/1.mp4',
    'assets/video/nuro_scoler_watch.mp4',
  ];

  static const List<String> iotVideos = [
    'assets/video/0.mp4',
    'assets/video/1.mp4',
    'assets/video/nuro_scoler_watch.mp4',
  ];

  static String uiUxVideo(int projectIndex) =>
      uiUxVideos[projectIndex % uiUxVideos.length];

  /// Video for any video-led category (0 = UI/UX, 2 = IoT).
  static String videoFor(int category, int projectIndex) {
    final list = category == 2 ? iotVideos : uiUxVideos;
    return list[projectIndex % list.length];
  }

  /// One gallery photo per project. Replace these with real project
  /// screenshots / hardware photos for a much stronger showcase.
  static const List<String> showcaseFiles = [
    '001.jpg',
    '003.jpg',
    '004.jpg',
    '005.jpg',
    '006.jpg',
    '007.jpg',
    '008.jpg',
    '009.jpg',
    '010.jpg',
    '011.jpg',
    '012.jpg',
    '021.jpg',
    '022.jpg',
  ];

  static String showcasePhoto(int projectIndex) =>
      'assets/gallery/${showcaseFiles[projectIndex % showcaseFiles.length]}';
  static const int galleryPhotoCount = 20;

  /// Real screenshots for Crowd Management Application
  /// (DEVELOPED category, index 0).
  static const List<String> crowdPhotos = [
    'assets/project/crowd_management/crowd_01.jpg',
    'assets/project/crowd_management/crowd_02.jpg',
    'assets/project/crowd_management/crowd_03.jpg',
    'assets/project/crowd_management/crowd_04.jpg',
    'assets/project/crowd_management/crowd_05.jpg',
    'assets/project/crowd_management/crowd_06.jpg',
  ];

  /// Real screenshots for Agriculture Management Application
  /// (DEVELOPED category, index 1).
  static const List<String> agriculturePhotos = [
    'assets/project/agriculture/agri_01.png',
    'assets/project/agriculture/agri_02.png',
    'assets/project/agriculture/agri_03.png',
    'assets/project/agriculture/agri_04.png',
    'assets/project/agriculture/agri_05.png',
    'assets/project/agriculture/agri_06.png',
    'assets/project/agriculture/agri_07.png',
    'assets/project/agriculture/agri_08.png',
    'assets/project/agriculture/agri_09.png',
    'assets/project/agriculture/agri_10.png',
    'assets/project/agriculture/agri_11.png',
    'assets/project/agriculture/agri_12.png',
  ];

  /// Real screenshots for Barcode Shopping Application
  /// (DEVELOPED category, index 3).
  static const List<String> barcodePhotos = [
    'assets/project/barcode/barcode_01.png',
    'assets/project/barcode/barcode_02.png',
    'assets/project/barcode/barcode_03.png',
    'assets/project/barcode/barcode_04.png',
    'assets/project/barcode/barcode_05.png',
    'assets/project/barcode/barcode_06.png',
    'assets/project/barcode/barcode_07.png',
    'assets/project/barcode/barcode_08.png',
  ];

  /// Real screenshots for VaidyaMithra Medical Kiosk
  /// (DEVELOPED category, index 5). Add more files to
  /// assets/project/medi_kiosk/ and extend this list.
  static const List<String> mediKioskPhotos = [
    'assets/project/medi_kiosk/medi_01.png',
    'assets/project/medi_kiosk/medi_02.png',
    'assets/project/medi_kiosk/medi_03.png',
  ];

  /// College Management Portal (DEVELOPED index 4) — folder is empty.
  /// Drop screenshots into assets/project/college_portal/ as
  /// college_01.png, college_02.png … then list them here.
  static const List<String> collegePhotos = [];

  static const List<String?> developmentImages = [
    'assets/project/crowd_management/crowd_01.jpg',
    'assets/project/agriculture/agri_01.png',
    null,
    'assets/project/barcode/barcode_01.png',
    null,
    'assets/project/medi_kiosk/medi_01.png',
    null, null,
  ];

  static int get projectCount => 8;

  static String title(int cat, int i) =>
      names[cat % names.length][i % names[cat % names.length].length]
          .replaceAll('\n', ' ');

  static String description(int cat, int i) =>
      descriptions[cat % descriptions.length][i %
          descriptions[cat % descriptions.length].length];

  static List<String> stack(int cat, int i) =>
      techStacks[cat % techStacks.length][i %
          techStacks[cat % techStacks.length].length];

  static List<String> uiUxPhotos(int projectIndex) => List.generate(4, (index) {
    final photoNumber = (projectIndex * 4 + index) % galleryPhotoCount + 1;
    return 'assets/gallery/${photoNumber.toString().padLeft(3, '0')}.jpg';
  });

  /// Gallery for any project — real screenshots where available.
  /// DEVELOPED projects WITHOUT real screenshots return an empty list
  /// so the UI can show a styled empty slot (gradient + pattern)
  /// instead of unrelated gallery images. Just drop images in the
  /// matching assets/project/ folder and add them to the list above.
  static List<String> photosFor(int category, int projectIndex) {
    if (category == 1) {
      if (projectIndex == 0) return crowdPhotos;
      if (projectIndex == 1) return agriculturePhotos;
      if (projectIndex == 3) return barcodePhotos;
      if (projectIndex == 4) return collegePhotos;
      if (projectIndex == 5) return mediKioskPhotos;
      return const [];
    }
    return uiUxPhotos(projectIndex);
  }

  /// True when a project has viewable images. DEVELOPED slots with
  /// no screenshots return false — UI shows empty placeholder.
  static bool hasRealPhotos(int category, int projectIndex) =>
      photosFor(category, projectIndex).isNotEmpty;

  /// Cover image for any project — real screenshot where available,
  /// null when the slot is intentionally empty (add images later).
  static String? coverPhoto(int category, int projectIndex) {
    final photos = photosFor(category, projectIndex);
    if (photos.isNotEmpty) return photos.first;
    if (category == 1) return null;
    return showcasePhoto(projectIndex);
  }

  static String? developmentImage(int projectIndex) =>
      developmentImages[projectIndex % developmentImages.length];
}

class _CatStyle {
  final Color bg;
  final Color border;
  final Color text;
  const _CatStyle(this.bg, this.border, this.text);

  static _CatStyle of(int cat) {
    switch (cat) {
      case 1:
        return const _CatStyle(_kOrange, AppColors.white, AppColors.black);
      case 2:
        return const _CatStyle(AppColors.white, _kOrange, AppColors.black);
      default:
        return const _CatStyle(AppColors.black, AppColors.white, _kOrange);
    }
  }
}

// ─────────────────────────────────────────────────────────────────────────────
// CARD (on the landing page)
// ─────────────────────────────────────────────────────────────────────────────

class PremiumProjectCard extends StatefulWidget {
  final int index;
  final int categoryIndex; // 0: UI/UX, 1: Development, 2: IoT
  final bool? forceHovered;

  const PremiumProjectCard({
    super.key,
    required this.index,
    this.categoryIndex = 0,
    this.forceHovered,
  });

  @override
  State<PremiumProjectCard> createState() => _PremiumProjectCardState();
}

class _PremiumProjectCardState extends State<PremiumProjectCard> {
  bool _localHover = false;
  bool get isHovered => widget.forceHovered ?? _localHover;

  @override
  Widget build(BuildContext context) {
    final bool isMobile = MediaQuery.of(context).size.width <= 800;

    final double cardWidth = isMobile ? 168 : 300;
    final double cardHeight = isMobile ? 108 : 190;
    final double borderWidth = isMobile ? 5 : 8;
    final double cut = isMobile ? 14 : 24;
    final double titleFontSize = isMobile ? 14 : 22;

    final style = _CatStyle.of(widget.categoryIndex);
    final title = ProjectData.title(widget.categoryIndex, widget.index);

    return MouseRegion(
      onEnter: (_) => setState(() => _localHover = true),
      onExit: (_) => setState(() => _localHover = false),
      cursor: SystemMouseCursors.click,
      child: GestureDetector(
        onTap: () => openShowcase(
          context,
          category: widget.categoryIndex,
          index: widget.index,
        ),
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 250),
          curve: Curves.easeOutCubic,
          width: cardWidth,
          height: cardHeight,
          transform: Matrix4.identity()
            ..scale(isMobile ? 1.0 : (isHovered ? 1.06 : 1.0)),
          transformAlignment: Alignment.center,
          decoration: BoxDecoration(
            boxShadow: [
              BoxShadow(
                color: (isHovered ? _kOrange : AppColors.white).withOpacity(
                  isHovered ? 0.45 : 0.10,
                ),
                blurRadius: isHovered ? 34 : 18,
                spreadRadius: isHovered ? 2 : 0,
              ),
            ],
          ),
          child: ClipPath(
            clipper: _ChamferClipper(cut),
            child: Container(
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  begin: Alignment.topLeft,
                  end: Alignment.bottomRight,
                  colors: [
                    style.border,
                    Color.lerp(style.border, _kOrange, 0.35)!,
                  ],
                ),
              ),
              padding: EdgeInsets.all(borderWidth),
              child: ClipPath(
                clipper: _ChamferClipper(
                  (cut - borderWidth * 1.4).clamp(4.0, cut),
                ),
                child: Container(
                  decoration: BoxDecoration(
                    gradient: LinearGradient(
                      begin: Alignment.topCenter,
                      end: Alignment.bottomCenter,
                      colors: [
                        Color.lerp(style.bg, AppColors.white, 0.10)!,
                        style.bg,
                        Color.lerp(style.bg, AppColors.black, 0.25)!,
                      ],
                      stops: const [0.0, 0.45, 1.0],
                    ),
                  ),
                  child: Stack(
                    children: [
                      Positioned(
                        left: 0,
                        right: 0,
                        top: 0,
                        height: cardHeight * 0.42,
                        child: Container(
                          decoration: BoxDecoration(
                            gradient: LinearGradient(
                              begin: Alignment.topCenter,
                              end: Alignment.bottomCenter,
                              colors: [
                                AppColors.white.withOpacity(
                                  isHovered ? 0.22 : 0.14,
                                ),
                                AppColors.white.withOpacity(0.0),
                              ],
                            ),
                          ),
                        ),
                      ),
                      Positioned(
                        top: -cardHeight * 0.25,
                        bottom: -cardHeight * 0.25,
                        left: cardWidth * 0.12,
                        width: cardWidth * 0.30,
                        child: Transform.rotate(
                          angle: 0.5,
                          child: Container(
                            decoration: BoxDecoration(
                              gradient: LinearGradient(
                                colors: [
                                  AppColors.white.withOpacity(0.0),
                                  AppColors.white.withOpacity(
                                    isHovered ? 0.14 : 0.08,
                                  ),
                                  AppColors.white.withOpacity(0.0),
                                ],
                              ),
                            ),
                          ),
                        ),
                      ),
                      Positioned(
                        left: 0,
                        right: 0,
                        bottom: 0,
                        child: Container(
                          height: 4,
                          decoration: BoxDecoration(
                            gradient: LinearGradient(
                              colors: [
                                _kOrange.withOpacity(0.0),
                                _kOrange,
                                _kOrange.withOpacity(0.0),
                              ],
                            ),
                          ),
                        ),
                      ),
                      Padding(
                        padding: EdgeInsets.fromLTRB(
                          isMobile ? 10 : 16,
                          isMobile ? 10 : 14,
                          isMobile ? 10 : 16,
                          isMobile ? 10 : 14,
                        ),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Row(
                              children: [
                                Text(
                                  (widget.index + 1)
                                      .toString()
                                      .padLeft(2, '0'),
                                  style: TextStyle(
                                    fontFamily: 'League Spartan',
                                    fontSize: isMobile ? 10 : 12,
                                    fontWeight: FontWeight.w800,
                                    letterSpacing: 2,
                                    color: style.text.withOpacity(0.55),
                                  ),
                                ),
                                const Spacer(),
                                Container(
                                  width: isMobile ? 7 : 9,
                                  height: isMobile ? 7 : 9,
                                  decoration: BoxDecoration(
                                    shape: BoxShape.circle,
                                    color: isHovered
                                        ? _kOrange
                                        : style.text.withOpacity(0.5),
                                    boxShadow: isHovered
                                        ? [
                                            BoxShadow(
                                              color: _kOrange.withOpacity(0.8),
                                              blurRadius: 8,
                                            ),
                                          ]
                                        : [],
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
                                    fontFamily: 'League Spartan',
                                    fontSize: titleFontSize,
                                    fontWeight: FontWeight.w700,
                                    letterSpacing: isMobile ? 1.2 : 2,
                                    color: style.text,
                                    height: 1.15,
                                  ),
                                ),
                              ),
                            ),
                            Row(
                              mainAxisAlignment: MainAxisAlignment.center,
                              children: [
                                Text(
                                  'OPEN',
                                  style: TextStyle(
                                    fontFamily: 'League Spartan',
                                    fontSize: isMobile ? 8 : 10,
                                    fontWeight: FontWeight.w800,
                                    letterSpacing: 3,
                                    color: style.text.withOpacity(
                                      isHovered ? 0.9 : 0.45,
                                    ),
                                  ),
                                ),
                                const SizedBox(width: 5),
                                Icon(
                                  Icons.arrow_outward,
                                  size: isMobile ? 10 : 12,
                                  color: style.text.withOpacity(
                                    isHovered ? 0.9 : 0.45,
                                  ),
                                ),
                              ],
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
      ),
    );
  }
}

/// Chamfered corners (top-right + bottom-left cut) for the UFO cards.
class _ChamferClipper extends CustomClipper<Path> {
  final double cut;
  const _ChamferClipper(this.cut);

  @override
  Path getClip(Size size) {
    final c = cut.clamp(0.0, math.min(size.width, size.height) / 2);
    return Path()
      ..moveTo(0, 0)
      ..lineTo(size.width - c, 0)
      ..lineTo(size.width, c)
      ..lineTo(size.width, size.height)
      ..lineTo(c, size.height)
      ..lineTo(0, size.height - c)
      ..close();
  }

  @override
  bool shouldReclip(covariant _ChamferClipper old) => old.cut != cut;
}

// ─────────────────────────────────────────────────────────────────────────────
// NAVIGATION HELPERS  — all routes now lead to the new showcase
// ─────────────────────────────────────────────────────────────────────────────

void openProjectsGallery(BuildContext context, {int initialCategory = 0}) {
  openShowcase(context, category: initialCategory, index: 0);
}

void openVideoShot(
  BuildContext context, {
  required int category,
  required int index,
}) {
  openShowcase(context, category: category, index: index);
}

void openUiUxShot(BuildContext context, {required int index}) {
  openShowcase(context, category: 0, index: index);
}

void openProjectDetail(
  BuildContext context, {
  required int category,
  required int index,
}) {
  openShowcase(context, category: category, index: index);
}

void openSectionPage(
  BuildContext context, {
  required int category,
  required int index,
  bool replace = false,
}) {
  openShowcase(context, category: category, index: index, replace: replace);
}