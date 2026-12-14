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
  // Category 0 = UI/UX (8 slots), 1 = SOFTWARE (7), 2 = HARDWARE (11).
  static const List<String> categoryLabels = [
    'UI / UX DESIGN',
    'SOFTWARE',
    'HARDWARE',
  ];

  static const List<List<String>> names = [
    [
      "UI/UX Project\n01",
      "UI/UX Project\n02",
      "UI/UX Project\n03",
      "UI/UX Project\n04",
      "UI/UX Project\n05",
      "UI/UX Project\n06",
      "UI/UX Project\n07",
      "UI/UX Project\n08",
    ],
    [
      "Pilgrim Management\nMobile Application",
      "Agri Vision\nAgriculture App",
      "Shop Hear\nBarcode Shopping",
      "Manage It\nCollege Portal",
      "Vaidyamithra\nMedi-Kiosk",
      "AI Mail\nManagement",
      "Face Attendance\nSystem",
    ],
    [
      "Human-Following\nTrolley",
      "Accident\nNotification System",
      "Home Cleaning\nRobot",
      "RC\nCar",
      "Surveillance\nRobot Car",
      "Metal-Finding\nRobot Car",
      "Agriculture Robot\nwith Node-RED",
      "Smart Irrigation\nSystem",
      "Smart Weather\nStation",
      "Drone\n(UAV)",
      "Fire-Fighting\nRobot",
    ],
  ];

  static const List<List<String>> descriptions = [
    [
      "UI/UX design project — images and case study coming soon.",
      "UI/UX design project — images and case study coming soon.",
      "UI/UX design project — images and case study coming soon.",
      "UI/UX design project — images and case study coming soon.",
      "UI/UX design project — images and case study coming soon.",
      "UI/UX design project — images and case study coming soon.",
      "UI/UX design project — images and case study coming soon.",
      "UI/UX design project — images and case study coming soon.",
    ],
    [
      "A centralized mobile platform designed to streamline crowd flow, darshan slot booking, temple schedules, accommodation, and real-time navigation/alerts for pilgrims.",
      "A smart agricultural management platform that monitors farm conditions, tracks crop health, analyzes soil/weather parameters, and delivers actionable farming recommendations.",
      "A self-checkout retail and shopping mall mobile app that lets shoppers scan product barcodes directly with their phones, manage a live digital cart, view offers, and pay without waiting in billing queues.",
      "An academic ERP web portal for managing student profiles, faculty workloads, attendance, timetables, internal marks, and institutional announcements.",
      "A hospital patient intake and clinical kiosk software that captures patient symptoms, vitals, and medical history before doctor consultations to speed up diagnosis and triage.",
      "An intelligent email productivity tool that filters and highlights important emails, generates concise quick summaries, and drafts context-aware reply text for one-click responses.",
      "An automated facial recognition attendance system equipped with anti-spoofing to detect photos or electronic screens (mobile phones/tablets) and eye-blink detection to verify real human liveness.",
    ],
    [
      "An autonomous smart trolley that locks onto a user and tracks their movement while maintaining a safe following distance and avoiding obstacles.",
      "An automated vehicle safety unit that detects collisions or sudden impacts/tilts and immediately transmits the live GPS location via SMS/alerts to emergency contacts.",
      "An autonomous floor-cleaning robot capable of navigating room layouts, avoiding walls/furniture, and sweeping or mopping surfaces.",
      "A wireless remote-controlled vehicle engineered for responsive steering, speed control, and maneuverability.",
      "A remotely operated mobile rover equipped with live video streaming for monitoring restricted, hazardous, or remote areas.",
      "A mobile detection rover designed to scan terrain and alert operators upon detecting buried or hidden metallic objects.",
      "An agricultural field robot integrated with a Node-RED IoT dashboard for real-time telemetry, soil/crop monitoring, and remote task control.",
      "An automated water-management system that monitors soil moisture and weather conditions to control water pumps/valves automatically, preventing over- or under-watering.",
      "An environmental monitoring unit that continuously logs local temperature, humidity, atmospheric pressure, rainfall, and air quality data.",
      "A multi-rotor unmanned aerial vehicle built for stabilized flight, aerial telemetry, and payload/camera mounting.",
      "An autonomous or semi-autonomous safety robot that detects flame/heat sources, navigates toward the fire, and activates an onboard extinguisher mechanism.",
    ],
  ];

  static const List<List<List<String>>> techStacks = [
    [
      ["Figma", "UI/UX Design"],
      ["Figma", "UI/UX Design"],
      ["Figma", "UI/UX Design"],
      ["Figma", "UI/UX Design"],
      ["Figma", "UI/UX Design"],
      ["Figma", "UI/UX Design"],
      ["Figma", "UI/UX Design"],
      ["Figma", "UI/UX Design"],
    ],
    [
      ["Flutter", "Node.js", "Python", "Firebase", "Google Maps SDK"],
      ["Flutter", "Python", "OpenCV", "YOLOv8", "MySQL"],
      ["Flutter", "ML Kit Barcode", "REST APIs", "Razorpay", "MySQL"],
      ["React", "JavaScript", "PHP", "MySQL"],
      ["React", "TypeScript", "Python", "LLM", "OCR", "MySQL"],
      ["Python", "Gmail API", "LLM / NLP", "React"],
      ["Python", "OpenCV", "MediaPipe", "Flask", "MySQL"],
    ],
    [
      ["ESP32", "Raspberry Pi", "YOLOv8", "L298N"],
      ["ESP32", "MPU6050", "NEO-6M GPS", "SIM800L GSM"],
      ["Arduino Uno", "ESP32", "Ultrasonic", "L298N"],
      ["Arduino", "ESP32", "nRF24L01", "Servo Motor"],
      ["ESP32-CAM", "Wi-Fi Streaming", "Pan-Tilt Servo"],
      ["Arduino", "ESP32", "Metal Detector", "L298N"],
      ["ESP32", "Node-RED", "MQTT", "Soil Sensors"],
      ["ESP8266", "ESP32", "Soil Moisture", "Relay", "Blynk"],
      ["ESP32", "BME280", "Air Quality", "MQTT"],
      ["Pixhawk", "BLDC Motors", "ESCs", "GPS Module"],
      ["Arduino Uno", "Flame Sensors", "Ultrasonic", "L298N"],
    ],
  ];

  static const String githubUrl = 'https://github.com/Nithesh-Shettygar';

  /// UI/UX projects (category 0) — 8 slots, no images yet. Drop images
  /// into assets/project/uiux/ and add a list here per project.
  static const List<String> uiuxPhotos = [];

  /// Real screenshots for Pilgrim Management (SOFTWARE, index 0).
  static const List<String> crowdPhotos = [
    'assets/project/crowd_management/crowd_01.jpg',
    'assets/project/crowd_management/crowd_02.jpg',
    'assets/project/crowd_management/crowd_03.jpg',
    'assets/project/crowd_management/crowd_04.jpg',
    'assets/project/crowd_management/crowd_05.jpg',
    'assets/project/crowd_management/crowd_06.jpg',
  ];

  /// Real screenshots for Agri Vision (SOFTWARE, index 1).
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

  /// Real screenshots for Shop Hear (SOFTWARE, index 2).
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

  /// Real screenshots for Vaidyamithra (SOFTWARE, index 4). Add more
  /// files to assets/project/medi_kiosk/ and extend this list.
  static const List<String> mediKioskPhotos = [
    'assets/project/medi_kiosk/medi_01.png',
    'assets/project/medi_kiosk/medi_02.png',
    'assets/project/medi_kiosk/medi_03.png',
  ];

  /// Manage It — College Portal (SOFTWARE index 3) — folder is empty.
  /// Drop screenshots into assets/project/college_portal/ as
  /// college_01.png, college_02.png … then list them here.
  static const List<String> collegePhotos = [];

  /// HARDWARE projects — no photos yet. Drop images into
  /// assets/project/hardware/ and add a list here per project.
  static const List<String> hardwarePhotos = [];

  // SOFTWARE covers, in display order (null = empty slot).
  static const List<String?> developmentImages = [
    'assets/project/crowd_management/crowd_01.jpg',
    'assets/project/agriculture/agri_01.png',
    'assets/project/barcode/barcode_01.png',
    null,
    'assets/project/medi_kiosk/medi_01.png',
    null, null,
  ];

  /// Number of projects in a category (0 = UI/UX 8, 1 = SOFTWARE 7,
  /// 2 = HARDWARE 11).
  static int countFor(int cat) =>
      names[cat.clamp(0, names.length - 1)].length;

  static int get projectCount => countFor(0);

  static String title(int cat, int i) =>
      names[cat % names.length][i % names[cat % names.length].length]
          .replaceAll('\n', ' ');

  static String description(int cat, int i) =>
      descriptions[cat % descriptions.length][i %
          descriptions[cat % descriptions.length].length];

  static List<String> stack(int cat, int i) =>
      techStacks[cat % techStacks.length][i %
          techStacks[cat % techStacks.length].length];

  /// Gallery for any project — real screenshots where available.
  /// Projects WITHOUT screenshots return an empty list so the UI can
  /// show a styled empty slot (gradient + pattern) instead of
  /// unrelated gallery images. Drop images in the matching
  /// assets/project/ folder and add them to the lists above.
  static List<String> photosFor(int category, int projectIndex) {
    if (category == 1) {
      // SOFTWARE: 0 Pilgrim, 1 Agri Vision, 2 Shop Hear,
      // 3 Manage It (college), 4 Vaidyamithra, 5 AI Mail, 6 Face Attendance.
      if (projectIndex == 0) return crowdPhotos;
      if (projectIndex == 1) return agriculturePhotos;
      if (projectIndex == 2) return barcodePhotos;
      if (projectIndex == 3) return collegePhotos;
      if (projectIndex == 4) return mediKioskPhotos;
      return const [];
    }
    if (category == 2) {
      // HARDWARE — empty slots until photos are added.
      return hardwarePhotos;
    }
    // UI/UX — 8 empty slots until design images are added.
    return uiuxPhotos;
  }

  /// True when a project has viewable images. Slots with no
  /// screenshots return false — UI shows empty placeholder.
  static bool hasRealPhotos(int category, int projectIndex) =>
      photosFor(category, projectIndex).isNotEmpty;

  /// Cover image for any project — real screenshot where available,
  /// null when the slot is intentionally empty (add images later).
  static String? coverPhoto(int category, int projectIndex) {
    final photos = photosFor(category, projectIndex);
    return photos.isNotEmpty ? photos.first : null;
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
      case 1: // SOFTWARE
        return const _CatStyle(_kOrange, AppColors.white, AppColors.black);
      case 2: // HARDWARE
        return const _CatStyle(AppColors.white, _kOrange, AppColors.black);
      default: // UI/UX
        return const _CatStyle(AppColors.black, AppColors.white, _kOrange);
    }
  }
}

// ─────────────────────────────────────────────────────────────────────────────
// CARD (on the landing page)
// ─────────────────────────────────────────────────────────────────────────────

class PremiumProjectCard extends StatefulWidget {
  final int index;
  final int categoryIndex; // 0: UI/UX, 1: Software, 2: Hardware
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