import 'dart:convert';
import 'dart:typed_data';

import 'package:mavis/core/crypto/canonical_json.dart';
import 'package:mavis/core/crypto/ecdsa_verifier.dart';
import 'package:mavis/core/media/jpeg_xmp_codec.dart';
import 'package:mavis/core/media/watermark_renderer.dart';
import 'package:mavis/core/models/mavis_manifest.dart';

enum VerificationStatus {
  verified,
  softwareKeyLowerTrust,
  signatureInvalid,
  keyMismatch,
  noCertificateFound,
}

class VerificationResult {
  const VerificationResult({
    required this.status,
    required this.headline,
    required this.explanation,
    required this.whatThisMeans,
    this.manifest,
    this.computedSha256,
    this.manifestSource,
    this.clockTamperWarning,
  });

  final VerificationStatus status;
  final String headline;
  final String explanation;
  final String whatThisMeans;
  final MavisManifest? manifest;
  final String? computedSha256;
  final String? manifestSource;
  final String? clockTamperWarning;

  bool get isValid =>
      status == VerificationStatus.verified ||
      status == VerificationStatus.softwareKeyLowerTrust;
}

/// Offline cryptographic verification engine for MAVIS certificates.
class VerificationService {
  static const Duration futureClockTolerance = Duration(minutes: 5);

  /// Verifies [imageBytes] against either an embedded XMP manifest or an
  /// explicit [sidecarManifest] (`.mavis.json`).
  ///
  /// - Verifies ECDSA P-256 signature over the **literal stored `signedPayload` bytes**
  ///   (never re-serializing the manifest before signature verification).
  /// - Hashes **decoded, orientation-normalized sRGB RGBA pixels** so metadata-only
  ///   changes (e.g., EXIF edits) do not break pixel verification.
  static VerificationResult verifyBytes({
    required Uint8List imageBytes,
    MavisManifest? sidecarManifest,
    Map<String, String> knownPublicKeysByKeyId = const {},
    DateTime? nowUtc,
  }) {
    final embeddedManifest =
        JpegXmpCodec.isJpeg(imageBytes) ? JpegXmpCodec.extractManifest(imageBytes) : null;
    final manifest = sidecarManifest ?? embeddedManifest;
    final source = sidecarManifest != null
        ? 'Sidecar (.mavis.json)'
        : (embeddedManifest != null ? 'Embedded XMP metadata' : null);

    if (manifest == null) {
      return const VerificationResult(
        status: VerificationStatus.noCertificateFound,
        headline: 'No certificate found',
        explanation:
            'This image does not contain a MAVIS XMP certificate and no matching .mavis.json sidecar was supplied.',
        whatThisMeans:
            'Without a MAVIS Certificate of Capture, there is no cryptographic proof of when this image was captured or whether it has been altered. Re-saving or stripping metadata in messaging apps often removes embedded certificates.',
      );
    }

    // 1. Check for key mismatch against local known keys or inside signedPayload.
    final knownKey = knownPublicKeysByKeyId[manifest.key.keyId];
    if (knownKey != null && knownKey != manifest.key.publicKeySpkiBase64) {
      return VerificationResult(
        status: VerificationStatus.keyMismatch,
        headline: 'Key mismatch',
        explanation:
            'The public key in this certificate does not match the recorded key for Key ID ${manifest.key.keyId}.',
        whatThisMeans:
            'A key mismatch indicates the manifest key metadata was altered or substituted after capture.',
        manifest: manifest,
        manifestSource: source,
      );
    }

    // 2. Parse literal signedPayload and bind its fields to the outer manifest.
    Map<String, dynamic>? signedMap;
    try {
      final decoded = jsonDecode(manifest.signature.signedPayload);
      if (decoded is Map<String, dynamic>) {
        signedMap = decoded;
      }
    } catch (_) {
      signedMap = null;
    }

    if (signedMap == null) {
      return VerificationResult(
        status: VerificationStatus.signatureInvalid,
        headline: 'Signature invalid',
        explanation: 'The signedPayload inside this certificate is malformed.',
        whatThisMeans:
            'The signed JSON payload could not be parsed, so this certificate cannot be trusted.',
        manifest: manifest,
        manifestSource: source,
      );
    }

    final signedKey = signedMap['key'];
    if (signedKey is! Map<String, dynamic> ||
        signedKey['keyId'] != manifest.key.keyId ||
        signedKey['publicKeySpkiBase64'] != manifest.key.publicKeySpkiBase64) {
      return VerificationResult(
        status: VerificationStatus.keyMismatch,
        headline: 'Key mismatch',
        explanation:
            'The certificate key descriptor differs from the key that was actually signed.',
        whatThisMeans:
            'Someone modified the outer key metadata without re-signing with the original key.',
        manifest: manifest,
        manifestSource: source,
      );
    }

    if (canonicalJsonEncode(manifest.toUnsignedJson()) !=
        canonicalJsonEncode(signedMap)) {
      return VerificationResult(
        status: VerificationStatus.signatureInvalid,
        headline: 'Signature invalid',
        explanation:
            'Certificate fields do not match the signed payload and may have been edited.',
        whatThisMeans:
            'Outer manifest fields disagree with the signed payload (added, removed, or modified fields).',
        manifest: manifest,
        manifestSource: source,
      );
    }

    // 3. Verify ECDSA P-256 signature over the LITERAL stored signedPayload UTF-8 bytes.
    final literalPayloadBytes =
        Uint8List.fromList(utf8.encode(manifest.signature.signedPayload));
    final signatureValid = EcdsaP256Verifier.verify(
      publicKeySpkiBase64: manifest.key.publicKeySpkiBase64,
      payloadBytes: literalPayloadBytes,
      signatureBase64: manifest.signature.valueBase64,
    );

    if (!signatureValid) {
      return VerificationResult(
        status: VerificationStatus.signatureInvalid,
        headline: 'Signature invalid',
        explanation:
            'The ECDSA P-256 cryptographic signature failed verification against the embedded public key.',
        whatThisMeans:
            'The signature data is corrupted or forged. Do not trust this certificate.',
        manifest: manifest,
        manifestSource: source,
      );
    }

    // 4. Recompute SHA-256 over decoded, orientation-normalized sRGB RGBA pixels.
    String computedSha256;
    try {
      computedSha256 = WatermarkRenderer.hashDecodedRgbaPixels(imageBytes);
    } catch (_) {
      return VerificationResult(
        status: VerificationStatus.signatureInvalid,
        headline: 'Signature invalid',
        explanation: 'Could not decode image pixel data for verification.',
        whatThisMeans:
            'The image file is corrupted or in an unsupported format.',
        manifest: manifest,
        manifestSource: source,
      );
    }

    if (computedSha256.toLowerCase() != manifest.image.sha256.toLowerCase()) {
      return VerificationResult(
        status: VerificationStatus.signatureInvalid,
        headline: 'Signature invalid',
        explanation:
            'The decoded image pixels changed after signing (SHA-256 mismatch).',
        whatThisMeans:
            'Even a 1-pixel edit, crop, filter, or lossy re-compression produces a completely different SHA-256 digest. This image is NOT unchanged since capture.',
        manifest: manifest,
        computedSha256: computedSha256,
        manifestSource: source,
      );
    }

    // 5. Clock-tamper check: flag timestamps unreasonably far in the future.
    final clockNow = (nowUtc ?? DateTime.now()).toUtc();
    final capturedTime = DateTime.tryParse(manifest.capturedAt)?.toUtc();
    String? clockWarning;
    if (capturedTime != null &&
        capturedTime.isAfter(clockNow.add(futureClockTolerance))) {
      clockWarning =
          'Timestamp not trustworthy: capturedAt (${manifest.capturedAt}) is in the future relative to this device clock.';
    }

    // 6. Distinguish hardware-backed key vs. software fallback key honestly.
    if (!manifest.device.hardwareBackedKey) {
      return VerificationResult(
        status: VerificationStatus.softwareKeyLowerTrust,
        headline: 'Software key — lower trust',
        explanation:
            'Pixels are unchanged since capture, but the photo was signed with a software key rather than secure hardware.',
        whatThisMeans:
            'The decoded pixel SHA-256 hash and ECDSA signature match, meaning the image pixels have not changed since signing. However, because the device lacked StrongBox, TEE, or Secure Enclave hardware backing, the private key carries lower protection.',
        manifest: manifest,
        computedSha256: computedSha256,
        manifestSource: source,
        clockTamperWarning: clockWarning,
      );
    }

    return VerificationResult(
      status: VerificationStatus.verified,
      headline: 'Verified · Unchanged since capture',
      explanation:
          'Decoded pixel SHA-256 matches and the ECDSA P-256 signature was produced by a hardware-backed key.',
      whatThisMeans:
          'These pixels are identical to the moment MAVIS signed them, and the signing key is hardware-backed. Note: MAVIS proves integrity since capture, not whether the physical scene in front of the lens was staged.',
      manifest: manifest,
      computedSha256: computedSha256,
      manifestSource: source,
      clockTamperWarning: clockWarning,
    );
  }
}
