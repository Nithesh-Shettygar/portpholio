import 'package:flutter/material.dart';

import 'resume_opener_stub.dart'
    if (dart.library.io) 'resume_opener_io.dart'
    if (dart.library.html) 'resume_opener_web.dart';

/// Opens the bundled resume PDF (`assets/images/Nithesh.pdf`).
///
/// - Web: opens the asset URL in a new browser tab.
/// - Desktop / mobile: copies the asset to the temp folder and opens it
///   with the platform default PDF viewer.
Future<void> openResumePdf(BuildContext context) => openResumeImpl(context);
