import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:url_launcher/url_launcher.dart';
import '../../../../core/constants/colors.dart';
import '../../domain/models/parking_spot.dart';
import '../controllers/home_controller.dart';

class ParkingDetailsScreen extends ConsumerStatefulWidget {
  final ParkingSpot spot;

  const ParkingDetailsScreen({
    super.key,
    required this.spot,
  });

  @override
  ConsumerState<ParkingDetailsScreen> createState() =>
      _ParkingDetailsScreenState();
}

class _ParkingDetailsScreenState extends ConsumerState<ParkingDetailsScreen> {
  int _activeImageIndex = 0;
  late final PageController _pageController;

  @override
  void initState() {
    super.initState();
    _pageController = PageController();
  }

  @override
  void dispose() {
    _pageController.dispose();
    super.dispose();
  }

  Future<void> _openDirections(double lat, double lng, String name) async {
    final googleMapsUrl = Uri.parse(
      'https://www.google.com/maps/dir/?api=1&destination=$lat,$lng&destination_place_id=$name',
    );
    final fallbackUrl = Uri.parse('geo:$lat,$lng?q=$lat,$lng($name)');

    try {
      if (await canLaunchUrl(googleMapsUrl)) {
        await launchUrl(googleMapsUrl, mode: LaunchMode.externalApplication);
      } else if (await canLaunchUrl(fallbackUrl)) {
        await launchUrl(fallbackUrl, mode: LaunchMode.externalApplication);
      } else {
        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(
              content: Text('Could not open map application.'),
              backgroundColor: Colors.redAccent,
            ),
          );
        }
      }
    } catch (_) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('Could not launch directions.'),
            backgroundColor: Colors.redAccent,
          ),
        );
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    // Watch current spot from state to keep bookmark/saved state reactive
    final homeState = ref.watch(homeControllerProvider);
    final currentSpot = homeState.spots.firstWhere(
      (s) => s.id == widget.spot.id,
      orElse: () => widget.spot,
    );

    final allImages = <String>[
      if (currentSpot.imageUrl != null && currentSpot.imageUrl!.isNotEmpty)
        currentSpot.imageUrl!,
      ...currentSpot.imageGallery,
    ];

    return Scaffold(
      backgroundColor: AppColors.primaryDark,
      body: CustomScrollView(
        slivers: [
          // Collapsible Image Header
          SliverAppBar(
            expandedHeight: 300,
            pinned: true,
            backgroundColor: AppColors.primaryDark,
            leading: Padding(
              padding: const EdgeInsets.all(8.0),
              child: CircleAvatar(
                backgroundColor: Colors.black.withOpacity(0.55),
                child: IconButton(
                  icon: const Icon(Icons.arrow_back, color: Colors.white, size: 20),
                  onPressed: () => context.pop(),
                ),
              ),
            ),
            actions: [
              Padding(
                padding: const EdgeInsets.only(right: 8.0),
                child: CircleAvatar(
                  backgroundColor: Colors.black.withOpacity(0.55),
                  child: IconButton(
                    icon: Icon(
                      currentSpot.isSaved ? Icons.bookmark : Icons.bookmark_border,
                      color: currentSpot.isSaved
                          ? const Color(0xff4facfe)
                          : Colors.white,
                      size: 20,
                    ),
                    onPressed: () {
                      ref
                          .read(homeControllerProvider.notifier)
                          .toggleBookmark(currentSpot.id);
                    },
                  ),
                ),
              ),
            ],
            flexibleSpace: FlexibleSpaceBar(
              background: Stack(
                fit: StackFit.expand,
                children: [
                  if (allImages.isNotEmpty)
                    PageView.builder(
                      controller: _pageController,
                      itemCount: allImages.length,
                      onPageChanged: (i) => setState(() => _activeImageIndex = i),
                      itemBuilder: (context, index) {
                        return Image.network(
                          allImages[index],
                          fit: BoxFit.cover,
                          errorBuilder: (_, __, ___) => Container(
                            color: const Color(0xff2C3E4A),
                            child: const Center(
                              child: Icon(Icons.local_parking,
                                  size: 72, color: Colors.white30),
                            ),
                          ),
                        );
                      },
                    )
                  else
                    Container(
                      color: const Color(0xff2C3E4A),
                      child: const Center(
                        child: Icon(Icons.local_parking,
                            size: 72, color: Colors.white30),
                      ),
                    ),
                  // Dark gradient overlay
                  Positioned.fill(
                    child: Container(
                      decoration: BoxDecoration(
                        gradient: LinearGradient(
                          begin: Alignment.topCenter,
                          end: Alignment.bottomCenter,
                          colors: [
                            Colors.black.withOpacity(0.4),
                            Colors.transparent,
                            AppColors.primaryDark.withOpacity(0.9),
                            AppColors.primaryDark,
                          ],
                          stops: const [0.0, 0.4, 0.85, 1.0],
                        ),
                      ),
                    ),
                  ),
                  // Carousel dots
                  if (allImages.length > 1)
                    Positioned(
                      bottom: 16,
                      left: 0,
                      right: 0,
                      child: Row(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: List.generate(allImages.length, (idx) {
                          final isActive = idx == _activeImageIndex;
                          return AnimatedContainer(
                            duration: const Duration(milliseconds: 250),
                            margin: const EdgeInsets.symmetric(horizontal: 4),
                            width: isActive ? 20 : 6,
                            height: 6,
                            decoration: BoxDecoration(
                              color: isActive
                                  ? const Color(0xff4facfe)
                                  : Colors.white38,
                              borderRadius: BorderRadius.circular(3),
                            ),
                          );
                        }),
                      ),
                    ),
                ],
              ),
            ),
          ),

          // Main Content
          SliverToBoxAdapter(
            child: Padding(
              padding: const EdgeInsets.fromLTRB(20, 4, 20, 100),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // Verification badge & category
                  Row(
                    children: [
                      if (currentSpot.isVerified) ...[
                        Container(
                          padding: const EdgeInsets.symmetric(
                              horizontal: 10, vertical: 4),
                          decoration: BoxDecoration(
                            color: const Color(0xff10b981).withOpacity(0.18),
                            borderRadius: BorderRadius.circular(12),
                            border: Border.all(
                              color: const Color(0xff10b981).withOpacity(0.4),
                            ),
                          ),
                          child: const Row(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              Icon(Icons.verified,
                                  color: Color(0xff10b981), size: 14),
                              SizedBox(width: 4),
                              Text(
                                'Verified by ParQ',
                                style: TextStyle(
                                  color: Color(0xff10b981),
                                  fontSize: 12,
                                  fontWeight: FontWeight.w600,
                                ),
                              ),
                            ],
                          ),
                        ),
                        const SizedBox(width: 8),
                      ],
                      if (currentSpot.category != null)
                        Container(
                          padding: const EdgeInsets.symmetric(
                              horizontal: 10, vertical: 4),
                          decoration: BoxDecoration(
                            color: const Color(0xff35506A).withOpacity(0.4),
                            borderRadius: BorderRadius.circular(12),
                            border: Border.all(
                              color: const Color(0xff6B7E96).withOpacity(0.3),
                            ),
                          ),
                          child: Text(
                            currentSpot.category!,
                            style: const TextStyle(
                              color: Color(0xffcbd5e1),
                              fontSize: 12,
                              fontWeight: FontWeight.w500,
                            ),
                          ),
                        ),
                    ],
                  ),
                  const SizedBox(height: 12),

                  // Spot Name
                  Text(
                    currentSpot.name,
                    style: const TextStyle(
                      fontSize: 24,
                      fontWeight: FontWeight.bold,
                      color: Colors.white,
                      letterSpacing: -0.5,
                    ),
                  ),
                  const SizedBox(height: 6),

                  // Locality & Address
                  Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Icon(Icons.location_on,
                          color: Color(0xff4facfe), size: 18),
                      const SizedBox(width: 6),
                      Expanded(
                        child: Text(
                          currentSpot.locality != null
                              ? '${currentSpot.locality} • ${currentSpot.address}'
                              : currentSpot.address,
                          style: TextStyle(
                            fontSize: 14,
                            color: Colors.white.withOpacity(0.7),
                            height: 1.3,
                          ),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 20),

                  // Quick Stats Grid
                  _buildQuickStats(currentSpot),
                  const SizedBox(height: 16),

                  // Capacity Breakdown Card (Two-wheelers & Cars)
                  if (currentSpot.twoWheelerCapacity != null || currentSpot.carCapacity != null) ...[
                    _buildCapacityBreakdown(currentSpot),
                    const SizedBox(height: 24),
                  ] else ...[
                    const SizedBox(height: 8),
                  ],

                  // Overview / Description
                  if (currentSpot.description != null &&
                      currentSpot.description!.isNotEmpty) ...[
                    _buildSectionHeader('Overview'),
                    const SizedBox(height: 8),
                    Text(
                      currentSpot.description!,
                      style: TextStyle(
                        color: Colors.white.withOpacity(0.78),
                        fontSize: 14,
                        height: 1.5,
                      ),
                    ),
                    const SizedBox(height: 24),
                  ],

                  // Pricing & Payment Modes
                  _buildSectionHeader('Pricing & Payment'),
                  const SizedBox(height: 10),
                  _buildPricingCard(currentSpot),
                  const SizedBox(height: 24),

                  // Vehicle Types Supported
                  if (currentSpot.vehicleTypes.isNotEmpty) ...[
                    _buildSectionHeader('Supported Vehicles'),
                    const SizedBox(height: 10),
                    Wrap(
                      spacing: 8,
                      runSpacing: 8,
                      children: currentSpot.vehicleTypes.map((v) {
                        return _buildPill(
                          icon: _vehicleIcon(v),
                          label: v,
                          accentColor: const Color(0xff38bdf8),
                        );
                      }).toList(),
                    ),
                    const SizedBox(height: 24),
                  ],

                  // Facilities & Features
                  _buildSectionHeader('Facilities & Features'),
                  const SizedBox(height: 10),
                  _buildFacilitiesList(currentSpot),
                  const SizedBox(height: 24),

                  // Operating Hours
                  if (currentSpot.operatingHours != null) ...[
                    _buildSectionHeader('Operating Hours'),
                    const SizedBox(height: 10),
                    Container(
                      padding: const EdgeInsets.symmetric(
                          horizontal: 16, vertical: 14),
                      decoration: BoxDecoration(
                        color: const Color(0xff222F3E),
                        borderRadius: BorderRadius.circular(12),
                        border: Border.all(
                          color: Colors.white.withOpacity(0.08),
                        ),
                      ),
                      child: Row(
                        children: [
                          const Icon(Icons.access_time_filled,
                              color: Color(0xff4facfe), size: 20),
                          const SizedBox(width: 12),
                          Text(
                            currentSpot.operatingHours!,
                            style: const TextStyle(
                              color: Colors.white,
                              fontSize: 14,
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(height: 24),
                  ],

                  // Rules & Restrictions
                  if (currentSpot.restrictions != null ||
                      currentSpot.parkingRules != null) ...[
                    _buildSectionHeader('Rules & Restrictions'),
                    const SizedBox(height: 10),
                    Container(
                      padding: const EdgeInsets.all(16),
                      decoration: BoxDecoration(
                        color: const Color(0xff222F3E),
                        borderRadius: BorderRadius.circular(12),
                        border: Border.all(
                          color: Colors.white.withOpacity(0.08),
                        ),
                      ),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          if (currentSpot.restrictions != null) ...[
                            Row(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                const Icon(Icons.do_not_disturb_on,
                                    color: Colors.orangeAccent, size: 18),
                                const SizedBox(width: 10),
                                Expanded(
                                  child: Text(
                                    currentSpot.restrictions!,
                                    style: TextStyle(
                                      color: Colors.white.withOpacity(0.85),
                                      fontSize: 13,
                                      height: 1.4,
                                    ),
                                  ),
                                ),
                              ],
                            ),
                            if (currentSpot.parkingRules != null)
                              const Divider(
                                  color: Colors.white12, height: 20),
                          ],
                          if (currentSpot.parkingRules != null) ...[
                            Row(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                const Icon(Icons.rule,
                                    color: Color(0xff4facfe), size: 18),
                                const SizedBox(width: 10),
                                Expanded(
                                  child: Text(
                                    currentSpot.parkingRules!,
                                    style: TextStyle(
                                      color: Colors.white.withOpacity(0.85),
                                      fontSize: 13,
                                      height: 1.4,
                                    ),
                                  ),
                                ),
                              ],
                            ),
                          ],
                        ],
                      ),
                    ),
                    const SizedBox(height: 24),
                  ],

                  // Authority / Operator
                  if (currentSpot.authorityName != null) ...[
                    _buildSectionHeader('Managed By'),
                    const SizedBox(height: 10),
                    Container(
                      padding: const EdgeInsets.all(16),
                      decoration: BoxDecoration(
                        color: const Color(0xff222F3E),
                        borderRadius: BorderRadius.circular(12),
                        border: Border.all(
                          color: Colors.white.withOpacity(0.08),
                        ),
                      ),
                      child: Row(
                        children: [
                          CircleAvatar(
                            radius: 20,
                            backgroundColor:
                                const Color(0xff4facfe).withOpacity(0.2),
                            child: const Icon(Icons.business,
                                color: Color(0xff4facfe), size: 22),
                          ),
                          const SizedBox(width: 14),
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  currentSpot.authorityName!,
                                  style: const TextStyle(
                                    color: Colors.white,
                                    fontSize: 14,
                                    fontWeight: FontWeight.w600,
                                  ),
                                ),
                                if (currentSpot.authorityType != null)
                                  Text(
                                    currentSpot.authorityType!,
                                    style: TextStyle(
                                      color: Colors.white.withOpacity(0.6),
                                      fontSize: 12,
                                    ),
                                  ),
                              ],
                            ),
                          ),
                          if (currentSpot.authorityContact != null)
                            IconButton(
                              icon: const Icon(Icons.phone,
                                  color: Color(0xff4facfe)),
                              onPressed: () {
                                launchUrl(Uri.parse(
                                    'tel:${currentSpot.authorityContact}'));
                              },
                            ),
                        ],
                      ),
                    ),
                    const SizedBox(height: 24),
                  ],
                ],
              ),
            ),
          ),
        ],
      ),

      // Fixed Bottom Sticky Bar with "Get Directions"
      bottomNavigationBar: Container(
        padding: const EdgeInsets.fromLTRB(20, 14, 20, 24),
        decoration: BoxDecoration(
          color: const Color(0xff161E26),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withOpacity(0.5),
              blurRadius: 16,
              offset: const Offset(0, -4),
            ),
          ],
          border: Border(
            top: BorderSide(color: Colors.white.withOpacity(0.08)),
          ),
        ),
        child: SafeArea(
          top: false,
          child: Row(
            children: [
              // Distance / locality info
              Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    '${currentSpot.distanceKm.toStringAsFixed(1)} km away',
                    style: const TextStyle(
                      color: Colors.white,
                      fontSize: 16,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  const SizedBox(height: 2),
                  Text(
                    '~${currentSpot.estimatedMinutes} mins drive',
                    style: TextStyle(
                      color: Colors.white.withOpacity(0.55),
                      fontSize: 12,
                    ),
                  ),
                ],
              ),
              const SizedBox(width: 14),

              // Single Primary Action Button: Get Ticket (No overflow, direct flow)
              Expanded(
                child: SizedBox(
                  height: 54,
                  child: ElevatedButton(
                    style: ElevatedButton.styleFrom(
                      backgroundColor: const Color(0xff00f2fe),
                      foregroundColor: Colors.black,
                      elevation: 6,
                      shadowColor: const Color(0xff00f2fe).withOpacity(0.45),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(18),
                      ),
                    ),
                    onPressed: () {
                      ref.read(selectedParkingSpotProvider.notifier).state =
                          currentSpot;
                      context.push('/book-now');
                    },
                    child: const Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Icon(Icons.confirmation_num_rounded,
                            color: Colors.black, size: 22),
                        SizedBox(width: 8),
                        Text(
                          'Get Ticket',
                          style: TextStyle(
                            fontSize: 16.5,
                            fontWeight: FontWeight.bold,
                            letterSpacing: 0.3,
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildSectionHeader(String title) {
    return Text(
      title,
      style: const TextStyle(
        fontSize: 17,
        fontWeight: FontWeight.bold,
        color: Colors.white,
        letterSpacing: -0.2,
      ),
    );
  }

  Widget _buildQuickStats(ParkingSpot spot) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 16),
      decoration: BoxDecoration(
        color: const Color(0xff222F3E),
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: Colors.white.withOpacity(0.08)),
      ),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceAround,
        children: [
          _buildStatItem(
            icon: Icons.near_me,
            value: '${spot.distanceKm.toStringAsFixed(1)} km',
            label: 'Distance',
          ),
          _buildDivider(),
          _buildStatItem(
            icon: Icons.timer,
            value: '${spot.estimatedMinutes} min',
            label: 'Est. Drive',
          ),
          _buildDivider(),
          _buildStatItem(
            icon: Icons.star_rate_rounded,
            value: spot.rating.toStringAsFixed(1),
            label: '${spot.reviewsCount} reviews',
            iconColor: const Color(0xfffbbf24),
          ),
          if (spot.totalSlots != null) ...[
            _buildDivider(),
            _buildStatItem(
              icon: Icons.local_parking,
              value: '${spot.totalSlots}',
              label: 'Capacity',
            ),
          ],
        ],
      ),
    );
  }

  Widget _buildStatItem({
    required IconData icon,
    required String value,
    required String label,
    Color iconColor = const Color(0xff4facfe),
  }) {
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        Icon(icon, color: iconColor, size: 20),
        const SizedBox(height: 6),
        Text(
          value,
          style: const TextStyle(
            color: Colors.white,
            fontSize: 14,
            fontWeight: FontWeight.bold,
          ),
        ),
        const SizedBox(height: 2),
        Text(
          label,
          style: TextStyle(
            color: Colors.white.withOpacity(0.55),
            fontSize: 11,
          ),
        ),
      ],
    );
  }

  Widget _buildDivider() {
    return Container(
      width: 1,
      height: 32,
      color: Colors.white.withOpacity(0.1),
    );
  }

  Widget _buildCapacityBreakdown(ParkingSpot spot) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: const Color(0xff222F3E),
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: Colors.white.withOpacity(0.08)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              const Icon(Icons.inventory_2_outlined,
                  color: Color(0xff4facfe), size: 18),
              const SizedBox(width: 8),
              const Text(
                'Slot Capacity Breakdown',
                style: TextStyle(
                  color: Colors.white,
                  fontSize: 14,
                  fontWeight: FontWeight.bold,
                ),
              ),
              const Spacer(),
              if (spot.totalSlots != null)
                Container(
                  padding:
                      const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                  decoration: BoxDecoration(
                    color: Colors.white.withOpacity(0.08),
                    borderRadius: BorderRadius.circular(8),
                  ),
                  child: Text(
                    'Total: ${spot.totalSlots}',
                    style: const TextStyle(
                      color: Colors.white70,
                      fontSize: 11,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ),
            ],
          ),
          const SizedBox(height: 14),
          Row(
            children: [
              if (spot.twoWheelerCapacity != null && spot.twoWheelerCapacity! > 0)
                Expanded(
                  child: Container(
                    padding: const EdgeInsets.all(12),
                    decoration: BoxDecoration(
                      color: const Color(0xff00f2fe).withOpacity(0.08),
                      borderRadius: BorderRadius.circular(12),
                      border: Border.all(
                        color: const Color(0xff00f2fe).withOpacity(0.25),
                      ),
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          children: [
                            const Icon(Icons.two_wheeler,
                                color: Color(0xff00f2fe), size: 18),
                            const SizedBox(width: 6),
                            Text(
                              '${spot.twoWheelerCapacity}',
                              style: const TextStyle(
                                color: Color(0xff00f2fe),
                                fontSize: 18,
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 4),
                        const Text(
                          'Two-Wheeler Bays',
                          style: TextStyle(
                            color: Colors.white70,
                            fontSize: 11.5,
                            fontWeight: FontWeight.w500,
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              if (spot.twoWheelerCapacity != null &&
                  spot.twoWheelerCapacity! > 0 &&
                  spot.carCapacity != null &&
                  spot.carCapacity! > 0)
                const SizedBox(width: 10),
              if (spot.carCapacity != null && spot.carCapacity! > 0)
                Expanded(
                  child: Container(
                    padding: const EdgeInsets.all(12),
                    decoration: BoxDecoration(
                      color: const Color(0xff38bdf8).withOpacity(0.08),
                      borderRadius: BorderRadius.circular(12),
                      border: Border.all(
                        color: const Color(0xff38bdf8).withOpacity(0.25),
                      ),
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          children: [
                            const Icon(Icons.directions_car,
                                color: Color(0xff38bdf8), size: 18),
                            const SizedBox(width: 6),
                            Text(
                              '${spot.carCapacity}',
                              style: const TextStyle(
                                color: Color(0xff38bdf8),
                                fontSize: 18,
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 4),
                        const Text(
                          'Car Bays',
                          style: TextStyle(
                            color: Colors.white70,
                            fontSize: 11.5,
                            fontWeight: FontWeight.w500,
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildPricingCard(ParkingSpot spot) {
    final hasStructuredTiers = spot.priceTiers.isNotEmpty;

    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: const Color(0xff222F3E),
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: Colors.white.withOpacity(0.08)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          if (hasStructuredTiers) ...[
            // Two-Wheeler Rates
            if (spot.twoWheelerPrices.isNotEmpty) ...[
              Row(
                children: [
                  const Icon(Icons.two_wheeler,
                      color: Color(0xff00f2fe), size: 18),
                  const SizedBox(width: 8),
                  const Text(
                    'Two-Wheeler Rates',
                    style: TextStyle(
                      color: Color(0xff00f2fe),
                      fontSize: 14,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 8),
              Wrap(
                spacing: 8,
                runSpacing: 8,
                children: spot.twoWheelerPrices.map((tier) {
                  return Container(
                    padding: const EdgeInsets.symmetric(
                        horizontal: 12, vertical: 8),
                    decoration: BoxDecoration(
                      color: const Color(0xff00f2fe).withOpacity(0.08),
                      borderRadius: BorderRadius.circular(10),
                      border: Border.all(
                        color: const Color(0xff00f2fe).withOpacity(0.2),
                      ),
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Text(
                          '₹${tier.amount.toStringAsFixed(0)}',
                          style: const TextStyle(
                            color: Colors.white,
                            fontSize: 16,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                        const SizedBox(height: 2),
                        Text(
                          tier.period,
                          style: TextStyle(
                            color: Colors.white.withOpacity(0.65),
                            fontSize: 11,
                          ),
                        ),
                      ],
                    ),
                  );
                }).toList(),
              ),
              const SizedBox(height: 14),
            ],

            // Car / 4-Wheeler Rates
            if (spot.carPrices.isNotEmpty) ...[
              Row(
                children: [
                  const Icon(Icons.directions_car,
                      color: Color(0xff38bdf8), size: 18),
                  const SizedBox(width: 8),
                  const Text(
                    'Car / Four-Wheeler Rates',
                    style: TextStyle(
                      color: Color(0xff38bdf8),
                      fontSize: 14,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 8),
              Wrap(
                spacing: 8,
                runSpacing: 8,
                children: spot.carPrices.map((tier) {
                  return Container(
                    padding: const EdgeInsets.symmetric(
                        horizontal: 12, vertical: 8),
                    decoration: BoxDecoration(
                      color: const Color(0xff38bdf8).withOpacity(0.08),
                      borderRadius: BorderRadius.circular(10),
                      border: Border.all(
                        color: const Color(0xff38bdf8).withOpacity(0.2),
                      ),
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Text(
                          '₹${tier.amount.toStringAsFixed(0)}',
                          style: const TextStyle(
                            color: Colors.white,
                            fontSize: 16,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                        const SizedBox(height: 2),
                        Text(
                          tier.period,
                          style: TextStyle(
                            color: Colors.white.withOpacity(0.65),
                            fontSize: 11,
                          ),
                        ),
                      ],
                    ),
                  );
                }).toList(),
              ),
              const SizedBox(height: 14),
            ],
          ] else ...[
            Row(
              children: [
                const Icon(Icons.payments_outlined,
                    color: Color(0xff4facfe), size: 22),
                const SizedBox(width: 10),
                Text(
                  spot.formattedPrice ?? 'Pricing not published',
                  style: const TextStyle(
                    color: Colors.white,
                    fontSize: 16,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ],
            ),
          ],

          if (spot.paymentModes.isNotEmpty) ...[
            const SizedBox(height: 8),
            Text(
              'Accepted payment methods:',
              style: TextStyle(
                color: Colors.white.withOpacity(0.6),
                fontSize: 12,
              ),
            ),
            const SizedBox(height: 8),
            Wrap(
              spacing: 8,
              runSpacing: 6,
              children: spot.paymentModes.map((mode) {
                return Container(
                  padding:
                      const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                  decoration: BoxDecoration(
                    color: Colors.white.withOpacity(0.06),
                    borderRadius: BorderRadius.circular(8),
                    border: Border.all(color: Colors.white.withOpacity(0.12)),
                  ),
                  child: Text(
                    mode,
                    style: const TextStyle(
                      color: Colors.white70,
                      fontSize: 12,
                      fontWeight: FontWeight.w500,
                    ),
                  ),
                );
              }).toList(),
            ),
          ],
        ],
      ),
    );
  }

  Widget _buildFacilitiesList(ParkingSpot spot) {
    final facilityItems = <Widget>[];

    if (spot.isCovered) {
      facilityItems.add(_buildFacilityChip(
        icon: Icons.roofing,
        title: 'Covered Parking',
        subtitle: 'Protected from sun and rain',
      ));
    }
    if (spot.hasEvCharging) {
      facilityItems.add(_buildFacilityChip(
        icon: Icons.electric_car,
        title: 'EV Charging',
        subtitle: 'Charging stations available',
      ));
    }
    if (spot.hasSecurity) {
      facilityItems.add(_buildFacilityChip(
        icon: Icons.security,
        title: 'Security Guard',
        subtitle: 'On-site attendant present',
      ));
    }

    for (final f in spot.facilities) {
      facilityItems.add(_buildFacilityChip(
        icon: _facilityIcon(f),
        title: f,
        subtitle: null,
      ));
    }

    if (facilityItems.isEmpty) {
      return Text(
        'No special facility details provided.',
        style: TextStyle(color: Colors.white.withOpacity(0.5), fontSize: 13),
      );
    }

    return Column(children: facilityItems);
  }

  Widget _buildFacilityChip({
    required IconData icon,
    required String title,
    String? subtitle,
  }) {
    return Container(
      margin: const EdgeInsets.only(bottom: 8),
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
      decoration: BoxDecoration(
        color: const Color(0xff222F3E),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: Colors.white.withOpacity(0.08)),
      ),
      child: Row(
        children: [
          Container(
            padding: const EdgeInsets.all(8),
            decoration: BoxDecoration(
              color: const Color(0xff4facfe).withOpacity(0.15),
              borderRadius: BorderRadius.circular(10),
            ),
            child: Icon(icon, color: const Color(0xff4facfe), size: 18),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  title,
                  style: const TextStyle(
                    color: Colors.white,
                    fontSize: 14,
                    fontWeight: FontWeight.w500,
                  ),
                ),
                if (subtitle != null) ...[
                  const SizedBox(height: 2),
                  Text(
                    subtitle,
                    style: TextStyle(
                      color: Colors.white.withOpacity(0.55),
                      fontSize: 11.5,
                    ),
                  ),
                ],
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildPill({
    required IconData icon,
    required String label,
    required Color accentColor,
  }) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
      decoration: BoxDecoration(
        color: accentColor.withOpacity(0.12),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: accentColor.withOpacity(0.3)),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, color: accentColor, size: 16),
          const SizedBox(width: 6),
          Text(
            label,
            style: TextStyle(
              color: accentColor,
              fontSize: 13,
              fontWeight: FontWeight.w600,
            ),
          ),
        ],
      ),
    );
  }

  IconData _vehicleIcon(String vehicle) {
    final lower = vehicle.toLowerCase();
    if (lower.contains('car') || lower.contains('sedan') || lower.contains('suv')) {
      return Icons.directions_car;
    }
    if (lower.contains('bike') || lower.contains('two')) {
      return Icons.two_wheeler;
    }
    if (lower.contains('ev')) {
      return Icons.electric_car;
    }
    if (lower.contains('truck') || lower.contains('van')) {
      return Icons.local_shipping;
    }
    return Icons.directions_car;
  }

  IconData _facilityIcon(String facility) {
    final lower = facility.toLowerCase();
    if (lower.contains('cctv') || lower.contains('camera')) {
      return Icons.videocam;
    }
    if (lower.contains('wheelchair') || lower.contains('accessible')) {
      return Icons.accessible;
    }
    if (lower.contains('restroom') || lower.contains('washroom')) {
      return Icons.wc;
    }
    if (lower.contains('valet')) {
      return Icons.room_service;
    }
    if (lower.contains('wash') || lower.contains('clean')) {
      return Icons.local_car_wash;
    }
    if (lower.contains('helmet') || lower.contains('locker')) {
      return Icons.sports_motorsports;
    }
    if (lower.contains('two-wheeler') || lower.contains('bike') || lower.contains('bay')) {
      return Icons.two_wheeler;
    }
    if (lower.contains('ev') || lower.contains('charging')) {
      return Icons.electric_bolt;
    }
    if (lower.contains('lighting') || lower.contains('light')) {
      return Icons.light_mode_outlined;
    }
    if (lower.contains('barrier') || lower.contains('gate') || lower.contains('boom')) {
      return Icons.sensor_door_outlined;
    }
    if (lower.contains('security') || lower.contains('personnel') || lower.contains('guard')) {
      return Icons.shield_outlined;
    }
    if (lower.contains('payment') || lower.contains('digital') || lower.contains('upi')) {
      return Icons.qr_code_2;
    }
    if (lower.contains('covered')) {
      return Icons.roofing;
    }
    return Icons.check_circle_outline;
  }
}
