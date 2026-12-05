import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mavis/core/platform/hardware_crypto_channel.dart';
import 'package:mavis/core/state/app_providers.dart';
import 'package:mavis/core/storage/vault_database.dart';
import 'package:mavis/main.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:sqflite_common_ffi/sqflite_ffi.dart';

class _FakeHardwareCryptoBridge implements HardwareCryptoBridge {
  HardwareKeyInfo? _activeKey;

  @override
  Future<HardwareKeyInfo> generateOrLoadKey({required bool requireBiometrics}) async {
    _activeKey ??= HardwareKeyInfo(
      keyId: 'fake-key-1',
      publicKeySpkiBase64: 'MFkwEwYHKoZIzj0CAQYIKoZIzj0DAQcDQgAEfake',
      hardwareBacked: false,
      securityLevel: 'software',
      createdAt: DateTime.utc(2026, 11, 30),
      biometricProtected: requireBiometrics,
    );
    return _activeKey!;
  }

  @override
  Future<HardwareKeyInfo?> getActiveKeyInfo() async => _activeKey;

  @override
  Future<SecurityCapabilities> getSecurityCapabilities() async {
    return const SecurityCapabilities(
      biometricEnrolled: false,
      deviceCredentialAvailable: false,
      strongBoxSupported: false,
    );
  }

  @override
  Future<bool> isBiometricAvailable() async => false;

  @override
  Future<HardwareKeyInfo> rotateKey({required bool requireBiometrics}) async {
    _activeKey = HardwareKeyInfo(
      keyId: 'fake-key-2',
      publicKeySpkiBase64: 'MFkwEwYHKoZIzj0CAQYIKoZIzj0DAQcDQgAEfake2',
      hardwareBacked: false,
      securityLevel: 'software',
      createdAt: DateTime.utc(2026, 11, 30),
      biometricProtected: requireBiometrics,
    );
    return _activeKey!;
  }

  @override
  Future<Uint8List> signPayload({
    required String keyId,
    required Uint8List payloadBytes,
    required String promptTitle,
    required String promptSubtitle,
    required bool requireBiometrics,
  }) async {
    return Uint8List.fromList([1, 2, 3, 4]);
  }
}

void main() {
  sqfliteFfiInit();

  testWidgets(
    'Splash -> Onboarding -> HomeShell -> Verify & Settings key rotation',
    (tester) async {
      SharedPreferences.setMockInitialValues({});
      final fakeBridge = _FakeHardwareCryptoBridge();
      final db = VaultDatabase(
        factory: databaseFactoryFfiNoIsolate,
        overrideDbPath: inMemoryDatabasePath,
      );

      await tester.pumpWidget(
        ProviderScope(
          overrides: [
            hardwareCryptoProvider.overrideWithValue(fakeBridge),
            vaultDatabaseProvider.overrideWithValue(db),
          ],
          child: const MavisApp(),
        ),
      );

      expect(find.text('MAVIS'), findsOneWidget);
      await tester.pump(const Duration(milliseconds: 450));
      await tester.pumpAndSettle();

      expect(find.text('Proof at the moment of capture.'), findsOneWidget);
      await tester.tap(find.text('Skip'));
      await tester.pumpAndSettle();

      expect(find.text('Unchanged since capture — offline first.'), findsOneWidget);
      expect(find.text('Create my signing key'), findsOneWidget);

      await tester.tap(find.text('Create my signing key'));
      await tester.pump(const Duration(milliseconds: 500));
      await tester.pump(const Duration(milliseconds: 500));

      expect(find.byType(NavigationBar), findsOneWidget);
      expect(find.textContaining('Software key active'), findsOneWidget);

      // Navigate to Verify tab
      await tester.tap(find.text('Verify'));
      await tester.pumpAndSettle();
      expect(find.text('Verify a Capture'), findsOneWidget);
      expect(find.text('Scan QR'), findsOneWidget);
      expect(find.text('Choose file'), findsOneWidget);

      // Navigate to Vault tab (empty state)
      await tester.tap(find.text('Vault'));
      await tester.pumpAndSettle();
      expect(find.text('No certified captures yet'), findsOneWidget);

      // Navigate to Settings tab & test Rotate Key warning
      await tester.tap(find.text('Settings'));
      await tester.pumpAndSettle();
      expect(find.text('fake-key-1'), findsOneWidget);

      await tester.tap(find.text('Rotate Key'));
      await tester.pumpAndSettle();
      expect(find.text('Rotate signing key?'), findsOneWidget);
      await tester.tap(find.text('Rotate key'));
      await tester.pumpAndSettle();
      expect(find.text('fake-key-2'), findsOneWidget);

      await tester.drag(find.byType(ListView), const Offset(0, -400));
      await tester.pumpAndSettle();
      expect(find.textContaining('unchanged since capture'), findsWidgets);

      await db.close();
    },
  );

  testWidgets('Dynamic Type 200% renders Verify and Settings without overflow', (tester) async {
    SharedPreferences.setMockInitialValues({'mavis_onboarding_completed': true});
    final fakeBridge = _FakeHardwareCryptoBridge();
    await fakeBridge.generateOrLoadKey(requireBiometrics: false);
    final db = VaultDatabase(
      factory: databaseFactoryFfiNoIsolate,
      overrideDbPath: inMemoryDatabasePath,
    );

    await tester.pumpWidget(
      MediaQuery(
        data: const MediaQueryData(
          size: Size(411, 891),
          textScaler: TextScaler.linear(2.0),
        ),
        child: ProviderScope(
          overrides: [
            hardwareCryptoProvider.overrideWithValue(fakeBridge),
            vaultDatabaseProvider.overrideWithValue(db),
          ],
          child: const MavisApp(),
        ),
      ),
    );

    await tester.pump(const Duration(milliseconds: 450));
    await tester.pump(const Duration(milliseconds: 500));
    await tester.pump(const Duration(milliseconds: 500));

    await tester.tap(find.text('Verify'));
    await tester.pumpAndSettle();
    expect(find.text('Verify a Capture'), findsOneWidget);

    await tester.tap(find.text('Settings'));
    await tester.pumpAndSettle();
    expect(find.text('Settings'), findsWidgets);

    await db.close();
  });
}
