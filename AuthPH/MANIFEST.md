# MAVIS Manifest v1.0 Notes

## QR Watermark Pointer (`watermark.payload`)
- Format: `mavis://v/1?c=<captureId>&h=<16-hex-shortHash>`
- **Important:** `h` is the first 16 hex characters (64 bits) of the SHA-256 of the **pre-watermark** decoded RGBA pixels, used strictly as a collision-resistant local Vault lookup pointer alongside `captureId`.
- The verifier can confirm that the QR's `h` matches the manifest's `watermark.shortHash`, but cannot independently recompute `h` from the exported image. `h` is a lookup accelerator, not a verification input; `manifest.image.sha256` is the authoritative hash.
- On a fresh install with an empty Vault, `c` (`captureId`) is an opaque string with no local meaning until the user supplies the matching `.jpg` / `.mavis.json` file via **Verify → Choose matching image file**.
- `h` is **not** a prefix of `manifest.image.sha256`, which is the SHA-256 of the **post-watermark** decoded RGBA pixels of the exported JPEG. This avoids any circular dependency between rendering the QR badge and hashing the final image pixels.

## Image Downscaling (`downscaledAtCapture`, `originalDimensions`)
- Images with a longest edge `> 4096px` are downscaled deterministically before QR watermarking and JPEG encoding.
- When downscaled, `image.downscaledAtCapture` is `true` and `image.originalDimensions` records `{ "width": <origW>, "height": <origH> }`.
