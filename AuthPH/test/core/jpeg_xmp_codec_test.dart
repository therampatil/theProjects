import 'dart:typed_data';

import 'package:flutter_test/flutter_test.dart';
import 'package:image/image.dart' as img;
import 'package:mavis/core/media/jpeg_xmp_codec.dart';
import 'package:mavis/core/models/mavis_manifest.dart';

Uint8List _injectFakeExifApp1(Uint8List jpegBytes) {
  final exifPayload = 'Exif\x00\x00MM\x00*\x00\x00\x00\x08\x00\x00\x00\x00\x00\x00'.codeUnits;
  final segLen = exifPayload.length + 2;
  return Uint8List.fromList([
    jpegBytes[0],
    jpegBytes[1],
    0xFF,
    0xE1,
    (segLen >> 8) & 0xFF,
    segLen & 0xFF,
    ...exifPayload,
    ...jpegBytes.sublist(2),
  ]);
}

void main() {
  test('JpegXmpCodec preserves EXIF APP1 while injecting/extracting/stripping MAVIS XMP', () {
    final image = img.Image(width: 64, height: 48);
    img.fill(image, color: img.ColorRgb8(40, 120, 200));
    final originalJpeg = _injectFakeExifApp1(
      Uint8List.fromList(img.encodeJpg(image, quality: 90)),
    );

    final manifest = MavisManifest(
      captureId: 'cap-123',
      capturedAt: '2026-11-30T07:00:00.000Z',
      image: const MavisImageInfo(
        sha256: 'abc123def456',
        width: 64,
        height: 48,
      ),
      device: const MavisDeviceInfo(
        platform: 'android',
        model: 'Pixel 8',
        osVersion: '15',
        hardwareBackedKey: true,
      ),
      key: const MavisKeyDescriptor(
        keyId: 'key-1',
        publicKeySpkiBase64: 'MFkwEwYHKoZIzj0CAQYIKoZIzj0DAQcDQgAEtest',
      ),
      signature: const MavisSignature(
        valueBase64: 'c2ln',
        signedPayload: '{"a":"<test & check>"}',
      ),
      watermark: const MavisWatermarkInfo(payload: 'mavis://v/1?h=abc123def456'),
    );

    final withXmp = JpegXmpCodec.injectManifest(originalJpeg, manifest);
    expect(withXmp.length, greaterThan(originalJpeg.length));

    final extracted = JpegXmpCodec.extractManifest(withXmp);
    expect(extracted, isNotNull);
    expect(extracted!.captureId, equals('cap-123'));
    expect(extracted.signature.signedPayload, equals('{"a":"<test & check>"}'));

    // Stripping MAVIS XMP restores the EXIF-containing JPEG byte-for-byte
    final stripped = JpegXmpCodec.stripMavisXmp(withXmp);
    expect(stripped, equals(originalJpeg));
  });
}
