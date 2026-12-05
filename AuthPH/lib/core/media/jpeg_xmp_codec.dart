import 'dart:convert';
import 'dart:typed_data';

import 'package:mavis/core/models/mavis_manifest.dart';

/// Lossless JPEG APP1 XMP metadata injector, extractor, and canonical stripper.
///
/// Injecting or stripping the MAVIS XMP APP1 segment leaves compressed JPEG scan
/// frames and EXIF segments untouched so canonical SHA-256 verification is exact.
class JpegXmpCodec {
  static const List<int> _xmpHeaderBytes = [
    // "http://ns.adobe.com/xap/1.0/\0"
    0x68, 0x74, 0x74, 0x70, 0x3A, 0x2F, 0x2F, 0x6E, 0x73, 0x2E, 0x61, 0x64,
    0x6F, 0x62, 0x65, 0x2E, 0x63, 0x6F, 0x6D, 0x2F, 0x78, 0x61, 0x70, 0x2F,
    0x31, 0x2E, 0x30, 0x2F, 0x00,
  ];

  static const String _manifestStartTag = '<mavis:manifest>';
  static const String _manifestEndTag = '</mavis:manifest>';

  /// Returns true if [bytes] begins with a valid JPEG SOI (`0xFF 0xD8`).
  static bool isJpeg(Uint8List bytes) =>
      bytes.length >= 4 && bytes[0] == 0xFF && bytes[1] == 0xD8;

  /// Embeds [manifest] inside an Adobe XMP APP1 segment immediately after SOI.
  /// Any pre-existing MAVIS XMP APP1 segment is replaced first.
  static Uint8List injectManifest(Uint8List jpegBytes, MavisManifest manifest) {
    final cleanBytes = stripMavisXmp(jpegBytes);
    final xml = _buildXmpXml(jsonEncode(manifest.toJson()));
    final xmlBytes = utf8.encode(xml);
    final payloadLength = _xmpHeaderBytes.length + xmlBytes.length + 2;
    if (payloadLength > 0xFFFF) {
      throw StateError('MAVIS XMP manifest exceeds 64KB JPEG APP1 segment limit.');
    }

    final segment = BytesBuilder(copy: false)
      ..addByte(0xFF)
      ..addByte(0xE1)
      ..addByte((payloadLength >> 8) & 0xFF)
      ..addByte(payloadLength & 0xFF)
      ..add(_xmpHeaderBytes)
      ..add(xmlBytes);

    final out = BytesBuilder(copy: false)
      ..add(cleanBytes.sublist(0, 2))
      ..add(segment.toBytes())
      ..add(cleanBytes.sublist(2));
    return out.toBytes();
  }

  /// Extracts the embedded [MavisManifest] from JPEG XMP APP1 segments, or null.
  static MavisManifest? extractManifest(Uint8List jpegBytes) {
    if (!isJpeg(jpegBytes)) return null;
    for (final segment in _scanApp1Segments(jpegBytes)) {
      if (_startsWithXmpHeader(segment.payload)) {
        final xml = utf8.decode(
          segment.payload.sublist(_xmpHeaderBytes.length),
          allowMalformed: true,
        );
        final start = xml.indexOf(_manifestStartTag);
        final end = xml.indexOf(_manifestEndTag);
        if (start != -1 && end > start) {
          final escaped = xml.substring(start + _manifestStartTag.length, end);
          final jsonStr = _xmlUnescape(escaped);
          final parsed = MavisManifest.tryParseJsonString(jsonStr);
          if (parsed != null) return parsed;
        }
      }
    }
    return null;
  }

  /// Removes MAVIS XMP APP1 segments from [jpegBytes] while keeping all other
  /// JPEG markers, EXIF segments, and compressed scan frames intact.
  static Uint8List stripMavisXmp(Uint8List jpegBytes) {
    if (!isJpeg(jpegBytes)) {
      throw const FormatException('Not a valid JPEG image.');
    }
    final mavisRanges = <_SegmentRange>[];
    for (final segment in _scanApp1Segments(jpegBytes)) {
      if (_startsWithXmpHeader(segment.payload)) {
        final xml = utf8.decode(
          segment.payload.sublist(_xmpHeaderBytes.length),
          allowMalformed: true,
        );
        if (xml.contains(_manifestStartTag) && xml.contains(_manifestEndTag)) {
          mavisRanges.add(segment);
        }
      }
    }
    if (mavisRanges.isEmpty) return jpegBytes;

    final out = BytesBuilder(copy: false);
    var cursor = 0;
    for (final range in mavisRanges) {
      if (range.startOffset > cursor) {
        out.add(jpegBytes.sublist(cursor, range.startOffset));
      }
      cursor = range.endOffset;
    }
    if (cursor < jpegBytes.length) {
      out.add(jpegBytes.sublist(cursor));
    }
    return out.toBytes();
  }

  static List<_SegmentRange> _scanApp1Segments(Uint8List bytes) {
    final segments = <_SegmentRange>[];
    var offset = 2; // Skip SOI (FF D8)

    while (offset + 1 < bytes.length) {
      if (bytes[offset] != 0xFF) {
        break;
      }
      // Skip fill bytes 0xFF
      while (offset + 1 < bytes.length && bytes[offset + 1] == 0xFF) {
        offset++;
      }
      if (offset + 1 >= bytes.length) break;

      final marker = bytes[offset + 1];
      // Start of Scan (DA) or End of Image (D9): stop scanning metadata headers
      if (marker == 0xDA || marker == 0xD9) {
        break;
      }
      // Standalone markers without length field (RST0..RST7, SOI, TEM)
      if ((marker >= 0xD0 && marker <= 0xD8) || marker == 0x01 || marker == 0x00) {
        offset += 2;
        continue;
      }
      if (offset + 3 >= bytes.length) break;
      final segLen = (bytes[offset + 2] << 8) | bytes[offset + 3];
      if (segLen < 2 || offset + 2 + segLen > bytes.length) break;

      final segmentEnd = offset + 2 + segLen;
      if (marker == 0xE1) {
        segments.add(
          _SegmentRange(
            startOffset: offset,
            endOffset: segmentEnd,
            payload: bytes.sublist(offset + 4, segmentEnd),
          ),
        );
      }
      offset = segmentEnd;
    }
    return segments;
  }

  static bool _startsWithXmpHeader(Uint8List payload) {
    if (payload.length < _xmpHeaderBytes.length) return false;
    for (var i = 0; i < _xmpHeaderBytes.length; i++) {
      if (payload[i] != _xmpHeaderBytes[i]) return false;
    }
    return true;
  }

  static String _buildXmpXml(String rawJson) {
    final escaped = _xmlEscape(rawJson);
    return '<?xpacket begin="\uFEFF" id="W5M0MpCehiHzreSzNTczkc9d"?>'
        '<x:xmpmeta xmlns:x="adobe:ns:meta/">'
        '<rdf:RDF xmlns:rdf="http://www.w3.org/1999/02/22-rdf-syntax-ns#">'
        '<rdf:Description rdf:about="" '
        'xmlns:mavis="https://mavis.app/ns/1.0/" '
        'mavis:version="1.0">'
        '$_manifestStartTag$escaped$_manifestEndTag'
        '</rdf:Description>'
        '</rdf:RDF>'
        '</x:xmpmeta>'
        '<?xpacket end="w"?>';
  }

  static String _xmlEscape(String input) {
    return input
        .replaceAll('&', '&amp;')
        .replaceAll('<', '&lt;')
        .replaceAll('>', '&gt;');
  }

  static String _xmlUnescape(String input) {
    return input
        .replaceAll('&gt;', '>')
        .replaceAll('&lt;', '<')
        .replaceAll('&amp;', '&');
  }
}

class _SegmentRange {
  const _SegmentRange({
    required this.startOffset,
    required this.endOffset,
    required this.payload,
  });

  final int startOffset;
  final int endOffset;
  final Uint8List payload;
}
