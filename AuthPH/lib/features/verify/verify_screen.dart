import 'dart:io';
import 'dart:typed_data';

import 'package:file_picker/file_picker.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart';
import 'package:mavis/core/crypto/verification_service.dart';
import 'package:mavis/core/models/mavis_manifest.dart';
import 'package:mavis/core/state/app_providers.dart';
import 'package:mavis/ui/theme/mavis_theme.dart';
import 'package:mobile_scanner/mobile_scanner.dart';

class VerifyScreen extends ConsumerStatefulWidget {
  const VerifyScreen({super.key});

  @override
  ConsumerState<VerifyScreen> createState() => _VerifyScreenState();
}

class _VerifyScreenState extends ConsumerState<VerifyScreen> {
  VerificationResult? _result;
  String? _selectedFileName;
  Uint8List? _selectedImageBytes;
  MavisManifest? _sidecarManifest;
  String? _scannedShortHash;
  String? _statusMessage;
  bool _busy = false;

  Future<void> _pickImageFile() async {
    setState(() {
      _busy = true;
      _statusMessage = null;
    });
    try {
      final files = await FilePicker.pickFiles(
        type: FileType.custom,
        allowedExtensions: ['jpg', 'jpeg', 'png'],
      );
      if (files.isEmpty) {
        if (mounted) setState(() => _busy = false);
        return;
      }
      final file = files.first;
      final bytes = await file.xFile.readAsBytes();
      _selectedImageBytes = bytes;
      _selectedFileName = file.name;
      _scannedShortHash = null;
      await _runVerification();
    } catch (e) {
      if (mounted) {
        setState(() => _statusMessage = 'Could not open file: $e');
      }
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  Future<void> _pickSidecarManifest() async {
    try {
      final files = await FilePicker.pickFiles(
        type: FileType.custom,
        allowedExtensions: ['json'],
      );
      if (files.isEmpty) return;
      final file = files.first;
      final raw = await file.xFile.readAsString();
      final parsed = MavisManifest.tryParseJsonString(raw);
      if (parsed == null) {
        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(content: Text('Selected file is not a valid .mavis.json manifest.')),
          );
        }
        return;
      }
      _sidecarManifest = parsed;
      if (_selectedImageBytes != null) {
        await _runVerification();
      } else if (mounted) {
        setState(() {
          _statusMessage =
              'Loaded ${file.name}. Now choose the matching image file to complete verification.';
        });
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Could not read sidecar manifest: $e')),
        );
      }
    }
  }

  Future<void> _runVerification() async {
    final imageBytes = _selectedImageBytes;
    if (imageBytes == null) return;

    final knownKeys = await ref.read(vaultDatabaseProvider).getAllKnownPublicKeys();
    final res = VerificationService.verifyBytes(
      imageBytes: imageBytes,
      sidecarManifest: _sidecarManifest,
      knownPublicKeysByKeyId: knownKeys,
    );
    if (mounted) {
      setState(() => _result = res);
    }
  }

  Future<void> _scanQrCode() async {
    final scanned = await Navigator.of(context).push<String>(
      MaterialPageRoute(builder: (_) => const _QrScannerPage()),
    );
    if (scanned == null || !mounted) return;

    final uri = Uri.tryParse(scanned.trim());
    final captureId = uri?.queryParameters['c'];
    final shortHash = uri?.queryParameters['h'];
    if (uri == null || uri.scheme != 'mavis' || shortHash == null || shortHash.isEmpty) {
      setState(() {
        _result = null;
        _scannedShortHash = null;
        _statusMessage = 'Scanned QR is not a MAVIS verification pointer ($scanned).';
      });
      return;
    }

    setState(() {
      _busy = true;
      _scannedShortHash = shortHash;
      _statusMessage = null;
    });

    try {
      final db = ref.read(vaultDatabaseProvider);
      var record = (captureId != null && captureId.isNotEmpty)
          ? await db.findByCaptureId(captureId)
          : null;
      record ??= await db.findByShortHash(shortHash);
      if (record != null &&
          record.shortHash.toLowerCase() == shortHash.toLowerCase() &&
          await File(record.imagePath).exists()) {
        final bytes = await File(record.imagePath).readAsBytes();
        _selectedImageBytes = bytes;
        _selectedFileName = 'Vault match ($shortHash)';
        _sidecarManifest = record.manifest;
        await _runVerification();
      } else {
        setState(() {
          _result = null;
          _statusMessage =
              'QR pointer "$shortHash" is not in this device\'s local Vault. Choose the shared .jpg or .mavis.json file to verify its bytes offline.';
        });
      }
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  void _reset() {
    setState(() {
      _result = null;
      _selectedFileName = null;
      _selectedImageBytes = null;
      _sidecarManifest = null;
      _scannedShortHash = null;
      _statusMessage = null;
    });
  }

  @override
  Widget build(BuildContext context) {
    return ListView(
      padding: const EdgeInsets.all(20),
      children: [
        const Text(
          'Verify a Capture',
          style: TextStyle(fontSize: 22, fontWeight: FontWeight.w700),
        ),
        const SizedBox(height: 6),
        const Text(
          'Check whether an image is unchanged since capture, completely offline.',
          style: TextStyle(color: MavisColors.textSecondary, fontSize: 13.5),
        ),
        const SizedBox(height: 18),
        Row(
          children: [
            Expanded(
              child: FilledButton.icon(
                onPressed: _busy ? null : _scanQrCode,
                icon: const Icon(Icons.qr_code_scanner_rounded),
                label: const Text('Scan QR'),
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: OutlinedButton.icon(
                onPressed: _busy ? null : _pickImageFile,
                icon: const Icon(Icons.file_open_outlined),
                label: const Text('Choose file'),
              ),
            ),
          ],
        ),
        const SizedBox(height: 10),
        Align(
          alignment: Alignment.centerLeft,
          child: TextButton.icon(
            onPressed: _busy ? null : _pickSidecarManifest,
            icon: const Icon(Icons.data_object_rounded, size: 18),
            label: Text(
              _sidecarManifest == null
                  ? 'Attach .mavis.json sidecar (optional)'
                  : 'Sidecar attached · Change',
            ),
          ),
        ),
        if (_busy)
          const Padding(
            padding: EdgeInsets.symmetric(vertical: 28),
            child: Center(child: CircularProgressIndicator()),
          ),
        if (_statusMessage != null) ...[
          const SizedBox(height: 12),
          Card(
            child: Padding(
              padding: const EdgeInsets.all(14),
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Icon(Icons.qr_code_2_rounded, color: MavisColors.accent),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        if (_scannedShortHash != null)
                          Text(
                            'Pointer: mavis://v/1?h=$_scannedShortHash',
                            style: const TextStyle(
                              fontFamily: 'monospace',
                              fontSize: 12,
                              color: MavisColors.accent,
                            ),
                          ),
                        const SizedBox(height: 4),
                        Text(
                          _statusMessage!,
                          style: const TextStyle(
                            color: MavisColors.textPrimary,
                            fontSize: 13.5,
                            height: 1.4,
                          ),
                        ),
                        if (_scannedShortHash != null) ...[
                          const SizedBox(height: 10),
                          OutlinedButton.icon(
                            onPressed: _busy ? null : _pickImageFile,
                            icon: const Icon(Icons.file_open_outlined, size: 18),
                            label: const Text('Choose matching image file'),
                          ),
                        ],
                      ],
                    ),
                  ),
                ],
              ),
            ),
          ),
        ],
        if (_result != null) ...[
          const SizedBox(height: 16),
          _VerificationResultCard(
            result: _result!,
            fileName: _selectedFileName,
            previewBytes: _selectedImageBytes,
            onClear: _reset,
          ),
        ] else if (_statusMessage == null && !_busy) ...[
          const SizedBox(height: 28),
          Card(
            child: Padding(
              padding: const EdgeInsets.all(22),
              child: Column(
                children: const [
                  Icon(Icons.verified_user_outlined,
                      size: 44, color: MavisColors.textSecondary),
                  SizedBox(height: 12),
                  Text(
                    'No file checked yet',
                    style: TextStyle(fontSize: 16, fontWeight: FontWeight.w600),
                  ),
                  SizedBox(height: 6),
                  Text(
                    'Scan a MAVIS QR watermark or pick a JPEG exported from MAVIS to recompute its SHA-256 hash and validate the ECDSA P-256 signature.',
                    textAlign: TextAlign.center,
                    style: TextStyle(
                      color: MavisColors.textSecondary,
                      fontSize: 13,
                      height: 1.45,
                    ),
                  ),
                ],
              ),
            ),
          ),
        ],
      ],
    );
  }
}

class _VerificationResultCard extends StatelessWidget {
  const _VerificationResultCard({
    required this.result,
    this.fileName,
    this.previewBytes,
    required this.onClear,
  });

  final VerificationResult result;
  final String? fileName;
  final Uint8List? previewBytes;
  final VoidCallback onClear;

  @override
  Widget build(BuildContext context) {
    final (Color color, IconData icon) = switch (result.status) {
      VerificationStatus.verified => (
          MavisColors.verified,
          Icons.verified_rounded,
        ),
      VerificationStatus.softwareKeyLowerTrust => (
          MavisColors.warning,
          Icons.warning_amber_rounded,
        ),
      VerificationStatus.signatureInvalid => (
          MavisColors.danger,
          Icons.gpp_bad_rounded,
        ),
      VerificationStatus.keyMismatch => (
          MavisColors.danger,
          Icons.key_off_rounded,
        ),
      VerificationStatus.noCertificateFound => (
          MavisColors.neutral,
          Icons.help_outline_rounded,
        ),
    };

    final manifest = result.manifest;
    final capturedAt = manifest != null
        ? DateTime.tryParse(manifest.capturedAt)?.toLocal()
        : null;

    return Card(
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(16),
        side: BorderSide(color: color.withValues(alpha: 0.6), width: 1.4),
      ),
      child: Padding(
        padding: const EdgeInsets.all(18),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                CircleAvatar(
                  backgroundColor: color.withValues(alpha: 0.16),
                  foregroundColor: color,
                  child: Icon(icon),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Text(
                    result.headline,
                    style: TextStyle(
                      fontSize: 17,
                      fontWeight: FontWeight.w700,
                      color: color,
                    ),
                  ),
                ),
                IconButton(
                  tooltip: 'Clear verification result',
                  onPressed: onClear,
                  icon: const Icon(Icons.close_rounded, size: 20),
                ),
              ],
            ),
            const SizedBox(height: 12),
            Text(
              result.explanation,
              style: const TextStyle(
                fontSize: 14,
                color: MavisColors.textPrimary,
                height: 1.4,
              ),
            ),
            if (result.clockTamperWarning != null) ...[
              const SizedBox(height: 12),
              Container(
                padding: const EdgeInsets.all(10),
                decoration: BoxDecoration(
                  color: MavisColors.warning.withValues(alpha: 0.14),
                  borderRadius: BorderRadius.circular(10),
                  border: Border.all(
                    color: MavisColors.warning.withValues(alpha: 0.45),
                  ),
                ),
                child: Row(
                  children: [
                    const Icon(Icons.schedule_rounded,
                        color: MavisColors.warning, size: 18),
                    const SizedBox(width: 8),
                    Expanded(
                      child: Text(
                        result.clockTamperWarning!,
                        style: const TextStyle(fontSize: 12.5),
                      ),
                    ),
                  ],
                ),
              ),
            ],
            if (previewBytes != null) ...[
              const SizedBox(height: 14),
              ClipRRect(
                borderRadius: BorderRadius.circular(10),
                child: SizedBox(
                  height: 150,
                  width: double.infinity,
                  child: Image.memory(previewBytes!, fit: BoxFit.cover),
                ),
              ),
            ],
            if (fileName != null) ...[
              const SizedBox(height: 10),
              Text(
                'File: $fileName',
                style: const TextStyle(
                  fontSize: 12,
                  color: MavisColors.textSecondary,
                ),
              ),
            ],
            if (manifest != null) ...[
              const Divider(height: 22, color: MavisColors.border),
              if (capturedAt != null)
                _VerifyMetaRow(
                  'Captured',
                  DateFormat('MMM d, yyyy · HH:mm:ss').format(capturedAt),
                ),
              _VerifyMetaRow('Key ID', manifest.key.keyId),
              _VerifyMetaRow(
                'Hardware-backed',
                manifest.device.hardwareBackedKey ? 'Yes' : 'No (Software key)',
              ),
              if (result.manifestSource != null)
                _VerifyMetaRow('Certificate source', result.manifestSource!),
              _VerifyMetaRow('SHA-256', manifest.image.sha256, mono: true),
            ],
            const SizedBox(height: 8),
            Theme(
              data: Theme.of(context).copyWith(dividerColor: Colors.transparent),
              child: ExpansionTile(
                tilePadding: EdgeInsets.zero,
                title: const Text(
                  'What this means',
                  style: TextStyle(fontSize: 14, fontWeight: FontWeight.w600),
                ),
                children: [
                  Padding(
                    padding: const EdgeInsets.only(bottom: 8),
                    child: Text(
                      result.whatThisMeans,
                      style: const TextStyle(
                        fontSize: 13,
                        color: MavisColors.textSecondary,
                        height: 1.45,
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _VerifyMetaRow extends StatelessWidget {
  const _VerifyMetaRow(this.label, this.value, {this.mono = false});

  final String label;
  final String value;
  final bool mono;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 3),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          SizedBox(
            width: 118,
            child: Text(
              label,
              style: const TextStyle(
                fontSize: 12,
                color: MavisColors.textSecondary,
              ),
            ),
          ),
          Expanded(
            child: Text(
              value,
              style: TextStyle(
                fontSize: 12,
                fontFamily: mono ? 'monospace' : null,
                color: MavisColors.textPrimary,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _QrScannerPage extends StatefulWidget {
  const _QrScannerPage();

  @override
  State<_QrScannerPage> createState() => _QrScannerPageState();
}

class _QrScannerPageState extends State<_QrScannerPage> {
  bool _handled = false;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Scan MAVIS QR')),
      body: Stack(
        fit: StackFit.expand,
        children: [
          MobileScanner(
            onDetect: (capture) {
              if (_handled) return;
              for (final barcode in capture.barcodes) {
                final raw = barcode.rawValue;
                if (raw != null && raw.isNotEmpty) {
                  _handled = true;
                  Navigator.of(context).pop(raw);
                  break;
                }
              }
            },
          ),
          Align(
            alignment: Alignment.bottomCenter,
            child: Container(
              margin: const EdgeInsets.all(24),
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
              decoration: BoxDecoration(
                color: Colors.black87,
                borderRadius: BorderRadius.circular(12),
              ),
              child: const Text(
                'Point the camera at the QR badge on a MAVIS photo or PDF.',
                style: TextStyle(color: Colors.white, fontSize: 13),
                textAlign: TextAlign.center,
              ),
            ),
          ),
        ],
      ),
    );
  }
}
