import 'package:flutter/material.dart';
import 'package:font_awesome_flutter/font_awesome_flutter.dart';
import 'parq_legal_documents.dart';

class AboutUsContent extends StatelessWidget {
  const AboutUsContent({super.key});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16.0, vertical: 16.0),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.center,
        children: [
          // Logo Area
          Image.asset(
            'assets/parq_logo.png',
            height: 60,
            fit: BoxFit.contain,
            errorBuilder: (c, e, s) => const Text(
              'ParQ',
              style: TextStyle(
                color: Colors.white,
                fontSize: 36,
                fontWeight: FontWeight.bold,
              ),
            ),
          ),
          const SizedBox(height: 6),
          const Text(
            'It Is More Than Just Parking',
            style: TextStyle(
              color: Color(0xFF00E5FF),
              fontSize: 11,
              fontWeight: FontWeight.bold,
              letterSpacing: 0.5,
            ),
          ),
          
          const SizedBox(height: 16),
          
          // Main Content
          Expanded(
            child: SingleChildScrollView(
              physics: const BouncingScrollPhysics(),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Container(
                    padding: const EdgeInsets.all(14),
                    decoration: BoxDecoration(
                      color: Colors.white.withOpacity(0.03),
                      borderRadius: BorderRadius.circular(16),
                      border: Border.all(color: Colors.white.withOpacity(0.06)),
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const Row(
                          children: [
                            Icon(Icons.explore_outlined,
                                color: Color(0xFF00E5FF), size: 18),
                            SizedBox(width: 8),
                            Text(
                              'Our Mission',
                              style: TextStyle(
                                color: Colors.white,
                                fontSize: 13,
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 8),
                        Text(
                          'Finding reliable parking in congested cities like Pune shouldn\'t be stressful. ParQ was founded to empower drivers with instant discovery of verified municipal, commercial, and multi-level parking facilities.',
                          style: TextStyle(
                            color: Colors.white.withOpacity(0.8),
                            fontSize: 11.5,
                            height: 1.55,
                          ),
                        ),
                      ],
                    ),
                  ),

                  const SizedBox(height: 12),

                  Container(
                    padding: const EdgeInsets.all(14),
                    decoration: BoxDecoration(
                      color: Colors.white.withOpacity(0.03),
                      borderRadius: BorderRadius.circular(16),
                      border: Border.all(color: Colors.white.withOpacity(0.06)),
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const Row(
                          children: [
                            Icon(Icons.verified_outlined,
                                color: Color(0xFF00E5FF), size: 18),
                            SizedBox(width: 8),
                            Text(
                              'Verified Details & Tariffs',
                              style: TextStyle(
                                color: Colors.white,
                                fontSize: 13,
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 8),
                        Text(
                          'Every parking facility in our network includes verified hourly rates, operating hours, amenities (EV charging, CCTV, security guards), and direct turn-by-turn navigation guidance.',
                          style: TextStyle(
                            color: Colors.white.withOpacity(0.8),
                            fontSize: 11.5,
                            height: 1.55,
                          ),
                        ),
                      ],
                    ),
                  ),

                  const SizedBox(height: 14),

                  // Legal Links row
                  Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      TextButton(
                        onPressed: () =>
                            ParqLegalDocuments.showPrivacyPolicy(context),
                        child: const Text(
                          'Privacy Policy',
                          style: TextStyle(
                            color: Color(0xFF00E5FF),
                            fontSize: 11,
                          ),
                        ),
                      ),
                      Text(
                        '•',
                        style: TextStyle(color: Colors.white.withOpacity(0.3)),
                      ),
                      TextButton(
                        onPressed: () =>
                            ParqLegalDocuments.showTermsOfService(context),
                        child: const Text(
                          'Terms of Service',
                          style: TextStyle(
                            color: Color(0xFF00E5FF),
                            fontSize: 11,
                          ),
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ),
          
          const SizedBox(height: 8),
          
          // Social Icons
          Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Icon(FontAwesomeIcons.linkedin, color: Colors.white.withOpacity(0.7), size: 16),
              const SizedBox(width: 16),
              Icon(FontAwesomeIcons.youtube, color: Colors.white.withOpacity(0.7), size: 16),
              const SizedBox(width: 16),
              Icon(FontAwesomeIcons.xTwitter, color: Colors.white.withOpacity(0.7), size: 16),
              const SizedBox(width: 16),
              Icon(FontAwesomeIcons.instagram, color: Colors.white.withOpacity(0.7), size: 16),
            ],
          ),
          
          const SizedBox(height: 10),
          
          // Copyright
          Text(
            '© 2026 ParQ Innovations Pvt Ltd • All Rights Reserved',
            style: TextStyle(color: Colors.white.withOpacity(0.4), fontSize: 9),
          ),
        ],
      ),
    );
  }
}
