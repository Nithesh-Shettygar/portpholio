import 'package:flutter/gestures.dart';
import 'package:flutter/material.dart';
import 'package:nithesh/loading_page.dart';
import 'package:nithesh/screens/home_page.dart';
import 'package:nithesh/screens/widget/scroll_reveal.dart';
import 'package:nithesh/screens/widget/thread_cursor.dart';
import 'package:nithesh/utils/color.dart';

void main() {
  WidgetsFlutterBinding.ensureInitialized();
  // Nothing reveals on scroll until the loader has finished.
  OnVisible.defaultGate = LoadingScreen.finished;
  runApp(const MyApp());
}

/// Mouse / trackpad / touch can all drag-scroll, scrollbar hidden for a
/// cleaner look (the side nav already shows progress).
class _AppScrollBehavior extends MaterialScrollBehavior {
  const _AppScrollBehavior();

  @override
  Set<PointerDeviceKind> get dragDevices => {
        PointerDeviceKind.touch,
        PointerDeviceKind.mouse,
        PointerDeviceKind.trackpad,
        PointerDeviceKind.stylus,
      };

  @override
  Widget buildScrollbar(
          BuildContext context, Widget child, ScrollableDetails details) =>
      child;
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Nithesh Portfolio',
      debugShowCheckedModeBanner: false,
      scrollBehavior: const _AppScrollBehavior(),
      theme: ThemeData(
        useMaterial3: true,
        primarySwatch: AppColors.orangeSwatch,
        scaffoldBackgroundColor: AppColors.black,
        fontFamily: 'League Spartan',
      ),
      home: const LandingPage(),
      builder: (context, child) {
        final mq = MediaQuery.of(context);
        final w = mq.size.width;
        final isDesktop = w > 800;

        // Desktop text scale now adapts to the window: 1.6x on big screens
        // (>= 1920px, same as before) shrinking to 1.0x on small laptops,
        // so nothing overflows on narrower windows.
        final desktopScale = (w / 1200).clamp(1.0, 1.6).toDouble();

        return MediaQuery(
          data: mq.copyWith(
            textScaler: isDesktop
                ? TextScaler.linear(desktopScale)
                : mq.textScaler.clamp(minScaleFactor: 1.0, maxScaleFactor: 1.1),
          ),
          child: ThreadCursorOverlay(child: child ?? const SizedBox.shrink()),
        );
      },
    );
  }
}