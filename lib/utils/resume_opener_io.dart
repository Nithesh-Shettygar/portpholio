import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:url_launcher/url_launcher.dart';

/// Desktop / mobile implementation: copy the bundled PDF asset to the
/// system temp directory and open it with the platform's default viewer.
Future<void> openResumeImpl(BuildContext context) async {
  const assetPath = 'assets/images/Nithesh.pdf';
  try {
    final ByteData data = await rootBundle.load(assetPath);
    final Uint8List bytes = data.buffer.asUint8List();

    final Directory tmp = Directory.systemTemp;
    final File file = File('${tmp.path}/Nithesh_Resume.pdf');
    await file.writeAsBytes(bytes, flush: true);

    final Uri uri = Uri.file(file.path);
    if (await canLaunchUrl(uri)) {
      await launchUrl(uri, mode: LaunchMode.externalApplication);
    } else {
      throw 'Could not launch ${file.path}';
    }
  } catch (e) {
    debugPrint('openResume (io) failed: $e');
    if (context.mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Could not open resume PDF.')),
      );
    }
  }
}
