import 'dart:io';

import 'package:mavis/core/models/mavis_manifest.dart';
import 'package:mavis/core/platform/hardware_crypto_channel.dart';
import 'package:path/path.dart' as p;
import 'package:sqflite/sqflite.dart';

class VaultCaptureRecord {
  const VaultCaptureRecord({
    required this.captureId,
    required this.shortHash,
    required this.sha256,
    required this.capturedAt,
    required this.imagePath,
    required this.sidecarPath,
    required this.manifestJson,
    required this.keyId,
    required this.hardwareBacked,
    required this.width,
    required this.height,
    required this.fileSizeBytes,
  });

  factory VaultCaptureRecord.fromRow(Map<String, Object?> row) {
    return VaultCaptureRecord(
      captureId: row['capture_id'] as String,
      shortHash: row['short_hash'] as String,
      sha256: row['sha256'] as String,
      capturedAt: row['captured_at'] as String,
      imagePath: row['image_path'] as String,
      sidecarPath: row['sidecar_path'] as String,
      manifestJson: row['manifest_json'] as String,
      keyId: row['key_id'] as String,
      hardwareBacked: (row['hardware_backed'] as int) == 1,
      width: (row['width'] as int?) ?? 0,
      height: (row['height'] as int?) ?? 0,
      fileSizeBytes: (row['file_size_bytes'] as int?) ?? 0,
    );
  }

  final String captureId;
  final String shortHash;
  final String sha256;
  final String capturedAt;
  final String imagePath;
  final String sidecarPath;
  final String manifestJson;
  final String keyId;
  final bool hardwareBacked;
  final int width;
  final int height;
  final int fileSizeBytes;

  MavisManifest? get manifest => MavisManifest.tryParseJsonString(manifestJson);

  DateTime get capturedAtDate => DateTime.tryParse(capturedAt) ?? DateTime.now().toUtc();
}

/// Offline SQLite persistence for certified captures and public key history.
class VaultDatabase {
  VaultDatabase({
    DatabaseFactory? factory,
    String? overrideDbPath,
  })  : _factory = factory,
        _overrideDbPath = overrideDbPath;

  static const int softVaultQuotaBytes = 500 * 1024 * 1024; // 500 MB soft cap

  final DatabaseFactory? _factory;
  final String? _overrideDbPath;
  Database? _db;

  Future<Database> _open() async {
    if (_db != null && _db!.isOpen) return _db!;
    final dbFactory = _factory ?? databaseFactory;
    final path = _overrideDbPath ??
        p.join(await dbFactory.getDatabasesPath(), 'mavis_vault.db');

    _db = await dbFactory.openDatabase(
      path,
      options: OpenDatabaseOptions(
        version: 1,
        onCreate: (db, version) async {
          await db.execute('''
            CREATE TABLE signing_keys (
              key_id TEXT PRIMARY KEY,
              public_key_spki_base64 TEXT NOT NULL,
              hardware_backed INTEGER NOT NULL,
              security_level TEXT NOT NULL,
              created_at TEXT NOT NULL,
              is_active INTEGER NOT NULL DEFAULT 1,
              attestation_base64 TEXT
            )
          ''');
          await db.execute('''
            CREATE TABLE captures (
              capture_id TEXT PRIMARY KEY,
              short_hash TEXT NOT NULL,
              sha256 TEXT NOT NULL,
              captured_at TEXT NOT NULL,
              image_path TEXT NOT NULL,
              sidecar_path TEXT NOT NULL,
              manifest_json TEXT NOT NULL,
              key_id TEXT NOT NULL,
              hardware_backed INTEGER NOT NULL,
              width INTEGER NOT NULL,
              height INTEGER NOT NULL,
              file_size_bytes INTEGER NOT NULL DEFAULT 0
            )
          ''');
          await db.execute(
            'CREATE INDEX idx_captures_short_hash ON captures(short_hash)',
          );
          await db.execute(
            'CREATE INDEX idx_captures_captured_at ON captures(captured_at DESC)',
          );
        },
      ),
    );
    return _db!;
  }

  Future<void> upsertSigningKey(
    HardwareKeyInfo key, {
    bool setActive = true,
  }) async {
    final db = await _open();
    await db.transaction((txn) async {
      if (setActive) {
        await txn.update('signing_keys', {'is_active': 0});
      }
      await txn.insert(
        'signing_keys',
        {
          'key_id': key.keyId,
          'public_key_spki_base64': key.publicKeySpkiBase64,
          'hardware_backed': key.hardwareBacked ? 1 : 0,
          'security_level': key.securityLevel,
          'created_at': key.createdAt.toUtc().toIso8601String(),
          'is_active': setActive ? 1 : 0,
          'attestation_base64': key.attestationBase64,
        },
        conflictAlgorithm: ConflictAlgorithm.replace,
      );
    });
  }

  Future<Map<String, String>> getAllKnownPublicKeys() async {
    final db = await _open();
    final rows = await db.query(
      'signing_keys',
      columns: ['key_id', 'public_key_spki_base64'],
    );
    return {
      for (final row in rows)
        row['key_id'] as String: row['public_key_spki_base64'] as String,
    };
  }

  Future<void> insertCapture(VaultCaptureRecord record) async {
    final db = await _open();
    await db.insert(
      'captures',
      {
        'capture_id': record.captureId,
        'short_hash': record.shortHash,
        'sha256': record.sha256,
        'captured_at': record.capturedAt,
        'image_path': record.imagePath,
        'sidecar_path': record.sidecarPath,
        'manifest_json': record.manifestJson,
        'key_id': record.keyId,
        'hardware_backed': record.hardwareBacked ? 1 : 0,
        'width': record.width,
        'height': record.height,
        'file_size_bytes': record.fileSizeBytes,
      },
      conflictAlgorithm: ConflictAlgorithm.replace,
    );
  }

  Future<List<VaultCaptureRecord>> listCaptures({String query = ''}) async {
    final db = await _open();
    final trimmed = query.trim();
    if (trimmed.isEmpty) {
      final rows = await db.query('captures', orderBy: 'captured_at DESC');
      return rows.map(VaultCaptureRecord.fromRow).toList();
    }
    final like = '%$trimmed%';
    final rows = await db.query(
      'captures',
      where:
          'capture_id LIKE ? OR sha256 LIKE ? OR short_hash LIKE ? OR captured_at LIKE ?',
      whereArgs: [like, like, like, like],
      orderBy: 'captured_at DESC',
    );
    return rows.map(VaultCaptureRecord.fromRow).toList();
  }

  Future<VaultCaptureRecord?> findByCaptureId(String captureId) async {
    final db = await _open();
    final rows = await db.query(
      'captures',
      where: 'capture_id = ?',
      whereArgs: [captureId.trim()],
      limit: 1,
    );
    if (rows.isEmpty) return null;
    return VaultCaptureRecord.fromRow(rows.first);
  }

  Future<VaultCaptureRecord?> findByShortHash(String shortHash) async {
    final db = await _open();
    final normalized = shortHash.trim().toLowerCase();
    final rows = await db.query(
      'captures',
      where: 'LOWER(short_hash) = ? OR LOWER(sha256) LIKE ?',
      whereArgs: [normalized, '$normalized%'],
      orderBy: 'captured_at DESC',
      limit: 1,
    );
    if (rows.isEmpty) return null;
    return VaultCaptureRecord.fromRow(rows.first);
  }

  Future<int> getTotalVaultSizeBytes() async {
    final db = await _open();
    final rows = await db.rawQuery(
      'SELECT COALESCE(SUM(file_size_bytes), 0) AS total FROM captures',
    );
    if (rows.isEmpty) return 0;
    return (rows.first['total'] as num?)?.toInt() ?? 0;
  }

  Future<void> deleteCapture(VaultCaptureRecord record) async {
    final db = await _open();
    await db.delete(
      'captures',
      where: 'capture_id = ?',
      whereArgs: [record.captureId],
    );
    for (final path in [record.imagePath, record.sidecarPath]) {
      final file = File(path);
      if (await file.exists()) {
        await file.delete();
      }
    }
  }

  Future<void> wipeVault() async {
    final records = await listCaptures();
    for (final r in records) {
      for (final path in [r.imagePath, r.sidecarPath]) {
        final file = File(path);
        if (await file.exists()) {
          await file.delete();
        }
      }
    }
    final db = await _open();
    await db.delete('captures');
  }

  Future<void> close() async {
    await _db?.close();
    _db = null;
  }
}
