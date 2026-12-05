import 'package:flutter/material.dart';

/// Fallback stub when running on web without dart:io File support.
Widget buildLocalImageView({
  required String path,
  BoxFit fit = BoxFit.cover,
  Widget? fallback,
}) {
  return fallback ?? const SizedBox.shrink();
}

