import 'dart:io';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:mavis/core/capture/certification_service.dart';
import 'package:mavis/core/platform/hardware_crypto_channel.dart';
import 'package:mavis/core/storage/vault_database.dart';
import 'package:shared_preferences/shared_preferences.dart';

class AppBootstrapState {
  const AppBootstrapState({
    required this.initialized,
    required this.onboardingCompleted,
    required this.requireBiometrics,
    required this.activeKey,
    required this.capabilities,
  });

  final bool initialized;
  final bool onboardingCompleted;
  final bool requireBiometrics;
  final HardwareKeyInfo? activeKey;
  final SecurityCapabilities capabilities;

  AppBootstrapState copyWith({
    bool? initialized,
    bool? onboardingCompleted,
    bool? requireBiometrics,
    HardwareKeyInfo? activeKey,
    SecurityCapabilities? capabilities,
  }) {
    return AppBootstrapState(
      initialized: initialized ?? this.initialized,
      onboardingCompleted: onboardingCompleted ?? this.onboardingCompleted,
      requireBiometrics: requireBiometrics ?? this.requireBiometrics,
      activeKey: activeKey ?? this.activeKey,
      capabilities: capabilities ?? this.capabilities,
    );
  }
}

final hardwareCryptoProvider = Provider<HardwareCryptoBridge>((ref) {
  return MethodChannelHardwareCryptoBridge();
});

final vaultDatabaseProvider = Provider<VaultDatabase>((ref) {
  return VaultDatabase();
});

final certificationServiceProvider = Provider<CertificationService>((ref) {
  return CertificationService(
    cryptoBridge: ref.watch(hardwareCryptoProvider),
  );
});

final appBootstrapProvider =
    StateNotifierProvider<AppBootstrapNotifier, AppBootstrapState>((ref) {
  return AppBootstrapNotifier(
    cryptoBridge: ref.watch(hardwareCryptoProvider),
    vaultDb: ref.watch(vaultDatabaseProvider),
  );
});

class AppBootstrapNotifier extends StateNotifier<AppBootstrapState> {
  AppBootstrapNotifier({
    required HardwareCryptoBridge cryptoBridge,
    required VaultDatabase vaultDb,
  })  : _cryptoBridge = cryptoBridge,
        _vaultDb = vaultDb,
        super(
          const AppBootstrapState(
            initialized: false,
            onboardingCompleted: false,
            requireBiometrics: true,
            activeKey: null,
            capabilities: SecurityCapabilities(
              biometricEnrolled: false,
              deviceCredentialAvailable: false,
              strongBoxSupported: false,
            ),
          ),
        );

  static const _prefOnboarding = 'mavis_onboarding_completed';
  static const _prefBiometrics = 'mavis_require_biometrics';

  final HardwareCryptoBridge _cryptoBridge;
  final VaultDatabase _vaultDb;

  Future<void> initialize() async {
    final prefs = await SharedPreferences.getInstance();
    final onboardingDone = prefs.getBool(_prefOnboarding) ?? false;
    final requireBio = prefs.getBool(_prefBiometrics) ?? true;
    final activeKey = await _cryptoBridge.getActiveKeyInfo();
    final capabilities = await _cryptoBridge.getSecurityCapabilities();

    if (activeKey != null) {
      await _vaultDb.upsertSigningKey(activeKey, setActive: true);
    }

    state = AppBootstrapState(
      initialized: true,
      onboardingCompleted: onboardingDone && activeKey != null,
      requireBiometrics: requireBio,
      activeKey: activeKey,
      capabilities: capabilities,
    );
  }

  Future<HardwareKeyInfo> createFirstSigningKey() async {
    final key = await _cryptoBridge.generateOrLoadKey(
      requireBiometrics: state.requireBiometrics,
    );
    await _vaultDb.upsertSigningKey(key, setActive: true);
    final prefs = await SharedPreferences.getInstance();
    await prefs.setBool(_prefOnboarding, true);

    state = state.copyWith(
      onboardingCompleted: true,
      activeKey: key,
    );
    return key;
  }

  Future<HardwareKeyInfo> rotateSigningKey() async {
    final key = await _cryptoBridge.rotateKey(
      requireBiometrics: state.requireBiometrics,
    );
    await _vaultDb.upsertSigningKey(key, setActive: true);
    state = state.copyWith(activeKey: key);
    return key;
  }

  Future<void> setRequireBiometrics(bool enabled) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setBool(_prefBiometrics, enabled);
    state = state.copyWith(requireBiometrics: enabled);
  }
}

final vaultSearchQueryProvider = StateProvider<String>((ref) => '');

final vaultCapturesProvider =
    FutureProvider<List<VaultCaptureRecord>>((ref) async {
  final db = ref.watch(vaultDatabaseProvider);
  final query = ref.watch(vaultSearchQueryProvider);
  return db.listCaptures(query: query);
});

final vaultStorageBytesProvider = FutureProvider<int>((ref) async {
  final db = ref.watch(vaultDatabaseProvider);
  return db.getTotalVaultSizeBytes();
});

Future<void> saveArtifactToVault({
  required VaultDatabase db,
  required CertifiedCaptureArtifact artifact,
  required WidgetRef ref,
}) async {
  final imgSize = await File(artifact.imagePath).length();
  final sidecarSize = await File(artifact.sidecarPath).length();
  await db.insertCapture(
    VaultCaptureRecord(
      captureId: artifact.captureId,
      shortHash: artifact.shortHash,
      sha256: artifact.manifest.image.sha256,
      capturedAt: artifact.manifest.capturedAt,
      imagePath: artifact.imagePath,
      sidecarPath: artifact.sidecarPath,
      manifestJson: artifact.manifest.toPrettyJson(),
      keyId: artifact.manifest.key.keyId,
      hardwareBacked: artifact.manifest.device.hardwareBackedKey,
      width: artifact.manifest.image.width,
      height: artifact.manifest.image.height,
      fileSizeBytes: imgSize + sidecarSize,
    ),
  );
  ref.invalidate(vaultCapturesProvider);
  ref.invalidate(vaultStorageBytesProvider);
}
