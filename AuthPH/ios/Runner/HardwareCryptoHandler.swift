import Flutter
import Foundation
import LocalAuthentication
import Security

/// Native iOS Secure Enclave + Keychain ECDSA P-256 handler for MAVIS.
final class HardwareCryptoHandler: NSObject {
  static let channelName = "com.mavis.app/hardware_crypto"
  private static let activeKeyDefaultsKey = "mavis_active_key_id"
  private static let recordPrefix = "mavis_key_record_"
  private static let tagPrefix = "com.mavis.app.signingkey."

  // ASN.1 SubjectPublicKeyInfo header for EC P-256 (prime256v1 / secp256r1) uncompressed point.
  private static let p256SpkiHeader = Data([
    0x30, 0x59, 0x30, 0x13, 0x06, 0x07, 0x2A, 0x86, 0x48, 0xCE, 0x3D, 0x02, 0x01,
    0x06, 0x08, 0x2A, 0x86, 0x48, 0xCE, 0x3D, 0x03, 0x01, 0x07, 0x03, 0x42, 0x00
  ])

  static func register(with messenger: FlutterBinaryMessenger) {
    let channel = FlutterMethodChannel(name: channelName, binaryMessenger: messenger)
    let instance = HardwareCryptoHandler()
    channel.setMethodCallHandler(instance.handle)
  }

  private func handle(_ call: FlutterMethodCall, result: @escaping FlutterResult) {
    switch call.method {
    case "generateOrLoadKey":
      let args = call.arguments as? [String: Any]
      let requireBiometrics = (args?["requireBiometrics"] as? Bool) ?? true
      generateOrLoadKey(requireBiometrics: requireBiometrics, result: result)
    case "getActiveKeyInfo":
      if let activeId = UserDefaults.standard.string(forKey: Self.activeKeyDefaultsKey),
         let info = loadRecord(keyId: activeId) {
        result(info)
      } else {
        result(nil)
      }
    case "rotateKey":
      let args = call.arguments as? [String: Any]
      let requireBiometrics = (args?["requireBiometrics"] as? Bool) ?? true
      rotateKey(requireBiometrics: requireBiometrics, result: result)
    case "signPayload":
      guard let args = call.arguments as? [String: Any],
            let keyId = args["keyId"] as? String,
            let payload = args["payloadBytes"] as? FlutterStandardTypedData else {
        result(FlutterError(code: "INVALID_ARGS", message: "keyId and payloadBytes required", details: nil))
        return
      }
      let promptSubtitle = (args["promptSubtitle"] as? String) ?? "Confirm identity to sign capture"
      signPayload(keyId: keyId, payload: payload.data, promptReason: promptSubtitle, result: result)
    case "isBiometricAvailable":
      let ctx = LAContext()
      var error: NSError?
      let canEval = ctx.canEvaluatePolicy(.deviceOwnerAuthenticationWithBiometrics, error: &error)
      result(canEval)
    case "getSecurityCapabilities":
      let ctx = LAContext()
      var error: NSError?
      let bio = ctx.canEvaluatePolicy(.deviceOwnerAuthenticationWithBiometrics, error: &error)
      let pass = ctx.canEvaluatePolicy(.deviceOwnerAuthentication, error: &error)
      #if targetEnvironment(simulator)
      let enclave = false
      #else
      let enclave = true
      #endif
      result([
        "biometricEnrolled": bio,
        "deviceCredentialAvailable": pass,
        "strongBoxSupported": enclave,
      ])
    default:
      result(FlutterMethodNotImplemented)
    }
  }

  private func generateOrLoadKey(requireBiometrics: Bool, result: @escaping FlutterResult) {
    if let activeId = UserDefaults.standard.string(forKey: Self.activeKeyDefaultsKey),
       let record = loadRecord(keyId: activeId),
       loadPrivateKey(keyId: activeId) != nil {
      result(record)
      return
    }
    rotateKey(requireBiometrics: requireBiometrics, result: result)
  }

  private func rotateKey(requireBiometrics: Bool, result: @escaping FlutterResult) {
    let keyId = UUID().uuidString.lowercased()
    let tag = Data((Self.tagPrefix + keyId).utf8)
    let createdAt = ISO8601DateFormatter().string(from: Date())

    #if targetEnvironment(simulator)
    let useEnclave = false
    #else
    let useEnclave = true
    #endif

    do {
      let (privateKey, hardwareBacked, securityLevel) = try createKey(
        tag: tag,
        useEnclave: useEnclave,
        requireBiometrics: requireBiometrics
      )
      guard let publicKey = SecKeyCopyPublicKey(privateKey) else {
        result(FlutterError(code: "KEY_GEN_FAILED", message: "Could not derive public key", details: nil))
        return
      }
      var exportError: Unmanaged<CFError>?
      guard let rawPublic = SecKeyCopyExternalRepresentation(publicKey, &exportError) as Data? else {
        result(FlutterError(code: "KEY_GEN_FAILED", message: "Could not export public key", details: nil))
        return
      }
      let spkiData = Self.wrapSpkiIfRawPoint(rawPublic, privateKey: privateKey)
      let record: [String: Any] = [
        "keyId": keyId,
        "publicKeySpkiBase64": spkiData.base64EncodedString(),
        "hardwareBacked": hardwareBacked,
        "securityLevel": securityLevel,
        "createdAt": createdAt,
        "biometricProtected": requireBiometrics,
      ]
      saveRecord(keyId: keyId, record: record)
      UserDefaults.standard.set(keyId, forKey: Self.activeKeyDefaultsKey)
      result(record)
    } catch {
      result(FlutterError(code: "KEY_GEN_FAILED", message: error.localizedDescription, details: nil))
    }
  }

  /// Prepends the ASN.1 P-256 SPKI header only when the exported public key is a
  /// raw 65-byte uncompressed X9.63 point (0x04 || X || Y) or Secure Enclave key.
  static func wrapSpkiIfRawPoint(_ rawPublic: Data, privateKey: SecKey? = nil) -> Data {
    if let privateKey,
       let attrs = SecKeyCopyAttributes(privateKey) as? [String: Any],
       let tokenId = attrs[kSecAttrTokenID as String] as? String,
       tokenId == (kSecAttrTokenIDSecureEnclave as String),
       rawPublic.count == 65,
       rawPublic.first == 0x04 {
      return p256SpkiHeader + rawPublic
    }
    if rawPublic.count == 65 && rawPublic.first == 0x04 {
      return p256SpkiHeader + rawPublic
    }
    return rawPublic
  }

  private func createKey(
    tag: Data,
    useEnclave: Bool,
    requireBiometrics: Bool
  ) throws -> (SecKey, Bool, String) {
    if useEnclave {
      var accessError: Unmanaged<CFError>?
      let flags: SecAccessControlCreateFlags = requireBiometrics
        ? [.privateKeyUsage, .biometryAny]
        : [.privateKeyUsage]
      if let access = SecAccessControlCreateWithFlags(
        kCFAllocatorDefault,
        kSecAttrAccessibleWhenUnlockedThisDeviceOnly,
        flags,
        &accessError
      ) {
        let attributes: [String: Any] = [
          kSecAttrKeyType as String: kSecAttrKeyTypeECSECPrimeRandom,
          kSecAttrKeySizeInBits as String: 256,
          kSecAttrTokenID as String: kSecAttrTokenIDSecureEnclave,
          kSecPrivateKeyAttrs as String: [
            kSecAttrIsPermanent as String: true,
            kSecAttrApplicationTag as String: tag,
            kSecAttrAccessControl as String: access,
          ],
        ]
        var keyError: Unmanaged<CFError>?
        if let key = SecKeyCreateRandomKey(attributes as CFDictionary, &keyError) {
          return (key, true, "secure_enclave")
        }
      }
    }

    // Software Keychain fallback (simulator or unsupported hardware)
    let fallbackAttrs: [String: Any] = [
      kSecAttrKeyType as String: kSecAttrKeyTypeECSECPrimeRandom,
      kSecAttrKeySizeInBits as String: 256,
      kSecPrivateKeyAttrs as String: [
        kSecAttrIsPermanent as String: true,
        kSecAttrApplicationTag as String: tag,
        kSecAttrAccessible as String: kSecAttrAccessibleWhenUnlockedThisDeviceOnly,
      ],
    ]
    var error: Unmanaged<CFError>?
    guard let key = SecKeyCreateRandomKey(fallbackAttrs as CFDictionary, &error) else {
      throw error?.takeRetainedValue() ?? NSError(domain: "MAVIS", code: -1)
    }
    return (key, false, "software")
  }

  private func signPayload(
    keyId: String,
    payload: Data,
    promptReason: String,
    result: @escaping FlutterResult
  ) {
    DispatchQueue.global(qos: .userInitiated).async {
      guard let privateKey = self.loadPrivateKey(keyId: keyId, promptReason: promptReason) else {
        DispatchQueue.main.async {
          result(FlutterError(code: "KEY_NOT_FOUND", message: "Signing key missing", details: nil))
        }
        return
      }
      var error: Unmanaged<CFError>?
      guard let signature = SecKeyCreateSignature(
        privateKey,
        .ecdsaSignatureMessageX962SHA256,
        payload as CFData,
        &error
      ) as Data? else {
        let err = error?.takeRetainedValue()
        DispatchQueue.main.async {
          result(FlutterError(code: "SIGN_FAILED", message: err?.localizedDescription ?? "Signing failed", details: nil))
        }
        return
      }
      DispatchQueue.main.async {
        result(FlutterStandardTypedData(bytes: signature))
      }
    }
  }

  private func loadPrivateKey(keyId: String, promptReason: String? = nil) -> SecKey? {
    let tag = Data((Self.tagPrefix + keyId).utf8)
    var query: [String: Any] = [
      kSecClass as String: kSecClassKey,
      kSecAttrApplicationTag as String: tag,
      kSecAttrKeyType as String: kSecAttrKeyTypeECSECPrimeRandom,
      kSecReturnRef as String: true,
    ]
    if let promptReason {
      let context = LAContext()
      context.localizedReason = promptReason
      query[kSecUseAuthenticationContext as String] = context
    }
    var item: CFTypeRef?
    let status = SecItemCopyMatching(query as CFDictionary, &item)
    guard status == errSecSuccess else { return nil }
    return (item as! SecKey)
  }

  private func saveRecord(keyId: String, record: [String: Any]) {
    if let data = try? JSONSerialization.data(withJSONObject: record) {
      UserDefaults.standard.set(data, forKey: Self.recordPrefix + keyId)
    }
  }

  private func loadRecord(keyId: String) -> [String: Any]? {
    guard let data = UserDefaults.standard.data(forKey: Self.recordPrefix + keyId),
          let dict = try? JSONSerialization.jsonObject(with: data) as? [String: Any] else {
      return nil
    }
    return dict
  }
}
