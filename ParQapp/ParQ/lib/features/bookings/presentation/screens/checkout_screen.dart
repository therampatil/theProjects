import 'package:flutter/material.dart';
import 'package:font_awesome_flutter/font_awesome_flutter.dart';
import 'package:go_router/go_router.dart';
import 'package:shimmer/shimmer.dart';

class CheckoutScreen extends StatefulWidget {
  const CheckoutScreen({super.key});

  @override
  State<CheckoutScreen> createState() => _CheckoutScreenState();
}

class _CheckoutScreenState extends State<CheckoutScreen> {
  int _selectedPayment = 0; // 0=UPI, 1=Cards, 2=NetBanking, 3=Wallets
  bool _upiExpanded = true;
  bool _netBankingExpanded = false;

  static const _bg = Color(0xFF161F25);
  static const _cardBg = Color(0xFF1E2830);
  static const _cardBorder = Color(0xFF2A3845);

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: _bg,
      body: Container(
        decoration: const BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
            colors: [Color(0xFF212E36), Color(0xFF131A1E)],
          ),
        ),
        child: SafeArea(
          child: Column(
            children: [
              _buildAppBar(context),
              Expanded(
                child: SingleChildScrollView(
                  physics: const BouncingScrollPhysics(),
                  padding: const EdgeInsets.symmetric(horizontal: 16),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      _buildBookingSummaryCard(),
                      const SizedBox(height: 20),
                      _buildPriceDetails(),
                      const SizedBox(height: 20),
                      _buildPaymentMethods(),
                      const SizedBox(height: 100),
                    ],
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
      bottomSheet: _buildPayButton(context),
    );
  }

  Widget _buildAppBar(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 12),
      child: Row(
        children: [
          IconButton(
            icon: const Icon(Icons.arrow_back, color: Colors.white, size: 26),
            onPressed: () => context.canPop() ? context.pop() : context.go('/home'),
          ),
          const SizedBox(width: 4),
          const Text(
            'Checkout',
            style: TextStyle(
              color: Colors.white,
              fontSize: 22,
              fontWeight: FontWeight.w300,
              letterSpacing: 0.3,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildBookingSummaryCard() {
    return _glassCard(
      child: Row(
        children: [
          // Parking thumbnail
          ClipRRect(
            borderRadius: BorderRadius.circular(12),
            child: Container(
              width: 100,
              height: 90,
              color: const Color(0xFF2A3845),
              child: Image.asset(
                'assets/Parking_1.jpeg',
                fit: BoxFit.cover,
                errorBuilder: (_, __, ___) => const Icon(
                  Icons.directions_car,
                  color: Colors.white30,
                  size: 40,
                ),
              ),
            ),
          ),
          const SizedBox(width: 14),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text(
                  'Rohan Anand Parking',
                  style: TextStyle(
                    color: Colors.white,
                    fontSize: 15,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                const SizedBox(height: 8),
                _summaryRow(FontAwesomeIcons.building, 'A4O6 , Block A , Wing A', 11),
                const SizedBox(height: 5),
                _summaryRow(Icons.location_on, 'Somatane Phata , Pune', 13),
                const SizedBox(height: 5),
                _summaryRow(Icons.calendar_today, 'Today : 17 Jan 2025', 13),
                const SizedBox(height: 5),
                _summaryRow(Icons.access_time, '1:54 pm to 2:54 pm', 13),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _summaryRow(IconData icon, String text, double size) {
    return Row(
      children: [
        Icon(icon, color: Colors.white54, size: size),
        const SizedBox(width: 6),
        Expanded(
          child: Text(
            text,
            style: const TextStyle(color: Colors.white70, fontSize: 12),
            overflow: TextOverflow.ellipsis,
          ),
        ),
      ],
    );
  }

  Widget _buildPriceDetails() {
    return _glassCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text(
            'Price Details',
            style: TextStyle(
              color: Colors.white,
              fontSize: 16,
              fontWeight: FontWeight.bold,
            ),
          ),
          const SizedBox(height: 14),
          _priceRow('Parking Fee (1 Hour)', '₹ 50'),
          const SizedBox(height: 10),
          _priceRow('Convenience Fee', '₹ 5'),
          const SizedBox(height: 10),
          _priceRow('GST (18%)', '₹ 5'),
          const SizedBox(height: 14),
          Divider(color: Colors.white.withOpacity(0.1)),
          const SizedBox(height: 10),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              const Text(
                'Total Amount',
                style: TextStyle(
                  color: Colors.white,
                  fontSize: 14,
                  fontWeight: FontWeight.w600,
                ),
              ),
              const Text(
                '₹ 60',
                style: TextStyle(
                  color: Colors.white,
                  fontSize: 18,
                  fontWeight: FontWeight.bold,
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _priceRow(String label, String value) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Text(label, style: const TextStyle(color: Colors.white70, fontSize: 13)),
        Text(value, style: const TextStyle(color: Colors.white70, fontSize: 13)),
      ],
    );
  }

  Widget _buildPaymentMethods() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            const Icon(Icons.payment, color: Colors.white70, size: 18),
            const SizedBox(width: 8),
            const Text(
              'Payment Methods',
              style: TextStyle(
                color: Colors.white,
                fontSize: 16,
                fontWeight: FontWeight.bold,
              ),
            ),
          ],
        ),
        const SizedBox(height: 12),
        _buildPaymentTile(
          index: 0,
          icon: Icons.account_balance_wallet_outlined,
          label: 'UPI',
          trailing: _upiLogos(),
          expandable: true,
          expanded: _upiExpanded,
          expandedContent: _upiExpandedContent(),
          onTap: () => setState(() {
            _selectedPayment = 0;
            _upiExpanded = !_upiExpanded;
          }),
        ),
        const SizedBox(height: 10),
        _buildPaymentTile(
          index: 1,
          icon: Icons.credit_card,
          label: 'Cards',
          expandable: true,
          expanded: false,
          onTap: () => setState(() => _selectedPayment = 1),
        ),
        const SizedBox(height: 10),
        _buildPaymentTile(
          index: 2,
          icon: Icons.account_balance,
          label: 'Net Banking',
          trailing: _netBankingLogos(),
          expandable: true,
          expanded: _netBankingExpanded,
          onTap: () => setState(() {
            _selectedPayment = 2;
            _netBankingExpanded = !_netBankingExpanded;
          }),
        ),
        const SizedBox(height: 10),
        _buildPaymentTile(
          index: 3,
          icon: Icons.account_balance_wallet,
          label: 'Wallets',
          expandable: false,
          expanded: false,
          onTap: () => setState(() => _selectedPayment = 3),
        ),
      ],
    );
  }

  Widget _buildPaymentTile({
    required int index,
    required IconData icon,
    required String label,
    Widget? trailing,
    required bool expandable,
    required bool expanded,
    Widget? expandedContent,
    required VoidCallback onTap,
  }) {
    final selected = _selectedPayment == index;
    return GestureDetector(
      onTap: onTap,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 200),
        decoration: BoxDecoration(
          color: selected
              ? Colors.white.withOpacity(0.07)
              : Colors.white.withOpacity(0.03),
          borderRadius: BorderRadius.circular(16),
          border: Border.all(
            color: selected
                ? Colors.white.withOpacity(0.15)
                : Colors.white.withOpacity(0.06),
          ),
        ),
        child: Column(
          children: [
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
              child: Row(
                children: [
                  Icon(icon, color: Colors.white70, size: 20),
                  const SizedBox(width: 12),
                  Text(
                    label,
                    style: const TextStyle(
                      color: Colors.white,
                      fontSize: 14,
                      fontWeight: FontWeight.w500,
                    ),
                  ),
                  const Spacer(),
                  if (trailing != null) trailing,
                  if (expandable) ...[
                    const SizedBox(width: 8),
                    Icon(
                      expanded ? Icons.keyboard_arrow_up : Icons.keyboard_arrow_down,
                      color: Colors.white54,
                      size: 20,
                    ),
                  ],
                ],
              ),
            ),
            if (expanded && expandedContent != null) ...[
              Divider(color: Colors.white.withOpacity(0.06), height: 1),
              expandedContent,
            ],
          ],
        ),
      ),
    );
  }

  Widget _upiLogos() {
    return Row(
      children: [
        ClipRRect(
          borderRadius: BorderRadius.circular(13),
          child: Image.asset('assets/googlepay.png', width: 26, height: 26, fit: BoxFit.cover,
            errorBuilder: (_, __, ___) => _payLogo('G', const Color(0xFF4285F4))),
        ),
        const SizedBox(width: 4),
        ClipRRect(
          borderRadius: BorderRadius.circular(13),
          child: Image.asset('assets/phonepay.png', width: 26, height: 26, fit: BoxFit.cover,
            errorBuilder: (_, __, ___) => _payLogo('Ph', const Color(0xFF5C2D91))),
        ),
        const SizedBox(width: 4),
        ClipRRect(
          borderRadius: BorderRadius.circular(13),
          child: Image.asset('assets/paytm.png', width: 26, height: 26, fit: BoxFit.cover,
            errorBuilder: (_, __, ___) => _payLogo('P', const Color(0xFF00BAF2))),
        ),
      ],
    );
  }

  Widget _payLogo(String text, Color color) {
    return Container(
      width: 26,
      height: 26,
      decoration: BoxDecoration(
        color: color,
        shape: BoxShape.circle,
      ),
      child: Center(
        child: Text(
          text,
          style: const TextStyle(
            color: Colors.white,
            fontSize: 9,
            fontWeight: FontWeight.bold,
          ),
        ),
      ),
    );
  }

  Widget _netBankingLogos() {
    return Row(
      children: [
        ClipRRect(
          borderRadius: BorderRadius.circular(6),
          child: Image.asset('assets/SBI.png', width: 40, height: 22, fit: BoxFit.contain,
            errorBuilder: (_, __, ___) => _bankChip('SBI', const Color(0xFF1565C0))),
        ),
        const SizedBox(width: 6),
        ClipRRect(
          borderRadius: BorderRadius.circular(6),
          child: Image.asset('assets/HDFC Bank.png', width: 50, height: 22, fit: BoxFit.contain,
            errorBuilder: (_, __, ___) => _bankChip('HDFC', const Color(0xFF8B0000))),
        ),
      ],
    );
  }

  Widget _bankChip(String text, Color color) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
      decoration: BoxDecoration(
        color: color.withOpacity(0.8),
        borderRadius: BorderRadius.circular(6),
      ),
      child: Text(
        text,
        style: const TextStyle(
          color: Colors.white,
          fontSize: 10,
          fontWeight: FontWeight.bold,
        ),
      ),
    );
  }

  Widget _upiExpandedContent() {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
      child: Column(
        children: [
          _upiOption('Google Pay', const Color(0xFF4285F4), 'G'),
          const SizedBox(height: 8),
          _upiOption('PhonePe', const Color(0xFF5C2D91), 'Ph'),
          const SizedBox(height: 8),
          _upiOption('Paytm', const Color(0xFF00BAF2), 'P'),
        ],
      ),
    );
  }

  Widget _upiOption(String name, Color color, String letter) {
    return Row(
      children: [
        _payLogo(letter, color),
        const SizedBox(width: 12),
        Text(name, style: const TextStyle(color: Colors.white70, fontSize: 13)),
        const Spacer(),
        Radio<String>(
          value: name,
          groupValue: 'Google Pay',
          onChanged: (_) {},
          activeColor: Colors.white,
          fillColor: WidgetStateProperty.all(Colors.white54),
        ),
      ],
    );
  }

  Widget _buildPayButton(BuildContext context) {
    return Container(
      padding: const EdgeInsets.fromLTRB(20, 14, 20, 28),
      decoration: BoxDecoration(
        gradient: const LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          colors: [Color(0xFF1E2830), Color(0xFF131A1E)],
        ),
        border: Border(top: BorderSide(color: Colors.white.withOpacity(0.06))),
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          GestureDetector(
            onTap: () => context.push('/ticket'),
            child: Container(
              width: double.infinity,
              padding: const EdgeInsets.symmetric(vertical: 16),
              decoration: BoxDecoration(
                gradient: const LinearGradient(
                  begin: Alignment.topLeft,
                  end: Alignment.bottomRight,
                  colors: [Color(0xFF3D5060), Color(0xFF253340)],
                ),
                borderRadius: BorderRadius.circular(30),
                border: Border.all(color: Colors.white.withOpacity(0.15)),
                boxShadow: [
                  BoxShadow(
                    color: Colors.black.withOpacity(0.4),
                    blurRadius: 12,
                    offset: const Offset(0, 4),
                  ),
                ],
              ),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Shimmer.fromColors(
                    baseColor: Colors.white,
                    highlightColor: Colors.white.withOpacity(0.4),
                    period: const Duration(milliseconds: 2500),
                    child: const Text(
                      'Pay',
                      style: TextStyle(
                        color: Colors.white,
                        fontSize: 16,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ),
                  const SizedBox(width: 8),
                  const Icon(Icons.arrow_forward, color: Colors.white, size: 18),
                ],
              ),
            ),
          ),
          const SizedBox(height: 10),
          Text(
            'By continuing you agree to our Terms & Refund Policy',
            style: TextStyle(color: Colors.white.withOpacity(0.4), fontSize: 11),
            textAlign: TextAlign.center,
          ),
        ],
      ),
    );
  }

  Widget _glassCard({required Widget child}) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: _cardBg,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: _cardBorder),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.2),
            blurRadius: 12,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: child,
    );
  }
}
