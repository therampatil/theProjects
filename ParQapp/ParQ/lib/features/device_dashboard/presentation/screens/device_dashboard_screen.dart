import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import '../../../../core/widgets/wavy_bottom_nav_bar.dart';

class DeviceDashboardScreen extends StatefulWidget {
  const DeviceDashboardScreen({super.key});

  @override
  State<DeviceDashboardScreen> createState() => _DeviceDashboardScreenState();
}

class _DeviceDashboardScreenState extends State<DeviceDashboardScreen> {
  int _selectedTab = 0; // 0: Overview, 1: Info, 2: Money, 3: Activity, 4: Power
  int _currentIndex = 0; // Bottom nav index (0 for Devices/Dashboard)
  bool _devicePowerState = true; // For Tab 4: Everyday Device Schedule switch

  @override
  Widget build(BuildContext context) {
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
              Column(
                children: [
                  const SizedBox(height: 15),
                  
                  // Top Custom App Bar
                  _buildTopBar(),

                  const SizedBox(height: 15),

                  // Content Area: Left Tab Content + Right Vertical Nav Bar
                  Expanded(
                    child: Padding(
                      padding: const EdgeInsets.symmetric(horizontal: 16.0),
                      child: Row(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          // Left Panel (Primary Tab Content + Bottom Cards)
                          Expanded(
                            child: Column(
                              children: [
                                // Selected Tab content
                                Expanded(
                                  child: SingleChildScrollView(
                                    physics: const BouncingScrollPhysics(),
                                    child: _buildSelectedTabContent(),
                                  ),
                                ),
                                const SizedBox(height: 12),
                                // Bottom Widgets: Total Devices Card + Earnings Banner
                                _buildBottomWidgets(),
                              ],
                            ),
                          ),
                          const SizedBox(width: 14),

                          // Right Slender Vertical Glassmorphic Tab Bar
                          _buildRightVerticalNavBar(),
                        ],
                      ),
                    ),
                  ),
                  const SizedBox(height: 120), // Spacer for bottom wavy nav bar
                ],
              ),

              // Wavy Bottom Nav Bar
              WavyBottomNavBar(
                currentIndex: _currentIndex,
                onTap: (index) {
                  if (index == 0) return; // Already on Device Dashboard
                  if (index == 1) context.go('/qr-scan');
                  if (index == 2) context.go('/authority-home');
                  if (index == 3) context.go('/authority-bookings');
                  if (index == 4) context.go('/profile');
                  setState(() => _currentIndex = index);
                },
              ),
            ],
          ),
        ),
      ),
    );
  }

  // Top Custom App Bar Widget
  Widget _buildTopBar() {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16.0),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          // Left back arrow
          GestureDetector(
            onTap: () => context.go('/authority-home'),
            child: Container(
              height: 48,
              width: 48,
              decoration: BoxDecoration(
                color: const Color(0xFF1E2830).withOpacity(0.6),
                borderRadius: BorderRadius.circular(15),
                border: Border.all(color: Colors.white.withOpacity(0.08)),
              ),
              child: const Icon(
                Icons.arrow_back_ios_new,
                color: Colors.white,
                size: 18,
              ),
            ),
          ),

          // Central title context: "Hi, I'm your ParQ device PQ2426"
          Expanded(
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 12.0),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    "Hi, I'm your ParQ device",
                    style: TextStyle(
                      color: Colors.white.withOpacity(0.5),
                      fontSize: 13,
                    ),
                  ),
                  const SizedBox(height: 2),
                  Row(
                    children: [
                      const Text(
                        'PQ2426',
                        style: TextStyle(
                          color: Colors.white,
                          fontSize: 22,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      const SizedBox(width: 8),
                      Icon(
                        Icons.edit_outlined,
                        color: Colors.white.withOpacity(0.5),
                        size: 16,
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ),

          // ParQ Bot avatar top right
          Container(
            padding: const EdgeInsets.all(2),
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              border: Border.all(color: Colors.white.withOpacity(0.12), width: 1.5),
              boxShadow: [
                BoxShadow(
                  color: Colors.black.withOpacity(0.2),
                  blurRadius: 8,
                  offset: const Offset(0, 3),
                ),
              ],
            ),
            child: CircleAvatar(
              radius: 22,
              backgroundColor: const Color(0xFF1C252C),
              backgroundImage: const AssetImage('assets/ParQbot1.png'),
              child: ClipOval(
                child: Image.asset(
                  'assets/ParQbot1.png',
                  fit: BoxFit.cover,
                  errorBuilder: (context, error, stackTrace) {
                    return const Icon(Icons.smart_toy, color: Colors.white, size: 22);
                  },
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  // Right-side vertical glassmorphic bar
  Widget _buildRightVerticalNavBar() {
    final List<IconData> tabIcons = [
      Icons.chat_bubble_outline,
      Icons.info_outline,
      Icons.currency_rupee,
      Icons.bar_chart,
      Icons.access_time_outlined,
    ];

    return Container(
      width: 54,
      padding: const EdgeInsets.symmetric(vertical: 12),
      decoration: BoxDecoration(
        color: const Color(0xFF1E2830).withOpacity(0.4),
        borderRadius: BorderRadius.circular(27),
        border: Border.all(color: Colors.white.withOpacity(0.05)),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.15),
            blurRadius: 10,
            offset: const Offset(3, 3),
          )
        ],
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          ...List.generate(5, (index) {
            final isSelected = _selectedTab == index;
            return GestureDetector(
              onTap: () => setState(() => _selectedTab = index),
              child: Container(
                margin: const EdgeInsets.symmetric(vertical: 10),
                height: 38,
                width: 38,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  color: isSelected ? Colors.white.withOpacity(0.1) : Colors.transparent,
                  border: Border.all(
                    color: isSelected ? Colors.white.withOpacity(0.15) : Colors.transparent,
                  ),
                ),
                child: Icon(
                  tabIcons[index],
                  color: isSelected ? Colors.white : Colors.white54,
                  size: 20,
                ),
              ),
            );
          }),
          
          const Divider(color: Colors.white12, height: 20, indent: 8, endIndent: 8),

          // Power shut-off/off button at the bottom
          GestureDetector(
            onTap: () {
              ScaffoldMessenger.of(context).showSnackBar(
                const SnackBar(
                  content: Text('Device shutdown command sent'),
                  duration: Duration(seconds: 2),
                ),
              );
            },
            child: Container(
              height: 38,
              width: 38,
              decoration: const BoxDecoration(
                shape: BoxShape.circle,
                color: Colors.transparent,
              ),
              child: const Icon(
                Icons.power_settings_new,
                color: Color(0xFFEF5350),
                size: 20,
              ),
            ),
          ),
        ],
      ),
    );
  }

  // Left Content Tab builders
  Widget _buildSelectedTabContent() {
    switch (_selectedTab) {
      case 0:
        return _buildOverviewTabContent();
      case 1:
        return _buildInfoTabContent();
      case 2:
        return _buildMoneyTabContent();
      case 3:
        return _buildActivityTabContent();
      case 4:
        return _buildPowerTabContent();
      default:
        return const SizedBox();
    }
  }

  // Tab 0: Overview
  Widget _buildOverviewTabContent() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const SizedBox(height: 10),
        _buildOverviewField('Location', 'Rohan Anand, Somatane\nPhata, Pune', isLocation: true),
        const SizedBox(height: 16),
        _buildOverviewField('Slot Details', 'A406 , Block A , Wing A'),
        const SizedBox(height: 16),
        _buildOverviewField('Network Connectivity', 'Rohan Airtel'),
        const SizedBox(height: 16),
        
        // Battery status container with horizontal progress bar
        Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text(
              'Battery Status',
              style: TextStyle(
                color: Colors.white70,
                fontSize: 14,
                fontWeight: FontWeight.w500,
              ),
            ),
            const SizedBox(height: 8),
            Container(
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                color: Colors.black.withOpacity(0.15),
                borderRadius: BorderRadius.circular(15),
                border: Border.all(color: Colors.white.withOpacity(0.04)),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      const Icon(
                        Icons.battery_charging_full,
                        color: Color(0xFF00E676),
                        size: 20,
                      ),
                      const SizedBox(width: 10),
                      const Text(
                        '3 Days To Discharge',
                        style: TextStyle(
                          color: Colors.white,
                          fontSize: 13,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 10),
                  // Progress Bar
                  ClipRRect(
                    borderRadius: BorderRadius.circular(5),
                    child: Container(
                      height: 8,
                      width: double.infinity,
                      decoration: BoxDecoration(
                        color: Colors.white.withOpacity(0.1),
                      ),
                      child: FractionallySizedBox(
                        alignment: Alignment.centerLeft,
                        widthFactor: 0.82,
                        child: Container(
                          decoration: const BoxDecoration(
                            gradient: LinearGradient(
                              colors: [Color(0xFF00E676), Color(0xFF00E5FF)],
                            ),
                          ),
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ],
    );
  }

  Widget _buildOverviewField(String label, String value, {bool isLocation = false}) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          label,
          style: TextStyle(
            color: Colors.white.withOpacity(0.55),
            fontSize: 14,
            fontWeight: FontWeight.w500,
          ),
        ),
        const SizedBox(height: 6),
        Container(
          width: double.infinity,
          padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
          decoration: BoxDecoration(
            color: const Color(0xFF1A2530).withOpacity(0.6),
            borderRadius: BorderRadius.circular(16),
            border: Border.all(color: Colors.white.withOpacity(0.06)),
          ),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Expanded(
                child: Text(
                  value,
                  style: const TextStyle(
                    color: Colors.white,
                    fontSize: 13,
                    fontWeight: FontWeight.w500,
                    height: 1.3,
                  ),
                ),
              ),
              if (isLocation)
                Icon(
                  Icons.info_outline,
                  color: Colors.white.withOpacity(0.4),
                  size: 18,
                ),
            ],
          ),
        ),
      ],
    );
  }

  // Tab 1: Device Info
  Widget _buildInfoTabContent() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const SizedBox(height: 10),
        _buildInfoRow('Serial Number', 'PQSN-764512'),
        const SizedBox(height: 12),
        _buildInfoRow('Device Model', 'ParQ W v1'),
        const SizedBox(height: 12),
        _buildInfoRow('Installed On', '12 Jan 2026'),
        const SizedBox(height: 12),
        _buildInfoRow('Manufacturing Batch', 'Jan 2026'),
        const SizedBox(height: 12),
        _buildInfoRow('Battery Type', 'Rechargeable (7800 mAh)'),
      ],
    );
  }

  Widget _buildInfoRow(String label, String value) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          label,
          style: TextStyle(
            color: Colors.white.withOpacity(0.55),
            fontSize: 14,
            fontWeight: FontWeight.w500,
          ),
        ),
        const SizedBox(height: 6),
        Container(
          width: double.infinity,
          padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
          decoration: BoxDecoration(
            color: const Color(0xFF1A2530).withOpacity(0.6),
            borderRadius: BorderRadius.circular(16),
            border: Border.all(color: Colors.white.withOpacity(0.06)),
          ),
          child: Text(
            value,
            style: const TextStyle(
              color: Colors.white,
              fontSize: 13,
              fontWeight: FontWeight.w500,
            ),
          ),
        ),
      ],
    );
  }

  // Tab 2: Device Money
  Widget _buildMoneyTabContent() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const SizedBox(height: 10),
        _buildMoneyRow('Pricing Per Half Hour', '₹ 15'),
        const SizedBox(height: 12),
        _buildMoneyRow('Today', '₹ 350'),
        const SizedBox(height: 12),
        _buildMoneyRow('This Week', '₹ 1420'),
        const SizedBox(height: 12),
        _buildMoneyRow('This Month', '₹ 6500'),
        const SizedBox(height: 12),
        _buildMoneyRow('Total Earnings', '₹ 22700'),
      ],
    );
  }

  Widget _buildMoneyRow(String label, String value) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
      decoration: BoxDecoration(
        color: const Color(0xFF1A2530).withOpacity(0.6),
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: Colors.white.withOpacity(0.06)),
      ),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(
            label,
            style: TextStyle(
              color: Colors.white.withOpacity(0.6),
              fontSize: 13,
              fontWeight: FontWeight.w500,
            ),
          ),
          Text(
            value,
            style: const TextStyle(
              color: Colors.white,
              fontSize: 14,
              fontWeight: FontWeight.bold,
            ),
          ),
        ],
      ),
    );
  }

  // Tab 3: Device Activity
  Widget _buildActivityTabContent() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const SizedBox(height: 10),
        _buildActivityRow('Total Bookings', '312'),
        const SizedBox(height: 12),
        _buildActivityRow('Total Parked Hours', '624 hrs'),
        const SizedBox(height: 12),
        _buildActivityRow('Average Daily Usage', '4.2 hrs'),
        const SizedBox(height: 12),
        _buildActivityRow('Utilization Rate', '68%'),
        const SizedBox(height: 15),
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 4.0),
          child: Text(
            '* Higher utilization leads to higher earnings.',
            style: TextStyle(
              color: Colors.white.withOpacity(0.4),
              fontSize: 11,
              fontStyle: FontStyle.italic,
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildActivityRow(String label, String value) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
      decoration: BoxDecoration(
        color: const Color(0xFF1A2530).withOpacity(0.6),
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: Colors.white.withOpacity(0.06)),
      ),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(
            label,
            style: TextStyle(
              color: Colors.white.withOpacity(0.6),
              fontSize: 13,
              fontWeight: FontWeight.w500,
            ),
          ),
          Text(
            value,
            style: const TextStyle(
              color: Colors.white,
              fontSize: 14,
              fontWeight: FontWeight.bold,
            ),
          ),
        ],
      ),
    );
  }

  // Tab 4: Power / Schedule
  Widget _buildPowerTabContent() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const SizedBox(height: 10),
        
        // Schedule Switch Header row
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Expanded(
              child: const Text(
                'Everyday Device Schedule',
                style: TextStyle(
                  color: Colors.white,
                  fontSize: 14,
                  fontWeight: FontWeight.bold,
                ),
                overflow: TextOverflow.ellipsis,
              ),
            ),
            const SizedBox(width: 4),
            Switch(
              value: _devicePowerState,
              onChanged: (val) => setState(() => _devicePowerState = val),
              activeColor: const Color(0xFF00E676),
              activeTrackColor: const Color(0xFF00E676).withOpacity(0.3),
            ),
          ],
        ),
        
        const SizedBox(height: 12),
        
        // On Time / Off Time Row
        Row(
          children: [
            Expanded(
              child: _buildTimePill('Device On Time', '08:00 am'),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: _buildTimePill('Device Off Time', '06:00 pm'),
            ),
          ],
        ),

        const SizedBox(height: 20),

        // Set Device Schedule
        const Text(
          'Set Device Schedule',
          style: TextStyle(
            color: Colors.white70,
            fontSize: 14,
            fontWeight: FontWeight.w500,
          ),
        ),
        const SizedBox(height: 10),
        
        // Schedule segmented switch (Weekly / Monthly)
        Container(
          padding: const EdgeInsets.all(4),
          decoration: BoxDecoration(
            color: Colors.black.withOpacity(0.2),
            borderRadius: BorderRadius.circular(20),
            border: Border.all(color: Colors.white.withOpacity(0.04)),
          ),
          child: Row(
            children: [
              Expanded(
                child: Container(
                  padding: const EdgeInsets.symmetric(vertical: 8),
                  decoration: BoxDecoration(
                    color: Colors.white.withOpacity(0.06),
                    borderRadius: BorderRadius.circular(16),
                  ),
                  child: const Center(
                    child: Text(
                      'Weekly',
                      style: TextStyle(
                        color: Colors.white,
                        fontSize: 12,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ),
                ),
              ),
              Expanded(
                child: Container(
                  padding: const EdgeInsets.symmetric(vertical: 8),
                  child: const Center(
                    child: Text(
                      'Monthly',
                      style: TextStyle(
                        color: Colors.white38,
                        fontSize: 12,
                      ),
                    ),
                  ),
                ),
              ),
            ],
          ),
        ),

        const SizedBox(height: 15),

        // August 24 large view card
        Container(
          width: double.infinity,
          padding: const EdgeInsets.symmetric(vertical: 20),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(20),
            color: Colors.black.withOpacity(0.15),
            border: Border.all(color: Colors.white.withOpacity(0.04)),
          ),
          child: Column(
            children: const [
              Text(
                'August',
                style: TextStyle(
                  color: Colors.white70,
                  fontSize: 20,
                  fontWeight: FontWeight.bold,
                  letterSpacing: 1,
                ),
              ),
              SizedBox(height: 6),
              Text(
                '24',
                style: TextStyle(
                  color: Colors.white,
                  fontSize: 38,
                  fontWeight: FontWeight.bold,
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }

  Widget _buildTimePill(String label, String time) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
      decoration: BoxDecoration(
        color: Colors.black.withOpacity(0.15),
        borderRadius: BorderRadius.circular(15),
        border: Border.all(color: Colors.white.withOpacity(0.04)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            label,
            style: TextStyle(
              color: Colors.white.withOpacity(0.4),
              fontSize: 10,
            ),
          ),
          const SizedBox(height: 4),
          Text(
            time,
            style: const TextStyle(
              color: Colors.white,
              fontSize: 13,
              fontWeight: FontWeight.bold,
            ),
          ),
        ],
      ),
    );
  }

  // Combined Bottom Widgets: Total Devices + Earnings Row
  Widget _buildBottomWidgets() {
    return Column(
      children: [
        // Total Devices status card
        Container(
          padding: const EdgeInsets.all(14),
          decoration: BoxDecoration(
            color: const Color(0xFF1E2C36).withOpacity(0.5),
            borderRadius: BorderRadius.circular(22),
            border: Border.all(color: Colors.white.withOpacity(0.06)),
            boxShadow: [
              BoxShadow(
                color: Colors.black.withOpacity(0.15),
                blurRadius: 10,
                offset: const Offset(0, 4),
              ),
            ],
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Text(
                'Total Devices',
                style: TextStyle(
                  color: Colors.white54,
                  fontSize: 11,
                  fontWeight: FontWeight.bold,
                ),
              ),
              const SizedBox(height: 8),
              
              // Chips row
              SingleChildScrollView(
                scrollDirection: Axis.horizontal,
                child: Row(
                  children: [
                    _buildBottomDeviceIdChip('PQ2426', isSelected: true),
                    const SizedBox(width: 6),
                    _buildBottomDeviceIdChip('PQ2526', isSelected: false),
                    const SizedBox(width: 6),
                    _buildBottomDeviceIdChip('PQ2626', isSelected: false),
                  ],
                ),
              ),
              
              const SizedBox(height: 10),
              
              const Text(
                'Status',
                style: TextStyle(
                  color: Colors.white54,
                  fontSize: 11,
                  fontWeight: FontWeight.bold,
                ),
              ),
              const SizedBox(height: 8),

              // Status badges row
              SingleChildScrollView(
                scrollDirection: Axis.horizontal,
                child: Row(
                  children: [
                    _buildBottomStatusChip('PQ2426', true),
                    const SizedBox(width: 6),
                    _buildBottomStatusChip('PQ2526', false),
                    const SizedBox(width: 6),
                    _buildBottomStatusChip('PQ2626', false),
                  ],
                ),
              ),
              const SizedBox(height: 8),
              // Legend row
              SingleChildScrollView(
                scrollDirection: Axis.horizontal,
                child: Row(
                  children: [
                    Container(width: 5, height: 5, decoration: const BoxDecoration(shape: BoxShape.circle, color: Color(0xFF00E676))),
                    const SizedBox(width: 4),
                    Text('Available', style: TextStyle(color: Colors.white.withOpacity(0.4), fontSize: 8)),
                    const SizedBox(width: 10),
                    Container(width: 5, height: 5, decoration: const BoxDecoration(shape: BoxShape.circle, color: Color(0xFFFF9800))),
                    const SizedBox(width: 4),
                    Text('Occupied', style: TextStyle(color: Colors.white.withOpacity(0.4), fontSize: 8)),
                    const SizedBox(width: 10),
                    Container(width: 5, height: 5, decoration: const BoxDecoration(shape: BoxShape.circle, color: Color(0xFFEF5350))),
                    const SizedBox(width: 4),
                    Text('Occupied', style: TextStyle(color: Colors.white.withOpacity(0.4), fontSize: 8)),
                  ],
                ),
              ),
            ],
          ),
        ),

        const SizedBox(height: 10),

        // Earnings overview row
        Container(
          padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
          decoration: BoxDecoration(
            color: const Color(0xFF1E2C36).withOpacity(0.5),
            borderRadius: BorderRadius.circular(22),
            border: Border.all(color: Colors.white.withOpacity(0.06)),
            boxShadow: [
              BoxShadow(
                color: Colors.black.withOpacity(0.15),
                blurRadius: 10,
                offset: const Offset(0, 4),
              ),
            ],
          ),
          child: Row(
            children: [
              _buildEarningsMiniWidget('Today', '₹ 200'),
              const SizedBox(width: 10),
              _buildEarningsMiniWidget('Month(Jan)', '₹ 6500'),
              const SizedBox(width: 10),
              _buildEarningsMiniWidget('Total', '₹ 22700'),
              const Spacer(),
              // Trend indicator
              Container(
                padding: const EdgeInsets.all(8),
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  color: Colors.white.withOpacity(0.06),
                  border: Border.all(color: Colors.white.withOpacity(0.08)),
                ),
                child: const Icon(
                  Icons.trending_up,
                  color: Colors.white70,
                  size: 18,
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }

  Widget _buildBottomDeviceIdChip(String id, {required bool isSelected}) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
      decoration: BoxDecoration(
        color: const Color(0xFF1A2530).withOpacity(0.7),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(
          color: isSelected ? Colors.white.withOpacity(0.7) : Colors.white.withOpacity(0.08),
        ),
      ),
      child: Text(
        'ID: $id',
        style: TextStyle(
          color: isSelected ? Colors.white : Colors.white54,
          fontSize: 9,
          fontWeight: FontWeight.bold,
        ),
      ),
    );
  }

  Widget _buildBottomStatusChip(String id, bool isAvailable) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
      decoration: BoxDecoration(
        color: const Color(0xFF1A2530).withOpacity(0.7),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: Colors.white.withOpacity(0.08)),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Text(
            'ID: $id',
            style: const TextStyle(
              color: Colors.white70,
              fontSize: 9,
              fontWeight: FontWeight.bold,
            ),
          ),
          const SizedBox(width: 5),
          Container(
            width: 5,
            height: 5,
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              color: isAvailable ? const Color(0xFF00E676) : const Color(0xFFEF5350),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildEarningsMiniWidget(String label, String value) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          label,
          style: TextStyle(
            color: Colors.white.withOpacity(0.4),
            fontSize: 9,
          ),
        ),
        const SizedBox(height: 2),
        Text(
          value,
          style: const TextStyle(
            color: Colors.white,
            fontSize: 12,
            fontWeight: FontWeight.bold,
          ),
        ),
      ],
    );
  }
}
