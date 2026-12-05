import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import '../../../core/theme/nez_colors.dart';
import '../../../core/theme/nez_typography.dart';

class PrivacyPolicyScreen extends StatelessWidget {
  const PrivacyPolicyScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: context.colors.canvas,
      body: SafeArea(
        child: Column(
          children: [
            Padding(
              padding: EdgeInsets.fromLTRB(20, 20, 20, 10),
              child: Row(
                children: [
                  GestureDetector(
                    onTap: () => context.pop(),
                    child: Container(
                      padding: EdgeInsets.all(10),
                      decoration: BoxDecoration(
                        color: context.colors.card,
                        borderRadius: BorderRadius.circular(12),
                        border: Border.all(color: context.colors.strokeLight),
                      ),
                      child: Icon(Icons.arrow_back_rounded, color: context.colors.ink, size: 20),
                    ),
                  ),
                  SizedBox(width: 16),
                  Text('Privacy Policy', style: NezTextStyle.displayLarge(fontSize: 24)),
                ],
              ),
            ),
            Expanded(
              child: SingleChildScrollView(
                physics: BouncingScrollPhysics(),
                padding: EdgeInsets.fromLTRB(24, 10, 24, 40),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    _PolicySection(
                      title: '1. Information We Collect',
                      content: 'We collect information you provide directly to us when you create an account, such as your name, email address, and preferences. We also collect data about your interactions with news articles to personalize your feed.',
                    ),
                    _PolicySection(
                      title: '2. How We Use Your Information',
                      content: 'We use the information we collect to provide, maintain, and improve our services, to personalize your news feed, and to communicate with you about updates and features.',
                    ),
                    _PolicySection(
                      title: '3. Data Storage and Security',
                      content: 'We implement industry-standard security measures to protect your personal information. Your data is stored securely and we do not sell your personal data to third parties.',
                    ),
                    _PolicySection(
                      title: '4. Third-Party Services',
                      content: 'We may use third-party services for authentication (e.g., Google Sign-In) and analytics. These services may collect information according to their own privacy policies.',
                    ),
                    _PolicySection(
                      title: '5. Your Rights',
                      content: 'You have the right to access, update, or delete your personal information at any time. You can manage your preferences or request account deletion through the app settings.',
                    ),
                    SizedBox(height: 20),
                    Text(
                      'Last updated: ${DateTime.now().year}-${DateTime.now().month.toString().padLeft(2, '0')}-${DateTime.now().day.toString().padLeft(2, '0')}',
                      style: NezTextStyle.bodySmall(color: context.colors.muted),
                    ),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _PolicySection extends StatelessWidget {
  const _PolicySection({required this.title, required this.content});
  final String title;
  final String content;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: EdgeInsets.only(bottom: 24),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(title, style: NezTextStyle.body(fontSize: 18).copyWith(fontWeight: FontWeight.w700)),
          SizedBox(height: 8),
          Text(content, style: NezTextStyle.body(color: context.colors.ink.withValues(alpha: 0.8), fontSize: 15).copyWith(height: 1.5)),
        ],
      ),
    );
  }
}
