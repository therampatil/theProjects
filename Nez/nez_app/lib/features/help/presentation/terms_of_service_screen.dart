import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import '../../../core/theme/nez_colors.dart';
import '../../../core/theme/nez_typography.dart';

class TermsOfServiceScreen extends StatelessWidget {
  const TermsOfServiceScreen({super.key});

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
                  Text('Terms of Service', style: NezTextStyle.displayLarge(fontSize: 24)),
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
                    _TermsSection(
                      title: '1. Acceptance of Terms',
                      content: 'By accessing and using the Nez application, you accept and agree to be bound by the terms and provision of this agreement. In addition, when using this app\'s particular services, you shall be subject to any posted guidelines or rules applicable to such services.',
                    ),
                    _TermsSection(
                      title: '2. Description of Service',
                      content: 'Nez provides users with access to a rich collection of resources, including news articles, editorial content, and personalized feeds. You understand and agree that the service is provided "AS-IS" and that Nez assumes no responsibility for the timeliness, deletion, mis-delivery, or failure to store any user communications or personalization settings.',
                    ),
                    _TermsSection(
                      title: '3. User Registration',
                      content: 'In consideration of your use of the Service, you represent that you are of legal age to form a binding contract. You also agree to provide true, accurate, current and complete information about yourself as prompted by the Service\'s registration form.',
                    ),
                    _TermsSection(
                      title: '4. User Conduct',
                      content: 'You understand that all information, data, text, or other materials, whether publicly posted or privately transmitted, are the sole responsibility of the person from which such content originated. You agree to not use the Service to upload, post, email, transmit or otherwise make available any content that is unlawful or objectionable.',
                    ),
                    _TermsSection(
                      title: '5. Modifications to Service',
                      content: 'Nez reserves the right at any time and from time to time to modify or discontinue, temporarily or permanently, the Service (or any part thereof) with or without notice. You agree that Nez shall not be liable to you or to any third party for any modification, suspension or discontinuance of the Service.',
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

class _TermsSection extends StatelessWidget {
  const _TermsSection({required this.title, required this.content});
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
