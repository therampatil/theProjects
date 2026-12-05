import 'dart:typed_data';
import 'dart:ui';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:image_picker/image_picker.dart';
import 'package:video_player/video_player.dart';
import 'package:font_awesome_flutter/font_awesome_flutter.dart';
import 'package:go_router/go_router.dart';
import 'package:shimmer/shimmer.dart';
import '../controllers/auth_controller.dart';

class CarDetailsScreen extends ConsumerStatefulWidget {
  const CarDetailsScreen({super.key});

  @override
  ConsumerState<CarDetailsScreen> createState() => _CarDetailsScreenState();
}

class _CarDetailsScreenState extends ConsumerState<CarDetailsScreen> {
  late VideoPlayerController _videoController;

  // Vehicle Type Selection: 'Car' vs 'Bike'
  String _vehicleType = 'Car'; // 'Car' or 'Bike'

  // Form Controllers
  final TextEditingController _vehicleNumberController = TextEditingController();
  final TextEditingController _phoneNumberController = TextEditingController();
  final TextEditingController _customBrandController = TextEditingController();
  final TextEditingController _customModelController = TextEditingController();

  String? _selectedBrand;
  String? _selectedModel;

  // Document 2 ID Type: Aadhaar vs PAN
  String _idDocumentType = 'Aadhaar'; // 'Aadhaar' or 'PAN'

  // Image Upload States (bytes and filenames)
  Uint8List? _vehiclePhotoBytes;
  String? _vehiclePhotoName;

  Uint8List? _dlBytes;
  String? _dlFileName;

  Uint8List? _idBytes;
  String? _idFileName;

  bool _isSubmitting = false;

  // Detailed Indian Market Automobile Database
  static const Map<String, List<String>> _carBrandModels = {
    'Maruti Suzuki': [
      'Swift',
      'Baleno',
      'Brezza',
      'Dzire',
      'Ertiga',
      'Fronx',
      'Grand Vitara',
      'WagonR',
      'Alto K10',
      'Ciaz',
      'Jimny',
      'XL6',
      'Invicto',
      'Ignis',
      'Other',
    ],
    'Hyundai': [
      'Creta',
      'Venue',
      'i20',
      'Verna',
      'Exter',
      'Grand i10 Nios',
      'Alcazar',
      'Tucson',
      'Aura',
      'Ioniq 5',
      'Other',
    ],
    'Tata Motors': [
      'Nexon',
      'Punch',
      'Harrier',
      'Safari',
      'Tiago',
      'Altroz',
      'Curvv',
      'Tigor',
      'Nexon EV',
      'Punch EV',
      'Tiago EV',
      'Other',
    ],
    'Mahindra': [
      'Thar',
      'Thar Roxx',
      'XUV700',
      'Scorpio-N',
      'Scorpio Classic',
      'XUV 3XO',
      'Bolero',
      'Bolero Neo',
      'XUV400 EV',
      'Other',
    ],
    'Toyota': [
      'Fortuner',
      'Innova Crysta',
      'Innova Hycross',
      'Urban Cruiser Hyryder',
      'Glanza',
      'Hilux',
      'Rumion',
      'Camry',
      'Other',
    ],
    'Kia': [
      'Seltos',
      'Sonet',
      'Carens',
      'EV6',
      'Carnival',
      'Other',
    ],
    'Honda': [
      'City',
      'Elevate',
      'Amaze',
      'WR-V',
      'Jazz',
      'Civic',
      'Other',
    ],
    'Volkswagen': [
      'Virtus',
      'Taigun',
      'Tiguan',
      'Polo',
      'Vento',
      'Other',
    ],
    'Skoda': [
      'Slavia',
      'Kushaq',
      'Kodiaq',
      'Superb',
      'Octavia',
      'Other',
    ],
    'MG Motor': [
      'Hector',
      'Astor',
      'ZS EV',
      'Comet EV',
      'Windsor EV',
      'Gloster',
      'Other',
    ],
    'Renault': [
      'Kwid',
      'Triber',
      'Kiger',
      'Duster',
      'Other',
    ],
    'Nissan': [
      'Magnite',
      'X-Trail',
      'Kicks',
      'Other',
    ],
    'BMW': [
      '3 Series',
      '5 Series',
      '7 Series',
      'X1',
      'X3',
      'X5',
      'X7',
      'i4',
      'iX',
      'Other',
    ],
    'Mercedes-Benz': [
      'A-Class',
      'C-Class',
      'E-Class',
      'S-Class',
      'GLA',
      'GLB',
      'GLC',
      'GLE',
      'GLS',
      'Other',
    ],
    'Audi': [
      'A4',
      'A6',
      'Q3',
      'Q5',
      'Q7',
      'Q8',
      'e-tron',
      'Other',
    ],
    'Other': [
      'Sedan',
      'Hatchback',
      'SUV',
      'MUV / Van',
      'Electric Vehicle',
      'Other',
    ],
  };

  static const Map<String, List<String>> _bikeBrandModels = {
    'Hero MotoCorp': [
      'Splendor Plus',
      'HF Deluxe',
      'Glamour',
      'Passion Pro',
      'Xpulse 200',
      'Karizma XMR',
      'Mavrick 440',
      'Xtreme 160R',
      'Xtreme 125R',
      'Destini 125',
      'Pleasure Plus',
      'Other',
    ],
    'Honda 2Wheelers': [
      'Activa 6G',
      'Activa 125',
      'Shine 125',
      'SP 125',
      'Dio 110',
      'Unicorn',
      'CB350 / H\'ness',
      'Hornet 2.0',
      'CB200X',
      'Dio 125',
      'Other',
    ],
    'TVS': [
      'Jupiter',
      'Jupiter 125',
      'Apache RTR 160 4V',
      'Apache RTR 200 4V',
      'Apache RR 310',
      'Raider 125',
      'Ntorq 125',
      'Ronin',
      'iQube Electric',
      'Sport',
      'Radeon',
      'Other',
    ],
    'Bajaj Auto': [
      'Pulsar 150',
      'Pulsar NS200',
      'Pulsar N160',
      'Pulsar 125',
      'Pulsar RS200',
      'Pulsar NS400Z',
      'Platina 100',
      'Platina 110',
      'Avenger Cruise 220',
      'Chetak EV',
      'Dominar 400',
      'Freedom 125 (CNG)',
      'Other',
    ],
    'Royal Enfield': [
      'Classic 350',
      'Hunter 350',
      'Bullet 350',
      'Meteor 350',
      'Himalayan 450',
      'Guerrilla 450',
      'Interceptor 650',
      'Continental GT 650',
      'Super Meteor 650',
      'Shotgun 650',
      'Other',
    ],
    'Yamaha': [
      'FZ-S FI',
      'MT-15 V2',
      'YZF R15 V4',
      'RayZR 125',
      'Aerox 155',
      'FZ-X',
      'Fascino 125',
      'R3',
      'Other',
    ],
    'Suzuki 2Wheelers': [
      'Access 125',
      'Burgman Street',
      'Gixxer SF',
      'Gixxer 150/250',
      'Avenis 125',
      'V-Strom SX 250',
      'Hayabusa',
      'Other',
    ],
    'KTM': [
      '200 Duke',
      '250 Duke',
      '390 Duke',
      'RC 200',
      'RC 390',
      '390 Adventure',
      '250 Adventure',
      'Other',
    ],
    'Ather Energy': [
      '450X',
      '450S',
      '450 Apex',
      'Rizta',
      'Other',
    ],
    'Ola Electric': [
      'S1 Pro Gen 2',
      'S1 Air',
      'S1 X',
      'Roadster',
      'Other',
    ],
    'Jawa / Yezdi': [
      'Jawa 42',
      'Jawa 350',
      'Yezdi Roadster',
      'Yezdi Adventure',
      'Yezdi Scrambler',
      'Jawa Perak',
      'Other',
    ],
    'Kawasaki': [
      'Ninja 300',
      'Ninja 400',
      'Ninja 500',
      'Ninja 650',
      'Ninja ZX-10R',
      'Z650',
      'Z900',
      'Other',
    ],
    'Other': [
      'Motorcycle',
      'Scooter / Moped',
      'Electric Scooter',
      'Cruiser',
      'Sports Bike',
      'Other',
    ],
  };

  List<String> get _brands => _vehicleType == 'Car'
      ? _carBrandModels.keys.toList()
      : _bikeBrandModels.keys.toList();

  List<String> get _models {
    if (_selectedBrand == null) return [];
    if (_vehicleType == 'Car') {
      return _carBrandModels[_selectedBrand] ?? ['Other'];
    } else {
      return _bikeBrandModels[_selectedBrand] ?? ['Other'];
    }
  }

  @override
  void initState() {
    super.initState();
    _videoController =
        VideoPlayerController.asset('assets/car_details_page_vid.mp4')
          ..initialize().then((_) {
            _videoController.setLooping(true);
            _videoController.play();
            _videoController.setVolume(0);
            if (mounted) setState(() {});
          }).catchError((error) {
            debugPrint('Video initialization failed: $error');
          });
  }

  @override
  void dispose() {
    _videoController.dispose();
    _vehicleNumberController.dispose();
    _phoneNumberController.dispose();
    _customBrandController.dispose();
    _customModelController.dispose();
    super.dispose();
  }

  Future<void> _pickImage({
    required ImageSource source,
    required Function(Uint8List bytes, String name) onPicked,
  }) async {
    try {
      final picker = ImagePicker();
      final pickedFile = await picker.pickImage(
        source: source,
        maxWidth: 1600,
        maxHeight: 1600,
        imageQuality: 85,
      );
      if (pickedFile != null) {
        final bytes = await pickedFile.readAsBytes();
        onPicked(bytes, pickedFile.name);
      }
    } catch (e) {
      debugPrint('Image pick error: $e');
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Could not access camera/gallery: $e'),
            backgroundColor: Colors.redAccent,
          ),
        );
      }
    }
  }

  void _showImageSourcePicker({
    required String title,
    required String subtitle,
    required Function(Uint8List bytes, String name) onPicked,
  }) {
    showModalBottomSheet(
      context: context,
      backgroundColor: const Color(0xFF1E293B),
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
      ),
      builder: (ctx) {
        return SafeArea(
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 16),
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
                const SizedBox(height: 16),
                Text(
                  title,
                  style: const TextStyle(
                    color: Colors.white,
                    fontSize: 16,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  subtitle,
                  style: TextStyle(
                    color: Colors.white.withOpacity(0.65),
                    fontSize: 12,
                  ),
                ),
                const SizedBox(height: 20),
                Row(
                  children: [
                    Expanded(
                      child: InkWell(
                        onTap: () {
                          Navigator.pop(ctx);
                          _pickImage(
                            source: ImageSource.camera,
                            onPicked: onPicked,
                          );
                        },
                        borderRadius: BorderRadius.circular(16),
                        child: Container(
                          padding: const EdgeInsets.symmetric(vertical: 18),
                          decoration: BoxDecoration(
                            color: Colors.white.withOpacity(0.06),
                            borderRadius: BorderRadius.circular(16),
                            border:
                                Border.all(color: Colors.white.withOpacity(0.1)),
                          ),
                          child: const Column(
                            children: [
                              Icon(Icons.camera_alt_rounded,
                                  color: Color(0xFF00E5FF), size: 28),
                              SizedBox(height: 8),
                              Text('Camera',
                                  style: TextStyle(
                                      color: Colors.white,
                                      fontWeight: FontWeight.w600)),
                            ],
                          ),
                        ),
                      ),
                    ),
                    const SizedBox(width: 14),
                    Expanded(
                      child: InkWell(
                        onTap: () {
                          Navigator.pop(ctx);
                          _pickImage(
                            source: ImageSource.gallery,
                            onPicked: onPicked,
                          );
                        },
                        borderRadius: BorderRadius.circular(16),
                        child: Container(
                          padding: const EdgeInsets.symmetric(vertical: 18),
                          decoration: BoxDecoration(
                            color: Colors.white.withOpacity(0.06),
                            borderRadius: BorderRadius.circular(16),
                            border:
                                Border.all(color: Colors.white.withOpacity(0.1)),
                          ),
                          child: const Column(
                            children: [
                              Icon(Icons.photo_library_rounded,
                                  color: Color(0xFF00E5FF), size: 28),
                              SizedBox(height: 8),
                              Text('Gallery',
                                  style: TextStyle(
                                      color: Colors.white,
                                      fontWeight: FontWeight.w600)),
                            ],
                          ),
                        ),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 12),
              ],
            ),
          ),
        );
      },
    );
  }

  void _showWarningSnackBar(String message) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Row(
          children: [
            const Icon(Icons.warning_amber_rounded, color: Colors.white),
            const SizedBox(width: 10),
            Expanded(child: Text(message)),
          ],
        ),
        backgroundColor: Colors.orange.shade800,
        behavior: SnackBarBehavior.floating,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
        margin: const EdgeInsets.all(16),
      ),
    );
  }

  Future<bool> _handleSaveCar() async {
    final vehicleNumber = _vehicleNumberController.text.trim();
    if (vehicleNumber.isEmpty) {
      _showWarningSnackBar('Please enter your ${_vehicleType.toLowerCase()} license plate number.');
      return false;
    }

    if (_vehiclePhotoBytes == null) {
      _showWarningSnackBar(
          'Please upload a photo of your ${_vehicleType.toLowerCase()} with the number plate visible properly.');
      return false;
    }

    if (_dlBytes == null) {
      _showWarningSnackBar('Please upload an image of your Driving Licence.');
      return false;
    }

    if (_idBytes == null) {
      _showWarningSnackBar(
          'Please upload an image of your $_idDocumentType Card.');
      return false;
    }

    final finalBrand = _selectedBrand == 'Other' && _customBrandController.text.trim().isNotEmpty
        ? _customBrandController.text.trim()
        : (_selectedBrand ?? (_vehicleType == 'Car' ? 'Four-Wheeler' : 'Two-Wheeler'));

    final finalModel = _selectedModel == 'Other' && _customModelController.text.trim().isNotEmpty
        ? _customModelController.text.trim()
        : (_selectedModel ?? 'Standard');

    setState(() => _isSubmitting = true);

    final success =
        await ref.read(authControllerProvider.notifier).completeDriverRegistration(
              licensePlate: vehicleNumber,
              brand: finalBrand,
              model: finalModel,
              vehicleType: _vehicleType,
              phoneNumber: _phoneNumberController.text.trim(),
              vehiclePhotoBytes: _vehiclePhotoBytes,
              vehiclePhotoName: _vehiclePhotoName,
              drivingLicenseBytes: _dlBytes,
              drivingLicenseName: _dlFileName,
              idDocumentType: _idDocumentType,
              idDocumentBytes: _idBytes,
              idDocumentName: _idFileName,
            );

    if (!mounted) return false;
    setState(() => _isSubmitting = false);

    if (success) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: const Row(
            children: [
              Icon(Icons.check_circle_outline, color: Colors.white),
              SizedBox(width: 10),
              Expanded(
                child: Text(
                  'Verification images submitted successfully! Welcome to ParQ.',
                  style: TextStyle(fontWeight: FontWeight.w600),
                ),
              ),
            ],
          ),
          backgroundColor: Colors.teal,
          behavior: SnackBarBehavior.floating,
          shape:
              RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
          margin: const EdgeInsets.all(16),
        ),
      );
      context.go('/home');
      return true;
    } else {
      final error = ref.read(authControllerProvider).errorMessage ??
          'Failed to complete registration';
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Row(
            children: [
              const Icon(Icons.error_outline, color: Colors.white),
              const SizedBox(width: 10),
              Expanded(child: Text(error)),
            ],
          ),
          backgroundColor: Colors.redAccent.shade700,
          behavior: SnackBarBehavior.floating,
          shape:
              RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
          margin: const EdgeInsets.all(16),
        ),
      );
      return false;
    }
  }

  @override
  Widget build(BuildContext context) {
    final user = ref.watch(authControllerProvider).user;
    final driverDisplayName = (user?.fullName.isNotEmpty ?? false)
        ? user!.fullName.split(' ').first
        : 'Driver';

    return Scaffold(
      body: Container(
        width: double.infinity,
        height: double.infinity,
        decoration: const BoxDecoration(
          gradient: RadialGradient(
            center: Alignment.topCenter,
            radius: 1.5,
            colors: [
              Color(0xff35506A),
              Color(0xff21384B),
              Color(0xff10161D),
            ],
          ),
        ),
        child: SafeArea(
          bottom: false,
          child: Column(
            children: [
              // Top Video Banner with Overlay & Back Button
              _buildVideoSection(driverDisplayName),

              const SizedBox(height: 12),

              // Title Header with Logo
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 24),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Image.asset(
                      'assets/parq_logo.png',
                      height: 22,
                      fit: BoxFit.contain,
                    ),
                    const SizedBox(width: 8),
                    Container(
                      width: 4,
                      height: 4,
                      decoration: const BoxDecoration(
                        color: Color(0xffA0B2C6),
                        shape: BoxShape.circle,
                      ),
                    ),
                    const SizedBox(width: 8),
                    Text(
                      "DRIVER & VEHICLE VERIFICATION",
                      style: TextStyle(
                        color: Colors.white.withOpacity(0.9),
                        fontSize: 11,
                        fontWeight: FontWeight.w700,
                        letterSpacing: 1.2,
                      ),
                    ),
                  ],
                ),
              ),

              const SizedBox(height: 10),

              // Glassmorphic Form Section
              Expanded(
                child: _buildFormSection(),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildVideoSection(String driverName) {
    return Container(
      height: 190,
      margin: const EdgeInsets.fromLTRB(16, 6, 16, 0),
      decoration: BoxDecoration(
        color: Colors.black,
        borderRadius: BorderRadius.circular(28),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.4),
            blurRadius: 25,
            offset: const Offset(0, 8),
          ),
        ],
      ),
      child: ClipRRect(
        borderRadius: BorderRadius.circular(28),
        child: Stack(
          alignment: Alignment.center,
          children: [
            Positioned.fill(
              child: CustomPaint(
                painter: RoadLinesPainter(),
              ),
            ),

            if (_videoController.value.isInitialized)
              Positioned.fill(
                child: FittedBox(
                  fit: BoxFit.cover,
                  child: SizedBox(
                    width: _videoController.value.size.width,
                    height: _videoController.value.size.height,
                    child: VideoPlayer(_videoController),
                  ),
                ),
              )
            else
              const Center(
                  child: CircularProgressIndicator(color: Colors.white24)),

            // Cohesive Video Gradient Tint
            Positioned.fill(
              child: Container(
                decoration: BoxDecoration(
                  gradient: LinearGradient(
                    begin: Alignment.topCenter,
                    end: Alignment.bottomCenter,
                    colors: [
                      Colors.black.withOpacity(0.2),
                      const Color(0xff10161D).withOpacity(0.80),
                    ],
                  ),
                ),
              ),
            ),

            // Driver Greeting
            Positioned(
              bottom: 16,
              left: 18,
              right: 18,
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'Hello, $driverName',
                    style: const TextStyle(
                      color: Colors.white,
                      fontSize: 22,
                      fontWeight: FontWeight.w800,
                      letterSpacing: -0.5,
                      shadows: [
                        Shadow(
                          color: Colors.black54,
                          blurRadius: 8,
                          offset: Offset(0, 2),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 2),
                  Text(
                    'Upload images of your driving licence, Aadhaar or PAN, and vehicle photo for verification.',
                    style: TextStyle(
                      color: Colors.white.withOpacity(0.85),
                      fontSize: 11.5,
                      fontWeight: FontWeight.w400,
                    ),
                  ),
                ],
              ),
            ),

            // Top-Most Interactive Glass Back Button
            Positioned(
              top: 12,
              left: 12,
              child: ClipRRect(
                borderRadius: BorderRadius.circular(18),
                child: BackdropFilter(
                  filter: ImageFilter.blur(sigmaX: 10, sigmaY: 10),
                  child: Container(
                    width: 36,
                    height: 36,
                    decoration: BoxDecoration(
                      color: Colors.white.withOpacity(0.12),
                      borderRadius: BorderRadius.circular(18),
                      border: Border.all(
                        color: Colors.white.withOpacity(0.2),
                        width: 1.2,
                      ),
                    ),
                    child: Material(
                      color: Colors.transparent,
                      child: InkWell(
                        borderRadius: BorderRadius.circular(18),
                        onTap: () {
                          if (context.canPop()) {
                            context.pop();
                          } else {
                            context.go('/home');
                          }
                        },
                        child: const Center(
                          child: Icon(
                            Icons.arrow_back_ios_new_rounded,
                            color: Colors.white,
                            size: 15,
                          ),
                        ),
                      ),
                    ),
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildFormSection() {
    return Container(
      width: double.infinity,
      margin: const EdgeInsets.fromLTRB(16, 0, 16, 0),
      child: ClipRRect(
        borderRadius: const BorderRadius.vertical(top: Radius.circular(30)),
        child: BackdropFilter(
          filter: ImageFilter.blur(sigmaX: 20, sigmaY: 20),
          child: Container(
            padding: const EdgeInsets.fromLTRB(20, 22, 20, 20),
            decoration: BoxDecoration(
              gradient: const LinearGradient(
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
                colors: [
                  Color(0xff6B7E96),
                  Color(0xff233543),
                ],
              ),
              borderRadius:
                  const BorderRadius.vertical(top: Radius.circular(30)),
              border: Border.all(
                color: Colors.white.withOpacity(0.20),
                width: 1.4,
              ),
              boxShadow: [
                BoxShadow(
                  color: Colors.black.withOpacity(0.45),
                  blurRadius: 30,
                  offset: const Offset(0, -5),
                ),
              ],
            ),
            child: SingleChildScrollView(
              physics: const BouncingScrollPhysics(),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // Section 1 Header: Vehicle Info
                  _buildSectionBadge(
                    icon: _vehicleType == 'Car'
                        ? Icons.directions_car_rounded
                        : Icons.two_wheeler_rounded,
                    title: '1. VEHICLE DETAILS',
                  ),
                  const SizedBox(height: 12),

                  // Vehicle Type Toggle (Car vs Bike)
                  _buildVehicleTypeSelector(),
                  const SizedBox(height: 14),

                  Text(
                    '$_vehicleType License Plate *',
                    style: const TextStyle(
                      color: Colors.white,
                      fontSize: 12.5,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                  const SizedBox(height: 6),
                  _buildGlassField(
                    controller: _vehicleNumberController,
                    hint: _vehicleType == 'Car' ? 'MH 12 AB 1234' : 'MH 12 CD 5678',
                    icon: FontAwesomeIcons.idCard,
                  ),

                  const SizedBox(height: 14),

                  const Text(
                    'Driver Contact Number',
                    style: TextStyle(
                      color: Colors.white,
                      fontSize: 12.5,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                  const SizedBox(height: 6),
                  _buildGlassField(
                    controller: _phoneNumberController,
                    hint: '+91 98765 43210',
                    icon: FontAwesomeIcons.phone,
                    keyboardType: TextInputType.phone,
                  ),

                  const SizedBox(height: 14),

                  Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            const Text(
                              'Brand',
                              style: TextStyle(
                                color: Colors.white,
                                fontSize: 12.5,
                                fontWeight: FontWeight.w600,
                              ),
                            ),
                            const SizedBox(height: 6),
                            _buildGlassDropdown(
                              hint: 'Select Brand',
                              value: _selectedBrand,
                              items: _brands,
                              icon: _vehicleType == 'Car'
                                  ? FontAwesomeIcons.car
                                  : FontAwesomeIcons.motorcycle,
                              onChanged: (val) {
                                setState(() {
                                  _selectedBrand = val;
                                  _selectedModel = null;
                                  _customBrandController.clear();
                                  _customModelController.clear();
                                });
                              },
                            ),
                          ],
                        ),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            const Text(
                              'Model',
                              style: TextStyle(
                                color: Colors.white,
                                fontSize: 12.5,
                                fontWeight: FontWeight.w600,
                              ),
                            ),
                            const SizedBox(height: 6),
                            _buildGlassDropdown(
                              hint: _selectedBrand == null
                                  ? 'Select Brand first'
                                  : 'Select Model',
                              value: _selectedModel,
                              items: _models,
                              icon: FontAwesomeIcons.cogs,
                              enabled: _selectedBrand != null,
                              onChanged: (val) {
                                setState(() {
                                  _selectedModel = val;
                                  _customModelController.clear();
                                });
                              },
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),

                  // If custom brand / model selected ('Other')
                  if (_selectedBrand == 'Other') ...[
                    const SizedBox(height: 10),
                    _buildGlassField(
                      controller: _customBrandController,
                      hint: 'Enter your ${_vehicleType.toLowerCase()} brand name',
                      icon: FontAwesomeIcons.tag,
                    ),
                  ],
                  if (_selectedModel == 'Other') ...[
                    const SizedBox(height: 10),
                    _buildGlassField(
                      controller: _customModelController,
                      hint: 'Enter your ${_vehicleType.toLowerCase()} model name',
                      icon: FontAwesomeIcons.tag,
                    ),
                  ],

                  const SizedBox(height: 18),

                  // Vehicle Photo with Number Plate Requirement
                  _buildDocumentUploadCard(
                    title: 'Photo of $_vehicleType with Number Plate Visible *',
                    subtitle:
                        'Capture clear front or rear view of your ${_vehicleType.toLowerCase()} with number plate clearly readable',
                    icon: Icons.camera_alt_outlined,
                    bytes: _vehiclePhotoBytes,
                    fileName: _vehiclePhotoName,
                    badgeText: 'Plate Must Be Readable',
                    onPick: () => _showImageSourcePicker(
                      title: '$_vehicleType Photo with Number Plate',
                      subtitle:
                          'Make sure the ${_vehicleType.toLowerCase()} license plate is clearly readable.',
                      onPicked: (bytes, name) {
                        setState(() {
                          _vehiclePhotoBytes = bytes;
                          _vehiclePhotoName = name;
                        });
                      },
                    ),
                    onRemove: () {
                      setState(() {
                        _vehiclePhotoBytes = null;
                        _vehiclePhotoName = null;
                      });
                    },
                  ),

                  const SizedBox(height: 24),

                  // Section 2 Header: Driver Verification Documents
                  _buildSectionBadge(
                    icon: Icons.verified_user_rounded,
                    title: '2. VERIFICATION DOCUMENTS',
                  ),
                  const SizedBox(height: 6),
                  Text(
                    'Upload clear photos of your Driving Licence and Identity Proof.',
                    style: TextStyle(
                      color: Colors.white.withOpacity(0.7),
                      fontSize: 11.5,
                    ),
                  ),
                  const SizedBox(height: 14),

                  // Document 1: Driving Licence Image
                  _buildDocumentUploadCard(
                    title: 'Driving Licence Image *',
                    subtitle: 'Upload clear photo/scan of your driving licence',
                    icon: Icons.badge_outlined,
                    bytes: _dlBytes,
                    fileName: _dlFileName,
                    badgeText: 'Driving Licence Image',
                    onPick: () => _showImageSourcePicker(
                      title: 'Driving Licence Image',
                      subtitle: 'Ensure your DL photo and details are clearly legible.',
                      onPicked: (bytes, name) {
                        setState(() {
                          _dlBytes = bytes;
                          _dlFileName = name;
                        });
                      },
                    ),
                    onRemove: () {
                      setState(() {
                        _dlBytes = null;
                        _dlFileName = null;
                      });
                    },
                  ),

                  const SizedBox(height: 18),

                  // Document 2: Identity Proof (Aadhaar or PAN) Selector & Image
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      const Text(
                        'Identity Proof Image *',
                        style: TextStyle(
                          color: Colors.white,
                          fontSize: 12.5,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                      Container(
                        padding: const EdgeInsets.symmetric(
                            horizontal: 6, vertical: 2),
                        decoration: BoxDecoration(
                          color: const Color(0xFF00E5FF).withOpacity(0.15),
                          borderRadius: BorderRadius.circular(6),
                        ),
                        child: const Text(
                          'Choose Aadhaar or PAN',
                          style: TextStyle(
                            color: Color(0xFF00E5FF),
                            fontSize: 10,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 8),

                  // Segmented Selector for Aadhaar / PAN
                  Container(
                    padding: const EdgeInsets.all(4),
                    decoration: BoxDecoration(
                      color: Colors.black.withOpacity(0.35),
                      borderRadius: BorderRadius.circular(14),
                      border: Border.all(
                        color: Colors.white.withOpacity(0.15),
                      ),
                    ),
                    child: Row(
                      children: [
                        Expanded(
                          child: InkWell(
                            onTap: () => setState(() => _idDocumentType = 'Aadhaar'),
                            borderRadius: BorderRadius.circular(10),
                            child: AnimatedContainer(
                              duration: const Duration(milliseconds: 200),
                              padding: const EdgeInsets.symmetric(vertical: 10),
                              decoration: BoxDecoration(
                                color: _idDocumentType == 'Aadhaar'
                                    ? const Color(0xFF00E5FF).withOpacity(0.25)
                                    : Colors.transparent,
                                borderRadius: BorderRadius.circular(10),
                                border: _idDocumentType == 'Aadhaar'
                                    ? Border.all(
                                        color: const Color(0xFF00E5FF)
                                            .withOpacity(0.6),
                                      )
                                    : null,
                              ),
                              child: Row(
                                mainAxisAlignment: MainAxisAlignment.center,
                                children: [
                                  Icon(
                                    Icons.fingerprint_rounded,
                                    size: 16,
                                    color: _idDocumentType == 'Aadhaar'
                                        ? const Color(0xFF00E5FF)
                                        : Colors.white60,
                                  ),
                                  const SizedBox(width: 8),
                                  Text(
                                    'Aadhaar Card',
                                    style: TextStyle(
                                      color: _idDocumentType == 'Aadhaar'
                                          ? Colors.white
                                          : Colors.white60,
                                      fontWeight: _idDocumentType == 'Aadhaar'
                                          ? FontWeight.bold
                                          : FontWeight.normal,
                                      fontSize: 12.5,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          ),
                        ),
                        const SizedBox(width: 4),
                        Expanded(
                          child: InkWell(
                            onTap: () => setState(() => _idDocumentType = 'PAN'),
                            borderRadius: BorderRadius.circular(10),
                            child: AnimatedContainer(
                              duration: const Duration(milliseconds: 200),
                              padding: const EdgeInsets.symmetric(vertical: 10),
                              decoration: BoxDecoration(
                                color: _idDocumentType == 'PAN'
                                    ? const Color(0xFF00E5FF).withOpacity(0.25)
                                    : Colors.transparent,
                                borderRadius: BorderRadius.circular(10),
                                border: _idDocumentType == 'PAN'
                                    ? Border.all(
                                        color: const Color(0xFF00E5FF)
                                            .withOpacity(0.6),
                                      )
                                    : null,
                              ),
                              child: Row(
                                mainAxisAlignment: MainAxisAlignment.center,
                                children: [
                                  Icon(
                                    Icons.credit_card_rounded,
                                    size: 16,
                                    color: _idDocumentType == 'PAN'
                                        ? const Color(0xFF00E5FF)
                                        : Colors.white60,
                                  ),
                                  const SizedBox(width: 8),
                                  Text(
                                    'PAN Card',
                                    style: TextStyle(
                                      color: _idDocumentType == 'PAN'
                                          ? Colors.white
                                          : Colors.white60,
                                      fontWeight: _idDocumentType == 'PAN'
                                          ? FontWeight.bold
                                          : FontWeight.normal,
                                      fontSize: 12.5,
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

                  const SizedBox(height: 10),

                  // Upload card for selected ID document image
                  _buildDocumentUploadCard(
                    title: '$_idDocumentType Card Image *',
                    subtitle:
                        'Upload clear photo of your $_idDocumentType card',
                    icon: _idDocumentType == 'Aadhaar'
                        ? Icons.fingerprint_rounded
                        : Icons.credit_card_rounded,
                    bytes: _idBytes,
                    fileName: _idFileName,
                    badgeText: '$_idDocumentType Card Image',
                    onPick: () => _showImageSourcePicker(
                      title: '$_idDocumentType Card Image',
                      subtitle:
                          'Ensure your $_idDocumentType details are clearly readable.',
                      onPicked: (bytes, name) {
                        setState(() {
                          _idBytes = bytes;
                          _idFileName = name;
                        });
                      },
                    ),
                    onRemove: () {
                      setState(() {
                        _idBytes = null;
                        _idFileName = null;
                      });
                    },
                  ),

                  const SizedBox(height: 28),

                  // Slide to Save Interactive Action
                  if (_isSubmitting)
                    Container(
                      height: 56,
                      width: double.infinity,
                      decoration: BoxDecoration(
                        color: Colors.black.withOpacity(0.3),
                        borderRadius: BorderRadius.circular(28),
                        border: Border.all(
                          color: const Color(0xFF00E5FF).withOpacity(0.3),
                        ),
                      ),
                      child: const Center(
                        child: Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            SizedBox(
                              width: 20,
                              height: 20,
                              child: CircularProgressIndicator(
                                color: Color(0xFF00E5FF),
                                strokeWidth: 2.5,
                              ),
                            ),
                            SizedBox(width: 12),
                            Text(
                              'Uploading images & registering...',
                              style: TextStyle(
                                color: Colors.white,
                                fontSize: 13.5,
                                fontWeight: FontWeight.w600,
                              ),
                            ),
                          ],
                        ),
                      ),
                    )
                  else
                    SlideToSaveButton(
                      onCompleted: _handleSaveCar,
                    ),

                  const SizedBox(height: 14),

                  // Skip Button
                  Center(
                    child: TextButton(
                      onPressed: () => context.go('/home'),
                      child: Text(
                        'Skip for now (Complete later in Profile)',
                        style: TextStyle(
                          color: Colors.white.withOpacity(0.60),
                          fontSize: 12.5,
                          fontWeight: FontWeight.w500,
                          decoration: TextDecoration.underline,
                          decorationColor: Colors.white30,
                        ),
                      ),
                    ),
                  ),

                  const SizedBox(height: 14),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildSectionBadge({required IconData icon, required String title}) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
      decoration: BoxDecoration(
        color: Colors.black.withOpacity(0.3),
        borderRadius: BorderRadius.circular(8),
        border: Border.all(color: Colors.white.withOpacity(0.12)),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, color: const Color(0xFF00E5FF), size: 14),
          const SizedBox(width: 8),
          Flexible(
            child: Text(
              title,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: const TextStyle(
                color: Color(0xFF00E5FF),
                fontSize: 11,
                fontWeight: FontWeight.bold,
                letterSpacing: 0.8,
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildVehicleTypeSelector() {
    return Container(
      padding: const EdgeInsets.all(4),
      decoration: BoxDecoration(
        color: Colors.black.withOpacity(0.35),
        borderRadius: BorderRadius.circular(14),
        border: Border.all(
          color: Colors.white.withOpacity(0.15),
        ),
      ),
      child: Row(
        children: [
          Expanded(
            child: InkWell(
              onTap: () {
                if (_vehicleType != 'Car') {
                  setState(() {
                    _vehicleType = 'Car';
                    _selectedBrand = null;
                    _selectedModel = null;
                    _customBrandController.clear();
                    _customModelController.clear();
                  });
                }
              },
              borderRadius: BorderRadius.circular(10),
              child: AnimatedContainer(
                duration: const Duration(milliseconds: 200),
                padding: const EdgeInsets.symmetric(vertical: 10),
                decoration: BoxDecoration(
                  color: _vehicleType == 'Car'
                      ? const Color(0xFF00E5FF).withOpacity(0.22)
                      : Colors.transparent,
                  borderRadius: BorderRadius.circular(10),
                  border: _vehicleType == 'Car'
                      ? Border.all(
                          color: const Color(0xFF00E5FF).withOpacity(0.7),
                          width: 1.2,
                        )
                      : null,
                ),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Icon(
                      Icons.directions_car_rounded,
                      size: 16,
                      color: _vehicleType == 'Car'
                          ? const Color(0xFF00E5FF)
                          : Colors.white60,
                    ),
                    const SizedBox(width: 8),
                    Text(
                      'Car / 4-Wheeler',
                      style: TextStyle(
                        color: _vehicleType == 'Car'
                            ? Colors.white
                            : Colors.white70,
                        fontWeight: _vehicleType == 'Car'
                            ? FontWeight.bold
                            : FontWeight.normal,
                        fontSize: 12,
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
          Expanded(
            child: InkWell(
              onTap: () {
                if (_vehicleType != 'Bike') {
                  setState(() {
                    _vehicleType = 'Bike';
                    _selectedBrand = null;
                    _selectedModel = null;
                    _customBrandController.clear();
                    _customModelController.clear();
                  });
                }
              },
              borderRadius: BorderRadius.circular(10),
              child: AnimatedContainer(
                duration: const Duration(milliseconds: 200),
                padding: const EdgeInsets.symmetric(vertical: 10),
                decoration: BoxDecoration(
                  color: _vehicleType == 'Bike'
                      ? const Color(0xFF00E5FF).withOpacity(0.22)
                      : Colors.transparent,
                  borderRadius: BorderRadius.circular(10),
                  border: _vehicleType == 'Bike'
                      ? Border.all(
                          color: const Color(0xFF00E5FF).withOpacity(0.7),
                          width: 1.2,
                        )
                      : null,
                ),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Icon(
                      Icons.two_wheeler_rounded,
                      size: 16,
                      color: _vehicleType == 'Bike'
                          ? const Color(0xFF00E5FF)
                          : Colors.white60,
                    ),
                    const SizedBox(width: 8),
                    Text(
                      'Bike / 2-Wheeler',
                      style: TextStyle(
                        color: _vehicleType == 'Bike'
                            ? Colors.white
                            : Colors.white70,
                        fontWeight: _vehicleType == 'Bike'
                            ? FontWeight.bold
                            : FontWeight.normal,
                        fontSize: 12,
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

  Widget _buildDocumentUploadCard({
    required String title,
    required String subtitle,
    required IconData icon,
    required Uint8List? bytes,
    required String? fileName,
    required String badgeText,
    required VoidCallback onPick,
    required VoidCallback onRemove,
  }) {
    if (bytes != null) {
      return Container(
        padding: const EdgeInsets.all(12),
        decoration: BoxDecoration(
          color: Colors.black.withOpacity(0.35),
          borderRadius: BorderRadius.circular(16),
          border: Border.all(
            color: const Color(0xFF00E5FF).withOpacity(0.4),
            width: 1.2,
          ),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Container(
                  padding:
                      const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
                  decoration: BoxDecoration(
                    color: const Color(0xFF00E5FF).withOpacity(0.2),
                    borderRadius: BorderRadius.circular(6),
                  ),
                  child: Text(
                    badgeText,
                    style: const TextStyle(
                      color: Color(0xFF00E5FF),
                      fontSize: 10,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ),
                const Spacer(),
                TextButton.icon(
                  onPressed: onPick,
                  icon: const Icon(Icons.refresh, size: 14, color: Colors.white70),
                  label: const Text(
                    'Replace',
                    style: TextStyle(color: Colors.white, fontSize: 11),
                  ),
                  style: TextButton.styleFrom(
                    padding:
                        const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
                    minimumSize: Size.zero,
                    tapTargetSize: MaterialTapTargetSize.shrinkWrap,
                  ),
                ),
                const SizedBox(width: 6),
                InkWell(
                  onTap: onRemove,
                  child: const Padding(
                    padding: EdgeInsets.all(4.0),
                    child: Icon(Icons.close, color: Colors.white54, size: 16),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 8),
            ClipRRect(
              borderRadius: BorderRadius.circular(10),
              child: Stack(
                children: [
                  Image.memory(
                    bytes,
                    height: 120,
                    width: double.infinity,
                    fit: BoxFit.cover,
                  ),
                  Positioned(
                    bottom: 6,
                    left: 6,
                    right: 6,
                    child: Container(
                      padding: const EdgeInsets.symmetric(
                          horizontal: 8, vertical: 4),
                      decoration: BoxDecoration(
                        color: Colors.black.withOpacity(0.7),
                        borderRadius: BorderRadius.circular(6),
                      ),
                      child: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          const Icon(Icons.check_circle,
                              color: Color(0xFF00E5FF), size: 13),
                          const SizedBox(width: 4),
                          Flexible(
                            child: Text(
                              fileName ?? 'Uploaded Document',
                              style: const TextStyle(
                                color: Colors.white,
                                fontSize: 10,
                                fontWeight: FontWeight.w500,
                              ),
                              overflow: TextOverflow.ellipsis,
                              maxLines: 1,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      );
    }

    return InkWell(
      onTap: onPick,
      borderRadius: BorderRadius.circular(16),
      child: Container(
        padding: const EdgeInsets.all(14),
        decoration: BoxDecoration(
          color: Colors.black.withOpacity(0.24),
          borderRadius: BorderRadius.circular(16),
          border: Border.all(
            color: Colors.white.withOpacity(0.18),
            style: BorderStyle.solid,
            width: 1.2,
          ),
        ),
        child: Row(
          children: [
            Container(
              padding: const EdgeInsets.all(10),
              decoration: BoxDecoration(
                color: const Color(0xFF00E5FF).withOpacity(0.12),
                shape: BoxShape.circle,
                border: Border.all(
                  color: const Color(0xFF00E5FF).withOpacity(0.3),
                ),
              ),
              child: Icon(icon, color: const Color(0xFF00E5FF), size: 20),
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
                      fontSize: 12.5,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                  const SizedBox(height: 2),
                  Text(
                    subtitle,
                    style: TextStyle(
                      color: Colors.white.withOpacity(0.65),
                      fontSize: 10.5,
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(width: 8),
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
              decoration: BoxDecoration(
                color: Colors.white.withOpacity(0.08),
                borderRadius: BorderRadius.circular(8),
                border: Border.all(color: Colors.white.withOpacity(0.15)),
              ),
              child: const Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Icon(Icons.add_a_photo, color: Color(0xFF00E5FF), size: 14),
                  SizedBox(width: 4),
                  Text(
                    'Upload',
                    style: TextStyle(
                      color: Colors.white,
                      fontSize: 11,
                      fontWeight: FontWeight.bold,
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

  Widget _buildGlassField({
    required TextEditingController controller,
    required String hint,
    required IconData icon,
    TextInputType keyboardType = TextInputType.text,
  }) {
    return TextFormField(
      controller: controller,
      keyboardType: keyboardType,
      style: const TextStyle(color: Colors.white, fontSize: 14.5),
      decoration: InputDecoration(
        hintText: hint,
        hintStyle: const TextStyle(color: Colors.white38, fontSize: 13),
        prefixIcon: Padding(
          padding: const EdgeInsets.only(left: 14, right: 12),
          child: FaIcon(icon, color: Colors.white70, size: 15),
        ),
        prefixIconConstraints:
            const BoxConstraints(minWidth: 44, minHeight: 44),
        filled: true,
        fillColor: Colors.black.withOpacity(0.24),
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(16),
          borderSide: BorderSide(color: Colors.white.withOpacity(0.14)),
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(16),
          borderSide: BorderSide(color: Colors.white.withOpacity(0.14)),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(16),
          borderSide: BorderSide(
            color: const Color(0xFF00E5FF).withOpacity(0.6),
            width: 1.5,
          ),
        ),
        contentPadding:
            const EdgeInsets.symmetric(horizontal: 16, vertical: 13),
      ),
    );
  }

  Widget _buildGlassDropdown({
    required String hint,
    required String? value,
    required List<String> items,
    required IconData icon,
    required ValueChanged<String?> onChanged,
    bool enabled = true,
  }) {
    final validValue = items.contains(value) ? value : null;

    return Container(
      decoration: BoxDecoration(
        color: enabled
            ? Colors.black.withOpacity(0.24)
            : Colors.black.withOpacity(0.12),
        borderRadius: BorderRadius.circular(16),
        border: Border.all(
          color: enabled
              ? Colors.white.withOpacity(0.14)
              : Colors.white.withOpacity(0.06),
          width: 1,
        ),
      ),
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 4),
      child: DropdownButtonHideUnderline(
        child: DropdownButton<String>(
          value: validValue,
          isExpanded: true,
          dropdownColor: const Color(0xFF21384B),
          icon: Icon(
            Icons.keyboard_arrow_down_rounded,
            color: enabled ? Colors.white.withOpacity(0.7) : Colors.white24,
          ),
          hint: Text(
            hint,
            style: TextStyle(
              color: enabled ? Colors.white38 : Colors.white24,
              fontSize: 12.5,
            ),
            overflow: TextOverflow.ellipsis,
          ),
          style: const TextStyle(color: Colors.white, fontSize: 13.5),
          items: items.map((String item) {
            return DropdownMenuItem<String>(
              value: item,
              child: Text(
                item,
                overflow: TextOverflow.ellipsis,
              ),
            );
          }).toList(),
          onChanged: enabled ? onChanged : null,
        ),
      ),
    );
  }
}

class SlideToSaveButton extends StatefulWidget {
  final Future<bool> Function() onCompleted;
  const SlideToSaveButton({super.key, required this.onCompleted});

  @override
  State<SlideToSaveButton> createState() => _SlideToSaveButtonState();
}

class _SlideToSaveButtonState extends State<SlideToSaveButton>
    with SingleTickerProviderStateMixin {
  late AnimationController _animController;
  double _dragValue = 0.0;
  bool _isSaved = false;
  bool _isLoading = false;

  @override
  void initState() {
    super.initState();
    _animController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 300),
    );
  }

  @override
  void dispose() {
    _animController.dispose();
    super.dispose();
  }

  void _onDragUpdate(DragUpdateDetails details, double maxWidth) {
    if (_isSaved || _isLoading) return;
    setState(() {
      _dragValue += details.primaryDelta! / maxWidth;
      _dragValue = _dragValue.clamp(0.0, 1.0);
    });
  }

  void _onDragEnd(double maxWidth) {
    if (_isSaved || _isLoading) return;

    double targetValue = _dragValue > 0.5 ? 1.0 : 0.0;

    Animation<double> animation = Tween<double>(
      begin: _dragValue,
      end: targetValue,
    ).animate(CurvedAnimation(
      parent: _animController,
      curve: Curves.easeOutCubic,
    ));

    _animController.duration = const Duration(milliseconds: 300);
    _animController.reset();

    final listener = () {
      setState(() {
        _dragValue = animation.value;
      });
    };

    _animController.addListener(listener);

    _animController.forward().then((_) async {
      _animController.removeListener(listener);
      if (targetValue == 1.0) {
        setState(() => _isLoading = true);
        final success = await widget.onCompleted();
        if (mounted) {
          setState(() {
            _isLoading = false;
            _isSaved = success;
            if (!success) {
              _dragValue = 0.0;
            }
          });
        }
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(builder: (context, constraints) {
      double maxWidth = constraints.maxWidth;
      double handleWidth = maxWidth * 0.60;

      return GestureDetector(
        onHorizontalDragUpdate: (details) =>
            _onDragUpdate(details, maxWidth - handleWidth),
        onHorizontalDragEnd: (_) => _onDragEnd(maxWidth - handleWidth),
        child: Container(
          height: 56,
          width: maxWidth,
          decoration: BoxDecoration(
            color: Colors.black.withOpacity(0.3),
            borderRadius: BorderRadius.circular(28),
            border: Border.all(
              color: Colors.white.withOpacity(0.15),
              width: 1.2,
            ),
            boxShadow: [
              BoxShadow(
                color: Colors.black.withOpacity(0.35),
                blurRadius: 16,
                offset: const Offset(0, 6),
              ),
            ],
          ),
          child: Stack(
            children: [
              Align(
                alignment: Alignment.centerRight,
                child: Padding(
                  padding: const EdgeInsets.only(right: 20.0),
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Text(
                        'SWIPE',
                        style: TextStyle(
                          color: Colors.white.withOpacity(0.35),
                          fontSize: 11,
                          fontWeight: FontWeight.w700,
                          letterSpacing: 1.2,
                        ),
                      ),
                      const SizedBox(width: 4),
                      Icon(Icons.arrow_forward_ios_rounded,
                          color: Colors.white.withOpacity(0.35), size: 14),
                    ],
                  ),
                ),
              ),
              Positioned(
                left: _dragValue * (maxWidth - handleWidth),
                child: Container(
                  height: 56,
                  width: handleWidth,
                  decoration: BoxDecoration(
                    borderRadius: BorderRadius.circular(28),
                    gradient: LinearGradient(
                      begin: Alignment.topLeft,
                      end: Alignment.bottomRight,
                      colors: [
                        Colors.white.withOpacity(0.28),
                        Colors.white.withOpacity(0.12),
                      ],
                    ),
                    border: Border.all(
                      color: Colors.white.withOpacity(0.40),
                      width: 1.4,
                    ),
                    boxShadow: [
                      BoxShadow(
                        color: Colors.black.withOpacity(0.45),
                        blurRadius: 12,
                        offset: const Offset(4, 0),
                      ),
                    ],
                  ),
                  child: Center(
                    child: _isLoading
                        ? const SizedBox(
                            width: 22,
                            height: 22,
                            child: CircularProgressIndicator(
                              color: Colors.white,
                              strokeWidth: 2.5,
                            ),
                          )
                        : _isSaved
                            ? const Row(
                                mainAxisSize: MainAxisSize.min,
                                children: [
                                  Icon(Icons.check_circle_rounded,
                                      color: Color(0xFF00E5FF), size: 18),
                                  SizedBox(width: 6),
                                  Text(
                                    'Saved!',
                                    style: TextStyle(
                                      color: Color(0xFF00E5FF),
                                      fontSize: 16,
                                      fontWeight: FontWeight.bold,
                                    ),
                                  ),
                                ],
                              )
                            : Shimmer.fromColors(
                                baseColor: Colors.white,
                                highlightColor: Colors.white.withOpacity(0.4),
                                period: const Duration(milliseconds: 2000),
                                child: const Row(
                                  mainAxisSize: MainAxisSize.min,
                                  children: [
                                    Icon(Icons.directions_car_filled_rounded,
                                        color: Colors.white, size: 18),
                                    SizedBox(width: 8),
                                    Text(
                                      'Slide to Submit',
                                      style: TextStyle(
                                        color: Colors.white,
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
              ),
            ],
          ),
        ),
      );
    });
  }
}

class RoadLinesPainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..color = Colors.white.withOpacity(0.12)
      ..style = PaintingStyle.fill;

    const double lineThickness = 24.0;
    const double spacing = 55.0;

    for (double i = -size.width; i < size.width * 2; i += spacing) {
      Path path = Path();
      path.moveTo(i, size.height);
      path.lineTo(i + lineThickness, size.height);
      path.lineTo(i + lineThickness + 90, 0);
      path.lineTo(i + 90, 0);
      path.close();
      canvas.drawPath(path, paint);
    }
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}
