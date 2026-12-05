import 'dart:convert';
import 'dart:typed_data';

import 'package:flutter_test/flutter_test.dart';
import 'package:image/image.dart' as img;
import 'package:mavis/core/crypto/canonical_json.dart';
import 'package:mavis/core/crypto/verification_service.dart';
import 'package:mavis/core/media/jpeg_xmp_codec.dart';
import 'package:mavis/core/media/watermark_renderer.dart';
import 'package:mavis/core/models/mavis_manifest.dart';
import 'package:pointycastle/api.dart';
import 'package:pointycastle/asn1/asn1_encoding_rule.dart';
import 'package:pointycastle/asn1/primitives/asn1_integer.dart';
import 'package:pointycastle/asn1/primitives/asn1_sequence.dart';
import 'package:pointycastle/digests/sha256.dart';
import 'package:pointycastle/ecc/api.dart';
import 'package:pointycastle/ecc/curves/secp256r1.dart';
import 'package:pointycastle/key_generators/api.dart';
import 'package:pointycastle/key_generators/ec_key_generator.dart';
import 'package:pointycastle/random/fortuna_random.dart';
import 'package:pointycastle/signers/ecdsa_signer.dart';

const _p256SpkiHeader = [
  0x30, 0x59, 0x30, 0x13, 0x06, 0x07, 0x2A, 0x86, 0x48, 0xCE, 0x3D, 0x02, 0x01,
  0x06, 0x08, 0x2A, 0x86, 0x48, 0xCE, 0x3D, 0x03, 0x01, 0x07, 0x03, 0x42, 0x00,
];

({ECPrivateKey priv, String spkiBase64}) _generateTestP256KeyPair(int seedByte) {
  final random = FortunaRandom()
    ..seed(KeyParameter(Uint8List.fromList(List.filled(32, seedByte))));
  final gen = ECKeyGenerator()
    ..init(ParametersWithRandom(ECKeyGeneratorParameters(ECCurve_secp256r1()), random));
  final pair = gen.generateKeyPair();
  final pub = pair.publicKey;
  final rawPoint = pub.Q!.getEncoded(false);
  final spki = Uint8List.fromList([..._p256SpkiHeader, ...rawPoint]);
  return (priv: pair.privateKey, spkiBase64: base64Encode(spki));
}

String _signPayloadDer(ECPrivateKey priv, String signedPayload, int seedByte) {
  final random = FortunaRandom()
    ..seed(KeyParameter(Uint8List.fromList(List.filled(32, seedByte))));
  final signer = ECDSASigner(SHA256Digest(), null)
    ..init(true, ParametersWithRandom(PrivateKeyParameter<ECPrivateKey>(priv), random));
  final sig = signer.generateSignature(
    Uint8List.fromList(utf8.encode(signedPayload)),
  ) as ECSignature;
  final seq = ASN1Sequence(elements: [ASN1Integer(sig.r), ASN1Integer(sig.s)]);
  return base64Encode(seq.encode(encodingRule: ASN1EncodingRule.ENCODING_DER));
}

Uint8List _makeTestPhoto() {
  final image = img.Image(width: 640, height: 480);
  for (var y = 0; y < image.height; y++) {
    for (var x = 0; x < image.width; x++) {
      image.setPixelRgb(x, y, (x * 255) ~/ 640, (y * 255) ~/ 480, 90);
    }
  }
  return Uint8List.fromList(img.encodeJpg(image, quality: 92));
}

MavisManifest _buildSignedManifest({
  required WatermarkedImageResult processed,
  required ECPrivateKey priv,
  required String spkiBase64,
  required bool hardwareBacked,
  String keyId = 'key-001',
  String capturedAt = '2026-11-30T07:00:00.000Z',
  String? customSignedPayload,
}) {
  final imageInfo = MavisImageInfo(
    sha256: processed.decodedPixelSha256,
    width: processed.width,
    height: processed.height,
    downscaledAtCapture: processed.downscaledAtCapture,
  );
  final unsigned = {
    'version': '1.0',
    'app': 'MAVIS',
    'captureId': 'cap-001',
    'capturedAt': capturedAt,
    'image': imageInfo.toJson(),
    'device': MavisDeviceInfo(
      platform: 'android',
      model: 'TestDevice',
      osVersion: '15',
      hardwareBackedKey: hardwareBacked,
    ).toJson(),
    'key': MavisKeyDescriptor(
      keyId: keyId,
      publicKeySpkiBase64: spkiBase64,
    ).toJson(),
    'watermark': MavisWatermarkInfo(payload: processed.watermarkPayload).toJson(),
  };
  final signedPayload = customSignedPayload ?? canonicalJsonEncode(unsigned);
  final sigBase64 = _signPayloadDer(priv, signedPayload, 7);

  return MavisManifest(
    captureId: 'cap-001',
    capturedAt: capturedAt,
    image: imageInfo,
    device: MavisDeviceInfo(
      platform: 'android',
      model: 'TestDevice',
      osVersion: '15',
      hardwareBackedKey: hardwareBacked,
    ),
    key: MavisKeyDescriptor(
      keyId: keyId,
      publicKeySpkiBase64: spkiBase64,
    ),
    signature: MavisSignature(
      valueBase64: sigBase64,
      signedPayload: signedPayload,
    ),
    watermark: MavisWatermarkInfo(payload: processed.watermarkPayload),
  );
}

Uint8List _injectExifMakeApp1(Uint8List jpegBytes, String make) {
  // Minimal big-endian TIFF IFD0 with 1 tag: Make (0x010F), ASCII (type 2)
  final makeBytes = [...make.codeUnits, 0x00];
  final count = makeBytes.length;
  final valueOffset = 8 + 2 + 12 + 4; // TIFF header (8) + count (2) + 1 entry (12) + nextIFD (4)
  final tiff = <int>[
    0x4D, 0x4D, 0x00, 0x2A, 0x00, 0x00, 0x00, 0x08, // MM * offset 8
    0x00, 0x01, // 1 IFD entry
    0x01, 0x0F, // Tag 0x010F (Make)
    0x00, 0x02, // Type ASCII
    (count >> 24) & 0xFF, (count >> 16) & 0xFF, (count >> 8) & 0xFF, count & 0xFF,
    (valueOffset >> 24) & 0xFF, (valueOffset >> 16) & 0xFF, (valueOffset >> 8) & 0xFF, valueOffset & 0xFF,
    0x00, 0x00, 0x00, 0x00, // next IFD = 0
    ...makeBytes,
  ];
  final payload = [...'Exif\x00\x00'.codeUnits, ...tiff];
  final segLen = payload.length + 2;
  return Uint8List.fromList([
    jpegBytes[0],
    jpegBytes[1],
    0xFF,
    0xE1,
    (segLen >> 8) & 0xFF,
    segLen & 0xFF,
    ...payload,
    ...jpegBytes.sublist(2),
  ]);
}

Uint8List _injectExifOrientationApp1(Uint8List jpegBytes, int orientation) {
  // Minimal big-endian TIFF IFD0 with 1 tag: Orientation (0x0112), SHORT (type 3), count 1
  final tiff = <int>[
    0x4D, 0x4D, 0x00, 0x2A, 0x00, 0x00, 0x00, 0x08,
    0x00, 0x01,
    0x01, 0x12, // Tag 0x0112 (Orientation)
    0x00, 0x03, // Type SHORT
    0x00, 0x00, 0x00, 0x01, // count = 1
    0x00, orientation & 0xFF, 0x00, 0x00, // inline SHORT value
    0x00, 0x00, 0x00, 0x00,
  ];
  final payload = [...'Exif\x00\x00'.codeUnits, ...tiff];
  final segLen = payload.length + 2;
  return Uint8List.fromList([
    jpegBytes[0],
    jpegBytes[1],
    0xFF,
    0xE1,
    (segLen >> 8) & 0xFF,
    segLen & 0xFF,
    ...payload,
    ...jpegBytes.sublist(2),
  ]);
}

void main() {
  test('VerificationService verifies all 5 spec states, pixel tampering, EXIF Make/Orientation, literal payload, and future clock', () {
    final keyA = _generateTestP256KeyPair(11);
    final keyB = _generateTestP256KeyPair(22);
    final rawPhoto = _makeTestPhoto();
    final processed = WatermarkRenderer.processCaptureBytes(rawPhoto, captureId: 'cap-001');
    final fixedNow = DateTime.utc(2026, 11, 30, 8, 0);

    // 1. Verified · Unchanged since capture (hardware-backed)
    final hwManifest = _buildSignedManifest(
      processed: processed,
      priv: keyA.priv,
      spkiBase64: keyA.spkiBase64,
      hardwareBacked: true,
    );
    final hwJpeg = JpegXmpCodec.injectManifest(processed.canonicalJpegBytes, hwManifest);
    final resVerified = VerificationService.verifyBytes(
      imageBytes: hwJpeg,
      nowUtc: fixedNow,
    );
    expect(resVerified.status, VerificationStatus.verified);
    expect(resVerified.headline, 'Verified · Unchanged since capture');
    expect(resVerified.clockTamperWarning, isNull);
    // QR shortHash is a pre-watermark lookup pointer, never equal to post-watermark image.sha256
    expect(
      hwManifest.image.sha256.startsWith(hwManifest.watermark.shortHash!),
      isFalse,
    );

    // 1b. Decoder determinism: repeated decoded-pixel hashing of same JPEG is identical
    expect(
      WatermarkRenderer.hashDecodedRgbaPixels(hwJpeg),
      equals(WatermarkRenderer.hashDecodedRgbaPixels(hwJpeg)),
    );

    // 1c. Non-orientation EXIF edit (Make = "MAVIS_TEST") -> STILL VERIFIED
    final exifModifiedJpeg = _injectExifMakeApp1(hwJpeg, 'MAVIS_TEST');
    final resExifEdit = VerificationService.verifyBytes(
      imageBytes: exifModifiedJpeg,
      nowUtc: fixedNow,
    );
    expect(resExifEdit.status, VerificationStatus.verified);

    // 1c-neg. Orientation EXIF flip (1 -> 6) on exported file -> signatureInvalid
    final flippedOrientationJpeg = _injectExifOrientationApp1(hwJpeg, 6);
    final resOrientationFlip = VerificationService.verifyBytes(
      imageBytes: flippedOrientationJpeg,
      nowUtc: fixedNow,
    );
    expect(resOrientationFlip.status, VerificationStatus.signatureInvalid);

    // 1c-cam. Camera capture with EXIF Orientation=6 (sideways pixels) -> bakeOrientation -> STILL VERIFIED
    final rawOrient6 = _injectExifOrientationApp1(rawPhoto, 6);
    final processedOrient6 =
        WatermarkRenderer.processCaptureBytes(rawOrient6, captureId: 'cap-o6');
    expect(processedOrient6.width, 480);
    expect(processedOrient6.height, 640);
    final orient6Manifest = _buildSignedManifest(
      processed: processedOrient6,
      priv: keyA.priv,
      spkiBase64: keyA.spkiBase64,
      hardwareBacked: true,
    );
    final orient6Jpeg =
        JpegXmpCodec.injectManifest(processedOrient6.canonicalJpegBytes, orient6Manifest);
    final resOrient6 = VerificationService.verifyBytes(
      imageBytes: orient6Jpeg,
      nowUtc: fixedNow,
    );
    expect(resOrient6.status, VerificationStatus.verified);

    // 1d. Literal stored signedPayload with non-canonical whitespace/key order -> STILL VERIFIED
    final nonCanonicalPayload =
        '{\n  "watermark": {"payload": "${processed.watermarkPayload}", "type": "qr"},\n'
        '  "version": "1.0",\n'
        '  "app": "MAVIS",\n'
        '  "captureId": "cap-001",\n'
        '  "capturedAt": "2026-11-30T07:00:00.000Z",\n'
        '  "image": {"sha256": "${processed.decodedPixelSha256}", "width": ${processed.width}, "height": ${processed.height}, "format": "image/jpeg", "orientation": 1, "decoder": "dart:image/4.5.4", "downscaledAtCapture": false},\n'
        '  "device": {"platform": "android", "model": "TestDevice", "osVersion": "15", "hardwareBackedKey": true, "attestation": null},\n'
        '  "key": {"keyId": "key-001", "algorithm": "ES256", "publicKeySpkiBase64": "${keyA.spkiBase64}"}\n'
        '}';
    final literalManifest = _buildSignedManifest(
      processed: processed,
      priv: keyA.priv,
      spkiBase64: keyA.spkiBase64,
      hardwareBacked: true,
      customSignedPayload: nonCanonicalPayload,
    );
    final literalJpeg =
        JpegXmpCodec.injectManifest(processed.canonicalJpegBytes, literalManifest);
    final resLiteral = VerificationService.verifyBytes(
      imageBytes: literalJpeg,
      nowUtc: fixedNow,
    );
    expect(resLiteral.status, VerificationStatus.verified);

    // 1e. Extra field inside signedPayload not matching outer manifest -> signatureInvalid
    final extraFieldPayload =
        '{\n  "extra": "injected",\n'
        '  "watermark": {"payload": "${processed.watermarkPayload}", "type": "qr"},\n'
        '  "version": "1.0", "app": "MAVIS", "captureId": "cap-001", "capturedAt": "2026-11-30T07:00:00.000Z",\n'
        '  "image": {"sha256": "${processed.decodedPixelSha256}", "width": ${processed.width}, "height": ${processed.height}, "format": "image/jpeg", "orientation": 1, "decoder": "dart:image/4.5.4", "downscaledAtCapture": false},\n'
        '  "device": {"platform": "android", "model": "TestDevice", "osVersion": "15", "hardwareBackedKey": true, "attestation": null},\n'
        '  "key": {"keyId": "key-001", "algorithm": "ES256", "publicKeySpkiBase64": "${keyA.spkiBase64}"}\n'
        '}';
    final extraManifest = _buildSignedManifest(
      processed: processed,
      priv: keyA.priv,
      spkiBase64: keyA.spkiBase64,
      hardwareBacked: true,
      customSignedPayload: extraFieldPayload,
    );
    final extraJpeg =
        JpegXmpCodec.injectManifest(processed.canonicalJpegBytes, extraManifest);
    final resExtra = VerificationService.verifyBytes(
      imageBytes: extraJpeg,
      nowUtc: fixedNow,
    );
    expect(resExtra.status, VerificationStatus.signatureInvalid);

    // 1d. Clock-tamper warning (capturedAt > 5 mins in the future)
    final futureManifest = _buildSignedManifest(
      processed: processed,
      priv: keyA.priv,
      spkiBase64: keyA.spkiBase64,
      hardwareBacked: true,
      capturedAt: '2026-12-01T00:00:00.000Z',
    );
    final futureJpeg =
        JpegXmpCodec.injectManifest(processed.canonicalJpegBytes, futureManifest);
    final resFuture = VerificationService.verifyBytes(
      imageBytes: futureJpeg,
      nowUtc: fixedNow,
    );
    expect(resFuture.status, VerificationStatus.verified);
    expect(resFuture.clockTamperWarning, contains('Timestamp not trustworthy'));

    // 2. Software key — lower trust
    final swManifest = _buildSignedManifest(
      processed: processed,
      priv: keyA.priv,
      spkiBase64: keyA.spkiBase64,
      hardwareBacked: false,
    );
    final swJpeg = JpegXmpCodec.injectManifest(processed.canonicalJpegBytes, swManifest);
    final resSoftware = VerificationService.verifyBytes(
      imageBytes: swJpeg,
      nowUtc: fixedNow,
    );
    expect(resSoftware.status, VerificationStatus.softwareKeyLowerTrust);
    expect(resSoftware.headline, 'Software key — lower trust');

    // 3. Tampered pixel -> signatureInvalid
    final decodedForTamper = img.decodeJpg(processed.canonicalJpegBytes)!;
    decodedForTamper.setPixelRgb(10, 10, 255, 0, 0);
    final reencodedTampered = Uint8List.fromList(img.encodeJpg(decodedForTamper, quality: 92));
    final tamperedWithXmp = JpegXmpCodec.injectManifest(reencodedTampered, hwManifest);
    final resTampered = VerificationService.verifyBytes(
      imageBytes: tamperedWithXmp,
      nowUtc: fixedNow,
    );
    expect(resTampered.status, VerificationStatus.signatureInvalid);

    // 4. Key mismatch (known local key registry differs from manifest key)
    final resMismatch = VerificationService.verifyBytes(
      imageBytes: hwJpeg,
      knownPublicKeysByKeyId: {'key-001': keyB.spkiBase64},
      nowUtc: fixedNow,
    );
    expect(resMismatch.status, VerificationStatus.keyMismatch);

    // 5. No certificate found
    final resNoCert = VerificationService.verifyBytes(
      imageBytes: rawPhoto,
      nowUtc: fixedNow,
    );
    expect(resNoCert.status, VerificationStatus.noCertificateFound);

    // 6. Manifest-swap attack: transplant Image A's valid manifest onto unsigned Image B
    final imgB = img.Image(width: 640, height: 480);
    img.fill(imgB, color: img.ColorRgb8(20, 180, 120));
    final rawPhotoB = Uint8List.fromList(img.encodeJpg(imgB, quality: 92));
    final transplantedB = JpegXmpCodec.injectManifest(rawPhotoB, hwManifest);
    final resTransplant = VerificationService.verifyBytes(
      imageBytes: transplantedB,
      nowUtc: fixedNow,
    );
    expect(resTransplant.status, VerificationStatus.signatureInvalid);

    final resSidecarSwap = VerificationService.verifyBytes(
      imageBytes: rawPhotoB,
      sidecarManifest: hwManifest,
      nowUtc: fixedNow,
    );
    expect(resSidecarSwap.status, VerificationStatus.signatureInvalid);
  });
}
