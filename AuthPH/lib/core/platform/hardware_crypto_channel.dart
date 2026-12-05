import 'package:flutter/services.dart';

/// Metadata describing an ECDSA P-256 signing key managed by native hardware keystore.
class HardwareKeyInfo {
  const HardwareKeyInfo({
    required this.keyId,
    required this.publicKeySpkiBase64,
    required this.hardwareBacked,
    required this.securityLevel,
    required this.createdAt,
    required this.biometricProtected,
    this.attestationBase64,
  });

  factory HardwareKeyInfo.fromMap(Map<Object?, Object?> map) {
    return HardwareKeyInfo(
      keyId: map['keyId'] as String,
      publicKeySpkiBase64: map['publicKeySpkiBase64'] as String,
      hardwareBacked: map['hardwareBacked'] as bool? ?? false,
      securityLevel: map['securityLevel'] as String? ?? 'software',
      createdAt: DateTime.parse(map['createdAt'] as String).toUtc(),
      biometricProtected: map['biometricProtected'] as bool? ?? false,
      attestationBase64: map['attestationBase64'] as String?,
    );
  }

  final String keyId;
  final String publicKeySpkiBase64;
  final bool hardwareBacked;
  final String securityLevel;
  final DateTime createdAt;
  final bool biometricProtected;
  final String? attestationBase64;

  String get humanSecurityLabel {
    switch (securityLevel) {
      case 'strongbox':
        return 'Hardware · Android StrongBox';
      case 'tee':
        return 'Hardware · Trusted Execution Environment';
      case 'secure_enclave':
        return 'Hardware · Apple Secure Enclave';
      default:
        return 'Software key (no secure hardware)';
    }
  }

  Map<String, dynamic> toMap() => {
        'keyId': keyId,
        'publicKeySpkiBase64': publicKeySpkiBase64,
        'hardwareBacked': hardwareBacked,
        'securityLevel': securityLevel,
        'createdAt': createdAt.toUtc().toIso8601String(),
        'biometricProtected': biometricProtected,
        'attestationBase64': attestationBase64,
      };
}

class SecurityCapabilities {
  const SecurityCapabilities({
    required this.biometricEnrolled,
    required this.deviceCredentialAvailable,
    required this.strongBoxSupported,
  });

  factory SecurityCapabilities.fromMap(Map<Object?, Object?> map) {
    return SecurityCapabilities(
      biometricEnrolled: map['biometricEnrolled'] as bool? ?? false,
      deviceCredentialAvailable:
          map['deviceCredentialAvailable'] as bool? ?? false,
      strongBoxSupported: map['strongBoxSupported'] as bool? ?? false,
    );
  }

  final bool biometricEnrolled;
  final bool deviceCredentialAvailable;
  final bool strongBoxSupported;
}

class HardwareCryptoException implements Exception {
  const HardwareCryptoException(this.code, this.message);

  final String code;
  final String message;

  bool get isUserCanceled => code == 'USER_CANCELED';
  bool get isKeyInvalidated => code == 'KEY_INVALIDATED';

  @override
  String toString() => 'HardwareCryptoException($code): $message';
}

/// Abstract bridge so native keystore calls can be tested cleanly.
abstract interface class HardwareCryptoBridge {
  Future<HardwareKeyInfo> generateOrLoadKey({required bool requireBiometrics});
  Future<HardwareKeyInfo?> getActiveKeyInfo();
  Future<HardwareKeyInfo> rotateKey({required bool requireBiometrics});
  Future<Uint8List> signPayload({
    required String keyId,
    required Uint8List payloadBytes,
    required String promptTitle,
    required String promptSubtitle,
    required bool requireBiometrics,
  });
  Future<bool> isBiometricAvailable();
  Future<SecurityCapabilities> getSecurityCapabilities();
}

/// Production platform-channel bridge delegating all key generation and signing
/// to native Android Keystore / iOS Secure Enclave.
class MethodChannelHardwareCryptoBridge implements HardwareCryptoBridge {
  MethodChannelHardwareCryptoBridge({MethodChannel? channel})
      : _channel = channel ?? const MethodChannel('com.mavis.app/hardware_crypto');

  final MethodChannel _channel;

  @override
  Future<HardwareKeyInfo> generateOrLoadKey({
    required bool requireBiometrics,
  }) async {
    try {
      final result = await _channel.invokeMapMethod<Object?, Object?>(
        'generateOrLoadKey',
        {'requireBiometrics': requireBiometrics},
      );
      if (result == null) {
        throw const HardwareCryptoException(
          'KEY_GEN_FAILED',
          'Native keystore returned null key info.',
        );
      }
      return HardwareKeyInfo.fromMap(result);
    } on PlatformException catch (e) {
      throw HardwareCryptoException(e.code, e.message ?? 'Key generation failed');
    }
  }

  @override
  Future<HardwareKeyInfo?> getActiveKeyInfo() async {
    try {
      final result =
          await _channel.invokeMapMethod<Object?, Object?>('getActiveKeyInfo');
      if (result == null) return null;
      return HardwareKeyInfo.fromMap(result);
    } on PlatformException catch (e) {
      throw HardwareCryptoException(e.code, e.message ?? 'Failed to read key');
    }
  }

  @override
  Future<HardwareKeyInfo> rotateKey({required bool requireBiometrics}) async {
    try {
      final result = await _channel.invokeMapMethod<Object?, Object?>(
        'rotateKey',
        {'requireBiometrics': requireBiometrics},
      );
      if (result == null) {
        throw const HardwareCryptoException(
          'KEY_GEN_FAILED',
          'Key rotation returned null key info.',
        );
      }
      return HardwareKeyInfo.fromMap(result);
    } on PlatformException catch (e) {
      throw HardwareCryptoException(e.code, e.message ?? 'Key rotation failed');
    }
  }

  @override
  Future<Uint8List> signPayload({
    required String keyId,
    required Uint8List payloadBytes,
    required String promptTitle,
    required String promptSubtitle,
    required bool requireBiometrics,
  }) async {
    try {
      final signature = await _channel.invokeMethod<Uint8List>(
        'signPayload',
        {
          'keyId': keyId,
          'payloadBytes': payloadBytes,
          'promptTitle': promptTitle,
          'promptSubtitle': promptSubtitle,
          'requireBiometrics': requireBiometrics,
        },
      );
      if (signature == null) {
        throw const HardwareCryptoException(
          'SIGN_FAILED',
          'Native signing returned empty signature.',
        );
      }
      return signature;
    } on PlatformException catch (e) {
      throw HardwareCryptoException(e.code, e.message ?? 'Signing failed');
    }
  }

  @override
  Future<bool> isBiometricAvailable() async {
    try {
      return await _channel.invokeMethod<bool>('isBiometricAvailable') ?? false;
    } on PlatformException {
      return false;
    }
  }

  @override
  Future<SecurityCapabilities> getSecurityCapabilities() async {
    try {
      final map = await _channel
          .invokeMapMethod<Object?, Object?>('getSecurityCapabilities');
      if (map == null) {
        return const SecurityCapabilities(
          biometricEnrolled: false,
          deviceCredentialAvailable: false,
          strongBoxSupported: false,
        );
      }
      return SecurityCapabilities.fromMap(map);
    } on PlatformException {
      return const SecurityCapabilities(
        biometricEnrolled: false,
        deviceCredentialAvailable: false,
        strongBoxSupported: false,
      );
    }
  }
}
