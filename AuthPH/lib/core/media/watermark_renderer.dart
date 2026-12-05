import 'dart:math' as math;
import 'dart:typed_data';

import 'package:crypto/crypto.dart';
import 'package:image/image.dart' as img;
import 'package:qr/qr.dart';

class WatermarkedImageResult {
  const WatermarkedImageResult({
    required this.canonicalJpegBytes,
    required this.decodedPixelSha256,
    required this.qrShortHash,
    required this.watermarkPayload,
    required this.width,
    required this.height,
    required this.downscaledAtCapture,
    this.originalWidth,
    this.originalHeight,
  });

  final Uint8List canonicalJpegBytes;
  final String decodedPixelSha256;
  final String qrShortHash;
  final String watermarkPayload;
  final int width;
  final int height;
  final bool downscaledAtCapture;
  final int? originalWidth;
  final int? originalHeight;
}

/// Decodes raw captured JPEG bytes, normalizes orientation (sRGB RGBA),
/// stamps a crisp high-contrast QR corner badge, encodes canonical JPEG bytes,
/// and hashes the **decoded RGBA pixel buffer** of that encoded JPEG so that
/// metadata-only changes (e.g. EXIF edits) do not break pixel verification.
class WatermarkRenderer {
  /// Maximum longest-edge pixels before deterministic downscale (>48MP guard).
  static const int maxHashDimension = 4096;

  /// Computes SHA-256 over the decoded, EXIF-baked sRGB RGBA pixel buffer.
  static String hashDecodedRgbaPixels(Uint8List imageBytes) {
    final decoded = img.decodeImage(imageBytes);
    if (decoded == null) {
      throw const FormatException('Could not decode image for pixel hashing.');
    }
    final upright = img.bakeOrientation(decoded);
    final rgbaBytes = upright.getBytes(order: img.ChannelOrder.rgba);
    return sha256.convert(rgbaBytes).toString();
  }

  static WatermarkedImageResult processCaptureBytes(
    Uint8List rawCaptureBytes, {
    String? captureId,
    int jpegQuality = 92,
  }) {
    final decoded = img.decodeImage(rawCaptureBytes);
    if (decoded == null) {
      throw const FormatException('Could not decode captured camera image.');
    }

    final upright = img.bakeOrientation(decoded);
    final origW = upright.width;
    final origH = upright.height;
    final needsResize = origW > maxHashDimension || origH > maxHashDimension;
    final canvas = needsResize
        ? img.copyResize(
            upright,
            width: origW >= origH ? maxHashDimension : null,
            height: origH > origW ? maxHashDimension : null,
          )
        : upright;

    // 16 hex chars (64 bits) from pre-watermark pixel buffer for QR pointer lookup.
    final rawPixelBytes = canvas.getBytes(order: img.ChannelOrder.rgba);
    final rawPixelDigest = sha256.convert(rawPixelBytes).toString();
    final qrShortHash = rawPixelDigest.substring(0, 16);
    final watermarkPayload = captureId != null
        ? 'mavis://v/1?c=$captureId&h=$qrShortHash'
        : 'mavis://v/1?h=$qrShortHash';

    _drawCornerQrBadge(canvas, watermarkPayload, qrShortHash);

    final canonicalJpegBytes = img.encodeJpg(canvas, quality: jpegQuality);
    // Hash the decoded RGBA pixels of the encoded JPEG so Verify computes
    // the exact same digest regardless of EXIF/XMP container edits.
    final decodedPixelSha256 = hashDecodedRgbaPixels(canonicalJpegBytes);

    return WatermarkedImageResult(
      canonicalJpegBytes: canonicalJpegBytes,
      decodedPixelSha256: decodedPixelSha256,
      qrShortHash: qrShortHash,
      watermarkPayload: watermarkPayload,
      width: canvas.width,
      height: canvas.height,
      downscaledAtCapture: needsResize,
      originalWidth: needsResize ? origW : null,
      originalHeight: needsResize ? origH : null,
    );
  }

  static void _drawCornerQrBadge(
    img.Image canvas,
    String payload,
    String shortHash,
  ) {
    final qrCode = QrCode.fromData(
      data: payload,
      errorCorrectLevel: QrErrorCorrectLevel.M,
    );
    final qrImage = QrImage(qrCode);
    final modules = qrImage.moduleCount;

    final minSide = math.min(canvas.width, canvas.height);
    final targetQrPixels = math.max(96, math.min(240, (minSide * 0.13).round()));
    final moduleScale = math.max(2, targetQrPixels ~/ modules);
    final qrSize = modules * moduleScale;
    final quietZone = math.max(8, moduleScale * 2);
    final margin = math.max(16, (minSide * 0.025).round());

    final badgeWidth = qrSize + (quietZone * 2);
    final labelHeight = math.max(20, (quietZone * 2.2).round());
    final badgeHeight = qrSize + (quietZone * 2) + labelHeight;

    final left = math.max(0, canvas.width - badgeWidth - margin);
    final top = math.max(0, canvas.height - badgeHeight - margin);

    final white = img.ColorRgb8(255, 255, 255);
    final ink = img.ColorRgb8(15, 23, 42);
    final border = img.ColorRgb8(203, 213, 225);

    img.fillRect(
      canvas,
      x1: math.max(0, left - 2),
      y1: math.max(0, top - 2),
      x2: math.min(canvas.width - 1, left + badgeWidth + 1),
      y2: math.min(canvas.height - 1, top + badgeHeight + 1),
      color: border,
    );
    img.fillRect(
      canvas,
      x1: left,
      y1: top,
      x2: math.min(canvas.width - 1, left + badgeWidth - 1),
      y2: math.min(canvas.height - 1, top + badgeHeight - 1),
      color: white,
    );

    final qrLeft = left + quietZone;
    final qrTop = top + quietZone;

    for (var r = 0; r < modules; r++) {
      for (var c = 0; c < modules; c++) {
        if (qrImage.isDark(r, c)) {
          final x1 = qrLeft + c * moduleScale;
          final y1 = qrTop + r * moduleScale;
          img.fillRect(
            canvas,
            x1: x1,
            y1: y1,
            x2: math.min(canvas.width - 1, x1 + moduleScale - 1),
            y2: math.min(canvas.height - 1, y1 + moduleScale - 1),
            color: ink,
          );
        }
      }
    }

    final label = 'MAVIS ${shortHash.substring(0, 6).toUpperCase()}';
    final labelX = left + quietZone;
    final labelY =
        (top + quietZone + qrSize + math.max(2, (labelHeight - 14) ~/ 2)).toInt();
    if (labelY + 14 < canvas.height) {
      img.drawString(
        canvas,
        label,
        font: img.arial14,
        x: labelX,
        y: labelY,
        color: ink,
      );
    }
  }
}
