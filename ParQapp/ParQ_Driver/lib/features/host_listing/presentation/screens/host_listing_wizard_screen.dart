import 'dart:math' as math;
import 'dart:ui';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../../../home/domain/models/parking_spot.dart';
import '../../../home/presentation/controllers/home_controller.dart';
import '../../../notifications/domain/models/parq_notification.dart';
import '../../../notifications/presentation/controllers/notification_controller.dart';
import '../widgets/droplet_shimmer_button.dart';
import '../widgets/glassmorphic_dropdown_sheet.dart';

class HostListingWizardScreen extends ConsumerStatefulWidget {
  const HostListingWizardScreen({super.key});

  @override
  ConsumerState<HostListingWizardScreen> createState() =>
      _HostListingWizardScreenState();
}

class _HostListingWizardScreenState extends ConsumerState<HostListingWizardScreen>
    with TickerProviderStateMixin {
  int _currentStep = 0; // Steps: 0 = Authority, 1 = Parking, 2 = Device, 3 = Payment

  // Tab titles
  final List<String> _tabs = ["Authority", "Parking", "Device", "Payment"];

  // ----------------------------------------------------
  // Form Controllers & State Variables
  // ----------------------------------------------------
  // Step 0: Authority
  final _authorityNameController = TextEditingController();
  String? _selectedAuthorityType;
  final _primaryContactController = TextEditingController();
  final _mobileNumberController = TextEditingController();
  final _addressController = TextEditingController();

  // Step 1: Parking
  final _slotIdentityController = TextEditingController();
  String? _selectedVehicleType;
  final _locationController = TextEditingController();
  String? _selectedAvailability;
  final _priceController = TextEditingController();
  String? _selectedFeatures;

  // Step 2: Device
  final _deviceIdController = TextEditingController();
  final _linkingSlotController = TextEditingController();
  String? _selectedDeviceType;
  final _wifiUsernameController = TextEditingController();
  final _passwordController = TextEditingController();
  bool _photosUploaded = false;

  // Step 3: Payment
  final _cardHolderController = TextEditingController();
  final _cardNumberController = TextEditingController();
  final _cardExpiryController = TextEditingController();
  final _cardCvvController = TextEditingController();
  String? _selectedBank;

  // ----------------------------------------------------
  // Animation and Scroll Controllers
  // ----------------------------------------------------
  late ScrollController _tabScrollController;

  @override
  void initState() {
    super.initState();
    _tabScrollController = ScrollController();
  }

  @override
  void dispose() {
    _authorityNameController.dispose();
    _primaryContactController.dispose();
    _mobileNumberController.dispose();
    _addressController.dispose();
    _slotIdentityController.dispose();
    _locationController.dispose();
    _priceController.dispose();
    _deviceIdController.dispose();
    _linkingSlotController.dispose();
    _wifiUsernameController.dispose();
    _passwordController.dispose();
    _cardHolderController.dispose();
    _cardNumberController.dispose();
    _cardExpiryController.dispose();
    _cardCvvController.dispose();
    _tabScrollController.dispose();
    super.dispose();
  }

  void _nextStep() {
    if (_currentStep < 3) {
      setState(() {
        _currentStep++;
      });
      _scrollToActiveTab();
    }
  }

  void _previousStep() {
    if (_currentStep > 0) {
      setState(() {
        _currentStep--;
      });
      _scrollToActiveTab();
    } else {
      if (context.canPop()) {
        context.pop();
      } else {
        context.go('/home');
      }
    }
  }

  void _scrollToActiveTab() {
    if (_tabScrollController.hasClients) {
      double offset = _currentStep * 80.0;
      _tabScrollController.animateTo(
        offset.clamp(0.0, _tabScrollController.position.maxScrollExtent),
        duration: const Duration(milliseconds: 300),
        curve: Curves.easeOut,
      );
    }
  }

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
              Color(0xFF212E36), // Light blue-grey glow top
              Color(0xFF131A1E), // Deep dark teal/black bottom
            ],
          ),
        ),
        child: SafeArea(
          bottom: false,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Top Action Bar
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 16.0, vertical: 12.0),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    IconButton(
                      icon: const Icon(Icons.arrow_back, color: Colors.white, size: 28),
                      onPressed: _previousStep,
                    ),
                    // Default profile CircleAvatar in top right
                    const CircleAvatar(
                      radius: 22,
                      backgroundColor: Color(0xFF4C5B65),
                      child: Icon(Icons.person, color: Colors.white, size: 26),
                    ),
                  ],
                ),
              ),

              // Title Section
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 24.0, vertical: 8.0),
                child: Text(
                  _tabs[_currentStep],
                  style: const TextStyle(
                    color: Colors.white,
                    fontSize: 34,
                    fontWeight: FontWeight.bold,
                    letterSpacing: 0.5,
                  ),
                ),
              ),

              // Horizontal Navigation Tabs
              Padding(
                padding: const EdgeInsets.symmetric(vertical: 12.0),
                child: SizedBox(
                  height: 45,
                  child: ListView.builder(
                    controller: _tabScrollController,
                    scrollDirection: Axis.horizontal,
                    physics: const BouncingScrollPhysics(),
                    padding: const EdgeInsets.symmetric(horizontal: 16.0),
                    itemCount: _tabs.length,
                    itemBuilder: (context, index) {
                      final isActive = _currentStep == index;
                      return GestureDetector(
                        onTap: () {
                          setState(() {
                            _currentStep = index;
                          });
                          _scrollToActiveTab();
                        },
                        behavior: HitTestBehavior.opaque,
                        child: Container(
                          margin: const EdgeInsets.symmetric(horizontal: 12.0),
                          child: Column(
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: [
                              Text(
                                _tabs[index],
                                style: TextStyle(
                                  color: isActive ? Colors.white : Colors.white.withOpacity(0.38),
                                  fontSize: 16,
                                  fontWeight: isActive ? FontWeight.bold : FontWeight.normal,
                                  letterSpacing: 0.5,
                                ),
                              ),
                              const SizedBox(height: 6),
                              // Smooth sliding active tab indicator line
                              AnimatedContainer(
                                duration: const Duration(milliseconds: 250),
                                height: 2,
                                width: isActive ? 50 : 0,
                                decoration: BoxDecoration(
                                  color: Colors.white,
                                  borderRadius: BorderRadius.circular(1),
                                  boxShadow: [
                                    if (isActive)
                                      BoxShadow(
                                        color: Colors.white.withOpacity(0.5),
                                        blurRadius: 4,
                                        spreadRadius: 1,
                                      ),
                                  ],
                                ),
                              ),
                            ],
                          ),
                        ),
                      );
                    },
                  ),
                ),
              ),

              const SizedBox(height: 10),

              // Expanded Container for Card & Flip Animation
              Expanded(
                child: Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 16.0),
                  child: AnimatedSwitcher(
                    duration: const Duration(milliseconds: 650),
                    layoutBuilder: (Widget? currentChild, List<Widget> previousChildren) {
                      return Stack(
                        alignment: Alignment.center,
                        children: <Widget>[
                          ...previousChildren,
                          if (currentChild != null) currentChild,
                        ],
                      );
                    },
                    transitionBuilder: (Widget child, Animation<double> animation) {
                      // Custom Stacking deck-of-cards transition (mimics Profile Layout flip style)
                      final rotateAnim = Tween<double>(begin: math.pi, end: 0.0).animate(
                        CurvedAnimation(parent: animation, curve: Curves.easeOutCubic),
                      );

                      return AnimatedBuilder(
                        animation: rotateAnim,
                        child: child,
                        builder: (context, child) {
                          final isUnder = (ValueKey(_currentStep) != child?.key);
                          var tilt = ((animation.value - 0.5).abs() - 0.5) * 0.003;
                          tilt *= isUnder ? -1.0 : 1.0;
                          final value = isUnder ? math.min(rotateAnim.value, math.pi / 2) : rotateAnim.value;
                          
                          final scale = isUnder ? (1.0 + (1.0 - animation.value) * 0.06) : (0.88 + animation.value * 0.12);
                          final slide = isUnder ? Offset((1.0 - animation.value) * 120, 0) : Offset.zero;

                          return Transform(
                            transform: Matrix4.translationValues(slide.dx, slide.dy, 0.0)
                              ..scale(scale)
                              ..rotateY(value)
                              ..setEntry(3, 0, tilt),
                            alignment: Alignment.center,
                            child: child,
                          );
                        },
                      );
                    },
                    child: KeyedSubtree(
                      key: ValueKey(_currentStep),
                      child: Stack(
                        children: [
                          // 2nd Back Card (visual depth indicator)
                          Positioned(
                            left: 15,
                            right: 15,
                            top: 24,
                            bottom: 24,
                            child: Container(
                              decoration: BoxDecoration(
                                color: const Color(0xFF1E262C).withOpacity(0.55),
                                borderRadius: const BorderRadius.vertical(top: Radius.circular(45)),
                                border: Border.all(color: Colors.white.withOpacity(0.02)),
                                boxShadow: [
                                  BoxShadow(color: Colors.black.withOpacity(0.2), blurRadius: 15)
                                ],
                              ),
                            ),
                          ),
                          // Front Main Form Card
                          Positioned(
                            left: 0,
                            right: 0,
                            top: 0,
                            bottom: 0,
                            child: Container(
                              clipBehavior: Clip.antiAlias,
                              decoration: BoxDecoration(
                                gradient: LinearGradient(
                                  begin: Alignment.topCenter,
                                  end: Alignment.bottomCenter,
                                  colors: [
                                    const Color(0xFF182228).withOpacity(0.92), // Sleek glass card gradient
                                    const Color(0xFF0F1518).withOpacity(0.96),
                                  ],
                                ),
                                borderRadius: const BorderRadius.vertical(top: Radius.circular(45)),
                                border: Border.all(color: Colors.white.withOpacity(0.08)),
                                boxShadow: [
                                  BoxShadow(
                                    color: Colors.black.withOpacity(0.4),
                                    blurRadius: 20,
                                    offset: const Offset(0, 8),
                                  ),
                                ],
                              ),
                              child: _buildStepContent(),
                            ),
                          ),
                        ],
                      ),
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

  // ----------------------------------------------------
  // Form Content Builder by Step Index
  // ----------------------------------------------------
  Widget _buildStepContent() {
    switch (_currentStep) {
      case 0:
        return _buildAuthorityStep();
      case 1:
        return _buildParkingStep();
      case 2:
        return _buildDeviceStep();
      case 3:
        return _buildPaymentStep();
      default:
        return const SizedBox();
    }
  }

  // ----------------------------------------------------
  // STEP 0: Authority Form
  // ----------------------------------------------------
  Widget _buildAuthorityStep() {
    return Padding(
      padding: const EdgeInsets.only(left: 24, right: 24, top: 32, bottom: 20),
      child: Column(
        children: [
          Expanded(
            child: SingleChildScrollView(
              physics: const BouncingScrollPhysics(),
              child: Column(
                children: [
                  _buildTextInputField(
                    icon: Icons.badge_outlined,
                    controller: _authorityNameController,
                    label: "Name of Authority",
                  ),
                  _buildDropdownField(
                    icon: Icons.business_outlined,
                    value: _selectedAuthorityType,
                    label: "Authority Type",
                    items: [
                      "Municipal Corporation",
                      "Private Parking Provider",
                      "Cooperative Housing Society",
                      "Commercial Mall / Office",
                      "Independent Host",
                    ],
                    onChanged: (val) => setState(() => _selectedAuthorityType = val),
                  ),
                  _buildTextInputField(
                    icon: Icons.contact_page_outlined,
                    controller: _primaryContactController,
                    label: "Primary Contact Person",
                  ),
                  _buildTextInputField(
                    icon: Icons.dialpad_outlined,
                    controller: _mobileNumberController,
                    label: "Authority Mobile Number",
                    keyboardType: TextInputType.phone,
                  ),
                  _buildTextInputField(
                    icon: Icons.home_work_outlined,
                    controller: _addressController,
                    label: "Address (building / society)",
                    maxLines: 2,
                  ),
                ],
              ),
            ),
          ),
          
          // Navigation Bottom Area
          Row(
            mainAxisAlignment: MainAxisAlignment.end,
            children: [
              _buildCircularActionButton(
                icon: Icons.arrow_forward,
                onTap: _nextStep,
              ),
            ],
          ),
        ],
      ),
    );
  }

  // ----------------------------------------------------
  // STEP 1: Parking Form
  // ----------------------------------------------------
  Widget _buildParkingStep() {
    return Padding(
      padding: const EdgeInsets.only(left: 24, right: 24, top: 32, bottom: 20),
      child: Column(
        children: [
          Expanded(
            child: SingleChildScrollView(
              physics: const BouncingScrollPhysics(),
              child: Column(
                children: [
                  _buildTextInputField(
                    icon: Icons.local_parking_rounded,
                    controller: _slotIdentityController,
                    label: "Slot Identity(EX. A024)",
                  ),
                  _buildDropdownField(
                    icon: Icons.directions_car_outlined,
                    value: _selectedVehicleType,
                    label: "Vehicle Type Allowed",
                    items: [
                      "Two Wheelers Only",
                      "Four Wheelers Only",
                      "Both (Two & Four)",
                      "Heavy Vehicles Only",
                    ],
                    onChanged: (val) => setState(() => _selectedVehicleType = val),
                  ),
                  _buildTextInputField(
                    icon: Icons.location_on_outlined,
                    controller: _locationController,
                    label: "Parking Location",
                  ),
                  _buildDropdownField(
                    icon: Icons.check_circle_outline_rounded,
                    value: _selectedAvailability,
                    label: "Availability",
                    items: [
                      "24/7 Available",
                      "Weekdays (9 AM - 6 PM)",
                      "Weekends Only",
                      "Custom Timing Slots",
                    ],
                    onChanged: (val) => setState(() => _selectedAvailability = val),
                  ),
                  _buildTextInputField(
                    icon: Icons.percent_outlined,
                    controller: _priceController,
                    label: "Pricing Per Half Hour (min -15 ,max - 40)",
                    keyboardType: TextInputType.number,
                  ),
                  _buildDropdownField(
                    icon: Icons.grid_view_outlined,
                    value: _selectedFeatures,
                    label: "Parking features",
                    items: [
                      "CCTV & Security Shield",
                      "Security Guard Patrol",
                      "Covered Parking Bays",
                      "CCTV, Guard & Covered All",
                    ],
                    onChanged: (val) => setState(() => _selectedFeatures = val),
                  ),
                ],
              ),
            ),
          ),
          
          // Navigation Bottom Area
          Center(
            child: _buildCircularActionButton(
              icon: Icons.keyboard_arrow_down,
              onTap: _nextStep,
            ),
          ),
        ],
      ),
    );
  }

  // ----------------------------------------------------
  // STEP 2: Device Form
  // ----------------------------------------------------
  Widget _buildDeviceStep() {
    return Padding(
      padding: const EdgeInsets.only(left: 24, right: 24, top: 32, bottom: 20),
      child: Column(
        children: [
          Expanded(
            child: SingleChildScrollView(
              physics: const BouncingScrollPhysics(),
              child: Column(
                children: [
                  _buildTextInputField(
                    icon: Icons.developer_board_outlined,
                    controller: _deviceIdController,
                    label: "Device ID (Ex. PQ2426 )",
                  ),
                  _buildTextInputField(
                    icon: Icons.local_parking_rounded,
                    controller: _linkingSlotController,
                    label: "Linking Parking Slot",
                  ),
                  _buildDropdownField(
                    icon: Icons.sensors_outlined,
                    value: _selectedDeviceType,
                    label: "Device Type",
                    items: [
                      "Smart Sensor Plate v1",
                      "IoT Barrier Gate v2",
                      "RF Reader Tag System",
                      "Camera Surveillance IoT",
                    ],
                    onChanged: (val) => setState(() => _selectedDeviceType = val),
                  ),
                  _buildTextInputField(
                    icon: Icons.wifi,
                    controller: _wifiUsernameController,
                    label: "Wifi Username",
                  ),
                  _buildTextInputField(
                    icon: Icons.key_outlined,
                    controller: _passwordController,
                    label: "Password",
                    obscureText: true,
                  ),
                ],
              ),
            ),
          ),
          
          const SizedBox(height: 12),

          // Upload button & Next action layout matching Figma
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Expanded(
                child: Padding(
                  padding: const EdgeInsets.only(right: 16.0),
                  child: DropletShimmerButton(
                    onTap: () {
                      setState(() {
                        _photosUploaded = true;
                      });
                      ScaffoldMessenger.of(context).showSnackBar(
                        SnackBar(
                          backgroundColor: const Color(0xFF283640),
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(15),
                          ),
                          content: const Text(
                            "Photos Uploaded Successfully!",
                            style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold),
                          ),
                        ),
                      );
                    },
                    text: _photosUploaded ? "Photos Selected" : "Upload Device Photos",
                    icon: Icons.upload_outlined,
                  ),
                ),
              ),
              _buildCircularActionButton(
                icon: Icons.arrow_forward,
                onTap: _nextStep,
              ),
            ],
          ),
        ],
      ),
    );
  }

  // ----------------------------------------------------
  // STEP 3: Payment Form (Wizard Final Step)
  // ----------------------------------------------------
  Widget _buildPaymentStep() {
    return Padding(
      padding: const EdgeInsets.only(left: 24, right: 24, top: 32, bottom: 20),
      child: Column(
        children: [
          Expanded(
            child: SingleChildScrollView(
              physics: const BouncingScrollPhysics(),
              child: Column(
                children: [
                  _buildTextInputField(
                    icon: Icons.person_outline,
                    controller: _cardHolderController,
                    label: "Account Holder Name",
                  ),
                  _buildTextInputField(
                    icon: Icons.credit_card,
                    controller: _cardNumberController,
                    label: "Card Number",
                    keyboardType: TextInputType.number,
                  ),
                  Row(
                    children: [
                      Expanded(
                        child: _buildTextInputField(
                          icon: Icons.calendar_today_outlined,
                          controller: _cardExpiryController,
                          label: "Expiry Date (MM/YY)",
                          keyboardType: TextInputType.datetime,
                        ),
                      ),
                      const SizedBox(width: 15),
                      Expanded(
                        child: _buildTextInputField(
                          icon: Icons.lock_outline,
                          controller: _cardCvvController,
                          label: "CVV",
                          obscureText: true,
                          keyboardType: TextInputType.number,
                        ),
                      ),
                    ],
                  ),
                  _buildDropdownField(
                    icon: Icons.account_balance_outlined,
                    value: _selectedBank,
                    label: "Bank Name",
                    items: [
                      "State Bank of India (SBI)",
                      "HDFC Bank",
                      "ICICI Bank",
                      "Axis Bank",
                      "Kotak Mahindra Bank",
                    ],
                    onChanged: (val) => setState(() => _selectedBank = val),
                  ),
                ],
              ),
            ),
          ),
          
          const SizedBox(height: 12),

          // Droplet button to Submit Listing
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Expanded(
                child: Padding(
                  padding: const EdgeInsets.only(right: 16.0),
                  child: DropletShimmerButton(
                    onTap: _submitListing,
                    text: "Proceed & Save Listing",
                    icon: Icons.check_circle_outline,
                  ),
                ),
              ),
              _buildCircularActionButton(
                icon: Icons.check,
                onTap: _submitListing,
              ),
            ],
          ),
        ],
      ),
    );
  }

  void _submitListing() async {
    final spotName = _slotIdentityController.text.trim().isNotEmpty
        ? _slotIdentityController.text.trim()
        : (_authorityNameController.text.trim().isNotEmpty
            ? '${_authorityNameController.text.trim()} Parking Bay'
            : 'Private Driveway Bay');

    final spotAddress = _locationController.text.trim().isNotEmpty
        ? _locationController.text.trim()
        : (_addressController.text.trim().isNotEmpty
            ? _addressController.text.trim()
            : 'Koregaon Park, Pune');

    final hourlyRate = double.tryParse(_priceController.text.trim()) ?? 50.0;
    final isEv = _selectedFeatures?.contains('EV') == true;

    final newSpot = ParkingSpot(
      id: 'host-spot-${DateTime.now().millisecondsSinceEpoch}',
      name: spotName,
      address: spotAddress,
      latitude: 18.5362,
      longitude: 73.8940,
      hourlyRate: hourlyRate,
      totalSlots: 1,
      imageUrl: 'assets/Parking_3.jpeg',
      rating: 5.0,
      reviewsCount: 1,
      isCovered: true,
      hasEvCharging: isEv,
      distanceKm: 0.5,
      estimatedMinutes: 3,
    );

    // Dispatch host publication notification
    try {
      ref.read(notificationControllerProvider.notifier).addNotification(
            ParqNotification(
              id: 'host-${DateTime.now().millisecondsSinceEpoch}',
              title: 'Host Listing Published! 🏡',
              message:
                  'Your space at $spotName ($spotAddress) is active and available for bookings.',
              timestamp: DateTime.now(),
              type: ParqNotificationType.general,
              isRead: false,
              actionRoute: '/home',
            ),
          );
    } catch (_) {}

    if (!mounted) return;

    // Show success dialog and return home
    showDialog(
      context: context,
      barrierColor: Colors.black87,
      builder: (context) => BackdropFilter(
        filter: ImageFilter.blur(sigmaX: 12, sigmaY: 12),
        child: AlertDialog(
          backgroundColor: const Color(0xFF141C21).withOpacity(0.95),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(30),
            side: BorderSide(color: Colors.white.withOpacity(0.08)),
          ),
          title: const Center(
            child: Icon(
              Icons.check_circle,
              color: Color(0xFF00E5FF),
              size: 54,
            ),
          ),
          content: Text(
            'Your host listing "$spotName" is now live and listed on ParQ!',
            textAlign: TextAlign.center,
            style: const TextStyle(color: Colors.white, fontSize: 16),
          ),
          actionsAlignment: MainAxisAlignment.center,
          actions: [
            TextButton(
              onPressed: () {
                Navigator.pop(context); // Close dialog
                context.go('/home'); // Go home
              },
              child: Container(
                padding:
                    const EdgeInsets.symmetric(horizontal: 24, vertical: 12),
                decoration: BoxDecoration(
                  color: const Color(0xFF00E5FF).withOpacity(0.15),
                  borderRadius: BorderRadius.circular(20),
                  border: Border.all(
                      color: const Color(0xFF00E5FF).withOpacity(0.3)),
                ),
                child: const Text(
                  'View on Map',
                  style: TextStyle(
                      color: Color(0xFF00E5FF), fontWeight: FontWeight.bold),
                ),
              ),
            )
          ],
        ),
      ),
    );
  }

  // ----------------------------------------------------
  // Custom Reusable Field UI Builders
  // ----------------------------------------------------
  Widget _buildTextInputField({
    required IconData icon,
    required TextEditingController controller,
    required String label,
    TextInputType keyboardType = TextInputType.text,
    bool obscureText = false,
    int maxLines = 1,
  }) {
    return Column(
      children: [
        Padding(
          padding: const EdgeInsets.symmetric(vertical: 6),
          child: Row(
            crossAxisAlignment: maxLines > 1 ? CrossAxisAlignment.start : CrossAxisAlignment.center,
            children: [
              Padding(
                padding: EdgeInsets.only(top: maxLines > 1 ? 12 : 0, left: 4),
                child: Icon(
                  icon,
                  color: Colors.white.withOpacity(0.7),
                  size: 24,
                ),
              ),
              // Custom vertical divider line separator
              Container(
                width: 1.2,
                height: maxLines > 1 ? 40 : 22,
                margin: const EdgeInsets.symmetric(horizontal: 16),
                color: Colors.white.withOpacity(0.12),
              ),
              Expanded(
                child: TextField(
                  controller: controller,
                  keyboardType: keyboardType,
                  obscureText: obscureText,
                  maxLines: maxLines,
                  style: const TextStyle(
                    color: Colors.white,
                    fontSize: 15,
                  ),
                  decoration: InputDecoration(
                    hintText: label,
                    hintStyle: TextStyle(
                      color: Colors.white.withOpacity(0.4),
                      fontSize: 15,
                    ),
                    border: InputBorder.none,
                    contentPadding: const EdgeInsets.symmetric(vertical: 12),
                  ),
                ),
              ),
            ],
          ),
        ),
        // Horizontal divider separating items
        Divider(
          color: Colors.white.withOpacity(0.08),
          height: 1,
          thickness: 1.0,
        ),
        const SizedBox(height: 8),
      ],
    );
  }

  Widget _buildDropdownField({
    required IconData icon,
    required String? value,
    required String label,
    required List<String> items,
    required ValueChanged<String?> onChanged,
  }) {
    return Column(
      children: [
        GestureDetector(
          onTap: () async {
            final val = await showGlassmorphicDropdown(
              context: context,
              title: label,
              items: items,
              selectedItem: value,
            );
            if (val != null) {
              onChanged(val);
            }
          },
          behavior: HitTestBehavior.opaque,
          child: Padding(
            padding: const EdgeInsets.symmetric(vertical: 6),
            child: Row(
              children: [
                Padding(
                  padding: const EdgeInsets.only(left: 4.0),
                  child: Icon(
                    icon,
                    color: Colors.white.withOpacity(0.7),
                    size: 24,
                  ),
                ),
                // Custom vertical divider line separator
                Container(
                  width: 1.2,
                  height: 22,
                  margin: const EdgeInsets.symmetric(horizontal: 16),
                  color: Colors.white.withOpacity(0.12),
                ),
                Expanded(
                  child: Text(
                    value ?? label,
                    style: TextStyle(
                      color: value != null ? Colors.white : Colors.white.withOpacity(0.4),
                      fontSize: 15,
                    ),
                  ),
                ),
                Icon(
                  Icons.keyboard_arrow_down,
                  color: Colors.white.withOpacity(0.7),
                  size: 22,
                ),
                const SizedBox(width: 4),
              ],
            ),
          ),
        ),
        const SizedBox(height: 10),
        Divider(
          color: Colors.white.withOpacity(0.08),
          height: 1,
          thickness: 1.0,
        ),
        const SizedBox(height: 8),
      ],
    );
  }

  Widget _buildCircularActionButton({
    required IconData icon,
    required VoidCallback onTap,
  }) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        width: 48,
        height: 48,
        decoration: BoxDecoration(
          shape: BoxShape.circle,
          border: Border.all(
            color: Colors.white.withOpacity(0.24),
            width: 1.5,
          ),
          gradient: LinearGradient(
            colors: [
              Colors.white.withOpacity(0.08),
              Colors.transparent,
            ],
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
          ),
        ),
        child: Icon(
          icon,
          color: Colors.white,
          size: 24,
        ),
      ),
    );
  }
}
