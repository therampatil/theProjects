import 'package:flutter_test/flutter_test.dart';
import 'package:mavis/core/platform/hardware_crypto_channel.dart';
import 'package:mavis/core/storage/vault_database.dart';
import 'package:sqflite_common_ffi/sqflite_ffi.dart';

void main() {
  sqfliteFfiInit();

  test('VaultDatabase stores keys, searches captures, and wipes cleanly', () async {
    final db = VaultDatabase(
      factory: databaseFactoryFfi,
      overrideDbPath: inMemoryDatabasePath,
    );

    final key = HardwareKeyInfo(
      keyId: 'key-alpha',
      publicKeySpkiBase64: 'spki-123',
      hardwareBacked: true,
      securityLevel: 'strongbox',
      createdAt: DateTime.utc(2026, 11, 30, 7, 0),
      biometricProtected: true,
    );
    await db.upsertSigningKey(key);

    final known = await db.getAllKnownPublicKeys();
    expect(known['key-alpha'], equals('spki-123'));

    await db.insertCapture(
      const VaultCaptureRecord(
        captureId: 'cap-1',
        shortHash: 'abc123def456',
        sha256: 'abc123def4560000',
        capturedAt: '2026-11-30T07:05:00.000Z',
        imagePath: '/tmp/nonexistent_1.jpg',
        sidecarPath: '/tmp/nonexistent_1.mavis.json',
        manifestJson: '{}',
        keyId: 'key-alpha',
        hardwareBacked: true,
        width: 1920,
        height: 1080,
        fileSizeBytes: 2048,
      ),
    );

    expect((await db.listCaptures()).length, 1);
    expect((await db.listCaptures(query: 'abc123')).length, 1);
    expect((await db.listCaptures(query: 'zzz')).length, 0);

    final found = await db.findByShortHash('ABC123DEF456');
    expect(found?.captureId, 'cap-1');
    expect(await db.getTotalVaultSizeBytes(), 2048);

    await db.wipeVault();
    expect(await db.listCaptures(), isEmpty);
    await db.close();
  });
}
