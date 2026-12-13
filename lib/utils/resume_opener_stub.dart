import 'package:flutter/material.dart';

/// Fallback stub — used when neither io nor web is available.
/// The real implementation is picked via conditional import in
/// `resume_opener.dart`.
Future<void> openResumeImpl(BuildContext context) async {
  if (context.mounted) {
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(content: Text('Resume is not available on this platform.')),
    );
  }
}
