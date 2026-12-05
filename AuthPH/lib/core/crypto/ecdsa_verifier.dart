import 'dart:convert';
import 'dart:typed_data';

import 'package:pointycastle/api.dart';
import 'package:pointycastle/asn1/asn1_parser.dart';
import 'package:pointycastle/asn1/primitives/asn1_bit_string.dart';
import 'package:pointycastle/asn1/primitives/asn1_integer.dart';
import 'package:pointycastle/asn1/primitives/asn1_sequence.dart';
import 'package:pointycastle/digests/sha256.dart';
import 'package:pointycastle/ecc/api.dart';
import 'package:pointycastle/ecc/curves/secp256r1.dart';
import 'package:pointycastle/signers/ecdsa_signer.dart';

/// Pure-Dart ECDSA P-256 (ES256) verifier supporting standard X.509 SPKI DER
/// public keys and ASN.1 DER signatures emitted by Android Keystore and iOS Secure Enclave.
class EcdsaP256Verifier {
  static final ECCurve_secp256r1 _curveParams = ECCurve_secp256r1();

  static bool verify({
    required String publicKeySpkiBase64,
    required Uint8List payloadBytes,
    required String signatureBase64,
  }) {
    try {
      final spkiBytes = base64Decode(publicKeySpkiBase64.trim());
      final sigBytes = base64Decode(signatureBase64.trim());

      final publicKey = decodeSpkiPublicKey(spkiBytes);
      final ecSignature = decodeDerSignature(sigBytes);
      if (publicKey == null || ecSignature == null) {
        return false;
      }

      final signer = ECDSASigner(SHA256Digest(), null);
      signer.init(false, PublicKeyParameter<ECPublicKey>(publicKey));
      return signer.verifySignature(payloadBytes, ecSignature);
    } catch (_) {
      return false;
    }
  }

  static ECPublicKey? decodeSpkiPublicKey(Uint8List spkiBytes) {
    try {
      final top = ASN1Parser(spkiBytes).nextObject();
      if (top is! ASN1Sequence || top.elements == null || top.elements!.length < 2) {
        return null;
      }
      final bitString = top.elements![1];
      if (bitString is! ASN1BitString) return null;
      final pointBytes = bitString.stringValues;
      if (pointBytes == null || pointBytes.isEmpty) return null;
      final ecPoint = _curveParams.curve.decodePoint(pointBytes);
      if (ecPoint == null || ecPoint.isInfinity) return null;
      return ECPublicKey(ecPoint, _curveParams);
    } catch (_) {
      return null;
    }
  }

  static ECSignature? decodeDerSignature(Uint8List derBytes) {
    try {
      final seq = ASN1Parser(derBytes).nextObject();
      if (seq is! ASN1Sequence || seq.elements == null || seq.elements!.length != 2) {
        return null;
      }
      final rObj = seq.elements![0];
      final sObj = seq.elements![1];
      if (rObj is! ASN1Integer || sObj is! ASN1Integer) return null;
      final r = rObj.integer;
      final s = sObj.integer;
      if (r == null || s == null || r <= BigInt.zero || s <= BigInt.zero) {
        return null;
      }
      return ECSignature(r, s);
    } catch (_) {
      return null;
    }
  }
}
