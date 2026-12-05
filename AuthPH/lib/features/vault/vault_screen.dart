import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart';
import 'package:mavis/core/state/app_providers.dart';
import 'package:mavis/core/storage/vault_database.dart';
import 'package:mavis/features/vault/certificate_detail_screen.dart';
import 'package:mavis/ui/theme/mavis_theme.dart';
import 'package:mavis/ui/widgets/status_badges.dart';

class VaultScreen extends ConsumerWidget {
  const VaultScreen({
    super.key,
    required this.onGoToCapture,
  });

  final VoidCallback onGoToCapture;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final capturesAsync = ref.watch(vaultCapturesProvider);
    final totalBytesAsync = ref.watch(vaultStorageBytesProvider);
    final query = ref.watch(vaultSearchQueryProvider);

    final totalBytes = totalBytesAsync.valueOrNull ?? 0;
    final nearQuota = totalBytes >= (VaultDatabase.softVaultQuotaBytes * 0.9);

    return Column(
      children: [
        Padding(
          padding: const EdgeInsets.fromLTRB(16, 16, 16, 8),
          child: TextField(
            decoration: InputDecoration(
              hintText: 'Search by capture ID, hash, or date',
              prefixIcon: const Icon(Icons.search_rounded),
              suffixIcon: query.isNotEmpty
                  ? IconButton(
                      tooltip: 'Clear search',
                      onPressed: () =>
                          ref.read(vaultSearchQueryProvider.notifier).state = '',
                      icon: const Icon(Icons.close_rounded),
                    )
                  : null,
            ),
            onChanged: (val) =>
                ref.read(vaultSearchQueryProvider.notifier).state = val,
          ),
        ),
        if (nearQuota)
          Container(
            margin: const EdgeInsets.fromLTRB(16, 4, 16, 8),
            padding: const EdgeInsets.all(12),
            decoration: BoxDecoration(
              color: MavisColors.warning.withValues(alpha: 0.14),
              borderRadius: BorderRadius.circular(12),
              border: Border.all(
                color: MavisColors.warning.withValues(alpha: 0.45),
              ),
            ),
            child: const Row(
              children: [
                Icon(Icons.sd_storage_outlined, color: MavisColors.warning),
                SizedBox(width: 10),
                Expanded(
                  child: Text(
                    'Vault storage is nearly full. Export important certificates and delete older captures to free space.',
                    style: TextStyle(fontSize: 12.5),
                  ),
                ),
              ],
            ),
          ),
        Expanded(
          child: capturesAsync.when(
            loading: () => const Center(child: CircularProgressIndicator()),
            error: (err, _) => Center(
              child: Text('Could not load Vault: $err'),
            ),
            data: (records) {
              if (records.isEmpty) {
                return Center(
                  child: Padding(
                    padding: const EdgeInsets.all(32),
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        const Icon(
                          Icons.photo_library_outlined,
                          size: 52,
                          color: MavisColors.textSecondary,
                        ),
                        const SizedBox(height: 14),
                        Text(
                          query.isEmpty
                              ? 'No certified captures yet'
                              : 'No captures match "$query"',
                          style: const TextStyle(
                            fontSize: 17,
                            fontWeight: FontWeight.w700,
                          ),
                          textAlign: TextAlign.center,
                        ),
                        const SizedBox(height: 8),
                        Text(
                          query.isEmpty
                              ? 'Photos taken with MAVIS are automatically hashed, signed, and stored offline here.'
                              : 'Try searching by date (YYYY-MM-DD) or the first characters of a SHA-256 hash.',
                          style: const TextStyle(
                            color: MavisColors.textSecondary,
                            fontSize: 13.5,
                          ),
                          textAlign: TextAlign.center,
                        ),
                        if (query.isEmpty) ...[
                          const SizedBox(height: 18),
                          FilledButton.icon(
                            onPressed: onGoToCapture,
                            icon: const Icon(Icons.camera_alt_outlined),
                            label: const Text('Take a photo'),
                          ),
                        ],
                      ],
                    ),
                  ),
                );
              }

              return GridView.builder(
                padding: const EdgeInsets.all(16),
                gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                  crossAxisCount: 2,
                  crossAxisSpacing: 12,
                  mainAxisSpacing: 12,
                  childAspectRatio: 0.78,
                ),
                itemCount: records.length,
                itemBuilder: (context, index) {
                  final record = records[index];
                  return _VaultTile(record: record);
                },
              );
            },
          ),
        ),
      ],
    );
  }
}

class _VaultTile extends StatelessWidget {
  const _VaultTile({required this.record});

  final VaultCaptureRecord record;

  @override
  Widget build(BuildContext context) {
    final dateText =
        DateFormat('MMM d · HH:mm').format(record.capturedAtDate.toLocal());
    final imageFile = File(record.imagePath);

    return Card(
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: () {
          Navigator.of(context).push(
            MaterialPageRoute(
              builder: (_) => CertificateDetailScreen(record: record),
            ),
          );
        },
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Expanded(
              child: Stack(
                fit: StackFit.expand,
                children: [
                  if (imageFile.existsSync())
                    Image.file(imageFile, fit: BoxFit.cover)
                  else
                    const ColoredBox(
                      color: MavisColors.surfaceElevated,
                      child: Icon(Icons.broken_image_outlined),
                    ),
                  Positioned(
                    top: 8,
                    left: 8,
                    child: TrustBadge(
                      hardwareBacked: record.hardwareBacked,
                      compact: true,
                    ),
                  ),
                ],
              ),
            ),
            Padding(
              padding: const EdgeInsets.all(10),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    dateText,
                    style: const TextStyle(
                      fontSize: 12.5,
                      fontWeight: FontWeight.w600,
                    ),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                  ),
                  const SizedBox(height: 2),
                  Text(
                    record.shortHash,
                    style: const TextStyle(
                      fontFamily: 'monospace',
                      fontSize: 11,
                      color: MavisColors.textSecondary,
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
