import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:font_awesome_flutter/font_awesome_flutter.dart';
import 'package:go_router/go_router.dart';
import 'package:shimmer/shimmer.dart';
import '../../../auth/presentation/controllers/auth_controller.dart';
import '../../../home/presentation/controllers/home_controller.dart';
import '../../domain/models/booking.dart';
import '../controllers/booking_controller.dart';

class CheckoutScreen extends ConsumerStatefulWidget {
  const CheckoutScreen({super.key});

  @override
  ConsumerState<CheckoutScreen> createState() => _CheckoutScreenState();
}

class _CheckoutScreenState extends ConsumerState<CheckoutScreen> {
  int _selectedPayment = 0; // 0=UPI, 1=Cards, 2=NetBanking, 3=Wallets
  String _selectedUpiApp = 'Google Pay';

  static const _bg = Color(0xFF161F25);
  static const _cardBg = Color(0xFF1E2830);
  static const _cardBorder = Color(0xFF2A3845);

  BookingDraft _getDraft() {
    return ref.watch(currentBookingDraftProvider) ??
        BookingDraft(
          spotId: 'spot-1',
          spotName: 'Rohan Anand Parking',
          spotAddress: 'Somatane Phata, Pune',
          hourlyRate: 50.0,
          selectedDate: DateTime.now(),
          arrivalTime: const TimeOfDay(hour: 14, minute: 30),
          durationHours: 2.0,
          vehiclePlate: 'MH 12 AB 1234',
        );
  }

  String _getPaymentMethodName() {
    switch (_selectedPayment) {
      case 0:
        return 'UPI ($_selectedUpiApp)';
      case 1:
        return 'Credit / Debit Card';
      case 2:
        return 'Net Banking';
      case 3:
        return 'ParQ Fastag Wallet';
      default:
        return 'UPI';
    }
  }

  Future<void> _handlePayment() async {
    final draft = _getDraft();
    final user = ref.read(authControllerProvider).user;
    final userId = user?.id ?? 'driver-1';
    final methodName = _getPaymentMethodName();

    final booking = await ref
        .read(bookingControllerProvider.notifier)
        .confirmBooking(paymentMethod: methodName, userId: userId);

    if (!mounted) return;

    if (booking != null) {
      context.push('/ticket');
    } else {
      final error = ref.read(bookingControllerProvider).errorMessage ??
          'Payment processing failed';
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(error),
          backgroundColor: Colors.redAccent,
          behavior: SnackBarBehavior.floating,
        ),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final draft = _getDraft();
    final bookingState = ref.watch(bookingControllerProvider);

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
                      _buildBookingSummaryCard(draft),
                      const SizedBox(height: 20),
                      _buildPriceDetails(draft),
                      const SizedBox(height: 20),
                      _buildPaymentMethods(),
                      const SizedBox(height: 120),
                    ],
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
      bottomSheet: _buildPayButton(context, draft, bookingState),
    );
  }

  Widget _buildAppBar(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 12),
      child: Row(
        children: [
          IconButton(
            icon: const Icon(Icons.arrow_back, color: Colors.white, size: 26),
            onPressed: () =>
                context.canPop() ? context.pop() : context.go('/home'),
          ),
          const SizedBox(width: 4),
          const Text(
            'Checkout',
            style: TextStyle(
              color: Colors.white,
              fontSize: 22,
              fontWeight: FontWeight.w400,
              letterSpacing: 0.3,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildBookingSummaryCard(BookingDraft draft) {
    final startHour = draft.arrivalTime.hourOfPeriod == 0
        ? 12
        : draft.arrivalTime.hourOfPeriod;
    final startMin =
        draft.arrivalTime.minute.toString().padLeft(2, '0');
    final period = draft.arrivalTime.period == DayPeriod.am ? 'AM' : 'PM';
    final timeStr = '$startHour:$startMin $period';

    return _glassCard(
      child: Row(
        children: [
          ClipRRect(
            borderRadius: BorderRadius.circular(14),
            child: Container(
              width: 90,
              height: 85,
              color: const Color(0xFF2A3845),
              child: Image.asset(
                'assets/Parking_1.jpeg',
                fit: BoxFit.cover,
              ),
            ),
          ),
          const SizedBox(width: 14),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  draft.spotName,
                  style: const TextStyle(
                    color: Colors.white,
                    fontWeight: FontWeight.bold,
                    fontSize: 16,
                  ),
                  overflow: TextOverflow.ellipsis,
                ),
                const SizedBox(height: 4),
                Text(
                  draft.spotAddress,
                  style: const TextStyle(color: Colors.white60, fontSize: 12),
                  overflow: TextOverflow.ellipsis,
                ),
                const SizedBox(height: 8),
                Row(
                  children: [
                    Container(
                      padding: const EdgeInsets.symmetric(
                          horizontal: 8, vertical: 3),
                      decoration: BoxDecoration(
                        color: const Color(0xFF00E5FF).withOpacity(0.15),
                        borderRadius: BorderRadius.circular(6),
                      ),
                      child: Text(
                        'Time: $timeStr',
                        style: const TextStyle(
                          color: Color(0xFF00E5FF),
                          fontSize: 11,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ),
                    const SizedBox(width: 8),
                    Container(
                      padding: const EdgeInsets.symmetric(
                          horizontal: 8, vertical: 3),
                      decoration: BoxDecoration(
                        color: Colors.white.withOpacity(0.08),
                        borderRadius: BorderRadius.circular(6),
                      ),
                      child: Text(
                        '${draft.durationHours.toStringAsFixed(1)} hrs',
                        style: const TextStyle(
                          color: Colors.white70,
                          fontSize: 11,
                        ),
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildPriceDetails(BookingDraft draft) {
    return _glassCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text(
            'Price Breakdown',
            style: TextStyle(
              color: Colors.white,
              fontWeight: FontWeight.bold,
              fontSize: 15,
            ),
          ),
          const SizedBox(height: 12),
          _priceRow(
            'Parking Fee (${draft.durationHours.toStringAsFixed(1)} hrs @ ₹${draft.hourlyRate.toStringAsFixed(0)}/hr)',
            '₹ ${draft.subtotal.toStringAsFixed(2)}',
          ),
          const SizedBox(height: 8),
          _priceRow('Convenience & GST (18%)', '₹ ${draft.serviceTax.toStringAsFixed(2)}'),
          const Divider(color: Colors.white12, height: 20),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              const Text(
                'Total Payable',
                style: TextStyle(
                  color: Colors.white,
                  fontWeight: FontWeight.bold,
                  fontSize: 16,
                ),
              ),
              Text(
                '₹ ${draft.totalAmount.toStringAsFixed(2)}',
                style: const TextStyle(
                  color: Color(0xFF00E5FF),
                  fontWeight: FontWeight.bold,
                  fontSize: 18,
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
        Text(value, style: const TextStyle(color: Colors.white, fontSize: 13)),
      ],
    );
  }

  Widget _buildPaymentMethods() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Text(
          'Select Payment Method',
          style: TextStyle(
            color: Colors.white,
            fontWeight: FontWeight.bold,
            fontSize: 16,
          ),
        ),
        const SizedBox(height: 14),

        // UPI Option
        _paymentTile(
          index: 0,
          title: 'UPI (Instant & Free)',
          subtitle: 'GPay, PhonePe, Paytm, BHIM',
          icon: FontAwesomeIcons.bolt,
          child: Column(
            children: [
              const SizedBox(height: 10),
              Wrap(
                spacing: 10,
                children: ['Google Pay', 'PhonePe', 'Paytm'].map((app) {
                  final isSelected = _selectedUpiApp == app;
                  return ChoiceChip(
                    label: Text(app),
                    selected: isSelected,
                    onSelected: (val) {
                      if (val) setState(() => _selectedUpiApp = app);
                    },
                    selectedColor: const Color(0xFF00E5FF).withOpacity(0.25),
                    backgroundColor: Colors.white.withOpacity(0.05),
                    labelStyle: TextStyle(
                      color: isSelected ? const Color(0xFF00E5FF) : Colors.white70,
                      fontWeight: isSelected ? FontWeight.bold : FontWeight.normal,
                      fontSize: 12,
                    ),
                  );
                }).toList(),
              ),
            ],
          ),
        ),

        const SizedBox(height: 10),

        // Credit / Debit Card Option
        _paymentTile(
          index: 1,
          title: 'Credit / Debit Cards',
          subtitle: 'Visa, MasterCard, RuPay',
          icon: FontAwesomeIcons.creditCard,
        ),

        const SizedBox(height: 10),

        // Fastag / Wallet Option
        _paymentTile(
          index: 3,
          title: 'ParQ Fastag Wallet',
          subtitle: 'Balance: ₹ 450.00 (Auto-deduct)',
          icon: FontAwesomeIcons.wallet,
        ),
      ],
    );
  }

  Widget _paymentTile({
    required int index,
    required String title,
    required String subtitle,
    required IconData icon,
    Widget? child,
  }) {
    final isSelected = _selectedPayment == index;
    return GestureDetector(
      onTap: () => setState(() => _selectedPayment = index),
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 200),
        padding: const EdgeInsets.all(14),
        decoration: BoxDecoration(
          color: _cardBg,
          borderRadius: BorderRadius.circular(16),
          border: Border.all(
            color: isSelected
                ? const Color(0xFF00E5FF)
                : Colors.white.withOpacity(0.08),
            width: isSelected ? 1.5 : 1,
          ),
        ),
        child: Column(
          children: [
            Row(
              children: [
                FaIcon(
                  icon,
                  color: isSelected ? const Color(0xFF00E5FF) : Colors.white60,
                  size: 18,
                ),
                const SizedBox(width: 14),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        title,
                        style: TextStyle(
                          color: isSelected ? Colors.white : Colors.white70,
                          fontWeight:
                              isSelected ? FontWeight.bold : FontWeight.normal,
                          fontSize: 14,
                        ),
                      ),
                      Text(
                        subtitle,
                        style: const TextStyle(
                            color: Colors.white38, fontSize: 11),
                      ),
                    ],
                  ),
                ),
                Radio<int>(
                  value: index,
                  groupValue: _selectedPayment,
                  onChanged: (val) =>
                      setState(() => _selectedPayment = val ?? 0),
                  activeColor: const Color(0xFF00E5FF),
                ),
              ],
            ),
            if (isSelected && child != null) child,
          ],
        ),
      ),
    );
  }

  Widget _buildPayButton(
      BuildContext context, BookingDraft draft, BookingState state) {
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
            onTap: state.isLoading ? null : _handlePayment,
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
                  if (state.isLoading)
                    const SizedBox(
                      width: 20,
                      height: 20,
                      child: CircularProgressIndicator(
                        color: Colors.white,
                        strokeWidth: 2,
                      ),
                    )
                  else
                    Shimmer.fromColors(
                      baseColor: Colors.white,
                      highlightColor: Colors.white.withOpacity(0.4),
                      period: const Duration(milliseconds: 2500),
                      child: Text(
                        'Pay ₹ ${draft.totalAmount.toStringAsFixed(2)}',
                        style: const TextStyle(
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
          const SizedBox(height: 8),
          Text(
            'Secured with 256-bit encryption • ParQ Guarantee',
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
