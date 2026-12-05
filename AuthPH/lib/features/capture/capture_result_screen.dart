import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:intl/intl.dart';
import 'package:mavis/core/capture/certification_service.dart';
import 'package:mavis/ui/theme/mavis_theme.dart';
import 'package:mavis/ui/widgets/status_badges.dart';
import 'package:share_plus/share_plus.dart';

class CaptureResultScreen extends StatelessWidget {
  const CaptureResultScreen({
    super.key,
    required this.artifact,
  });

  final CertifiedCaptureArtifact artifact;

  Future<void> _shareCapture(BuildContext context) async {
    await SharePlus.instance.share(
      ShareParams(
        files: [
          XFile(artifact.imagePath, mimeType: 'image/jpeg'),
          XFile(artifact.sidecarPath, mimeType: 'application/json'),
        ],
        subject: 'MAVIS Certificate of Capture',
        text:
            'MAVIS certified capture (${artifact.shortHash}). Verify unchanged since capture inside MAVIS.',
      ),
    );
  }

  void _copyHash(BuildContext context) {
    Clipboard.setData(ClipboardData(text: artifact.manifest.image.sha256));
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(content: Text('SHA-256 hash copied to clipboard')),
    );
  }

  @override
  Widget build(BuildContext context) {
    final manifest = artifact.manifest;
    final capturedLocal =
        DateTime.tryParse(manifest.capturedAt)?.toLocal() ?? DateTime.now();
    final formattedDate =
        DateFormat('MMM d, yyyy · HH:mm:ss').format(capturedLocal);

    return Scaffold(
      appBar: AppBar(
        title: const Text('Certificate of Capture'),
        automaticallyImplyLeading: false,
      ),
      body: SafeArea(
        child: ListView(
          padding: const EdgeInsets.all(20),
          children: [
            ClipRRect(
              borderRadius: BorderRadius.circular(16),
              child: AspectRatio(
                aspectRatio: 4 / 3,
                child: Image.file(
                  File(artifact.imagePath),
                  fit: BoxFit.cover,
                ),
              ),
            ),
            const SizedBox(height: 16),
            Align(
              alignment: Alignment.centerLeft,
              child: TrustBadge(
                hardwareBacked: manifest.device.hardwareBackedKey,
              ),
            ),
            const SizedBox(height: 14),
            Card(
              child: Padding(
                padding: const EdgeInsets.all(16),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    _DetailItem(label: 'Captured', value: formattedDate),
                    const Divider(height: 20, color: MavisColors.border),
                    _DetailItem(
                      label: 'Signing Key',
                      value:
                          '${manifest.key.keyId.substring(0, 8)}… (${artifact.keyInfo.humanSecurityLabel})',
                    ),
                    const Divider(height: 20, color: MavisColors.border),
                    Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Expanded(
                          child: _DetailItem(
                            label: 'SHA-256',
                            value: manifest.image.sha256,
                            mono: true,
                          ),
                        ),
                        IconButton(
                          tooltip: 'Copy SHA-256 hash',
                          onPressed: () => _copyHash(context),
                          icon: const Icon(Icons.copy_rounded, size: 18),
                        ),
                      ],
                    ),
                    const Divider(height: 20, color: MavisColors.border),
                    _DetailItem(
                      label: 'Saved to Vault',
                      value: 'Watermarked JPEG + .mavis.json manifest',
                    ),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 20),
            Row(
              children: [
                Expanded(
                  child: OutlinedButton.icon(
                    onPressed: () => _shareCapture(context),
                    icon: const Icon(Icons.ios_share_rounded),
                    label: const Text('Share'),
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: FilledButton.icon(
                    onPressed: () => Navigator.of(context).pop(),
                    icon: const Icon(Icons.check_rounded),
                    label: const Text('Done'),
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}

class _DetailItem extends StatelessWidget {
  const _DetailItem({
    required this.label,
    required this.value,
    this.mono = false,
  });

  final String label;
  final String value;
  final bool mono;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          label,
          style: const TextStyle(
            fontSize: 12,
            color: MavisColors.textSecondary,
          ),
        ),
        const SizedBox(height: 4),
        Text(
          value,
          style: TextStyle(
            fontSize: mono ? 12.5 : 14,
            fontFamily: mono ? 'monospace' : null,
            color: MavisColors.textPrimary,
            fontWeight: FontWeight.w500,
          ),
        ),
      ],
    );
  }
}
