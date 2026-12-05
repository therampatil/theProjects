import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart';
import 'package:mavis/core/state/app_providers.dart';
import 'package:mavis/ui/theme/mavis_theme.dart';
import 'package:mavis/ui/widgets/status_badges.dart';

class SettingsScreen extends ConsumerStatefulWidget {
  const SettingsScreen({super.key});

  @override
  ConsumerState<SettingsScreen> createState() => _SettingsScreenState();
}

class _SettingsScreenState extends ConsumerState<SettingsScreen> {
  bool _rotating = false;
  bool _wiping = false;

  Future<void> _confirmRotateKey() async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Rotate signing key?'),
        content: const Text(
          'A brand-new ECDSA P-256 keypair will be generated for future captures. Existing certificates in your Vault keep and verify against the old key.',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(context).pop(false),
            child: const Text('Cancel'),
          ),
          FilledButton(
            onPressed: () => Navigator.of(context).pop(true),
            child: const Text('Rotate key'),
          ),
        ],
      ),
    );
    if (confirmed != true) return;

    setState(() => _rotating = true);
    try {
      await ref.read(appBootstrapProvider.notifier).rotateSigningKey();
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('New signing key generated')),
        );
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Key rotation failed: $e')),
        );
      }
    } finally {
      if (mounted) setState(() => _rotating = false);
    }
  }

  Future<void> _confirmWipeVault() async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Wipe local Vault?'),
        content: const Text(
          'This permanently deletes all certified photos and .mavis.json manifests stored in MAVIS. Exported files shared elsewhere are unaffected.',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(context).pop(false),
            child: const Text('Cancel'),
          ),
          FilledButton(
            onPressed: () => Navigator.of(context).pop(true),
            style: FilledButton.styleFrom(backgroundColor: MavisColors.danger),
            child: const Text('Wipe Vault'),
          ),
        ],
      ),
    );
    if (confirmed != true) return;

    setState(() => _wiping = true);
    try {
      await ref.read(vaultDatabaseProvider).wipeVault();
      ref.invalidate(vaultCapturesProvider);
      ref.invalidate(vaultStorageBytesProvider);
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Local Vault wiped')),
        );
      }
    } finally {
      if (mounted) setState(() => _wiping = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final bootstrap = ref.watch(appBootstrapProvider);
    final activeKey = bootstrap.activeKey;
    final totalBytes = ref.watch(vaultStorageBytesProvider).valueOrNull ?? 0;
    final sizeMb = (totalBytes / (1024 * 1024)).toStringAsFixed(1);

    return ListView(
      padding: const EdgeInsets.all(20),
      children: [
        const Text(
          'Settings',
          style: TextStyle(fontSize: 22, fontWeight: FontWeight.w700),
        ),
        const SizedBox(height: 16),
        if (activeKey != null)
          Card(
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Wrap(
                    spacing: 8,
                    runSpacing: 8,
                    crossAxisAlignment: WrapCrossAlignment.center,
                    alignment: WrapAlignment.spaceBetween,
                    children: [
                      const Text(
                        'Active Signing Key',
                        style: TextStyle(
                          fontSize: 15,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                      TrustBadge(
                        hardwareBacked: activeKey.hardwareBacked,
                        compact: true,
                      ),
                    ],
                  ),
                  const SizedBox(height: 12),
                  _SettingRow('Key ID', activeKey.keyId, mono: true),
                  _SettingRow('Algorithm', 'ECDSA P-256 (ES256)'),
                  _SettingRow('Protection', activeKey.humanSecurityLabel),
                  _SettingRow(
                    'Created',
                    DateFormat('MMM d, yyyy · HH:mm')
                        .format(activeKey.createdAt.toLocal()),
                  ),
                  const SizedBox(height: 10),
                  Wrap(
                    spacing: 10,
                    runSpacing: 10,
                    children: [
                      OutlinedButton.icon(
                        onPressed: () {
                          Clipboard.setData(
                            ClipboardData(text: activeKey.publicKeySpkiBase64),
                          );
                          ScaffoldMessenger.of(context).showSnackBar(
                            const SnackBar(content: Text('Public key copied')),
                          );
                        },
                        icon: const Icon(Icons.copy_rounded, size: 16),
                        label: const Text('Copy Public Key'),
                      ),
                      OutlinedButton.icon(
                        onPressed: _rotating ? null : _confirmRotateKey,
                        icon: _rotating
                            ? const SizedBox(
                                width: 16,
                                height: 16,
                                child: CircularProgressIndicator(strokeWidth: 2),
                              )
                            : const Icon(Icons.autorenew_rounded, size: 16),
                        label: const Text('Rotate Key'),
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ),
        const SizedBox(height: 12),
        Card(
          child: SwitchListTile(
            title: const Text('Require biometric confirmation'),
            subtitle: const Text(
              'Prompt for fingerprint/Face ID when signing new captures.',
            ),
            value: bootstrap.requireBiometrics,
            onChanged: (val) => ref
                .read(appBootstrapProvider.notifier)
                .setRequireBiometrics(val),
          ),
        ),
        const SizedBox(height: 12),
        Card(
          child: ListTile(
            title: const Text('Local Vault storage'),
            subtitle: Text('$sizeMb MB stored offline on device'),
            trailing: TextButton(
              onPressed: _wiping ? null : _confirmWipeVault,
              style: TextButton.styleFrom(foregroundColor: MavisColors.danger),
              child: Text(_wiping ? 'Wiping…' : 'Wipe Vault'),
            ),
          ),
        ),
        const SizedBox(height: 16),
        const HonestScopeCard(),
        const SizedBox(height: 16),
        const Center(
          child: Text(
            'MAVIS v1.0 · Proof at the moment of capture',
            style: TextStyle(color: MavisColors.textSecondary, fontSize: 12),
          ),
        ),
      ],
    );
  }
}

class _SettingRow extends StatelessWidget {
  const _SettingRow(this.label, this.value, {this.mono = false});

  final String label;
  final String value;
  final bool mono;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 4),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          SizedBox(
            width: 92,
            child: Text(
              label,
              style: const TextStyle(
                fontSize: 12.5,
                color: MavisColors.textSecondary,
              ),
            ),
          ),
          Expanded(
            child: Text(
              value,
              style: TextStyle(
                fontSize: mono ? 11.5 : 13,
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
