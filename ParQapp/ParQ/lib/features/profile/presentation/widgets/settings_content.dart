import 'package:flutter/material.dart';

class SettingsContent extends StatelessWidget {
  final VoidCallback onChangeEmailTap;
  final VoidCallback onChangePasswordTap;

  const SettingsContent({
    super.key,
    required this.onChangeEmailTap,
    required this.onChangePasswordTap,
  });

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 20.0, vertical: 25.0),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.center,
        children: [
          // Illustration Placeholder (Gears)
          Center(
            child: Image.asset(
              'assets/settings gear.png',
              height: 100,
              errorBuilder: (context, error, stackTrace) => const Icon(Icons.settings, color: Colors.white70, size: 70),
            ),
          ),
          
          const SizedBox(height: 25),
          
          // Content
          Expanded(
            child: SingleChildScrollView(
              physics: const BouncingScrollPhysics(),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  _buildSectionTitle('Account Settings'),
                  _buildListTile(Icons.email_outlined, 'Change Email', onTap: onChangeEmailTap),
                  _buildListTile(Icons.lock_outline, 'Change Password', onTap: onChangePasswordTap),
                  _buildListTile(Icons.shield_outlined, 'Change Authentication'),
                  _buildListTile(Icons.sync, 'Switch Account'),
                  
                  const SizedBox(height: 15),
                  
                  _buildSectionTitle('Payment & Billing'),
                  _buildListTile(Icons.account_balance_wallet_outlined, 'Saved Payment Methods'),
                  _buildListTile(Icons.receipt_long_outlined, 'Billing History & Invoices'),
                  
                  const SizedBox(height: 15),
                  
                  _buildSectionTitle('Privacy & Security'),
                  _buildListTile(Icons.security, 'Two-factor Authentication'),
                  _buildListTile(
                    Icons.location_on_outlined,
                    'Allow Location Access',
                    trailing: _buildCustomSwitch(),
                  ),
                  _buildListTile(Icons.person_off_outlined, 'Delete / Disable Account'),
                  
                  const SizedBox(height: 20),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildSectionTitle(String title) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 12.0, top: 5.0),
      child: Text(
        title,
        style: const TextStyle(
          color: Colors.white,
          fontSize: 14,
          fontWeight: FontWeight.bold,
        ),
      ),
    );
  }

  Widget _buildListTile(IconData icon, String title, {Widget? trailing, VoidCallback? onTap}) {
    return GestureDetector(
      onTap: onTap,
      behavior: HitTestBehavior.opaque,
      child: Padding(
        padding: const EdgeInsets.only(bottom: 16.0),
        child: Row(
          children: [
            Icon(icon, color: Colors.white70, size: 20),
            const SizedBox(width: 15),
            Expanded(
              child: Text(
                title,
                style: TextStyle(
                  color: Colors.white.withOpacity(0.85),
                  fontSize: 12,
                ),
              ),
            ),
            trailing ?? Icon(Icons.arrow_forward_ios, color: Colors.white.withOpacity(0.5), size: 14),
          ],
        ),
      ),
    );
  }

  Widget _buildCustomSwitch() {
    return Container(
      width: 45,
      height: 24,
      decoration: BoxDecoration(
        color: const Color(0xFF2C3943),
        borderRadius: BorderRadius.circular(15),
        border: Border.all(color: Colors.white.withOpacity(0.1)),
        boxShadow: [
          BoxShadow(color: Colors.black.withOpacity(0.3), blurRadius: 4), // slight inner shadow effect
        ],
      ),
      child: Stack(
        children: [
          const Align(
            alignment: Alignment.centerLeft,
            child: Padding(
              padding: EdgeInsets.only(left: 6.0),
              child: Text(
                'On',
                style: TextStyle(color: Colors.white70, fontSize: 9, fontWeight: FontWeight.bold),
              ),
            ),
          ),
          Align(
            alignment: Alignment.centerRight,
            child: Container(
              margin: const EdgeInsets.all(2),
              width: 20,
              height: 20,
              decoration: BoxDecoration(
                color: const Color(0xFF5A6B77), // Lighter slider
                shape: BoxShape.circle,
                boxShadow: [
                  BoxShadow(color: Colors.black.withOpacity(0.3), blurRadius: 3, offset: const Offset(-1, 1)),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}
