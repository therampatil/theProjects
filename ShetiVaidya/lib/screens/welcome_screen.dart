import 'package:flutter/material.dart';
import 'package:sheti_vaidya/screens/auth_screen.dart';
import 'package:sheti_vaidya/services/sheti_vaidya_repository.dart';
import 'package:sheti_vaidya/theme/app_theme.dart';
import 'package:sheti_vaidya/widgets/minimal_ui.dart';

/// Minimal welcome screen introducing ShetiVaidya in Marathi with English actions.
class WelcomeScreen extends StatelessWidget {
  const WelcomeScreen({super.key, required this.repository});

  final ShetiVaidyaRepository repository;

  void _openPhoneVerification(BuildContext context) {
    Navigator.of(context).push(
      MaterialPageRoute<void>(
        builder: (_) => AuthScreen(repository: repository),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: ResponsiveShell(
        child: Container(
          decoration: const BoxDecoration(
            gradient: LinearGradient(
              begin: Alignment.topCenter,
              end: Alignment(0, 0.38),
              colors: [AppColors.surfaceGlow, AppColors.background],
            ),
          ),
          child: SafeArea(
            child: Column(
              children: [
                Expanded(
                  child: SingleChildScrollView(
                    padding: const EdgeInsets.fromLTRB(
                      AppSpacing.lg,
                      AppSpacing.lg,
                      AppSpacing.lg,
                      AppSpacing.md,
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const StatusPill(
                          label: 'शेतकऱ्यांसाठी कृषी सल्ला सेवा',
                          dotColor: AppColors.onlineDot,
                          backgroundColor: AppColors.background,
                        ),
                        const SizedBox(height: AppSpacing.lg),
                        const AppBrandLogo(size: 68),
                        const SizedBox(height: AppSpacing.md),
                        const Text(
                          'शेतीवैद्य',
                          style: TextStyle(
                            fontSize: 32,
                            fontWeight: FontWeight.w800,
                            color: AppColors.textPrimary,
                            letterSpacing: -0.4,
                          ),
                        ),
                        const SizedBox(height: 6),
                        const Text(
                          'तुमच्या पिकांच्या प्रत्येक समस्येवर तज्ज्ञांचा थेट सल्ला.',
                          style: TextStyle(
                            fontSize: 18,
                            fontWeight: FontWeight.w700,
                            color: AppColors.primary,
                            height: 1.4,
                          ),
                        ),
                        const SizedBox(height: 8),
                        const Text(
                          'पीक निवडा, अनुभवी कृषी तज्ज्ञांशी जोडा आणि व्हिडिओ कॉल व चॅटद्वारे झटपट मार्गदर्शन मिळवा.',
                          style: TextStyle(
                            fontSize: 13.5,
                            color: AppColors.textSecondary,
                            height: 1.55,
                          ),
                        ),
                        const SizedBox(height: AppSpacing.lg),
                        MinimalCard(
                          backgroundColor: AppColors.surfaceFaint,
                          radius: AppRadii.xl,
                          softShadow: false,
                          padding: const EdgeInsets.all(18),
                          child: const Column(
                            children: [
                              _FeatureRow(
                                icon: Icons.eco_outlined,
                                title: 'पीक निवडा व तज्ज्ञ जोडा',
                                subtitle: 'प्रत्येक पिकासाठी स्वतंत्र कृषी तज्ज्ञ',
                              ),
                              Divider(height: 22),
                              _FeatureRow(
                                icon: Icons.videocam_outlined,
                                title: 'थेट व्हिडिओ कॉल आणि चॅट',
                                subtitle:
                                    'पिकाची पाने व समस्या थेट कॅमेऱ्यातून दाखवा',
                              ),
                              Divider(height: 22),
                              _FeatureRow(
                                icon: Icons.timer_outlined,
                                title: 'लवचिक वेळ व थेट मार्गदर्शन',
                                subtitle:
                                    'किमान ५ मिनिटांपासून गरजेनुसार वेळ वाढवता येईल',
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
                Padding(
                  padding: const EdgeInsets.fromLTRB(
                    AppSpacing.lg,
                    AppSpacing.sm,
                    AppSpacing.lg,
                    AppSpacing.lg,
                  ),
                  child: PrimaryButton(
                    label: 'Get Started',
                    icon: Icons.arrow_forward_rounded,
                    onPressed: () => _openPhoneVerification(context),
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

class _FeatureRow extends StatelessWidget {
  const _FeatureRow({
    required this.icon,
    required this.title,
    required this.subtitle,
  });

  final IconData icon;
  final String title;
  final String subtitle;

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Container(
          width: 42,
          height: 42,
          decoration: BoxDecoration(
            color: AppColors.background,
            shape: BoxShape.circle,
            border: Border.all(color: AppColors.border, width: 1.4),
          ),
          child: Icon(icon, size: 20, color: AppColors.primary),
        ),
        const SizedBox(width: 14),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                title,
                style: const TextStyle(
                  fontSize: 13.5,
                  fontWeight: FontWeight.w700,
                  color: AppColors.textPrimary,
                ),
              ),
              const SizedBox(height: 2),
              Text(
                subtitle,
                style: const TextStyle(
                  fontSize: 12,
                  color: AppColors.textSecondary,
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }
}
