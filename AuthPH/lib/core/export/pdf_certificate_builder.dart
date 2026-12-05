import 'dart:typed_data';

import 'package:mavis/core/models/mavis_manifest.dart';
import 'package:pdf/pdf.dart';
import 'package:pdf/widgets.dart' as pw;

/// Generates a clean, printable PDF Certificate of Capture for any MAVIS record.
class PdfCertificateBuilder {
  static Future<Uint8List> build({
    required MavisManifest manifest,
    required Uint8List imageBytes,
  }) async {
    final doc = pw.Document(
      title: 'MAVIS Certificate of Capture ${manifest.captureId}',
      author: 'MAVIS',
    );

    final pdfImage = pw.MemoryImage(imageBytes);
    final isHw = manifest.device.hardwareBackedKey;
    final statusColor =
        isHw ? PdfColor.fromHex('#059669') : PdfColor.fromHex('#D97706');
    final statusText = isHw
        ? 'UNCHANGED SINCE CAPTURE (HARDWARE-BACKED)'
        : 'SOFTWARE KEY — LOWER TRUST (UNCHANGED SINCE CAPTURE)';

    doc.addPage(
      pw.MultiPage(
        pageFormat: PdfPageFormat.a4,
        margin: const pw.EdgeInsets.all(32),
        build: (context) => [
          pw.Row(
            mainAxisAlignment: pw.MainAxisAlignment.spaceBetween,
            crossAxisAlignment: pw.CrossAxisAlignment.start,
            children: [
              pw.Column(
                crossAxisAlignment: pw.CrossAxisAlignment.start,
                children: [
                  pw.Text(
                    'MAVIS',
                    style: pw.TextStyle(
                      fontSize: 24,
                      fontWeight: pw.FontWeight.bold,
                      letterSpacing: 2,
                    ),
                  ),
                  pw.SizedBox(height: 2),
                  pw.Text(
                    'Certificate of Capture · Proof at the moment of capture',
                    style: pw.TextStyle(
                      fontSize: 10,
                      color: PdfColors.grey700,
                    ),
                  ),
                ],
              ),
              pw.BarcodeWidget(
                barcode: pw.Barcode.qrCode(),
                data: manifest.watermark.payload,
                width: 68,
                height: 68,
              ),
            ],
          ),
          pw.SizedBox(height: 12),
          pw.Container(
            width: double.infinity,
            padding: const pw.EdgeInsets.symmetric(horizontal: 12, vertical: 8),
            decoration: pw.BoxDecoration(
              color: isHw
                  ? PdfColor.fromHex('#ECFDF5')
                  : PdfColor.fromHex('#FFFBEB'),
              border: pw.Border.all(color: statusColor, width: 1),
              borderRadius: pw.BorderRadius.circular(4),
            ),
            child: pw.Text(
              statusText,
              style: pw.TextStyle(
                color: statusColor,
                fontSize: 10,
                fontWeight: pw.FontWeight.bold,
              ),
            ),
          ),
          pw.SizedBox(height: 16),
          pw.Center(
            child: pw.Container(
              constraints: const pw.BoxConstraints(maxHeight: 260),
              decoration: pw.BoxDecoration(
                border: pw.Border.all(color: PdfColors.grey300),
              ),
              child: pw.Image(pdfImage, fit: pw.BoxFit.contain),
            ),
          ),
          pw.SizedBox(height: 16),
          _sectionHeader('Capture Metadata'),
          _kvRow('Capture ID', manifest.captureId),
          _kvRow('Captured At (UTC)', manifest.capturedAt),
          _kvRow(
            'Dimensions',
            '${manifest.image.width} × ${manifest.image.height} (${manifest.image.format})',
          ),
          _kvRow('Image SHA-256', manifest.image.sha256, mono: true),
          _kvRow('QR Pointer', manifest.watermark.payload, mono: true),
          pw.SizedBox(height: 12),
          _sectionHeader('Device & Signing Key'),
          _kvRow(
            'Device',
            '${manifest.device.platform} · ${manifest.device.model} (OS ${manifest.device.osVersion})',
          ),
          _kvRow(
            'Hardware-Backed Key',
            isHw ? 'Yes (Secure Enclave / StrongBox / TEE)' : 'No (Software Key)',
          ),
          _kvRow('Key ID', manifest.key.keyId, mono: true),
          _kvRow('Algorithm', manifest.signature.algorithm),
          pw.SizedBox(height: 8),
          _blockField('Public Key (SPKI DER Base64)', manifest.key.publicKeySpkiBase64),
          pw.SizedBox(height: 8),
          _blockField('Signature (ES256 Base64)', manifest.signature.valueBase64),
          pw.SizedBox(height: 14),
          pw.Text(
            'Scope Notice: This certificate proves the image bytes are unchanged since the moment of signing inside MAVIS. It does not assert the real-world truth of the photographed scene.',
            style: pw.TextStyle(fontSize: 8.5, color: PdfColors.grey700),
          ),
        ],
      ),
    );

    return doc.save();
  }

  static pw.Widget _sectionHeader(String title) {
    return pw.Padding(
      padding: const pw.EdgeInsets.only(bottom: 6),
      child: pw.Text(
        title.toUpperCase(),
        style: pw.TextStyle(
          fontSize: 9,
          fontWeight: pw.FontWeight.bold,
          color: PdfColors.grey800,
          letterSpacing: 1,
        ),
      ),
    );
  }

  static pw.Widget _kvRow(String label, String value, {bool mono = false}) {
    return pw.Padding(
      padding: const pw.EdgeInsets.symmetric(vertical: 2.5),
      child: pw.Row(
        crossAxisAlignment: pw.CrossAxisAlignment.start,
        children: [
          pw.SizedBox(
            width: 130,
            child: pw.Text(
              label,
              style: pw.TextStyle(fontSize: 9, color: PdfColors.grey700),
            ),
          ),
          pw.Expanded(
            child: pw.Text(
              value,
              style: pw.TextStyle(
                fontSize: 9,
                font: mono ? pw.Font.courier() : null,
              ),
            ),
          ),
        ],
      ),
    );
  }

  static pw.Widget _blockField(String label, String value) {
    return pw.Column(
      crossAxisAlignment: pw.CrossAxisAlignment.start,
      children: [
        pw.Text(
          label,
          style: pw.TextStyle(fontSize: 8.5, color: PdfColors.grey700),
        ),
        pw.SizedBox(height: 2),
        pw.Container(
          width: double.infinity,
          padding: const pw.EdgeInsets.all(6),
          decoration: pw.BoxDecoration(
            color: PdfColors.grey100,
            borderRadius: pw.BorderRadius.circular(3),
          ),
          child: pw.Text(
            value,
            style: pw.TextStyle(fontSize: 7.5, font: pw.Font.courier()),
          ),
        ),
      ],
    );
  }
}
