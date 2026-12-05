import 'dart:io';

import 'package:flutter/material.dart';

/// Displays a locally captured/selected image file on mobile platforms.
Widget buildLocalImageView({
  required String path,
  BoxFit fit = BoxFit.cover,
  Widget? fallback,
}) {
  final file = File(path);
  return Image.file(
    file,
    fit: fit,
    errorBuilder: (_, _, _) => fallback ?? const SizedBox.shrink(),
  );
}

