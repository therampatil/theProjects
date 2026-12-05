# MAVIS Security & Determinism Invariants

## 1. Encoder & Decoder Determinism
- Both capture-time JPEG encoding/hashing and offline verification decode JPEG images exclusively through the pure-Dart `package:image` package pinned to **`image: 4.5.4`** (exact version, no `^`) in `pubspec.yaml` and `pubspec.lock`.
- **Hard Invariant:** Both the `image` package's **encoder and decoder** are frozen at `4.5.4` for the lifetime of manifest version `1.0`. Any upgrade—even a patch—that alters JPEG quantization rounding, IDCT, or chroma upsampling can break verification of historical `1.0` certificates. Upgrading requires a manifest version bump (`1.1`) and dual-decoder verification (verify `1.0` certs with `4.5.4`, sign new ones with the new version). Do not run `flutter pub upgrade` without preserving this invariant.
- **CI Enforcement:** Every CI job must run `flutter pub get --enforce-lockfile` as its first step so any transitive lockfile drift fails loudly.
- Neither capture hashing nor verification delegates JPEG decoding to platform decoders (Android Skia / iOS ImageIO), avoiding ±1 LSB IDCT and chroma-upsampling differences across OS versions.
- Note: The Flutter UI renders thumbnails/previews using Flutter's native Skia/Impeller decoder, while cryptographic hashing/verification uses `dart:image/4.5.4`; pixels on screen are visually identical to—though not guaranteed bit-identical with—the hashed pixels.
- `downscaledAtCapture`: Images with a longest edge `> 4096px` are deterministically downscaled *before* canonical JPEG encoding and QR watermarking, with `originalDimensions` recorded in the manifest. Verification decodes the exported JPEG directly without resizing.

## 2. Biometric Enrollment & Key Invalidation Tradeoff
- Android keys use `setInvalidatedByBiometricEnrollment(false)` and iOS Secure Enclave keys use `.biometryAny` rather than `.biometryCurrentSet`.
- **Tradeoff:** Enrolling a new fingerprint or Face ID on the device does not brick the user's active signing key, preserving usability. However, an attacker who already has the device passcode and enrolls a new biometric could authorize new signatures with that key.
- Users can rotate keys at any time in **Settings → Rotate Key**; historical public keys remain in the local Vault so old certificates continue to verify.

## 3. Hardware-Backed vs. Software Keys
- Android verifies hardware backing via `KeyInfo.securityLevel` (`strongbox` / `tee` vs. `software`) so emulator or software-backed keys are never mislabeled.
- iOS hardcodes `hardwareBacked: false` under `#if targetEnvironment(simulator)` and uses `kSecAttrTokenIDSecureEnclave` on physical devices.

## 4. Offline-First Guarantee
- `android/app/src/main/AndroidManifest.xml` declares no `INTERNET` permission, and `pubspec.yaml` includes no networking, cloud, or analytics SDKs.
