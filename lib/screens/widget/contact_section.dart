import 'package:flutter/material.dart';
import 'package:nithesh/screens/widget/interactive_tilt.dart';
import 'package:url_launcher/url_launcher.dart';
import 'package:font_awesome_flutter/font_awesome_flutter.dart';
import 'scroll_reveal.dart';
import '../../utils/color.dart';

class ContactSection extends StatefulWidget {
  final double screenWidth;
  final double screenHeight;

  const ContactSection({
    super.key,
    required this.screenWidth,
    required this.screenHeight,
  });

  @override
  State<ContactSection> createState() => _ContactSectionState();
}

class _ContactSectionState extends State<ContactSection>
    with SingleTickerProviderStateMixin {
  bool isEmailHovered = false;
  late AnimationController _pulseController;

  @override
  void initState() {
    super.initState();
    _pulseController = AnimationController(
      vsync: this,
      duration: const Duration(seconds: 2),
    )..repeat(reverse: true);
  }

  @override
  void dispose() {
    _pulseController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    bool isMobile = widget.screenWidth <= 800;

    // Dynamic sizing based on screen
    double titleSize = isMobile ? (widget.screenWidth < 380 ? 44 : 52) : 130;
    double letterSpace = isMobile ? 2 : 10;

    // Calculate indents for the cascade effect
    double step2Indent = isMobile ? 12 : widget.screenWidth * 0.08;
    double step3Indent = isMobile ? 24 : widget.screenWidth * 0.16;

    final base = TextStyle(
      fontSize: titleSize,
      fontFamily: 'selznick',
      fontWeight: FontWeight.normal,
      letterSpacing: letterSpace,
    );

    return Container(
      color: AppColors.black,
      padding: EdgeInsets.fromLTRB(
        widget.screenWidth > 900 ? widget.screenWidth * 0.1 : 20,
        isMobile ? 70 : 110, // was 90 / 150
        widget.screenWidth > 900 ? widget.screenWidth * 0.1 : 20,
        isMobile ? 36 : 40, // was 50
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // INTRO TEXT WITH PULSE
          RevealBox(
            dy: 20,
            child: Row(
              children: [
                AnimatedBuilder(
                  animation: _pulseController,
                  builder: (context, child) {
                    return Container(
                      width: 12,
                      height: 12,
                      decoration: BoxDecoration(
                        color: AppColors.orange,
                        shape: BoxShape.circle,
                        boxShadow: [
                          BoxShadow(
                            color: AppColors.orange.withOpacity(
                              0.6 * _pulseController.value,
                            ),
                            blurRadius: 10 * _pulseController.value,
                            spreadRadius: 4 * _pulseController.value,
                          ),
                        ],
                      ),
                    );
                  },
                ),
                const SizedBox(width: 16),
                Flexible(
                  child: Text(
                    'Got a project in mind?',
                    style: TextStyle(
                      fontFamily: 'Yellowtail',
                      fontWeight: FontWeight.normal,
                      color: AppColors.orange,
                      fontSize: 26,
                    ),
                  ),
                ),
              ],
            ),
          ),
          SizedBox(height: isMobile ? 32 : 28), // was 40

          // CASCADING TYPOGRAPHY – one FittedBox scales all 3 lines together,
          // so the cascade stays aligned and never overflows.
          ScrollParallax(
            shift: 20,
            child: FittedBox(
              fit: BoxFit.scaleDown,
              alignment: Alignment.centerLeft,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  RevealText(
                    "LET'S BUILD",
                    stagger: const Duration(milliseconds: 110),
                    style: base.copyWith(color: AppColors.white, height: 0.9),
                  ),
                  Padding(
                    padding: EdgeInsets.only(left: step2Indent),
                    child: RevealText(
                      "SOMETHING",
                      delay: const Duration(milliseconds: 200),
                      stagger: const Duration(milliseconds: 110),
                      style: base.copyWith(
                        color: AppColors.white.withOpacity(0.15),
                        height: 0.86,
                      ),
                    ),
                  ),
                  Padding(
                    padding: EdgeInsets.only(left: step3Indent),
                    child: RevealText(
                      "EXTRAORDINARY.",
                      delay: const Duration(milliseconds: 400),
                      style: base.copyWith(
                        fontSize: isMobile ? titleSize * 0.84 : titleSize,
                        color: AppColors.orange,
                        height: 0.86,
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),

          SizedBox(height: isMobile ? 44 : 80), // was 60 / 120
          RevealBox(
            dy: 0,
            child: Container(
              height: 1,
              width: double.infinity,
              color: AppColors.white.withOpacity(0.1),
            ),
          ),
          SizedBox(height: isMobile ? 32 : 52), // was 45 / 80

          // INTERACTIVE TEXT EMAIL BUTTON
          RevealBox(
            child: MouseRegion(
              onEnter: (_) => setState(() => isEmailHovered = true),
              onExit: (_) => setState(() => isEmailHovered = false),
              cursor: SystemMouseCursors.none, // custom cursor draws the ring
              child: isMobile
                  ? Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        _buildEmailText(isMobile),
                        const SizedBox(height: 14),
                        _buildEmailArrow(isMobile),
                      ],
                    )
                  : FittedBox(
                      fit: BoxFit.scaleDown,
                      alignment: Alignment.centerLeft,
                      child: Row(
                        mainAxisSize: MainAxisSize.min,
                        crossAxisAlignment: CrossAxisAlignment.center,
                        children: [
                          _buildEmailText(isMobile),
                          const SizedBox(width: 20),
                          _buildEmailArrow(isMobile),
                        ],
                      ),
                    ),
            ),
          ),

          SizedBox(height: isMobile ? 50 : 76), // was 70 / 120

          // FOOTER: SOCIALS & COPYRIGHT
          RevealBox(
            dy: 20,
            child: isMobile
                ? Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      _buildSocialLinks(isMobile),
                      const SizedBox(height: 32),
                      _buildCopyright(),
                    ],
                  )
                : Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Flexible(child: _buildCopyright()),
                      const SizedBox(width: 20),
                      _buildSocialLinks(isMobile),
                    ],
                  ),
          ),
        ],
      ),
    );
  }

  Widget _buildEmailText(bool isMobile) {
    final emailText = AnimatedDefaultTextStyle(
      duration: const Duration(milliseconds: 300),
      style: TextStyle(
        fontSize: isMobile ? 24 : 64,
        fontFamily: 'selznick',
        fontWeight: FontWeight.normal,
        letterSpacing: isMobile ? 1.2 : 4,
        color: isEmailHovered ? AppColors.white : AppColors.white70,
      ),
      child: const Text("nitheshs829@gmail.com"),
    );

    return Stack(
      clipBehavior: Clip.none,
      children: [
        if (isMobile)
          SizedBox(
            width: widget.screenWidth - 40,
            child: FittedBox(
              fit: BoxFit.scaleDown,
              alignment: Alignment.centerLeft,
              child: emailText,
            ),
          )
        else
          emailText,
        Positioned(
          bottom: -10,
          left: 0,
          child: AnimatedContainer(
            duration: const Duration(milliseconds: 400),
            curve: Curves.easeOutQuint,
            height: 4,
            width: isEmailHovered ? (isMobile ? 220 : 500) : 0,
            color: AppColors.orange,
          ),
        ),
      ],
    );
  }

  Widget _buildEmailArrow(bool isMobile) {
    return AnimatedContainer(
      duration: const Duration(milliseconds: 400),
      curve: Curves.easeOutQuint,
      transform: Matrix4.identity()..translate(isEmailHovered ? 20.0 : 0.0),
      child: Opacity(
        opacity: isEmailHovered ? 1.0 : 0.0,
        child: Icon(
          Icons.arrow_forward_rounded,
          color: AppColors.orange,
          size: isMobile ? 32 : 64,
        ),
      ),
    );
  }

  Widget _buildSocialLinks(bool isMobile) {
    // Native font icons (Font Awesome) render identically on mobile, web
    // and desktop — unlike the SVG logos, which showed up broken.
    const icons = [
      _HoverIconLink(
        icon: FontAwesomeIcons.github,
        url: "https://github.com/Nithesh-Shettygar",
      ),
      _HoverIconLink(
        icon: FontAwesomeIcons.linkedinIn,
        url: "https://www.linkedin.com/in/nitheshshettygar",
      ),
      _HoverIconLink(
        icon: FontAwesomeIcons.instagram,
        url: "https://www.instagram.com/art_maker_nithesh/",
      ),
    ];

    if (isMobile) {
      return Row(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          icons[0],
          const SizedBox(width: 25),
          icons[1],
          const SizedBox(width: 25),
          icons[2],
        ],
      );
    }

    return Wrap(spacing: 25, runSpacing: 15, children: icons);
  }

  Widget _buildCopyright() {
    return Text(
      "© ${DateTime.now().year} NITHESH. ALL RIGHTS RESERVED.",
      style: TextStyle(
        fontFamily: 'League Spartan',
        fontSize: 12,
        color: AppColors.white.withOpacity(0.4),
        letterSpacing: 1,
      ),
    );
  }
}

// --- WIDGET FOR ICON HOVER & LAUNCHING ---
class _HoverIconLink extends StatefulWidget {
  final FaIconData icon;
  final String url;

  const _HoverIconLink({required this.icon, required this.url});

  @override
  State<_HoverIconLink> createState() => _HoverIconLinkState();
}

class _HoverIconLinkState extends State<_HoverIconLink> {
  bool isHovered = false;

  Future<void> _launchUrl() async {
    final Uri uri = Uri.parse(widget.url);
    if (await canLaunchUrl(uri)) {
      await launchUrl(uri, mode: LaunchMode.externalApplication);
    } else {
      debugPrint('Could not launch ${widget.url}');
    }
  }

  @override
  Widget build(BuildContext context) {
    return MouseRegion(
      onEnter: (_) => setState(() => isHovered = true),
      onExit: (_) => setState(() => isHovered = false),
      cursor: SystemMouseCursors.none, // custom cursor draws the ring
      child: GestureDetector(
        behavior: HitTestBehavior.opaque,
        onTap: _launchUrl,
        child: AnimatedScale(
          scale: isHovered ? 1.12 : 1.0,
          duration: const Duration(milliseconds: 200),
          curve: Curves.easeOutCubic,
          child: AnimatedContainer(
            duration: const Duration(milliseconds: 200),
            curve: Curves.easeOutCubic,
            width: 48,
            height: 48,
            alignment: Alignment.center,
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              color: isHovered
                  ? AppColors.orange.withOpacity(0.12)
                  : AppColors.transparent,
              border: Border.all(
                color: isHovered
                    ? AppColors.orange
                    : AppColors.white.withOpacity(0.3),
                width: 1.5,
              ),
            ),
            child: FaIcon(
              widget.icon,
              size: 20,
              color: isHovered ? AppColors.orange : AppColors.white,
            ),
          ),
        ),
      ),
    );
  }
}