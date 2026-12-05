import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:font_awesome_flutter/font_awesome_flutter.dart';
import 'package:go_router/go_router.dart';
import 'package:shimmer/shimmer.dart';
import '../../../notifications/presentation/controllers/notification_controller.dart';
import '../../domain/models/parking_spot.dart';
import '../controllers/home_controller.dart';

class HomeScreen extends ConsumerStatefulWidget {
  const HomeScreen({super.key});

  @override
  ConsumerState<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends ConsumerState<HomeScreen> {
  final TextEditingController _searchController = TextEditingController();

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  void _showFilterModal() {
    final currentFilter = ref.read(homeControllerProvider).selectedFilter;

    showModalBottomSheet(
      context: context,
      backgroundColor: const Color(0xFF212C33),
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(30)),
      ),
      builder: (ctx) {
        return StatefulBuilder(
          builder: (context, setModalState) {
            return Padding(
              padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 20),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Center(
                    child: Container(
                      width: 40,
                      height: 4,
                      decoration: BoxDecoration(
                        color: Colors.white24,
                        borderRadius: BorderRadius.circular(2),
                      ),
                    ),
                  ),
                  const SizedBox(height: 18),
                  const Text(
                    'Filter Parking Spots',
                    style: TextStyle(
                      color: Colors.white,
                      fontSize: 18,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  const SizedBox(height: 15),
                  _buildFilterOption(
                    title: 'All Spots',
                    filter: ParkingFilter.all,
                    current: currentFilter,
                    icon: Icons.local_parking,
                  ),
                  _buildFilterOption(
                    title: 'Car Parking (Cars & SUVs)',
                    filter: ParkingFilter.car,
                    current: currentFilter,
                    icon: Icons.directions_car_rounded,
                  ),
                  _buildFilterOption(
                    title: 'Two-Wheelers (Bikes & Scooters)',
                    filter: ParkingFilter.twoWheeler,
                    current: currentFilter,
                    icon: Icons.two_wheeler_rounded,
                  ),
                  _buildFilterOption(
                    title: 'Covered Parking Only',
                    filter: ParkingFilter.covered,
                    current: currentFilter,
                    icon: Icons.roofing_rounded,
                  ),
                  _buildFilterOption(
                    title: 'EV Charging Enabled',
                    filter: ParkingFilter.evCharging,
                    current: currentFilter,
                    icon: Icons.electric_car,
                  ),
                  const SizedBox(height: 20),
                ],
              ),
            );
          },
        );
      },
    );
  }

  Widget _buildFilterOption({
    required String title,
    required ParkingFilter filter,
    required ParkingFilter current,
    required IconData icon,
  }) {
    final isSelected = filter == current;
    return InkWell(
      onTap: () {
        ref.read(homeControllerProvider.notifier).setFilter(filter);
        Navigator.pop(context);
      },
      borderRadius: BorderRadius.circular(15),
      child: Container(
        padding: const EdgeInsets.symmetric(vertical: 12, horizontal: 14),
        margin: const EdgeInsets.only(bottom: 8),
        decoration: BoxDecoration(
          color: isSelected
              ? const Color(0xFF00E5FF).withOpacity(0.15)
              : Colors.white.withOpacity(0.04),
          borderRadius: BorderRadius.circular(15),
          border: Border.all(
            color: isSelected
                ? const Color(0xFF00E5FF)
                : Colors.white.withOpacity(0.08),
          ),
        ),
        child: Row(
          children: [
            Icon(
              icon,
              color: isSelected ? const Color(0xFF00E5FF) : Colors.white70,
              size: 20,
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Text(
                title,
                style: TextStyle(
                  color: isSelected ? Colors.white : Colors.white70,
                  fontWeight: isSelected ? FontWeight.bold : FontWeight.normal,
                ),
              ),
            ),
            if (isSelected)
              const Icon(Icons.check, color: Color(0xFF00E5FF), size: 20),
          ],
        ),
      ),
    );
  }

  void _showLocationDialog() {
    final locationController = TextEditingController(
      text: ref.read(homeControllerProvider).userLocation,
    );

    final presets = [
      {'name': 'Somatane Phata, Pune', 'lat': 18.5626, 'lng': 73.9168},
      {'name': 'Hinjewadi Phase 1, Pune', 'lat': 18.5913, 'lng': 73.7389},
      {'name': 'Dange Chowk, Wakad', 'lat': 18.6012, 'lng': 73.7635},
      {'name': 'Shivaji Nagar, Pune', 'lat': 18.5314, 'lng': 73.8446},
      {'name': 'Viman Nagar, Pune', 'lat': 18.5619, 'lng': 73.9171},
    ];

    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        backgroundColor: const Color(0xFF212C33),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
        title: const Text(
          'Select Location',
          style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold),
        ),
        content: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Live GPS option
              InkWell(
                onTap: () {
                  ref.read(homeControllerProvider.notifier).refreshLocation();
                  Navigator.pop(ctx);
                },
                borderRadius: BorderRadius.circular(10),
                child: Container(
                  padding:
                      const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
                  decoration: BoxDecoration(
                    color: const Color(0xFF00E5FF).withOpacity(0.12),
                    borderRadius: BorderRadius.circular(10),
                    border: Border.all(
                        color: const Color(0xFF00E5FF).withOpacity(0.3)),
                  ),
                  child: const Row(
                    children: [
                      Icon(Icons.my_location,
                          color: Color(0xFF00E5FF), size: 18),
                      SizedBox(width: 10),
                      Text(
                        'Use Current GPS Location',
                        style: TextStyle(
                            color: Color(0xFF00E5FF),
                            fontWeight: FontWeight.bold,
                            fontSize: 13),
                      ),
                    ],
                  ),
                ),
              ),
              const SizedBox(height: 15),
              const Text(
                'Quick Presets (Test Proximity Sorting):',
                style: TextStyle(
                    color: Colors.white70,
                    fontSize: 12,
                    fontWeight: FontWeight.w600),
              ),
              const SizedBox(height: 8),
              Wrap(
                spacing: 8,
                runSpacing: 8,
                children: presets.map((p) {
                  return ActionChip(
                    backgroundColor: const Color(0xFF2E3D48),
                    side: BorderSide.none,
                    avatar: const Icon(Icons.place,
                        color: Colors.white70, size: 14),
                    label: Text(
                      (p['name'] as String).split(',').first,
                      style: const TextStyle(color: Colors.white, fontSize: 12),
                    ),
                    onPressed: () {
                      ref.read(homeControllerProvider.notifier).setLocation(
                            p['name'] as String,
                            latitude: p['lat'] as double,
                            longitude: p['lng'] as double,
                          );
                      Navigator.pop(ctx);
                    },
                  );
                }).toList(),
              ),
              const SizedBox(height: 15),
              const Text(
                'Or Type Custom Location:',
                style: TextStyle(color: Colors.white70, fontSize: 12),
              ),
              const SizedBox(height: 8),
              TextField(
                controller: locationController,
                style: const TextStyle(color: Colors.white, fontSize: 13),
                decoration: InputDecoration(
                  hintText: 'Enter area or city',
                  hintStyle: const TextStyle(color: Colors.white38),
                  filled: true,
                  fillColor: Colors.white.withOpacity(0.08),
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(10),
                    borderSide: BorderSide.none,
                  ),
                  prefixIcon: const Icon(Icons.location_on,
                      color: Colors.white70, size: 18),
                ),
              ),
            ],
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx),
            child: const Text('Cancel', style: TextStyle(color: Colors.white54)),
          ),
          ElevatedButton(
            style: ElevatedButton.styleFrom(
              backgroundColor: const Color(0xFF00E5FF),
              shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(10)),
            ),
            onPressed: () {
              final newLoc = locationController.text.trim();
              if (newLoc.isNotEmpty) {
                ref.read(homeControllerProvider.notifier).setLocation(newLoc);
              }
              Navigator.pop(ctx);
            },
            child: const Text(
              'Set Location',
              style:
                  TextStyle(color: Colors.black, fontWeight: FontWeight.bold),
            ),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final homeState = ref.watch(homeControllerProvider);

    return Scaffold(
      extendBody: true,
      backgroundColor: const Color(0xFF161F25),
      body: Container(
        decoration: const BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
            colors: [
              Color(0xFF212E36),
              Color(0xFF131A1E),
            ],
          ),
        ),
        child: SafeArea(
          bottom: false,
          child: Stack(
            children: [
              RefreshIndicator(
                color: const Color(0xFF00E5FF),
                backgroundColor: const Color(0xFF212C33),
                onRefresh: () =>
                    ref.read(homeControllerProvider.notifier).refreshLocation(),
                child: SingleChildScrollView(
                  physics: const AlwaysScrollableScrollPhysics(
                      parent: BouncingScrollPhysics()),
                  padding: const EdgeInsets.symmetric(horizontal: 10.0),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const SizedBox(height: 10),
                      // Header Card
                      _buildHeaderCard(homeState),
                      const SizedBox(height: 16),

                      // Quick Services (My Bookings, Gate Scanner, Host a Spot)
                      _buildQuickActionsRow(),
                      const SizedBox(height: 20),

                      // Nearby / Search Section Header
                      Padding(
                        padding: const EdgeInsets.symmetric(horizontal: 8.0),
                        child: Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            Expanded(
                              child: RichText(
                                text: TextSpan(
                                  style: const TextStyle(
                                      color: Colors.white, fontSize: 16),
                                  children: [
                                    if (homeState.searchQuery.isNotEmpty) ...[
                                      const TextSpan(text: 'Results for '),
                                      TextSpan(
                                        text: '"${homeState.searchQuery}"',
                                        style: const TextStyle(
                                          fontWeight: FontWeight.bold,
                                          color: Color(0xFF00E5FF),
                                        ),
                                      ),
                                    ] else ...[
                                      const TextSpan(text: 'Nearby '),
                                      const TextSpan(
                                        text: 'ParQ',
                                        style: TextStyle(
                                            fontWeight: FontWeight.bold),
                                      ),
                                      const TextSpan(text: ' Parking'),
                                      TextSpan(
                                        text:
                                            ' (< ${homeState.maxRadiusKm?.toInt() ?? 15} km)',
                                        style: TextStyle(
                                          fontSize: 12,
                                          color: Colors.white.withOpacity(0.55),
                                          fontWeight: FontWeight.normal,
                                        ),
                                      ),
                                    ],
                                  ],
                                ),
                              ),
                            ),
                            Text(
                              '${homeState.spots.length} ${homeState.spots.length == 1 ? "Place" : "Places"}',
                              style: const TextStyle(
                                  color: Colors.white70,
                                  fontSize: 13,
                                  fontWeight: FontWeight.w500),
                            ),
                          ],
                        ),
                      ),
                      const SizedBox(height: 14),

                      // Horizontal Parking List / Loading / Empty
                      if (homeState.isLoading)
                        _buildShimmerLoading()
                      else if (homeState.spots.isEmpty)
                        _buildEmptyState()
                      else
                        SizedBox(
                          height: 360,
                          child: ListView.builder(
                            scrollDirection: Axis.horizontal,
                            physics: const BouncingScrollPhysics(),
                            itemCount: homeState.spots.length,
                            itemBuilder: (context, index) {
                              final spot = homeState.spots[index];
                              return Padding(
                                padding:
                                    const EdgeInsets.only(right: 15, left: 8.0),
                                child: SizedBox(
                                  width: 320,
                                  child: _buildParkingCard(spot),
                                ),
                              );
                            },
                          ),
                        ),

                      const SizedBox(height: 120),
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

  Widget _buildQuickActionsRow() {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 4),
      child: Row(
        children: [
          _buildQuickActionItem(
            icon: Icons.confirmation_number_outlined,
            label: 'My Bookings',
            color: const Color(0xFF00E5FF),
            onTap: () => context.push('/bookings'),
          ),
          const SizedBox(width: 10),
          _buildQuickActionItem(
            icon: Icons.qr_code_scanner_rounded,
            label: 'Gate Scanner',
            color: const Color(0xFF10B981),
            onTap: () => context.push('/qr-scan'),
          ),
          const SizedBox(width: 10),
          _buildQuickActionItem(
            icon: Icons.add_business_rounded,
            label: 'Host a Spot',
            color: const Color(0xFFF59E0B),
            onTap: () => context.push('/host-listing'),
          ),
        ],
      ),
    );
  }

  Widget _buildQuickActionItem({
    required IconData icon,
    required String label,
    required Color color,
    required VoidCallback onTap,
  }) {
    return Expanded(
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(16),
        child: Container(
          padding: const EdgeInsets.symmetric(vertical: 12, horizontal: 8),
          decoration: BoxDecoration(
            color: Colors.white.withOpacity(0.04),
            borderRadius: BorderRadius.circular(16),
            border: Border.all(color: Colors.white.withOpacity(0.08)),
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Container(
                padding: const EdgeInsets.all(8),
                decoration: BoxDecoration(
                  color: color.withOpacity(0.15),
                  shape: BoxShape.circle,
                ),
                child: Icon(icon, color: color, size: 18),
              ),
              const SizedBox(height: 6),
              Text(
                label,
                style: const TextStyle(
                  color: Colors.white,
                  fontSize: 11.5,
                  fontWeight: FontWeight.w600,
                ),
                textAlign: TextAlign.center,
                overflow: TextOverflow.ellipsis,
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildHeaderCard(HomeState state) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(22),
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(40),
        border: Border.all(color: Colors.white.withOpacity(0.04)),
        gradient: const LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [
            Color(0xFF4B5A65),
            Color(0xFF2C3943),
          ],
        ),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.2),
            blurRadius: 15,
            offset: const Offset(0, 10),
          )
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Expanded(
                child: GestureDetector(
                  onTap: _showLocationDialog,
                  behavior: HitTestBehavior.opaque,
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Text(
                        'Location',
                        style: TextStyle(
                          color: Colors.white,
                          fontSize: 14,
                          fontWeight: FontWeight.w500,
                        ),
                      ),
                      const SizedBox(height: 6),
                      Row(
                        children: [
                          const Icon(Icons.location_on,
                              color: Color(0xFF00E5FF), size: 22),
                          const SizedBox(width: 6),
                          Flexible(
                            child: Text(
                              state.userLocation,
                              style: const TextStyle(
                                color: Colors.white,
                                fontSize: 18,
                                fontWeight: FontWeight.w600,
                              ),
                              overflow: TextOverflow.ellipsis,
                            ),
                          ),
                          const SizedBox(width: 4),
                          const Icon(Icons.keyboard_arrow_down,
                              color: Colors.white, size: 20),
                        ],
                      ),
                      const SizedBox(height: 3),
                      Text(
                        state.weatherNotice,
                        style: TextStyle(
                          color: Colors.white.withOpacity(0.8),
                          fontSize: 11,
                          fontWeight: FontWeight.w400,
                        ),
                      ),
                    ],
                  ),
                ),
              ),
              const SizedBox(width: 10),
              // Notification Icon with dynamic badge
              GestureDetector(
                onTap: () => context.go('/notifications'),
                child: Container(
                  height: 48,
                  width: 48,
                  decoration: BoxDecoration(
                    borderRadius: BorderRadius.circular(15),
                    color: const Color(0xFF5D6B75),
                    boxShadow: [
                      BoxShadow(
                        color: Colors.black.withOpacity(0.15),
                        blurRadius: 10,
                        offset: const Offset(0, 5),
                      ),
                    ],
                  ),
                  child: Stack(
                    alignment: Alignment.center,
                    children: [
                      const Icon(Icons.notifications, color: Colors.white, size: 24),
                      if (ref.watch(notificationControllerProvider).unreadCount > 0)
                        Positioned(
                          right: 8,
                          top: 8,
                          child: Container(
                            height: 14,
                            width: 14,
                            decoration: const BoxDecoration(
                              color: Color(0xFF00E5FF),
                              shape: BoxShape.circle,
                            ),
                            child: Center(
                              child: Text(
                                '${ref.watch(notificationControllerProvider).unreadCount}',
                                style: const TextStyle(
                                  color: Colors.black,
                                  fontSize: 8,
                                  fontWeight: FontWeight.bold,
                                ),
                              ),
                            ),
                          ),
                        ),
                    ],
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 25),

          // Search + Filter Row
          Row(
            children: [
              Expanded(
                child: Container(
                  height: 50,
                  decoration: BoxDecoration(
                    color: const Color(0xFF586771),
                    borderRadius: BorderRadius.circular(25),
                    boxShadow: [
                      BoxShadow(
                        color: Colors.black.withOpacity(0.15),
                        blurRadius: 5,
                        offset: const Offset(0, 3),
                      )
                    ],
                  ),
                  child: TextField(
                    controller: _searchController,
                    onChanged: (val) {
                      ref
                          .read(homeControllerProvider.notifier)
                          .onSearchChanged(val);
                    },
                    style: const TextStyle(color: Colors.white, fontSize: 16),
                    decoration: InputDecoration(
                      hintText: 'Find Parking',
                      hintStyle: TextStyle(
                        color: Colors.white.withOpacity(0.8),
                        fontSize: 15,
                      ),
                      prefixIcon: const Icon(Icons.search,
                          color: Colors.white, size: 22),
                      suffixIcon: _searchController.text.isNotEmpty
                          ? IconButton(
                              icon: const Icon(Icons.clear,
                                  color: Colors.white70, size: 18),
                              onPressed: () {
                                _searchController.clear();
                                ref
                                    .read(homeControllerProvider.notifier)
                                    .onSearchChanged('');
                              },
                            )
                          : const Icon(Icons.mic,
                              color: Colors.white, size: 22),
                      border: InputBorder.none,
                      contentPadding:
                          const EdgeInsets.symmetric(vertical: 14),
                    ),
                  ),
                ),
              ),
              const SizedBox(width: 12),
              // Filter Button
              GestureDetector(
                onTap: _showFilterModal,
                child: Container(
                  height: 50,
                  width: 50,
                  decoration: BoxDecoration(
                    borderRadius: BorderRadius.circular(15),
                    color: state.selectedFilter != ParkingFilter.all
                        ? const Color(0xFF00E5FF).withOpacity(0.3)
                        : const Color(0xFF4C5B65),
                    border: state.selectedFilter != ParkingFilter.all
                        ? Border.all(color: const Color(0xFF00E5FF), width: 1.5)
                        : null,
                    boxShadow: [
                      BoxShadow(
                        color: Colors.black.withOpacity(0.2),
                        blurRadius: 5,
                        offset: const Offset(0, 3),
                      ),
                    ],
                  ),
                  child: Center(
                    child: Icon(
                      Icons.tune,
                      color: state.selectedFilter != ParkingFilter.all
                          ? const Color(0xFF00E5FF)
                          : Colors.white,
                      size: 24,
                    ),
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 16),

          // Vehicle Type Toggle (All, Car Parking, Bike Parking)
          _buildVehicleToggle(state),
        ],
      ),
    );
  }

  Widget _buildVehicleToggle(HomeState state) {
    return Container(
      height: 44,
      padding: const EdgeInsets.all(4),
      decoration: BoxDecoration(
        color: const Color(0xFF1E2830).withOpacity(0.85),
        borderRadius: BorderRadius.circular(22),
        border: Border.all(color: Colors.white.withOpacity(0.08)),
      ),
      child: Row(
        children: [
          _buildToggleOption(
            label: 'All',
            icon: Icons.grid_view_rounded,
            isSelected: state.selectedFilter != ParkingFilter.car &&
                state.selectedFilter != ParkingFilter.twoWheeler,
            onTap: () {
              ref
                  .read(homeControllerProvider.notifier)
                  .setFilter(ParkingFilter.all);
            },
          ),
          const SizedBox(width: 4),
          _buildToggleOption(
            label: 'Car Parking',
            icon: Icons.directions_car_rounded,
            isSelected: state.selectedFilter == ParkingFilter.car,
            onTap: () {
              if (state.selectedFilter == ParkingFilter.car) {
                ref
                    .read(homeControllerProvider.notifier)
                    .setFilter(ParkingFilter.all);
              } else {
                ref
                    .read(homeControllerProvider.notifier)
                    .setFilter(ParkingFilter.car);
              }
            },
          ),
          const SizedBox(width: 4),
          _buildToggleOption(
            label: 'Bike Parking',
            icon: Icons.two_wheeler_rounded,
            isSelected: state.selectedFilter == ParkingFilter.twoWheeler,
            onTap: () {
              if (state.selectedFilter == ParkingFilter.twoWheeler) {
                ref
                    .read(homeControllerProvider.notifier)
                    .setFilter(ParkingFilter.all);
              } else {
                ref
                    .read(homeControllerProvider.notifier)
                    .setFilter(ParkingFilter.twoWheeler);
              }
            },
          ),
        ],
      ),
    );
  }

  Widget _buildToggleOption({
    required String label,
    required IconData icon,
    required bool isSelected,
    required VoidCallback onTap,
  }) {
    return Expanded(
      child: GestureDetector(
        onTap: onTap,
        behavior: HitTestBehavior.opaque,
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 200),
          curve: Curves.easeInOut,
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(18),
            gradient: isSelected
                ? const LinearGradient(
                    colors: [Color(0xFF00E5FF), Color(0xFF00B0FF)],
                    begin: Alignment.topLeft,
                    end: Alignment.bottomRight,
                  )
                : null,
            color: isSelected ? null : Colors.transparent,
            boxShadow: isSelected
                ? [
                    BoxShadow(
                      color: const Color(0xFF00E5FF).withOpacity(0.35),
                      blurRadius: 8,
                      offset: const Offset(0, 2),
                    ),
                  ]
                : null,
          ),
          child: Center(
            child: Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Icon(
                  icon,
                  size: 16,
                  color: isSelected ? Colors.black : Colors.white70,
                ),
                const SizedBox(width: 5),
                Flexible(
                  child: Text(
                    label,
                    style: TextStyle(
                      color: isSelected ? Colors.black : Colors.white70,
                      fontSize: 12,
                      fontWeight:
                          isSelected ? FontWeight.bold : FontWeight.w500,
                    ),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildParkingCard(ParkingSpot spot) {
    return GestureDetector(
      onTap: () {
        ref.read(selectedParkingSpotProvider.notifier).state = spot;
        context.push('/parking-details');
      },
      child: Container(
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(30),
          border: Border.all(color: Colors.white.withOpacity(0.04)),
          gradient: const LinearGradient(
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
            colors: [
              Color(0xFF384955),
              Color(0xFF26333C),
            ],
          ),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withOpacity(0.2),
              blurRadius: 15,
              offset: const Offset(0, 8),
            ),
          ],
        ),
        child: Stack(
          children: [
            Padding(
              padding: const EdgeInsets.all(12.0),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  // 1. Image Container
                  Container(
                    height: 140,
                    width: double.infinity,
                    decoration: BoxDecoration(
                      borderRadius: BorderRadius.circular(20),
                      boxShadow: [
                        BoxShadow(
                          color: Colors.black.withOpacity(0.2),
                          blurRadius: 5,
                          offset: const Offset(0, 5),
                        ),
                      ],
                    ),
                    clipBehavior: Clip.antiAlias,
                    child: spot.imageUrl != null && spot.imageUrl!.startsWith('http')
                        ? Image.network(
                            spot.imageUrl!,
                            fit: BoxFit.cover,
                            errorBuilder: (context, error, stackTrace) =>
                                Image.asset('assets/Parking_1.jpeg', fit: BoxFit.cover),
                          )
                        : spot.imageUrl != null && spot.imageUrl!.startsWith('assets/')
                            ? Image.asset(spot.imageUrl!, fit: BoxFit.cover)
                            : Image.asset('assets/Parking_1.jpeg', fit: BoxFit.cover),
                  ),

                  const SizedBox(height: 12),

                  // 2. Information Container
                  Container(
                    padding: const EdgeInsets.all(14),
                    decoration: BoxDecoration(
                      borderRadius: BorderRadius.circular(22),
                      gradient: const LinearGradient(
                        begin: Alignment.topLeft,
                        end: Alignment.bottomRight,
                        colors: [
                          Color(0xFF2E3D48),
                          Color(0xFF212D35),
                        ],
                      ),
                      border: Border.all(color: Colors.white.withOpacity(0.05)),
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            Expanded(
                              child: Text(
                                spot.name,
                                style: const TextStyle(
                                  color: Colors.white,
                                  fontSize: 16,
                                  fontWeight: FontWeight.bold,
                                ),
                                overflow: TextOverflow.ellipsis,
                              ),
                            ),
                            Container(
                              padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                              decoration: BoxDecoration(
                                color: const Color(0xFF00E5FF).withOpacity(0.12),
                                borderRadius: BorderRadius.circular(8),
                                border: Border.all(color: const Color(0xFF00E5FF).withOpacity(0.3)),
                              ),
                              child: Row(
                                mainAxisSize: MainAxisSize.min,
                                children: [
                                  const Icon(Icons.navigation_rounded,
                                      color: Color(0xFF00E5FF), size: 12),
                                  const SizedBox(width: 4),
                                  Text(
                                    '${spot.distanceKm.toStringAsFixed(1)} km • ${spot.estimatedMinutes}m',
                                    style: const TextStyle(
                                      color: Color(0xFF00E5FF),
                                      fontSize: 12,
                                      fontWeight: FontWeight.bold,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 4),
                        Row(
                          children: [
                            const Icon(Icons.location_on,
                                color: Colors.white70, size: 14),
                            const SizedBox(width: 4),
                            Expanded(
                              child: Text(
                                spot.address,
                                style: const TextStyle(
                                    color: Colors.white70, fontSize: 11),
                                overflow: TextOverflow.ellipsis,
                              ),
                            ),
                            Container(
                              padding: const EdgeInsets.symmetric(
                                  horizontal: 6, vertical: 2),
                              decoration: BoxDecoration(
                                color: const Color(0xff10b981).withOpacity(0.18),
                                borderRadius: BorderRadius.circular(6),
                              ),
                              child: Text(
                                spot.category ?? (spot.isCovered ? 'Covered' : 'Public'),
                                style: const TextStyle(
                                  color: Color(0xff34d399),
                                  fontSize: 10,
                                  fontWeight: FontWeight.w600,
                                ),
                              ),
                            ),
                          ],
                        ),
                        if (spot.hasTwoWheelerParking) ...[
                          const SizedBox(height: 8),
                          Row(
                            children: [
                              Container(
                                padding: const EdgeInsets.symmetric(
                                    horizontal: 8, vertical: 2.5),
                                decoration: BoxDecoration(
                                  color: const Color(0xff00f2fe).withOpacity(0.12),
                                  borderRadius: BorderRadius.circular(6),
                                  border: Border.all(
                                      color: const Color(0xff00f2fe).withOpacity(0.3)),
                                ),
                                child: Row(
                                  mainAxisSize: MainAxisSize.min,
                                  children: [
                                    const Icon(Icons.two_wheeler,
                                        color: Color(0xff00f2fe), size: 13),
                                    const SizedBox(width: 4),
                                    Text(
                                      spot.twoWheelerCapacity != null
                                          ? '${spot.twoWheelerCapacity} Bike Bays'
                                          : 'Bikes Supported',
                                      style: const TextStyle(
                                        color: Color(0xff00f2fe),
                                        fontSize: 10.5,
                                        fontWeight: FontWeight.w600,
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                              if (spot.carCapacity != null && spot.carCapacity! > 0) ...[
                                const SizedBox(width: 6),
                                Container(
                                  padding: const EdgeInsets.symmetric(
                                      horizontal: 8, vertical: 2.5),
                                  decoration: BoxDecoration(
                                    color: Colors.white.withOpacity(0.08),
                                    borderRadius: BorderRadius.circular(6),
                                  ),
                                  child: Row(
                                    mainAxisSize: MainAxisSize.min,
                                    children: [
                                      const Icon(Icons.directions_car,
                                          color: Colors.white70, size: 12),
                                      const SizedBox(width: 4),
                                      Text(
                                        '${spot.carCapacity} Cars',
                                        style: const TextStyle(
                                          color: Colors.white70,
                                          fontSize: 10.5,
                                          fontWeight: FontWeight.w500,
                                        ),
                                      ),
                                    ],
                                  ),
                                ),
                              ],
                            ],
                          ),
                        ],
                        const SizedBox(height: 12),

                        // Bottom Buttons (Cost + View Details)
                        Row(
                          children: [
                            // Price Pill (Expanded to prevent any right overflow)
                            Expanded(
                              child: Container(
                                padding: const EdgeInsets.symmetric(
                                    horizontal: 10, vertical: 8),
                                decoration: BoxDecoration(
                                  color: const Color(0xFF465662),
                                  borderRadius: BorderRadius.circular(12),
                                ),
                                child: Text(
                                  spot.formattedPriceFiltered(
                                        forCar: ref.watch(homeControllerProvider).selectedFilter == ParkingFilter.car,
                                        forBike: ref.watch(homeControllerProvider).selectedFilter == ParkingFilter.twoWheeler,
                                      ) ??
                                      'On-site pricing',
                                  style: const TextStyle(
                                    color: Colors.white,
                                    fontSize: 13,
                                    fontWeight: FontWeight.bold,
                                  ),
                                  overflow: TextOverflow.ellipsis,
                                  maxLines: 1,
                                ),
                              ),
                            ),
                            const SizedBox(width: 8),

                            // View Details Button
                            GestureDetector(
                              onTap: () {
                                ref
                                    .read(selectedParkingSpotProvider.notifier)
                                    .state = spot;
                                context.push('/parking-details');
                              },
                              child: Container(
                                padding: const EdgeInsets.symmetric(
                                    horizontal: 14, vertical: 8),
                                decoration: BoxDecoration(
                                  gradient: const LinearGradient(
                                    begin: Alignment.topLeft,
                                    end: Alignment.bottomRight,
                                    colors: [
                                      Color(0xFF384954),
                                      Color(0xFF1E2830),
                                    ],
                                  ),
                                  borderRadius: BorderRadius.circular(15),
                                  border: Border.all(
                                      color: Colors.white.withOpacity(0.15)),
                                  boxShadow: [
                                    BoxShadow(
                                      color: Colors.black.withOpacity(0.2),
                                      blurRadius: 5,
                                      offset: const Offset(0, 3),
                                    ),
                                  ],
                                ),
                                child: Shimmer.fromColors(
                                  baseColor: Colors.white,
                                  highlightColor: Colors.white.withOpacity(0.4),
                                  period: const Duration(milliseconds: 2500),
                                  child: const Text(
                                    'View Details',
                                    style: TextStyle(
                                      color: Colors.white,
                                      fontSize: 12.5,
                                      fontWeight: FontWeight.bold,
                                    ),
                                  ),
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
            ),

            // Rating Badge on top-left
            Positioned(
              top: 0,
              left: 0,
              child: Container(
                padding:
                    const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
                decoration: const BoxDecoration(
                  color: Color(0xFF4B5B66),
                  borderRadius: BorderRadius.only(
                    topLeft: Radius.circular(30),
                    bottomRight: Radius.circular(15),
                  ),
                ),
                child: Row(
                  children: [
                    const Icon(Icons.star, color: Colors.amber, size: 14),
                    const SizedBox(width: 4),
                    Text(
                      spot.rating.toString(),
                      style: const TextStyle(
                          color: Colors.white,
                          fontWeight: FontWeight.bold,
                          fontSize: 13),
                    ),
                  ],
                ),
              ),
            ),

            // Bookmark Badge on top-right
            Positioned(
              top: 0,
              right: 0,
              child: GestureDetector(
                onTap: () {
                  ref
                      .read(homeControllerProvider.notifier)
                      .toggleBookmark(spot.id);
                  ScaffoldMessenger.of(context).showSnackBar(
                    SnackBar(
                      content: Text(spot.isSaved
                          ? 'Removed from saved parking'
                          : 'Saved to bookmarks!'),
                      duration: const Duration(seconds: 1),
                      behavior: SnackBarBehavior.floating,
                    ),
                  );
                },
                child: Container(
                  padding:
                      const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
                  decoration: const BoxDecoration(
                    color: Color(0xFF4B5B66),
                    borderRadius: BorderRadius.only(
                      topRight: Radius.circular(30),
                      bottomLeft: Radius.circular(15),
                    ),
                  ),
                  child: FaIcon(
                    spot.isSaved
                        ? FontAwesomeIcons.solidBookmark
                        : FontAwesomeIcons.bookmark,
                    color: spot.isSaved
                        ? const Color(0xFF00E5FF)
                        : Colors.white,
                    size: 15,
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildShimmerLoading() {
    return SizedBox(
      height: 335,
      child: ListView.builder(
        scrollDirection: Axis.horizontal,
        itemCount: 2,
        itemBuilder: (ctx, i) => Padding(
          padding: const EdgeInsets.only(right: 15, left: 8.0),
          child: Container(
            width: 310,
            decoration: BoxDecoration(
              color: Colors.white.withOpacity(0.05),
              borderRadius: BorderRadius.circular(30),
            ),
            child: Shimmer.fromColors(
              baseColor: Colors.white.withOpacity(0.04),
              highlightColor: Colors.white.withOpacity(0.08),
              child: Container(
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(30),
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildEmptyState() {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.symmetric(vertical: 40, horizontal: 20),
      margin: const EdgeInsets.symmetric(horizontal: 8),
      decoration: BoxDecoration(
        color: Colors.white.withOpacity(0.03),
        borderRadius: BorderRadius.circular(30),
        border: Border.all(color: Colors.white.withOpacity(0.05)),
      ),
      child: Column(
        children: [
          const Icon(Icons.search_off_rounded,
              color: Colors.white38, size: 55),
          const SizedBox(height: 12),
          const Text(
            'No parking spots found',
            style: TextStyle(
                color: Colors.white, fontSize: 16, fontWeight: FontWeight.bold),
          ),
          const SizedBox(height: 6),
          const Text(
            'Try searching for another area or clear active filters',
            textAlign: TextAlign.center,
            style: TextStyle(color: Colors.white54, fontSize: 12),
          ),
          const SizedBox(height: 15),
          ElevatedButton(
            style: ElevatedButton.styleFrom(
              backgroundColor: const Color(0xFF00E5FF),
              shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(20)),
            ),
            onPressed: () {
              _searchController.clear();
              ref
                  .read(homeControllerProvider.notifier)
                  .setFilter(ParkingFilter.all);
              ref
                  .read(homeControllerProvider.notifier)
                  .onSearchChanged('');
            },
            child: const Text(
              'Reset Filters',
              style: TextStyle(
                  color: Colors.black, fontWeight: FontWeight.bold),
            ),
          ),
        ],
      ),
    );
  }
}
