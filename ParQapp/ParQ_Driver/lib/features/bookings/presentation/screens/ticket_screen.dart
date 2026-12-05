import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:qr_flutter/qr_flutter.dart';
import 'package:shimmer/shimmer.dart';
import '../../domain/models/booking.dart';
import '../controllers/booking_controller.dart';
import '../../../home/presentation/controllers/home_controller.dart';
import '../../../home/domain/models/parking_spot.dart';

class TicketScreen extends ConsumerWidget {
  const TicketScreen({super.key});

  static const _bg = Color(0xFF161F25);

  Booking _getBooking(WidgetRef ref) {
    return ref.watch(confirmedBookingProvider) ??
        Booking(
          id: 'book-demo',
          userId: 'driver-1',
          parkingSpotId: 'spot-1',
          parkingSpotName: 'Rohan Anand Parking',
          parkingSpotAddress: 'Somatane Phata, Pune',
          vehicleLicensePlate: 'MH 12 AB 1234',
          bookingCode: 'PARQ-2026-X892',
          startTime: DateTime.now(),
          endTime: DateTime.now().add(const Duration(hours: 2)),
          durationHours: 2.0,
          totalAmount: 118.00,
          status: 'active',
          paymentMethod: 'UPI',
          qrCodeData:
              '{"code":"PARQ-2026-X892","spot":"Rohan Anand Parking","driver":"Driver"}',
          createdAt: DateTime.now(),
        );
  }

  String _formatTime(DateTime dt) {
    final hour = dt.hour > 12 ? dt.hour - 12 : (dt.hour == 0 ? 12 : dt.hour);
    final minute = dt.minute.toString().padLeft(2, '0');
    final period = dt.hour >= 12 ? 'pm' : 'am';
    return '$hour:$minute $period';
  }

  String _formatDate(DateTime dt) {
    const months = [
      'Jan', 'Feb', 'Mar', 'Apr', 'May', 'Jun',
      'Jul', 'Aug', 'Sep', 'Oct', 'Nov', 'Dec'
    ];
    return '${dt.day} ${months[dt.month - 1]} ${dt.year}';
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final booking = _getBooking(ref);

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
              const SizedBox(height: 4),
              const Text(
                'Show this entry pass at the parking gate',
                style: TextStyle(color: Colors.white70, fontSize: 13),
              ),
              const SizedBox(height: 20),
              Expanded(
                child: SingleChildScrollView(
                  physics: const BouncingScrollPhysics(),
                  padding: const EdgeInsets.symmetric(horizontal: 24),
                  child: Column(
                    children: [
                      _buildTicketCard(booking),
                      const SizedBox(height: 24),
                      _buildActionButtons(context, ref, booking),
                      const SizedBox(height: 20),
                      _buildHelpText(),
                      const SizedBox(height: 30),
                    ],
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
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
            'Parking Entry Pass',
            style: TextStyle(
              color: Colors.white,
              fontSize: 22,
              fontWeight: FontWeight.w600,
              letterSpacing: 0.3,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildTicketCard(Booking booking) {
    final timeRange =
        '${_formatTime(booking.startTime)} to ${_formatTime(booking.endTime)}';

    return Container(
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(24),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.4),
            blurRadius: 24,
            offset: const Offset(0, 8),
          ),
        ],
      ),
      child: ClipRRect(
        borderRadius: BorderRadius.circular(24),
        child: Column(
          children: [
            // Top blue-grey section
            Container(
              width: double.infinity,
              padding: const EdgeInsets.fromLTRB(20, 24, 20, 20),
              decoration: const BoxDecoration(
                gradient: LinearGradient(
                  begin: Alignment.topLeft,
                  end: Alignment.bottomRight,
                  colors: [Color(0xFF4A6572), Color(0xFF344955)],
                ),
              ),
              child: Column(
                children: [
                  // ParQ logo chip
                  Container(
                    padding:
                        const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
                    decoration: BoxDecoration(
                      color: Colors.white.withOpacity(0.15),
                      borderRadius: BorderRadius.circular(12),
                      border: Border.all(color: Colors.white.withOpacity(0.2)),
                    ),
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Container(
                          width: 28,
                          height: 28,
                          decoration: BoxDecoration(
                            color: Colors.white.withOpacity(0.9),
                            borderRadius: BorderRadius.circular(6),
                          ),
                          child: const Center(
                            child: Text(
                              '🅿',
                              style: TextStyle(fontSize: 16),
                            ),
                          ),
                        ),
                        const SizedBox(width: 8),
                        Text(
                          booking.bookingCode,
                          style: const TextStyle(
                            color: Colors.white,
                            fontSize: 13,
                            fontWeight: FontWeight.bold,
                            letterSpacing: 0.5,
                          ),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 18),
                  const Text(
                    'Yet to Park',
                    style: TextStyle(
                      color: Colors.white,
                      fontSize: 30,
                      fontWeight: FontWeight.bold,
                      height: 1.1,
                    ),
                  ),
                  const SizedBox(height: 6),
                  Text(
                    booking.parkingSpotName,
                    style: const TextStyle(color: Colors.white70, fontSize: 15),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    timeRange,
                    style: const TextStyle(
                      color: Color(0xFF00E5FF),
                      fontSize: 16,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  const SizedBox(height: 10),
                  Container(
                    padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 6),
                    decoration: BoxDecoration(
                      color: Colors.black.withOpacity(0.32),
                      borderRadius: BorderRadius.circular(20),
                      border: Border.all(
                        color: const Color(0xFF00E5FF).withOpacity(0.4),
                      ),
                    ),
                    child: const Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Icon(Icons.payments_rounded,
                            color: Color(0xFF00E5FF), size: 15),
                        SizedBox(width: 6),
                        Text(
                          'PAY ON PARKING GATE',
                          style: TextStyle(
                            color: Color(0xFF00E5FF),
                            fontSize: 11.5,
                            fontWeight: FontWeight.bold,
                            letterSpacing: 0.8,
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),

            // Ticket tear separator
            _buildTearLine(),

            // Bottom section
            Container(
              width: double.infinity,
              padding: const EdgeInsets.fromLTRB(20, 20, 20, 24),
              decoration: const BoxDecoration(
                gradient: LinearGradient(
                  begin: Alignment.topLeft,
                  end: Alignment.bottomRight,
                  colors: [Color(0xFF3D5260), Color(0xFF2A3D4A)],
                ),
              ),
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // Left info
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const Text(
                          'Booking Date:',
                          style: TextStyle(color: Colors.white70, fontSize: 12),
                        ),
                        Text(
                          _formatDate(booking.startTime),
                          style: const TextStyle(
                            color: Colors.white,
                            fontSize: 14,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                        const SizedBox(height: 10),
                        Text(
                          booking.parkingSpotAddress,
                          style: const TextStyle(
                              color: Colors.white70, fontSize: 11),
                        ),
                        const SizedBox(height: 4),
                        Text(
                          'Vehicle: ${booking.vehicleLicensePlate ?? "MH 12 AB 1234"}',
                          style: const TextStyle(
                            color: Colors.white60,
                            fontSize: 11,
                            letterSpacing: 0.5,
                          ),
                        ),
                        const SizedBox(height: 12),
                        Container(
                          margin: const EdgeInsets.symmetric(vertical: 6),
                          padding: const EdgeInsets.symmetric(
                              horizontal: 10, vertical: 6),
                          decoration: BoxDecoration(
                            color: const Color(0xFF00E5FF).withOpacity(0.12),
                            borderRadius: BorderRadius.circular(8),
                            border: Border.all(
                                color: const Color(0xFF00E5FF).withOpacity(0.3)),
                          ),
                          child: Row(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              const Icon(Icons.currency_rupee_rounded,
                                  color: Color(0xFF00E5FF), size: 14),
                              Text(
                                '${booking.totalAmount.toStringAsFixed(0)} • Pay at Gate',
                                style: const TextStyle(
                                  color: Colors.white,
                                  fontSize: 12,
                                  fontWeight: FontWeight.bold,
                                ),
                              ),
                            ],
                          ),
                        ),
                        const Text(
                          'Cash / UPI / FASTag at gate',
                          style: TextStyle(color: Colors.white54, fontSize: 10.5),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(width: 12),
                  // QR Code
                  Container(
                    padding: const EdgeInsets.all(8),
                    decoration: BoxDecoration(
                      color: Colors.white,
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: QrImageView(
                      data: booking.qrCodeData.isNotEmpty
                          ? booking.qrCodeData
                          : booking.bookingCode,
                      version: QrVersions.auto,
                      size: 100,
                      backgroundColor: Colors.white,
                      eyeStyle: const QrEyeStyle(
                        eyeShape: QrEyeShape.square,
                        color: Colors.black,
                      ),
                      dataModuleStyle: const QrDataModuleStyle(
                        dataModuleShape: QrDataModuleShape.square,
                        color: Colors.black,
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildTearLine() {
    return Container(
      height: 24,
      color: const Color(0xFF3D5260),
      child: Row(
        children: [
          // Left notch
          Container(
            width: 20,
            height: 24,
            decoration: const BoxDecoration(
              color: Color(0xFF161F25),
              borderRadius: BorderRadius.only(
                topRight: Radius.circular(12),
                bottomRight: Radius.circular(12),
              ),
            ),
          ),
          Expanded(
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceEvenly,
              children: List.generate(
                18,
                (i) => Container(
                  width: 6,
                  height: 2,
                  color: Colors.white.withOpacity(0.25),
                ),
              ),
            ),
          ),
          // Right notch
          Container(
            width: 20,
            height: 24,
            decoration: const BoxDecoration(
              color: Color(0xFF161F25),
              borderRadius: BorderRadius.only(
                topLeft: Radius.circular(12),
                bottomLeft: Radius.circular(12),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildActionButtons(BuildContext context, WidgetRef ref, Booking booking) {
    return Column(
      children: [
        // Primary Large Action: Get Directions
        SizedBox(
          width: double.infinity,
          height: 54,
          child: ElevatedButton.icon(
            style: ElevatedButton.styleFrom(
              backgroundColor: const Color(0xFF00E5FF),
              foregroundColor: Colors.black,
              elevation: 6,
              shadowColor: const Color(0xFF00E5FF).withOpacity(0.4),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(27),
              ),
            ),
            onPressed: () => _openDirections(context, ref, booking),
            icon: const Icon(Icons.navigation_rounded, size: 22, color: Colors.black),
            label: const Text(
              'Get Directions to Parking',
              style: TextStyle(
                fontSize: 16,
                fontWeight: FontWeight.bold,
                letterSpacing: 0.3,
              ),
            ),
          ),
        ),

        const SizedBox(height: 14),

        // Secondary Actions Row
        Row(
          children: [
            Expanded(
              child: _glassButton(
                label: 'View in Bookings',
                onTap: () => context.go('/bookings'),
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: _glassButton(
                label: 'Back to Home',
                shimmer: true,
                onTap: () => context.go('/home'),
              ),
            ),
          ],
        ),
      ],
    );
  }

  Future<void> _openDirections(
      BuildContext context, WidgetRef ref, Booking booking) async {
    // Find matching parking spot from loaded home spots or build one with known coords
    final homeState = ref.read(homeControllerProvider);
    ParkingSpot? targetSpot;
    try {
      targetSpot = homeState.spots.firstWhere(
        (s) =>
            s.id == booking.parkingSpotId ||
            s.name.trim().toLowerCase() == booking.parkingSpotName.trim().toLowerCase(),
      );
    } catch (_) {
      targetSpot = null;
    }

    if (targetSpot != null) {
      ref.read(selectedParkingSpotProvider.notifier).state = targetSpot;
    }

    // Launch In-App Live Google Maps-Style Moving Driver Navigation
    context.go('/map');
  }

  Widget _glassButton({
    required String label,
    bool shimmer = false,
    required VoidCallback onTap,
  }) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.symmetric(vertical: 14),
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
              color: Colors.black.withOpacity(0.35),
              blurRadius: 10,
              offset: const Offset(0, 4),
            ),
          ],
        ),
        child: Center(
          child: shimmer
              ? Shimmer.fromColors(
                  baseColor: Colors.white,
                  highlightColor: Colors.white.withOpacity(0.4),
                  period: const Duration(milliseconds: 2500),
                  child: Text(
                    label,
                    style: const TextStyle(
                      color: Colors.white,
                      fontSize: 13,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                )
              : Text(
                  label,
                  style: const TextStyle(
                    color: Colors.white,
                    fontSize: 13,
                    fontWeight: FontWeight.bold,
                  ),
                ),
        ),
      ),
    );
  }

  Widget _buildHelpText() {
    return Row(
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        const Text(
          'Need Help? Please ',
          style: TextStyle(color: Colors.white54, fontSize: 13),
        ),
        GestureDetector(
          onTap: () {},
          child: Shimmer.fromColors(
            baseColor: Colors.white,
            highlightColor: Colors.white.withOpacity(0.4),
            period: const Duration(milliseconds: 2500),
            child: const Text(
              'Connect Support',
              style: TextStyle(
                color: Color(0xFF00E5FF),
                fontSize: 13,
                fontWeight: FontWeight.bold,
              ),
            ),
          ),
        ),
        const Text(
          '.',
          style: TextStyle(color: Colors.white54, fontSize: 13),
        ),
      ],
    );
  }
}
