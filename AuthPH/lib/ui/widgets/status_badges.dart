import 'package:flutter/material.dart';
import 'package:mavis/ui/theme/mavis_theme.dart';

class TrustBadge extends StatelessWidget {
  const TrustBadge({
    super.key,
    required this.hardwareBacked,
    this.compact = false,
  });

  final bool hardwareBacked;
  final bool compact;

  @override
  Widget build(BuildContext context) {
    final color = hardwareBacked ? MavisColors.verified : MavisColors.warning;
    final icon = hardwareBacked ? Icons.verified_user_rounded : Icons.warning_amber_rounded;
    final label = hardwareBacked
        ? (compact ? 'Verified' : 'Unchanged since capture')
        : (compact ? 'Software key' : 'Software key · Unchanged since capture');

    return Semantics(
      label: label,
      child: Container(
        padding: EdgeInsets.symmetric(
          horizontal: compact ? 8 : 12,
          vertical: compact ? 4 : 6,
        ),
        decoration: BoxDecoration(
          color: color.withValues(alpha: 0.14),
          borderRadius: BorderRadius.circular(999),
          border: Border.all(color: color.withValues(alpha: 0.45)),
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(icon, size: compact ? 13 : 16, color: color),
            const SizedBox(width: 6),
            Flexible(
              child: Text(
                label,
                overflow: TextOverflow.ellipsis,
                style: TextStyle(
                  color: color,
                  fontSize: compact ? 11 : 13,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class SoftwareKeyBanner extends StatelessWidget {
  const SoftwareKeyBanner({super.key, this.onTap});

  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    return Material(
      color: MavisColors.warning.withValues(alpha: 0.14),
      child: InkWell(
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
          child: Row(
            children: [
              const Icon(
                Icons.warning_amber_rounded,
                color: MavisColors.warning,
                size: 18,
              ),
              const SizedBox(width: 10),
              const Expanded(
                child: Text(
                  'Software key active — no secure hardware chip detected. Certificates are labeled lower trust.',
                  style: TextStyle(
                    color: MavisColors.textPrimary,
                    fontSize: 12.5,
                    height: 1.3,
                  ),
                ),
              ),
              if (onTap != null)
                const Icon(
                  Icons.chevron_right_rounded,
                  color: MavisColors.warning,
                  size: 18,
                ),
            ],
          ),
        ),
      ),
    );
  }
}

class HonestScopeCard extends StatelessWidget {
  const HonestScopeCard({super.key});

  @override
  Widget build(BuildContext context) {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text(
              'What MAVIS proves — and does not prove',
              style: TextStyle(
                fontSize: 15,
                fontWeight: FontWeight.w700,
                color: MavisColors.textPrimary,
              ),
            ),
            const SizedBox(height: 10),
            _BulletRow(
              icon: Icons.check_circle_outline_rounded,
              color: MavisColors.verified,
              text:
                  'Proves the photo is unchanged since capture inside MAVIS using a non-exportable hardware key when available.',
            ),
            const SizedBox(height: 8),
            _BulletRow(
              icon: Icons.lock_outline_rounded,
              color: MavisColors.accent,
              text:
                  'Offline-first: zero cloud uploads, zero accounts, zero analytics, and zero AI editing.',
            ),
            const SizedBox(height: 8),
            _BulletRow(
              icon: Icons.info_outline_rounded,
              color: MavisColors.textSecondary,
              text:
                  'Does not prove real-world truth or prevent someone from photographing a screen. It proves file integrity since signing.',
            ),
          ],
        ),
      ),
    );
  }
}

class _BulletRow extends StatelessWidget {
  const _BulletRow({
    required this.icon,
    required this.color,
    required this.text,
  });

  final IconData icon;
  final Color color;
  final String text;

  @override
  Widget build(BuildContext context) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Padding(
          padding: const EdgeInsets.only(top: 2),
          child: Icon(icon, size: 16, color: color),
        ),
        const SizedBox(width: 10),
        Expanded(
          child: Text(
            text,
            style: const TextStyle(
              color: MavisColors.textSecondary,
              fontSize: 13,
              height: 1.4,
            ),
          ),
        ),
      ],
    );
  }
}
