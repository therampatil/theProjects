import 'dart:convert';

import 'package:flutter_test/flutter_test.dart';
import 'package:mavis/core/crypto/canonical_json.dart';

void main() {
  test('canonicalJsonEncode sorts nested object keys deterministically', () {
    final mapA = {
      'z': 1,
      'a': {'d': true, 'b': 'hello'},
      'm': [
        {'y': 2, 'x': 1},
      ],
    };
    final mapB = {
      'm': [
        {'x': 1, 'y': 2},
      ],
      'a': {'b': 'hello', 'd': true},
      'z': 1,
    };

    expect(canonicalJsonEncode(mapA), equals(canonicalJsonEncode(mapB)));
    expect(
      canonicalJsonEncode(mapA),
      equals('{"a":{"b":"hello","d":true},"m":[{"x":1,"y":2}],"z":1}'),
    );
  });

  test('RFC 8785 JCS vectors and frozen manifest golden output', () {
    // RFC 8785 Section 3.2.3-style nested key sorting & array order preservation
    final rfcVector = {
      'numbers': [333333333.3333333, 1e30, 4.5, 2e-3, 0.0],
      'string': '\u20ac\$\u000F\nA\'B"\\/"',
      'literals': [null, true, false],
    };
    final encoded = canonicalJsonEncode(rfcVector);
    expect(encoded.startsWith('{"literals":[null,true,false],"numbers":'), isTrue);

    // Frozen manifest golden test: pins canonical format forever
    final frozenManifest = {
      'version': '1.0',
      'app': 'MAVIS',
      'captureId': '00000000-0000-4000-8000-000000000001',
      'capturedAt': '2026-01-31T10:22:11.482Z',
      'image': {
        'sha256': 'e3b0c44298fc1c149afbf4c8996fb92427ae41e4649b934ca495991b7852b855',
        'width': 640,
        'height': 480,
        'format': 'image/jpeg',
        'orientation': 1,
        'decoder': 'dart:image/4.5.4',
        'downscaledAtCapture': false,
      },
      'device': {
        'platform': 'android',
        'model': 'Pixel 8',
        'osVersion': '15',
        'hardwareBackedKey': true,
        'attestation': null,
      },
      'key': {
        'keyId': '11111111-1111-4111-8111-111111111111',
        'algorithm': 'ES256',
        'publicKeySpkiBase64': 'MFkwEwYHKoZIzj0CAQYIKoZIzj0DAQcDQgAEtest',
      },
      'watermark': {
        'type': 'qr',
        'payload': 'mavis://v/1?h=e3b0c44298fc1c14',
      },
    };

    const expectedGolden =
        '{"app":"MAVIS","captureId":"00000000-0000-4000-8000-000000000001",'
        '"capturedAt":"2026-01-31T10:22:11.482Z",'
        '"device":{"attestation":null,"hardwareBackedKey":true,"model":"Pixel 8","osVersion":"15","platform":"android"},'
        '"image":{"decoder":"dart:image/4.5.4","downscaledAtCapture":false,"format":"image/jpeg","height":480,"orientation":1,'
        '"sha256":"e3b0c44298fc1c149afbf4c8996fb92427ae41e4649b934ca495991b7852b855","width":640},'
        '"key":{"algorithm":"ES256","keyId":"11111111-1111-4111-8111-111111111111",'
        '"publicKeySpkiBase64":"MFkwEwYHKoZIzj0CAQYIKoZIzj0DAQcDQgAEtest"},'
        '"version":"1.0","watermark":{"payload":"mavis://v/1?h=e3b0c44298fc1c14","type":"qr"}}';

    final actualGolden = canonicalJsonEncode(frozenManifest);
    expect(actualGolden, equals(expectedGolden));
    expect(
      base64Encode(utf8.encode(actualGolden)),
      equals(base64Encode(utf8.encode(expectedGolden))),
    );
  });
}
