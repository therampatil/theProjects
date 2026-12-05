# PROMPT: Build "MAVIS" — a mobile app that cryptographically certifies a photo at the moment of capture

## 0. Your role
You are a senior mobile engineer + product designer. You will design and build a production-quality
mobile app from this spec. Work in phases. **Before writing any code, output a short plan and ask
me 3–5 clarifying questions.** Then build phase by phase, showing file trees and full file contents.
Do not skip error states, accessibility, or empty states.

---

## 1. Product summary (one paragraph)
MAVIS is a minimal, privacy-first mobile app. When the user takes a photo inside MAVIS, the app
immediately computes a SHA-256 hash of the image's pixel data and signs that hash with a private key
that is **generated inside and never leaves the device's hardware secure element** (iOS Secure Enclave /
Android StrongBox). The app then produces a **Certificate of Capture** — a signed JSON manifest bound to
the image, plus a visible QR watermark that encodes a short verification pointer. Anyone can later open
MAVIS (or a public web page) and verify that the image is byte-identical to what was signed, and that the
signing key is hardware-backed and belongs to a genuine device.

**Tagline:** "Proof at the moment of capture."

---

## 2. What MAVIS is and is NOT (be honest in the UI copy)

**IS:**
- A tamper-EVIDENT capture tool. Any change after signing breaks verification.
- Hardware-rooted: private key is non-exportable, in Secure Enclave / StrongBox.
- Offline-first by default. No image leaves the device unless the user explicitly shares it.
- Deterministic: zero AI, zero generative editing, zero "enhance" features.

**IS NOT:**
- Not a claim that the photo is "true" or "unmanipulated in the real world" — only that it is unchanged
  since the moment of signing.
- Not DRM. A user can still screenshot or re-photograph. Verification proves integrity, not ownership.
- Not a cloud service in MVP. No accounts, no uploads, no analytics.

The UI must never overpromise. Use the phrase **"unchanged since capture"**, never "secure forever"
or "cannot be altered."

---

## 3. Platforms & stack

**Recommended (MVP):** native, single platform first.
- **iOS:** Swift + SwiftUI, `CryptoKit`, Secure Enclave via `SecKeyCreateRandomKey` with
  `kSecAttrTokenIDSecureEnclave`, curve `secp256r1` (P-256). Hashing via `CryptoKit.SHA256`.
  Optional device attestation via **App Attest**.
- **Android:** Kotlin + Jetpack Compose, Android Keystore with
  `KeyGenParameterSpec.Builder.setIsStrongBoxBacked(true)` falling back to TEE if unavailable,
  EC P-256, `Signature.getInstance("SHA256withECDSA")`. Optional **Play Integrity**.

**If a single cross-platform codebase is mandatory:** Flutter with **platform channels** for all
crypto and keystore work (never implement key generation in Dart). Justify this tradeoff explicitly
before choosing it.

**Local persistence:** SwiftData (iOS) / Room (Android). SQLite under the hood.
**Camera:** AVFoundation (iOS) / CameraX (Android).
**QR:** Vision framework (iOS) / ML Kit Barcode Scanning (Android).

**Simulator/dev fallback:** if no secure hardware is available, generate a software key and
**loudly label** every certificate as `hardwareBacked: false` with a visible amber "Software key"
badge in the UI. Never silently pretend a software key is hardware-backed.

---

## 4. Core features

### MVP (must ship)
1. **First-run key ceremony** — generate a P-256 keypair in secure hardware, store the public key +
   key ID + attestation record locally, require biometric unlock.
2. **In-app capture** — camera viewfinder, shutter, front/rear switch, flash toggle, grid toggle.
   Capture from camera only (no photo-library import for signing in MVP — explain why in the UI:
   importing a pre-existing file cannot prove the capture moment).
3. **Sign on capture** — compute SHA-256 of the decoded pixel buffer, sign, build manifest.
4. **Certificate of Capture** — a signed JSON manifest, embedded into the image's XMP metadata,
   plus a visible QR watermark in the corner.
5. **Result screen** — thumbnail, "Unchanged since capture", timestamp, key ID, copyable hash.
6. **Share / Save** — system share sheet for the watermarked image + a `.mavis.json` manifest sidecar.
7. **Verify** — two entry points: (a) scan a QR from a MAVIS image, (b) pick an image file.
   Verification recomputes the hash, parses the manifest, validates the signature against the
   embedded public key, and shows a result.
8. **Vault / History** — local grid of certified captures with a verified badge and search.
9. **Certificate detail** — full manifest, signature, public key, copy/export as PDF.
10. **Settings** — key info (key ID, algorithm, hardware-backed yes/no, created date), biometric lock
    toggle, rotate key (with warning that old certs keep the old key), wipe vault, about.

### V1 (design for it, do not build yet)
- Public web verification page (paste hash or open a share link).
- C2PA-compatible manifest export.
- Invisible DCT watermark (leak tracing) in addition to the visible QR.
- Optional timestamping authority (RFC 3161) for third-party time proof.
- Multi-device key linking.

### Explicitly out of scope — do not implement
- AI enhancement, background removal, filters, generative edits, auto-crop.
- Cloud upload, accounts, analytics, ad SDKs, crash reporters that send image data.
- Social feed, comments, likes.

---

## 5. User flows

**A. First launch**
Splash (logo mark, 400ms) → 3 onboarding cards, each one line of copy + one minimal illustration →
"Create my signing key" → biometric prompt → key created → Home.

**B. Capture → certify**
Home (camera) → shutter → preview (retake / use photo) → "Certifying…" progress (hashing → signing →
watermarking, shown as 3 named steps, ~600–1200ms) → Result screen → Save to Vault automatically →
Share / Done.

**C. Verify**
Verify tab → "Scan QR" (camera) or "Choose file" → verify → Result: one of
`Verified · Unchanged since capture` / `Signature invalid` / `No certificate found` / `Key mismatch` /
`Software key — lower trust`. Each state has a distinct icon, color, and one-sentence explanation,
plus a "What this means" expandable.

**D. Failure handling**
Camera permission denied → explainer + "Open Settings". No secure hardware → warning banner, app still
usable with software key. Vault full → prompt to export and delete.

---

## 6. Technical specification

### 6.1 Key generation
- Algorithm: **ECDSA P-256** (secp256r1), SHA-256 digest.
- Private key: non-exportable, hardware-backed. Access control:
  `kSecAccessControlBiometryCurrentSet` (iOS) / `setUserAuthenticationRequired(true)` (Android).
- Generate once on first run. Store `keyId` (UUIDv4), `publicKey` (DER), `hardwareBacked` (bool),
  `createdAt`, `attestation` (opaque blob, optional in MVP) in the local DB, never in Keychain-adjacent
  plaintext beyond what the OS secure store provides.

### 6.2 Manifest schema (JSON, versioned)
```json
{
  "version": "1.0",
  "app": "MAVIS",
  "captureId": "uuid",
  "capturedAt": "2026-01-31T10:22:11.482Z",
  "image": {
    "sha256": "hex",
    "width": 4032, "height": 3024,
    "format": "image/jpeg",
    "orientation": 1
  },
  "device": {
    "platform": "ios",
    "model": "iPhone15,2",
    "osVersion": "18.3",
    "hardwareBackedKey": true,
    "attestation": null
  },
  "key": {
    "keyId": "uuid",
    "algorithm": "ES256",
    "publicKeySpkiBase64": "..."
  },
  "signature": {
    "algorithm": "ES256",
    "valueBase64": "...",
    "signedPayload": "canonical-json-of-above-minus-signature"
  },
  "watermark": {
    "type": "qr",
    "payload": "mavis://v/1?h=<shortHash>"
  }
}