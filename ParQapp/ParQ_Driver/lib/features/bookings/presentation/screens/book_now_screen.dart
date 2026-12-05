import 'dart:math' as math;
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:font_awesome_flutter/font_awesome_flutter.dart';
import 'package:go_router/go_router.dart';
import 'package:shimmer/shimmer.dart';
import '../../../home/domain/models/parking_spot.dart';
import '../../../home/presentation/controllers/home_controller.dart';
import '../../../auth/presentation/controllers/auth_controller.dart';
import '../../domain/models/booking.dart';
import '../controllers/booking_controller.dart';

class BookNowScreen extends ConsumerStatefulWidget {
  const BookNowScreen({super.key});

  @override
  ConsumerState<BookNowScreen> createState() => _BookNowScreenState();
}

class _BookNowScreenState extends ConsumerState<BookNowScreen>
    with TickerProviderStateMixin {
  int _selectedDateIndex = 0;
  int _arrivalHour = 1;
  int _arrivalMinute = 30;
  bool _isAm = false; // PM default
  double _durationHours = 2.0;
  int _currentImageIndex = 0;

  late AnimationController _shimmerCtrl;

  final List<Map<String, dynamic>> _dates = [
    {'day': 'Today', 'date': 'Today', 'offsetDays': 0},
    {'day': 'Tomorrow', 'date': 'Tmrw', 'offsetDays': 1},
    {'day': 'Day After', 'date': '+2 Days', 'offsetDays': 2},
    {'day': 'Weekend', 'date': '+3 Days', 'offsetDays': 3},
  ];

  @override
  void initState() {
    super.initState();
    _shimmerCtrl = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 2000),
    )..repeat();

    // Default arrival time to now + 30 mins
    final now = DateTime.now().add(const Duration(minutes: 30));
    _arrivalHour = now.hour > 12 ? now.hour - 12 : (now.hour == 0 ? 12 : now.hour);
    _arrivalMinute = now.minute;
    _isAm = now.hour < 12;
  }

  @override
  void dispose() {
    _shimmerCtrl.dispose();
    super.dispose();
  }

  ParkingSpot _getSpot() {
    return ref.watch(selectedParkingSpotProvider) ??
        const ParkingSpot(
          id: 'spot-1',
          name: 'Rohan Anand Parking',
          address: 'Somatane Phata, Pune',
          latitude: 18.5626,
          longitude: 73.9168,
          hourlyRate: 50.0,
          totalSlots: 60,
          imageUrl: 'assets/Parking_1.jpeg',
          rating: 4.9,
          reviewsCount: 340,
          isCovered: true,
          hasEvCharging: true,
          distanceKm: 0.8,
          estimatedMinutes: 5,
        );
  }

  Future<void> _onConfirmBooking(ParkingSpot spot) async {
    final now = DateTime.now();
    final offset = _dates[_selectedDateIndex]['offsetDays'] as int;
    final selectedDate = DateTime(now.year, now.month, now.day + offset);

    int hour24 = _arrivalHour;
    if (_isAm && hour24 == 12) hour24 = 0;
    if (!_isAm && hour24 != 12) hour24 += 12;

    final arrivalTime = TimeOfDay(hour: hour24, minute: _arrivalMinute);

    final vehicles = ref.read(authControllerProvider).vehicles;
    final plate = vehicles.isNotEmpty
        ? vehicles.first.licensePlate
        : 'MH 12 AB 1234';

    final draft = BookingDraft(
      spotId: spot.id,
      spotName: spot.name,
      spotAddress: spot.address,
      hourlyRate: spot.hourlyRate ?? 50.0,
      selectedDate: selectedDate,
      arrivalTime: arrivalTime,
      durationHours: _durationHours,
      vehiclePlate: plate,
    );

    ref.read(currentBookingDraftProvider.notifier).state = draft;

    // Directly generate ticket with 'Pay on Parking Gate' (no in-app payment collection)
    final user = ref.read(authControllerProvider).user;
    final userId = user?.id ?? 'driver-1';

    final booking = await ref
        .read(bookingControllerProvider.notifier)
        .confirmBooking(
          paymentMethod: 'Pay on Parking Gate',
          userId: userId,
        );

    if (!mounted) return;

    if (booking != null) {
      context.push('/ticket');
    } else {
      context.push('/ticket');
    }
  }

  @override
  Widget build(BuildContext context) {
    final spot = _getSpot();
    final rate = spot.hourlyRate ?? 50.0;
    final totalPrice = rate * _durationHours;

    return Scaffold(
      backgroundColor: const Color(0xFF161F25),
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
                  child: Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 16),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        // Image + Parking Info in glassmorphic card
                        Container(
                          decoration: BoxDecoration(
                            borderRadius: BorderRadius.circular(24),
                            gradient: LinearGradient(
                              begin: Alignment.topLeft,
                              end: Alignment.bottomRight,
                              colors: [
                                const Color(0xFF2A3945).withOpacity(0.6),
                                const Color(0xFF1E2833).withOpacity(0.7),
                              ],
                            ),
                            border:
                                Border.all(color: Colors.white.withOpacity(0.06)),
                            boxShadow: [
                              BoxShadow(
                                color: Colors.black.withOpacity(0.2),
                                blurRadius: 16,
                                offset: const Offset(0, 6),
                              ),
                            ],
                          ),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              _buildImageCarousel(spot),
                              const SizedBox(height: 14),
                              _buildParkingInfo(spot),
                              const SizedBox(height: 14),
                            ],
                          ),
                        ),
                        const SizedBox(height: 20),
                        _buildDateSelector(),
                        const SizedBox(height: 20),
                        // Time & Duration
                        Container(
                          padding: const EdgeInsets.all(16),
                          decoration: BoxDecoration(
                            borderRadius: BorderRadius.circular(24),
                            gradient: LinearGradient(
                              begin: Alignment.topLeft,
                              end: Alignment.bottomRight,
                              colors: [
                                const Color(0xFF2A3945).withOpacity(0.5),
                                const Color(0xFF1E2833).withOpacity(0.6),
                              ],
                            ),
                            border:
                                Border.all(color: Colors.white.withOpacity(0.06)),
                            boxShadow: [
                              BoxShadow(
                                color: Colors.black.withOpacity(0.15),
                                blurRadius: 12,
                                offset: const Offset(0, 4),
                              ),
                            ],
                          ),
                          child: _buildTimeAndDuration(),
                        ),
                        const SizedBox(height: 100),
                      ],
                    ),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
      bottomSheet: _buildBottomBar(context, totalPrice, spot),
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
            'Book Parking Spot',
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

  Widget _buildImageCarousel(ParkingSpot spot) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(10, 10, 10, 0),
      child: Container(
        height: 200,
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(20),
          color: const Color(0xFF2A3945),
        ),
        clipBehavior: Clip.antiAlias,
        child: Stack(
          children: [
            Positioned.fill(
              child: spot.imageUrl != null && spot.imageUrl!.startsWith('assets/')
                  ? Image.asset(spot.imageUrl!, fit: BoxFit.cover)
                  : Image.asset('assets/Parking_1.jpeg', fit: BoxFit.cover),
            ),
            // Bookmark icon
            Positioned(
              top: 12,
              right: 12,
              child: GestureDetector(
                onTap: () {
                  ref
                      .read(homeControllerProvider.notifier)
                      .toggleBookmark(spot.id);
                  setState(() {});
                },
                child: Container(
                  padding: const EdgeInsets.all(8),
                  decoration: BoxDecoration(
                    color: Colors.black.withOpacity(0.4),
                    borderRadius: BorderRadius.circular(10),
                  ),
                  child: FaIcon(
                    spot.isSaved
                        ? FontAwesomeIcons.solidBookmark
                        : FontAwesomeIcons.bookmark,
                    color: spot.isSaved ? const Color(0xFF00E5FF) : Colors.white,
                    size: 16,
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildParkingInfo(ParkingSpot spot) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 14),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            spot.name,
            style: const TextStyle(
              color: Colors.white,
              fontSize: 18,
              fontWeight: FontWeight.bold,
            ),
          ),
          const SizedBox(height: 10),
          Row(
            children: [
              _infoRow(FontAwesomeIcons.building, 'A406, Block A', 12),
              const Spacer(),
              _infoRow(Icons.location_on, spot.address, 14),
            ],
          ),
          const SizedBox(height: 8),
          Row(
            children: [
              _infoRow(Icons.roofing_rounded, 'Type: ', 14),
              Text(
                spot.isCovered ? 'Covered' : 'Open Air',
                style: const TextStyle(
                  color: Colors.white,
                  fontSize: 12,
                  fontWeight: FontWeight.bold,
                ),
              ),
              const Spacer(),
              _infoRow(FontAwesomeIcons.indianRupeeSign,
                  '${(spot.hourlyRate ?? 0.0).toStringAsFixed(2)} /hr', 12),
            ],
          ),
          const SizedBox(height: 8),
          Row(
            children: [
              _infoRow(Icons.access_time,
                  '${spot.estimatedMinutes} min away', 14),
              const Spacer(),
              Row(
                children: [
                  const Icon(Icons.star, color: Color(0xFFFFD700), size: 14),
                  const SizedBox(width: 4),
                  Text(
                    '${spot.rating} (${spot.reviewsCount} reviews)',
                    style: TextStyle(
                        color: Colors.white.withOpacity(0.8), fontSize: 12),
                  ),
                ],
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _infoRow(IconData icon, String text, double iconSize) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Icon(icon, color: Colors.white70, size: iconSize),
        const SizedBox(width: 5),
        Text(text, style: const TextStyle(color: Colors.white, fontSize: 12)),
      ],
    );
  }

  Widget _buildDateSelector() {
    return SizedBox(
      height: 72,
      child: ListView.builder(
        scrollDirection: Axis.horizontal,
        padding: const EdgeInsets.symmetric(horizontal: 16),
        itemCount: _dates.length,
        itemBuilder: (context, i) {
          final selected = i == _selectedDateIndex;
          return GestureDetector(
            onTap: () => setState(() => _selectedDateIndex = i),
            child: AnimatedContainer(
              duration: const Duration(milliseconds: 200),
              margin: const EdgeInsets.only(right: 10),
              padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 10),
              decoration: BoxDecoration(
                gradient: selected
                    ? const LinearGradient(
                        begin: Alignment.topLeft,
                        end: Alignment.bottomRight,
                        colors: [Color(0xFF3D5060), Color(0xFF253340)],
                      )
                    : null,
                color: selected ? null : Colors.white.withOpacity(0.05),
                borderRadius: BorderRadius.circular(20),
                border: Border.all(
                  color: selected
                      ? const Color(0xFF00E5FF).withOpacity(0.5)
                      : Colors.white.withOpacity(0.07),
                ),
                boxShadow: selected
                    ? [
                        BoxShadow(
                            color: Colors.black.withOpacity(0.3),
                            blurRadius: 10)
                      ]
                    : null,
              ),
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Text(
                    _dates[i]['day'] as String,
                    style: TextStyle(
                      color: selected ? Colors.white : Colors.white54,
                      fontSize: 11,
                      fontWeight: FontWeight.w500,
                    ),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    _dates[i]['date'] as String,
                    style: TextStyle(
                      color: selected ? const Color(0xFF00E5FF) : Colors.white38,
                      fontSize: 13,
                      fontWeight:
                          selected ? FontWeight.bold : FontWeight.normal,
                    ),
                  ),
                ],
              ),
            ),
          );
        },
      ),
    );
  }

  Widget _buildTimeAndDuration() {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        // Arriving Time scroll picker
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Text(
                'Arriving Time',
                style: TextStyle(
                  color: Colors.white,
                  fontSize: 15,
                  fontWeight: FontWeight.w600,
                ),
              ),
              const SizedBox(height: 14),
              SizedBox(
                height: 140,
                child: Row(
                  children: [
                    // Hours
                    Expanded(
                      child: _buildScrollColumn(
                        values: List.generate(
                            12, (i) => (i + 1).toString().padLeft(2, '0')),
                        selectedIndex: _arrivalHour - 1,
                        onChanged: (i) => setState(() => _arrivalHour = i + 1),
                        large: true,
                      ),
                    ),
                    // Minutes
                    Expanded(
                      child: _buildScrollColumn(
                        values: List.generate(
                            60, (i) => i.toString().padLeft(2, '0')),
                        selectedIndex: _arrivalMinute,
                        onChanged: (i) => setState(() => _arrivalMinute = i),
                        large: false,
                      ),
                    ),
                    // AM/PM
                    Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        _amPmButton('AM', _isAm),
                        const SizedBox(height: 8),
                        _amPmButton('PM', !_isAm),
                      ],
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
        const SizedBox(width: 20),
        // Duration Dial
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Text(
                'Duration (Hours)',
                style: TextStyle(
                  color: Colors.white,
                  fontSize: 15,
                  fontWeight: FontWeight.w600,
                ),
              ),
              const SizedBox(height: 14),
              _buildDurationDial(),
            ],
          ),
        ),
      ],
    );
  }

  Widget _buildScrollColumn({
    required List<String> values,
    required int selectedIndex,
    required ValueChanged<int> onChanged,
    required bool large,
  }) {
    return ListWheelScrollView.useDelegate(
      itemExtent: 40,
      perspective: 0.005,
      physics: const FixedExtentScrollPhysics(),
      controller: FixedExtentScrollController(
          initialItem: selectedIndex.clamp(0, values.length - 1)),
      onSelectedItemChanged: onChanged,
      childDelegate: ListWheelChildBuilderDelegate(
        childCount: values.length,
        builder: (context, i) {
          final isSelected = i == selectedIndex;
          return Center(
            child: Text(
              values[i],
              style: TextStyle(
                color: isSelected ? Colors.white : Colors.white24,
                fontSize: isSelected ? (large ? 24 : 20) : (large ? 18 : 15),
                fontWeight: isSelected ? FontWeight.bold : FontWeight.normal,
              ),
            ),
          );
        },
      ),
    );
  }

  Widget _amPmButton(String label, bool isSelected) {
    return GestureDetector(
      onTap: () => setState(() => _isAm = label == 'AM'),
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 200),
        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
        decoration: BoxDecoration(
          color: isSelected
              ? const Color(0xFF00E5FF).withOpacity(0.2)
              : Colors.white.withOpacity(0.05),
          borderRadius: BorderRadius.circular(8),
          border: Border.all(
            color: isSelected
                ? const Color(0xFF00E5FF)
                : Colors.white.withOpacity(0.1),
          ),
        ),
        child: Text(
          label,
          style: TextStyle(
            color: isSelected ? const Color(0xFF00E5FF) : Colors.white54,
            fontSize: 12,
            fontWeight: isSelected ? FontWeight.bold : FontWeight.normal,
          ),
        ),
      ),
    );
  }

  Widget _buildDurationDial() {
    return Center(
      child: Column(
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              IconButton(
                icon: const Icon(Icons.remove_circle_outline,
                    color: Colors.white70),
                onPressed: _durationHours > 0.5
                    ? () => setState(() => _durationHours -= 0.5)
                    : null,
              ),
              Container(
                padding:
                    const EdgeInsets.symmetric(horizontal: 14, vertical: 6),
                decoration: BoxDecoration(
                  color: Colors.white.withOpacity(0.08),
                  borderRadius: BorderRadius.circular(12),
                  border: Border.all(color: Colors.white12),
                ),
                child: Text(
                  '${_durationHours.toStringAsFixed(1)} hrs',
                  style: const TextStyle(
                    color: Colors.white,
                    fontWeight: FontWeight.bold,
                    fontSize: 16,
                  ),
                ),
              ),
              IconButton(
                icon: const Icon(Icons.add_circle_outline,
                    color: Colors.white70),
                onPressed: _durationHours < 12.0
                    ? () => setState(() => _durationHours += 0.5)
                    : null,
              ),
            ],
          ),
          const SizedBox(height: 6),
          Text(
            '₹ ${(50.0 * _durationHours).toStringAsFixed(0)} estimated',
            style: const TextStyle(color: Colors.white54, fontSize: 11),
          ),
        ],
      ),
    );
  }

  Widget _buildBottomBar(
      BuildContext context, double totalPrice, ParkingSpot spot) {
    return Container(
      padding: const EdgeInsets.fromLTRB(16, 14, 16, 28),
      decoration: BoxDecoration(
        gradient: const LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          colors: [Color(0xFF1E2830), Color(0xFF131A1E)],
        ),
        border: Border(top: BorderSide(color: Colors.white.withOpacity(0.06))),
      ),
      child: Row(
        children: [
          // Price chip showing Pay at Gate
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
            decoration: BoxDecoration(
              color: const Color(0xFF2A3845),
              borderRadius: BorderRadius.circular(16),
              border: Border.all(color: Colors.white.withOpacity(0.1)),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisSize: MainAxisSize.min,
              children: [
                const Text(
                  'Pay at Gate',
                  style: TextStyle(color: Colors.white60, fontSize: 10.5),
                ),
                Text(
                  '₹ ${totalPrice.toStringAsFixed(0)}',
                  style: const TextStyle(
                    color: Color(0xFF00E5FF),
                    fontSize: 16,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(width: 12),
          // Single Direct Action: Confirm & Get Ticket
          Expanded(
            child: GestureDetector(
              onTap: () => _onConfirmBooking(spot),
              child: Container(
                padding: const EdgeInsets.symmetric(vertical: 14),
                decoration: BoxDecoration(
                  gradient: const LinearGradient(
                    colors: [Color(0xFF00E5FF), Color(0xFF00B0FF)],
                  ),
                  borderRadius: BorderRadius.circular(20),
                  boxShadow: [
                    BoxShadow(
                      color: const Color(0xFF00E5FF).withOpacity(0.35),
                      blurRadius: 12,
                      offset: const Offset(0, 4),
                    ),
                  ],
                ),
                child: const Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Icon(Icons.confirmation_num_rounded,
                        color: Colors.black, size: 20),
                    SizedBox(width: 8),
                    Text(
                      'Confirm & Get Ticket',
                      style: TextStyle(
                        color: Colors.black,
                        fontSize: 15,
                        fontWeight: FontWeight.bold,
                        letterSpacing: 0.2,
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}
