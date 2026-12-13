import 'package:flutter/material.dart';
import 'package:url_launcher/url_launcher.dart';

/// Web implementation: open the bundled PDF asset in a new browser tab.
///
/// Flutter serves declared assets under `assets/<asset-path>`, so
/// `assets/images/Nithesh.pdf` is reachable at
/// `assets/assets/images/Nithesh.pdf` relative to the app base URL.
Future<void> openResumeImpl(BuildContext context) async {
  const assetPath = 'assets/images/Nithesh.pdf';
  try {
    final Uri url = Uri.base.resolve('assets/$assetPath');
    if (await canLaunchUrl(url)) {
      await launchUrl(url, webOnlyWindowName: '_blank');
      return;
    }
    // Fallback: try the raw asset path (covers custom base-href setups).
    final Uri fallback = Uri.base.resolve(assetPath);
    if (await canLaunchUrl(fallback)) {
      await launchUrl(fallback, webOnlyWindowName: '_blank');
      return;
    }
    throw 'Could not launch $url';
  } catch (e) {
    debugPrint('openResume (web) failed: $e');
    if (context.mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Could not open resume PDF.')),
      );
    }
  }
}
