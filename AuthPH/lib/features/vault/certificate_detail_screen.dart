import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart';
import 'package:mavis/core/export/pdf_certificate_builder.dart';
import 'package:mavis/core/state/app_providers.dart';
import 'package:mavis/core/storage/vault_database.dart';
import 'package:mavis/ui/theme/mavis_theme.dart';
import 'package:mavis/ui/widgets/status_badges.dart';
import 'package:printing/printing.dart';
import 'package:qr_flutter/qr_flutter.dart';
import 'package:share_plus/share_plus.dart';

class CertificateDetailScreen extends ConsumerStatefulWidget {
  const CertificateDetailScreen({super.key, required this.record});

  final VaultCaptureRecord record;

  @override
  ConsumerState<CertificateDetailScreen> createState() =>
      _CertificateDetailScreenState();
}

class _CertificateDetailScreenState
    extends ConsumerState<CertificateDetailScreen> {
  bool _exportingPdf = false;

  Future<void> _exportPdf() async {
    final manifest = widget.record.manifest;
    if (manifest == null) return;
    setState(() => _exportingPdf = true);
    try {
      final imageBytes = await File(widget.record.imagePath).readAsBytes();
      final pdfBytes = await PdfCertificateBuilder.build(
        manifest: manifest,
        imageBytes: imageBytes,
      );
      await Printing.sharePdf(
        bytes: pdfBytes,
        filename: 'MAVIS_Certificate_${widget.record.shortHash}.pdf',
      );
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('PDF export failed: $e')),
        );
      }
    } finally {
      if (mounted) setState(() => _exportingPdf = false);
    }
  }

  Future<void> _shareBundle() async {
    await SharePlus.instance.share(
      ShareParams(
        files: [
          XFile(widget.record.imagePath, mimeType: 'image/jpeg'),
          XFile(widget.record.sidecarPath, mimeType: 'application/json'),
        ],
        subject: 'MAVIS Certificate of Capture',
      ),
    );
  }

  Future<void> _deleteCapture() async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Delete capture?'),
        content: const Text(
          'This removes the certified image and its .mavis.json manifest from your local Vault.',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(context).pop(false),
            child: const Text('Cancel'),
          ),
          FilledButton(
            onPressed: () => Navigator.of(context).pop(true),
            style: FilledButton.styleFrom(backgroundColor: MavisColors.danger),
            child: const Text('Delete'),
          ),
        ],
      ),
    );
    if (confirmed != true) return;
    await ref.read(vaultDatabaseProvider).deleteCapture(widget.record);
    ref.invalidate(vaultCapturesProvider);
    ref.invalidate(vaultStorageBytesProvider);
    if (mounted) Navigator.of(context).pop();
  }

  void _copy(String label, String text) {
    Clipboard.setData(ClipboardData(text: text));
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text('$label copied')),
    );
  }

  @override
  Widget build(BuildContext context) {
    final manifest = widget.record.manifest;
    final capturedLocal = widget.record.capturedAtDate.toLocal();

    return Scaffold(
      appBar: AppBar(
        title: const Text('Certificate Detail'),
        actions: [
          IconButton(
            tooltip: 'Share photo and manifest',
            onPressed: _shareBundle,
            icon: const Icon(Icons.ios_share_rounded),
          ),
          IconButton(
            tooltip: 'Delete capture',
            onPressed: _deleteCapture,
            icon: const Icon(Icons.delete_outline_rounded),
          ),
        ],
      ),
      body: ListView(
        padding: const EdgeInsets.all(20),
        children: [
          if (File(widget.record.imagePath).existsSync())
            ClipRRect(
              borderRadius: BorderRadius.circular(14),
              child: Image.file(
                File(widget.record.imagePath),
                fit: BoxFit.contain,
              ),
            ),
          const SizedBox(height: 16),
          Row(
            children: [
              Expanded(
                child: Align(
                  alignment: Alignment.centerLeft,
                  child: TrustBadge(
                    hardwareBacked: widget.record.hardwareBacked,
                  ),
                ),
              ),
              if (manifest != null)
                Container(
                  padding: const EdgeInsets.all(6),
                  decoration: BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.circular(8),
                    border: Border.all(color: MavisColors.border),
                  ),
                  child: QrImageView(
                    data: manifest.watermark.payload,
                    size: 56,
                    padding: EdgeInsets.zero,
                  ),
                ),
            ],
          ),
          const SizedBox(height: 14),
          FilledButton.icon(
            onPressed: _exportingPdf || manifest == null ? null : _exportPdf,
            icon: _exportingPdf
                ? const SizedBox(
                    width: 18,
                    height: 18,
                    child: CircularProgressIndicator(strokeWidth: 2),
                  )
                : const Icon(Icons.picture_as_pdf_outlined),
            label: Text(_exportingPdf ? 'Building PDF…' : 'Export as PDF'),
          ),
          const SizedBox(height: 16),
          Card(
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  _CopyableSection(
                    label: 'Captured (Local)',
                    value: DateFormat('MMM d, yyyy · HH:mm:ss').format(capturedLocal),
                    onCopy: () => _copy('Timestamp', widget.record.capturedAt),
                  ),
                  const Divider(height: 20, color: MavisColors.border),
                  _CopyableSection(
                    label: 'SHA-256 Digest',
                    value: widget.record.sha256,
                    mono: true,
                    onCopy: () => _copy('SHA-256', widget.record.sha256),
                  ),
                  if (manifest != null) ...[
                    const Divider(height: 20, color: MavisColors.border),
                    _CopyableSection(
                      label: 'Signature (${manifest.signature.algorithm})',
                      value: manifest.signature.valueBase64,
                      mono: true,
                      onCopy: () =>
                          _copy('Signature', manifest.signature.valueBase64),
                    ),
                    const Divider(height: 20, color: MavisColors.border),
                    _CopyableSection(
                      label: 'Public Key (SPKI Base64)',
                      value: manifest.key.publicKeySpkiBase64,
                      mono: true,
                      onCopy: () =>
                          _copy('Public Key', manifest.key.publicKeySpkiBase64),
                    ),
                  ],
                ],
              ),
            ),
          ),
          const SizedBox(height: 14),
          Card(
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      const Expanded(
                        child: Text(
                          'Full JSON Manifest',
                          style: TextStyle(
                            fontWeight: FontWeight.w700,
                            fontSize: 14,
                          ),
                        ),
                      ),
                      TextButton.icon(
                        onPressed: () =>
                            _copy('Manifest JSON', widget.record.manifestJson),
                        icon: const Icon(Icons.copy_rounded, size: 16),
                        label: const Text('Copy JSON'),
                      ),
                    ],
                  ),
                  const SizedBox(height: 8),
                  SelectableText(
                    widget.record.manifestJson,
                    style: const TextStyle(
                      fontFamily: 'monospace',
                      fontSize: 11.5,
                      color: MavisColors.textSecondary,
                      height: 1.4,
                    ),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _CopyableSection extends StatelessWidget {
  const _CopyableSection({
    required this.label,
    required this.value,
    required this.onCopy,
    this.mono = false,
  });

  final String label;
  final String value;
  final VoidCallback onCopy;
  final bool mono;

  @override
  Widget build(BuildContext context) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Expanded(
          child: Column(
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
              SelectableText(
                value,
                style: TextStyle(
                  fontSize: mono ? 12 : 14,
                  fontFamily: mono ? 'monospace' : null,
                  color: MavisColors.textPrimary,
                ),
              ),
            ],
          ),
        ),
        IconButton(
          tooltip: 'Copy $label',
          onPressed: onCopy,
          icon: const Icon(Icons.copy_rounded, size: 18),
        ),
      ],
    );
  }
}
