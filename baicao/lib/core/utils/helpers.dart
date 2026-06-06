import 'package:flutter/material.dart';

void showAppMessage(BuildContext context, String message) {
  ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(message)));
}

String? getDirectPdfUrl(String url) {
  if (url.isEmpty) return null;
  // Convert Google Drive view link to direct download link
  final driveRegex = RegExp(r'drive\.google\.com/file/d/([a-zA-Z0-9_-]+)');
  final match = driveRegex.firstMatch(url);
  if (match != null && match.groupCount >= 1) {
    final fileId = match.group(1);
    return 'https://drive.google.com/uc?export=download&id=$fileId';
  }
  return url;
}
