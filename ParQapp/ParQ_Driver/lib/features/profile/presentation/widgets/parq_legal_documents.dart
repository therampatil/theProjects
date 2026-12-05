import 'package:flutter/material.dart';

class ParqLegalDocuments {
  static void showPrivacyPolicy(BuildContext context) {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: const Color(0xFF1E2830),
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
      ),
      builder: (ctx) => DraggableScrollableSheet(
        initialChildSize: 0.85,
        minChildSize: 0.5,
        maxChildSize: 0.95,
        expand: false,
        builder: (context, scrollController) => Padding(
          padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Center(
                child: Container(
                  width: 40,
                  height: 4,
                  margin: const EdgeInsets.only(bottom: 16),
                  decoration: BoxDecoration(
                    color: Colors.white24,
                    borderRadius: BorderRadius.circular(2),
                  ),
                ),
              ),
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Row(
                    children: [
                      Container(
                        padding: const EdgeInsets.all(8),
                        decoration: BoxDecoration(
                          color: const Color(0xFF00E5FF).withOpacity(0.12),
                          borderRadius: BorderRadius.circular(10),
                        ),
                        child: const Icon(Icons.privacy_tip_outlined,
                            color: Color(0xFF00E5FF), size: 20),
                      ),
                      const SizedBox(width: 12),
                      const Text(
                        'Privacy Policy',
                        style: TextStyle(
                          color: Colors.white,
                          fontSize: 18,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ],
                  ),
                  IconButton(
                    icon: const Icon(Icons.close, color: Colors.white70),
                    onPressed: () => Navigator.pop(ctx),
                  ),
                ],
              ),
              const SizedBox(height: 12),
              Text(
                'Effective Date: January 1, 2026 • ParQ Driver v1.0.0',
                style: TextStyle(color: Colors.white.withOpacity(0.5), fontSize: 11),
              ),
              const Divider(color: Colors.white12, height: 24),
              Expanded(
                child: ListView(
                  controller: scrollController,
                  physics: const BouncingScrollPhysics(),
                  children: [
                    _buildSection(
                      title: '1. Overview',
                      content:
                          'ParQ ("we", "our", or "us") is dedicated to protecting driver and commuter privacy. This Privacy Policy outlines our transparent approach to collecting, utilizing, and safeguarding your personal information within the ParQ Parking Discovery ecosystem.',
                    ),
                    _buildSection(
                      title: '2. Information We Collect',
                      content:
                          '• Account Information: Name, verified email address, phone number, and optional vehicle details (vehicle type, license plate) stored securely in our database.\n\n• Location Data: Real-time precise and approximate GPS coordinates solely when the app is active, used to calculate distance and guide you to nearby verified parking spots in Pune.\n\n• Usage Analytics: Search history, saved spots, and app interactions to optimize navigation routing.',
                    ),
                    _buildSection(
                      title: '3. How We Use Your Data',
                      content:
                          '• To display verified parking facilities sorted by proximity.\n• To deliver turn-by-turn navigation via external map providers.\n• To safeguard user accounts and prevent fraudulent activity.\n• We do NOT sell, rent, or trade your personal data to third parties for advertising.',
                    ),
                    _buildSection(
                      title: '4. Location Permissions & Control',
                      content:
                          'Location tracking is voluntary. You can disable location access at any time through your device settings or via ParQ App Preferences. Disabling location may limit instant proximity calculation and route guidance.',
                    ),
                    _buildSection(
                      title: '5. Data Security & Storage',
                      content:
                          'We employ industry-standard AES-256 encryption, TLS connection protocols, and strict database access controls provided by Supabase Cloud Infrastructure to protect your information.',
                    ),
                    _buildSection(
                      title: '6. Account Deletion & Rights',
                      content:
                          'You have full control over your personal data. You may request account deactivation or total data deletion directly from Profile Settings or by emailing privacy@parqapp.com.',
                    ),
                    _buildSection(
                      title: '7. Contact Us',
                      content:
                          'ParQ Innovations Pvt. Ltd.\nEmail: myparq@gmail.com / privacy@parqapp.com\nPune, Maharashtra, India.',
                    ),
                    const SizedBox(height: 20),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  static void showTermsOfService(BuildContext context) {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: const Color(0xFF1E2830),
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
      ),
      builder: (ctx) => DraggableScrollableSheet(
        initialChildSize: 0.85,
        minChildSize: 0.5,
        maxChildSize: 0.95,
        expand: false,
        builder: (context, scrollController) => Padding(
          padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Center(
                child: Container(
                  width: 40,
                  height: 4,
                  margin: const EdgeInsets.only(bottom: 16),
                  decoration: BoxDecoration(
                    color: Colors.white24,
                    borderRadius: BorderRadius.circular(2),
                  ),
                ),
              ),
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Row(
                    children: [
                      Container(
                        padding: const EdgeInsets.all(8),
                        decoration: BoxDecoration(
                          color: const Color(0xFF00E5FF).withOpacity(0.12),
                          borderRadius: BorderRadius.circular(10),
                        ),
                        child: const Icon(Icons.description_outlined,
                            color: Color(0xFF00E5FF), size: 20),
                      ),
                      const SizedBox(width: 12),
                      const Text(
                        'Terms of Service',
                        style: TextStyle(
                          color: Colors.white,
                          fontSize: 18,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ],
                  ),
                  IconButton(
                    icon: const Icon(Icons.close, color: Colors.white70),
                    onPressed: () => Navigator.pop(ctx),
                  ),
                ],
              ),
              const SizedBox(height: 12),
              Text(
                'Last Updated: January 2026 • ParQ Platform Agreement',
                style: TextStyle(color: Colors.white.withOpacity(0.5), fontSize: 11),
              ),
              const Divider(color: Colors.white12, height: 24),
              Expanded(
                child: ListView(
                  controller: scrollController,
                  physics: const BouncingScrollPhysics(),
                  children: [
                    _buildSection(
                      title: '1. Discovery Service Nature',
                      content:
                          'ParQ operates as an informational parking discovery platform. Information including spot availability, operating hours, amenities, and hourly tariff rates are aggregated and verified by ParQ administration.',
                    ),
                    _buildSection(
                      title: '2. Driver Responsibilities',
                      content:
                          'Drivers must adhere to municipal traffic and parking laws at all times. ParQ does not manage vehicle custody or liability for damages occurring in third-party parking areas.',
                    ),
                    _buildSection(
                      title: '3. Tariff & Payments',
                      content:
                          'Listed rates are standard rates specified by facility operators. In the discovery version, payments are handled directly at the parking facility counter or toll gate.',
                    ),
                    _buildSection(
                      title: '4. Limitation of Liability',
                      content:
                          'ParQ makes reasonable efforts to maintain accurate real-time data but cannot guarantee unconditional availability during unexpected closures, peak festive events, or government restrictions.',
                    ),
                    const SizedBox(height: 20),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  static Widget _buildSection({required String title, required String content}) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 16.0),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            title,
            style: const TextStyle(
              color: Colors.white,
              fontSize: 14,
              fontWeight: FontWeight.bold,
            ),
          ),
          const SizedBox(height: 6),
          Text(
            content,
            style: TextStyle(
              color: Colors.white.withOpacity(0.75),
              fontSize: 12,
              height: 1.55,
            ),
          ),
        ],
      ),
    );
  }
}
