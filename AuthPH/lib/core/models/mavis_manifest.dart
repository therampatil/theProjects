import 'dart:convert';

import 'package:mavis/core/crypto/canonical_json.dart';

class MavisImageInfo {
  const MavisImageInfo({
    required this.sha256,
    required this.width,
    required this.height,
    this.format = 'image/jpeg',
    this.orientation = 1,
    this.decoder = 'dart:image/4.5.4',
    this.downscaledAtCapture = false,
    this.originalDimensions,
  });

  factory MavisImageInfo.fromJson(Map<String, dynamic> json) {
    final orig = json['originalDimensions'];
    return MavisImageInfo(
      sha256: json['sha256'] as String,
      width: (json['width'] as num).toInt(),
      height: (json['height'] as num).toInt(),
      format: json['format'] as String? ?? 'image/jpeg',
      orientation: (json['orientation'] as num?)?.toInt() ?? 1,
      decoder: json['decoder'] as String? ?? 'dart:image/4.5.4',
      downscaledAtCapture: json['downscaledAtCapture'] as bool? ?? false,
      originalDimensions: orig is Map<String, dynamic>
          ? {
              'width': (orig['width'] as num).toInt(),
              'height': (orig['height'] as num).toInt(),
            }
          : null,
    );
  }

  final String sha256;
  final int width;
  final int height;
  final String format;
  final int orientation;
  final String decoder;
  final bool downscaledAtCapture;
  final Map<String, int>? originalDimensions;

  Map<String, dynamic> toJson() => {
        'sha256': sha256,
        'width': width,
        'height': height,
        'format': format,
        'orientation': orientation,
        'decoder': decoder,
        'downscaledAtCapture': downscaledAtCapture,
        if (originalDimensions != null)
          'originalDimensions': originalDimensions,
      };
}

class MavisDeviceInfo {
  const MavisDeviceInfo({
    required this.platform,
    required this.model,
    required this.osVersion,
    required this.hardwareBackedKey,
    this.attestation,
  });

  factory MavisDeviceInfo.fromJson(Map<String, dynamic> json) {
    return MavisDeviceInfo(
      platform: json['platform'] as String,
      model: json['model'] as String,
      osVersion: json['osVersion'] as String,
      hardwareBackedKey: json['hardwareBackedKey'] as bool,
      attestation: json['attestation'] as String?,
    );
  }

  final String platform;
  final String model;
  final String osVersion;
  final bool hardwareBackedKey;
  final String? attestation;

  Map<String, dynamic> toJson() => {
        'platform': platform,
        'model': model,
        'osVersion': osVersion,
        'hardwareBackedKey': hardwareBackedKey,
        'attestation': attestation,
      };
}

class MavisKeyDescriptor {
  const MavisKeyDescriptor({
    required this.keyId,
    this.algorithm = 'ES256',
    required this.publicKeySpkiBase64,
  });

  factory MavisKeyDescriptor.fromJson(Map<String, dynamic> json) {
    return MavisKeyDescriptor(
      keyId: json['keyId'] as String,
      algorithm: json['algorithm'] as String? ?? 'ES256',
      publicKeySpkiBase64: json['publicKeySpkiBase64'] as String,
    );
  }

  final String keyId;
  final String algorithm;
  final String publicKeySpkiBase64;

  Map<String, dynamic> toJson() => {
        'keyId': keyId,
        'algorithm': algorithm,
        'publicKeySpkiBase64': publicKeySpkiBase64,
      };
}

class MavisSignature {
  const MavisSignature({
    this.algorithm = 'ES256',
    required this.valueBase64,
    required this.signedPayload,
  });

  factory MavisSignature.fromJson(Map<String, dynamic> json) {
    return MavisSignature(
      algorithm: json['algorithm'] as String? ?? 'ES256',
      valueBase64: json['valueBase64'] as String,
      signedPayload: json['signedPayload'] as String,
    );
  }

  final String algorithm;
  final String valueBase64;
  final String signedPayload;

  Map<String, dynamic> toJson() => {
        'algorithm': algorithm,
        'valueBase64': valueBase64,
        'signedPayload': signedPayload,
      };
}

class MavisWatermarkInfo {
  const MavisWatermarkInfo({
    this.type = 'qr',
    required this.payload,
  });

  factory MavisWatermarkInfo.fromJson(Map<String, dynamic> json) {
    return MavisWatermarkInfo(
      type: json['type'] as String? ?? 'qr',
      payload: json['payload'] as String,
    );
  }

  final String type;
  final String payload;

  String? get shortHash {
    final uri = Uri.tryParse(payload);
    if (uri == null) return null;
    final h = uri.queryParameters['h'];
    if (h != null && h.isNotEmpty) return h;
    return null;
  }

  Map<String, dynamic> toJson() => {
        'type': type,
        'payload': payload,
      };
}

class MavisManifest {
  const MavisManifest({
    this.version = '1.0',
    this.app = 'MAVIS',
    required this.captureId,
    required this.capturedAt,
    required this.image,
    required this.device,
    required this.key,
    required this.signature,
    required this.watermark,
  });

  factory MavisManifest.fromJson(Map<String, dynamic> json) {
    return MavisManifest(
      version: json['version'] as String? ?? '1.0',
      app: json['app'] as String? ?? 'MAVIS',
      captureId: json['captureId'] as String,
      capturedAt: json['capturedAt'] as String,
      image: MavisImageInfo.fromJson(json['image'] as Map<String, dynamic>),
      device: MavisDeviceInfo.fromJson(json['device'] as Map<String, dynamic>),
      key: MavisKeyDescriptor.fromJson(json['key'] as Map<String, dynamic>),
      signature:
          MavisSignature.fromJson(json['signature'] as Map<String, dynamic>),
      watermark:
          MavisWatermarkInfo.fromJson(json['watermark'] as Map<String, dynamic>),
    );
  }

  static MavisManifest? tryParseJsonString(String raw) {
    try {
      final decoded = jsonDecode(raw);
      if (decoded is! Map<String, dynamic>) return null;
      if (decoded['app'] != 'MAVIS') return null;
      return MavisManifest.fromJson(decoded);
    } catch (_) {
      return null;
    }
  }

  final String version;
  final String app;
  final String captureId;
  final String capturedAt;
  final MavisImageInfo image;
  final MavisDeviceInfo device;
  final MavisKeyDescriptor key;
  final MavisSignature signature;
  final MavisWatermarkInfo watermark;

  Map<String, dynamic> toUnsignedJson() => {
        'version': version,
        'app': app,
        'captureId': captureId,
        'capturedAt': capturedAt,
        'image': image.toJson(),
        'device': device.toJson(),
        'key': key.toJson(),
        'watermark': watermark.toJson(),
      };

  String computeCanonicalUnsignedPayload() =>
      canonicalJsonEncode(toUnsignedJson());

  Map<String, dynamic> toJson() => {
        ...toUnsignedJson(),
        'signature': signature.toJson(),
      };

  String toPrettyJson() => const JsonEncoder.withIndent('  ').convert(toJson());
}
