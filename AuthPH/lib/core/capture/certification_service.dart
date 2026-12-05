import 'dart:convert';
import 'dart:io';
import 'dart:isolate';
import 'dart:typed_data';

import 'package:device_info_plus/device_info_plus.dart';
import 'package:mavis/core/crypto/canonical_json.dart';
import 'package:mavis/core/media/jpeg_xmp_codec.dart';
import 'package:mavis/core/media/watermark_renderer.dart';
import 'package:mavis/core/models/mavis_manifest.dart';
import 'package:mavis/core/platform/hardware_crypto_channel.dart';
import 'package:path/path.dart' as p;
import 'package:path_provider/path_provider.dart';
import 'package:uuid/uuid.dart';

enum CertificationStep {
  hashing,
  signing,
  watermarking,
}

class CertifiedCaptureArtifact {
  const CertifiedCaptureArtifact({
    required this.captureId,
    required this.shortHash,
    required this.manifest,
    required this.imagePath,
    required this.sidecarPath,
    required this.keyInfo,
  });

  final String captureId;
  final String shortHash;
  final MavisManifest manifest;
  final String imagePath;
  final String sidecarPath;
  final HardwareKeyInfo keyInfo;
}

/// Orchestrates MAVIS capture certification:
/// 1. Watermark + canonical JPEG encoding + SHA-256 hashing (off UI thread)
/// 2. Canonical JSON build + native hardware-backed ECDSA P-256 signing
/// 3. Lossless XMP APP1 injection + `.jpg` / `.mavis.json` persistence
class CertificationService {
  CertificationService({
    required HardwareCryptoBridge cryptoBridge,
    Uuid? uuid,
  })  : _cryptoBridge = cryptoBridge,
        _uuid = uuid ?? const Uuid();

  final HardwareCryptoBridge _cryptoBridge;
  final Uuid _uuid;

  Future<CertifiedCaptureArtifact> certifyCapturedPhoto({
    required Uint8List rawCameraJpegBytes,
    required HardwareKeyInfo activeKey,
    required bool requireBiometrics,
    void Function(CertificationStep step)? onStep,
  }) async {
    final captureId = _uuid.v4();
    final capturedAt = DateTime.now().toUtc().toIso8601String();

    // Step 1: Decode, normalize orientation, stamp QR badge, encode JPEG & hash decoded RGBA pixels
    onStep?.call(CertificationStep.hashing);
    final processed = await Isolate.run(
      () => WatermarkRenderer.processCaptureBytes(
        rawCameraJpegBytes,
        captureId: captureId,
      ),
    );

    final deviceMeta = await _readDeviceMetadata(activeKey);

    final imageInfo = MavisImageInfo(
      sha256: processed.decodedPixelSha256,
      width: processed.width,
      height: processed.height,
      format: 'image/jpeg',
      orientation: 1,
      decoder: 'dart:image/4.5.4',
      downscaledAtCapture: processed.downscaledAtCapture,
      originalDimensions: processed.downscaledAtCapture &&
              processed.originalWidth != null &&
              processed.originalHeight != null
          ? {
              'width': processed.originalWidth!,
              'height': processed.originalHeight!,
            }
          : null,
    );

    final unsignedMap = <String, dynamic>{
      'version': '1.0',
      'app': 'MAVIS',
      'captureId': captureId,
      'capturedAt': capturedAt,
      'image': imageInfo.toJson(),
      'device': deviceMeta.toJson(),
      'key': MavisKeyDescriptor(
        keyId: activeKey.keyId,
        algorithm: 'ES256',
        publicKeySpkiBase64: activeKey.publicKeySpkiBase64,
      ).toJson(),
      'watermark': MavisWatermarkInfo(
        type: 'qr',
        payload: processed.watermarkPayload,
      ).toJson(),
    };

    final signedPayload = canonicalJsonEncode(unsignedMap);

    // Step 2: Sign canonical payload inside StrongBox / TEE / Secure Enclave
    onStep?.call(CertificationStep.signing);
    final sigBytes = await _cryptoBridge.signPayload(
      keyId: activeKey.keyId,
      payloadBytes: Uint8List.fromList(utf8.encode(signedPayload)),
      promptTitle: 'Certify Capture',
      promptSubtitle: 'Authorize signing with your hardware key',
      requireBiometrics: requireBiometrics,
    );

    final manifest = MavisManifest(
      version: '1.0',
      app: 'MAVIS',
      captureId: captureId,
      capturedAt: capturedAt,
      image: imageInfo,
      device: deviceMeta,
      key: MavisKeyDescriptor(
        keyId: activeKey.keyId,
        algorithm: 'ES256',
        publicKeySpkiBase64: activeKey.publicKeySpkiBase64,
      ),
      signature: MavisSignature(
        algorithm: 'ES256',
        valueBase64: base64Encode(sigBytes),
        signedPayload: signedPayload,
      ),
      watermark: MavisWatermarkInfo(
        type: 'qr',
        payload: processed.watermarkPayload,
      ),
    );

    // Step 3: Inject XMP metadata losslessly and write files to private vault directory
    onStep?.call(CertificationStep.watermarking);
    final finalJpegBytes = await Isolate.run(
      () => JpegXmpCodec.injectManifest(processed.canonicalJpegBytes, manifest),
    );

    final vaultDir = await _ensureVaultDirectory();
    final baseName = 'MAVIS_${captureId.substring(0, 8)}_${processed.qrShortHash}';
    final imagePath = p.join(vaultDir.path, '$baseName.jpg');
    final sidecarPath = p.join(vaultDir.path, '$baseName.mavis.json');

    await File(imagePath).writeAsBytes(finalJpegBytes, flush: true);
    await File(sidecarPath).writeAsString(manifest.toPrettyJson(), flush: true);

    return CertifiedCaptureArtifact(
      captureId: captureId,
      shortHash: processed.qrShortHash,
      manifest: manifest,
      imagePath: imagePath,
      sidecarPath: sidecarPath,
      keyInfo: activeKey,
    );
  }

  Future<Directory> _ensureVaultDirectory() async {
    final appDir = await getApplicationDocumentsDirectory();
    final dir = Directory(p.join(appDir.path, 'mavis_vault'));
    if (!await dir.exists()) {
      await dir.create(recursive: true);
    }
    return dir;
  }

  Future<MavisDeviceInfo> _readDeviceMetadata(HardwareKeyInfo keyInfo) async {
    final plugin = DeviceInfoPlugin();
    if (Platform.isAndroid) {
      final android = await plugin.androidInfo;
      return MavisDeviceInfo(
        platform: 'android',
        model: '${android.manufacturer} ${android.model}'.trim(),
        osVersion: android.version.release,
        hardwareBackedKey: keyInfo.hardwareBacked,
        attestation: keyInfo.attestationBase64,
      );
    }
    if (Platform.isIOS) {
      final ios = await plugin.iosInfo;
      return MavisDeviceInfo(
        platform: 'ios',
        model: ios.utsname.machine,
        osVersion: ios.systemVersion,
        hardwareBackedKey: keyInfo.hardwareBacked,
        attestation: keyInfo.attestationBase64,
      );
    }
    return MavisDeviceInfo(
      platform: Platform.operatingSystem,
      model: 'unknown',
      osVersion: Platform.operatingSystemVersion,
      hardwareBackedKey: keyInfo.hardwareBacked,
      attestation: keyInfo.attestationBase64,
    );
  }
}
