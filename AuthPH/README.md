# MAVIS — Proof at the moment of capture

MAVIS is an offline-first mobile app that cryptographically certifies a photograph at the moment of capture using a non-exportable hardware-backed ECDSA P-256 key.

> **Honest Scope:** MAVIS proves that an image's decoded pixels are **unchanged since capture** inside MAVIS. It does **not** prove real-world truth of the photographed scene, and it is not DRM.

---

## Architecture

- **UI & State (Flutter + Riverpod):** Camera viewfinder, 3-step certification progress, offline Vault, verification screens, and PDF Certificate export.
- **Native Hardware Security Boundary (`com.mavis.app/hardware_crypto`):** Private keys never cross into Dart memory.
  - **Android (`HardwareCryptoHandler.kt`):** Uses `AndroidKeyStore` (`StrongBox` → `TEE` → loudly-labeled `software` fallback) gated by `BiometricPrompt` + `CryptoObject`.
- **Offline-First Storage (`VaultDatabase`):** Local SQLite database (`signing_keys` + `captures`) and app-private `.jpg` / `.mavis.json` files. Zero cloud uploads, zero accounts, zero analytics, and `INTERNET` is stripped from the merged release Android manifest.

*iOS: not supported in this build.*

---

## User Flows

### 1. First Launch & Key Ceremony
1. Splash screen (`MavisLogo`) initializes local state and checks for an active signing key.
2. Onboarding walks through 3 cards explaining what MAVIS proves (*unchanged since capture*) and does not prove.
3. **Create my signing key** generates a non-exportable ECDSA P-256 keypair in secure hardware and stores its SPKI public key + `hardwareBacked` status in SQLite. If no secure hardware is present, a persistent amber banner (`Software key active`) warns that certificates carry lower trust.

### 2. Capture → Certify → Result
1. **Camera-Only Viewfinder:** Supports shutter, front/rear switch, flash (`off` / `auto` / `on`), and rule-of-thirds grid. Gallery import is disabled because pre-existing files cannot prove the capture moment.
2. **Preview:** `Retake` or `Use Photo` (zero filters, crops, or AI).
3. **3-Step Certification (`Isolate.run` off UI thread):**
   - **Hashing:** Decodes the photo, bakes EXIF orientation, downscales if `> 4096px` (`downscaledAtCapture: true`), computes a 16-hex pre-watermark lookup pointer (`h`), stamps the corner QR badge (`mavis://v/1?c=<captureId>&h=<shortHash>`), encodes the canonical JPEG with the frozen `dart:image/4.5.4` encoder, and hashes the `dart:image/4.5.4`-decoded RGBA pixels (`manifest.image.sha256`).
   - **Signing:** Builds canonical `signedPayload` (manifest minus `signature`) and prompts biometrics to sign its literal UTF-8 bytes inside `AndroidKeyStore`.
   - **Embedding:** Losslessly injects the signed JSON manifest into a JPEG `APP1` XMP segment, writes `.jpg` + `.mavis.json`, and saves the capture to SQLite.
4. **Result Screen:** Shows thumbnail, `"Unchanged since capture"` (or `"Software key"`) badge, timestamp, Key ID, copyable SHA-256, and system **Share** sheet (`.jpg` + `.mavis.json`).

### 3. Offline Verify
- **Scan QR:** Reads `mavis://v/1?c=<captureId>&h=<shortHash>`, looks up `captureId` in the local Vault, and validates the record's stored `shortHash` against the QR's `h`. If no local record matches, prompts the user to pick the matching `.jpg` or `.mavis.json` (the `h` field cannot be independently recomputed from the exported image — see `MANIFEST.md`).
- **Choose file:** Picks a `.jpg`/`.jpeg` (reads embedded XMP) and optionally a `.mavis.json` sidecar.
- **Verification Engine:**
  - Verifies the ECDSA P-256 signature against the embedded `publicKeySpkiBase64` over the literal stored `signedPayload` UTF-8 bytes regardless of local Vault state (so verification works on a fresh install / stranger's phone). If the `keyId` is present in the local Vault with a different public key, returns `Key mismatch`.
  - Enforces exact canonical bijection between the outer manifest and `signedPayload`.
  - Recomputes SHA-256 over the `dart:image/4.5.4`-decoded RGBA pixels.
  - Flags `capturedAt` timestamps `> 5 min` in the future with `"Timestamp not trustworthy"`.
  - Outputs one of 5 distinct states (`Verified · Unchanged since capture`, `Software key — lower trust`, `Signature invalid`, `Key mismatch`, `No certificate found`) with an expandable **"What this means"** section.

### 4. Vault & Settings
- **Vault:** Searchable grid of certified captures, storage quota warning, full JSON manifest/signature/public-key inspector, and **Export as PDF**.
- **Settings:** Active key metadata, biometric confirmation toggle, **Rotate Key** (retaining historical public keys in SQLite so past certificates continue to verify), **Wipe Vault**, and honest IS / IS NOT scope.

---

## Development & CI

```sh
flutter pub get --enforce-lockfile
flutter analyze
flutter test
flutter build apk --release --split-per-abi
```

See [SECURITY.md](SECURITY.md) and [MANIFEST.md](MANIFEST.md) for encoder/decoder freeze invariants and manifest details.
