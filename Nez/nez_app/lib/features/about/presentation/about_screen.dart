import 'package:flutter/material.dart';
import 'package:url_launcher/url_launcher.dart';

import '../../../core/theme/nez_colors.dart';
import '../../../core/theme/nez_typography.dart';

class AboutScreen extends StatelessWidget {
  const AboutScreen({super.key});

  Future<void> _launchEmail() async {
    final uri = Uri(scheme: 'mailto', path: 'support@nez.app');
    if (await canLaunchUrl(uri)) {
      await launchUrl(uri);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: context.colors.canvas,
      body: SafeArea(
        child: SingleChildScrollView(
          physics: BouncingScrollPhysics(),
          padding: EdgeInsets.only(bottom: 48),
          child: Padding(
            padding: EdgeInsets.symmetric(horizontal: 24),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                SizedBox(height: 20),
                // ── Header ─────────────────────────────────────────────────
                Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    GestureDetector(
                      onTap: () => Navigator.pop(context),
                      child: Container(
                        width: 42,
                        height: 42,
                        margin: EdgeInsets.only(top: 4, right: 16),
                        decoration: BoxDecoration(
                          color: context.colors.card,
                          borderRadius: BorderRadius.circular(14),
                          border: Border.all(color: context.colors.strokeLight, width: 1.5),
                        ),
                        child: Icon(Icons.arrow_back_rounded, color: context.colors.ink, size: 20),
                      ),
                    ),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            'THE APP',
                            style: NezTextStyle.eyebrow(
                                color: context.colors.muted, fontSize: 10),
                          ),
                          SizedBox(height: 2),
                          Text('About',
                              style: NezTextStyle.displayLarge(fontSize: 32)),
                        ],
                      ),
                    ),
                  ],
                ),

                SizedBox(height: 32),

                // ── About Nez card ─────────────────────────────────────────
                Container(
                  width: double.infinity,
                  padding: EdgeInsets.all(22),
                  decoration: BoxDecoration(
                    color: context.colors.card,
                    borderRadius: BorderRadius.circular(20),
                    border: Border.all(
                        color: context.colors.strokeLight, width: 1.5),
                    boxShadow: [
                      BoxShadow(
                        color: context.colors.ink.withValues(alpha: 0.05),
                        blurRadius: 14,
                        offset: Offset(0, 4),
                      ),
                    ],
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Container(
                        padding: EdgeInsets.symmetric(
                            horizontal: 12, vertical: 6),
                        decoration: BoxDecoration(
                          color: context.colors.yellow,
                          borderRadius: BorderRadius.circular(40),
                          border: Border.all(
                              color: context.colors.strokeInk, width: 1.5),
                        ),
                        child: Text(
                          'ABOUT NEZ',
                          style: NezTextStyle.chipLabel(fontSize: 10),
                        ),
                      ),
                      SizedBox(height: 14),
                      Text(
                        'Nez is a personalized news app built for focused minds.',
                        style: NezTextStyle.displayLarge(fontSize: 18),
                      ),
                      SizedBox(height: 12),
                      Text(
                        'We filter trusted sources into clear, concise updates'
                        ' tailored to your interests.\n\nOur mission is simple —'
                        ' remove the noise and surface what truly matters.',
                        style: NezTextStyle.subtitle(fontSize: 14)
                            .copyWith(height: 1.6),
                      ),
                    ],
                  ),
                ),

                SizedBox(height: 24),

                // ── Contact card ───────────────────────────────────────────
                Container(
                  width: double.infinity,
                  padding: EdgeInsets.all(22),
                  decoration: BoxDecoration(
                    color: context.colors.card,
                    borderRadius: BorderRadius.circular(20),
                    border: Border.all(
                        color: context.colors.strokeLight, width: 1.5),
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Container(
                        padding: EdgeInsets.symmetric(
                            horizontal: 12, vertical: 6),
                        decoration: BoxDecoration(
                          color: context.colors.yellow,
                          borderRadius: BorderRadius.circular(40),
                          border: Border.all(
                              color: context.colors.strokeInk, width: 1.5),
                        ),
                        child: Text(
                          'CONTACT US',
                          style: NezTextStyle.chipLabel(fontSize: 10),
                        ),
                      ),
                      SizedBox(height: 14),
                      _ContactRow(
                        label: 'Email',
                        value: 'support@nez.app',
                        onTap: _launchEmail,
                        isLink: true,
                      ),
                      SizedBox(height: 10),
                      _ContactRow(
                        label: 'Instagram',
                        value: '@nez.app',
                      ),
                    ],
                  ),
                ),

                SizedBox(height: 48),

                // ── Version ────────────────────────────────────────────────
                Center(
                  child: Text(
                    'App Version 1.0.0 © 2026 Nez',
                    style: NezTextStyle.subtitle(fontSize: 12),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _ContactRow extends StatelessWidget {
  const _ContactRow({
    required this.label,
    required this.value,
    this.onTap,
    this.isLink = false,
  });

  final String label;
  final String value;
  final VoidCallback? onTap;
  final bool isLink;

  @override
  Widget build(BuildContext context) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          '$label: ',
          style: NezTextStyle.body(fontSize: 14).copyWith(
            fontWeight: FontWeight.w900,
          ),
        ),
        Expanded(
          child: GestureDetector(
            onTap: onTap,
            child: Text(
              value,
              style: isLink
                  ? NezTextStyle.body(
                          fontSize: 14, color: context.colors.lavender)
                      .copyWith(decoration: TextDecoration.underline)
                  : NezTextStyle.body(fontSize: 14),
              overflow: TextOverflow.ellipsis,
            ),
          ),
        ),
      ],
    );
  }
}
