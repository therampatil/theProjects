import 'dart:ui';
import 'package:flutter/material.dart';
import 'package:video_player/video_player.dart';
import 'package:font_awesome_flutter/font_awesome_flutter.dart';
import 'package:go_router/go_router.dart';
import 'package:shimmer/shimmer.dart';

class CarDetailsScreen extends StatefulWidget {
  const CarDetailsScreen({super.key});

  @override
  State<CarDetailsScreen> createState() => _CarDetailsScreenState();
}

class _CarDetailsScreenState extends State<CarDetailsScreen> {
  late VideoPlayerController _videoController;
  final TextEditingController _vehicleNumberController = TextEditingController();
  final TextEditingController _phoneNumberController = TextEditingController();
  String? _selectedBrand;
  String? _selectedModel;

  final List<String> _brands = ['Audi', 'BMW', 'Mercedes', 'Toyota', 'Tesla'];
  final List<String> _models = ['Model S', 'A4', 'X5', 'C-Class', 'Fortuner'];

  @override
  void initState() {
    super.initState();
    _videoController = VideoPlayerController.asset('assets/car_details_page_vid.mp4')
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
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFF293238), // Base background matching the screenshot
      body: SafeArea(
        bottom: false,
        child: Column(
          children: [
            // Video Section touches boundaries but has curved edges
            _buildVideoSection(),
            const SizedBox(height: 20),
            
            // "Let's bring your car..." text
            Text(
              "Let's bring your car into the ParQ",
              style: TextStyle(
                color: Colors.white.withOpacity(0.7),
                fontSize: 16,
                fontWeight: FontWeight.w400,
              ),
            ),
            const SizedBox(height: 25),

            // Form Section spanning remaining height
            Expanded(
              child: _buildFormSection(),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildVideoSection() {
    return Container(
      height: 240, // Taller matching the aspect ratio
      width: double.infinity,
      decoration: BoxDecoration(
        color: Colors.black,
        borderRadius: BorderRadius.circular(40),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.3),
            blurRadius: 20,
            offset: const Offset(0, 10),
          ),
        ],
      ),
      child: ClipRRect(
        borderRadius: BorderRadius.circular(40), // Curved edges for asset
        child: Stack(
          alignment: Alignment.center,
          children: [
            // Road Marking Lines background logic (if needed for empty state)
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
              const Center(child: CircularProgressIndicator(color: Colors.white24)),
            
            // Hello Text
            Positioned(
              bottom: 25,
              child: Text(
                'Hello, Hariom',
                style: TextStyle(
                  color: Colors.white.withOpacity(0.8),
                  fontSize: 20,
                  fontWeight: FontWeight.w400, // Medium to match image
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
      padding: const EdgeInsets.symmetric(horizontal: 30, vertical: 40),
      decoration: BoxDecoration(
        gradient: const LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [
            Color(0xFF384955), // Lighter top-left
            Color(0xFF212C33), // Darker middle
            Color(0xFF182227), // Deep dark bottom-right
          ],
        ),
        borderRadius: const BorderRadius.vertical(top: Radius.circular(50)),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.4),
            blurRadius: 20,
            offset: const Offset(0, -5),
          ),
        ],
      ),
      child: SingleChildScrollView(
        physics: const ClampingScrollPhysics(),
        child: Column(
          children: [
            _buildTextField(
              controller: _vehicleNumberController,
              label: 'Vehicle Number',
              icon: FontAwesomeIcons.idCard,
            ),
            const SizedBox(height: 40),
            _buildTextField(
              controller: _phoneNumberController,
              label: 'Driver Phone Number',
              icon: FontAwesomeIcons.userTie, // Matched driver portrait visually
              keyboardType: TextInputType.phone,
            ),
            const SizedBox(height: 40),
            _buildDropdownField(
              label: 'Vehicle Brand',
              value: _selectedBrand,
              items: _brands,
              icon: FontAwesomeIcons.car,
              onChanged: (val) => setState(() => _selectedBrand = val),
            ),
            const SizedBox(height: 40),
            _buildDropdownField(
              label: 'Vehicle Model',
              value: _selectedModel,
              items: _models,
              icon: FontAwesomeIcons.cogs, // Matched pistons visually
              onChanged: (val) => setState(() => _selectedModel = val),
            ),
            const SizedBox(height: 50),
            
            // Slide to save button
            SlideToSaveButton(
              onCompleted: () {
                Future.delayed(const Duration(seconds: 1), () {
                  if (mounted) context.go('/home');
                });
              },
            ),
            const SizedBox(height: 20),
          ],
        ),
      ),
    );
  }

  Widget _buildTextField({
    required TextEditingController controller,
    required String label,
    required IconData icon,
    TextInputType keyboardType = TextInputType.text,
  }) {
    return Container(
      decoration: const BoxDecoration(
        border: Border(bottom: BorderSide(color: Colors.white38, width: 1.5)),
      ),
      padding: const EdgeInsets.only(bottom: 8),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.center,
        children: [
          FaIcon(icon, color: Colors.white70, size: 20),
          const SizedBox(width: 20),
          Expanded(
            child: TextField(
              controller: controller,
              keyboardType: keyboardType,
              style: const TextStyle(color: Colors.white, fontSize: 16),
              decoration: InputDecoration(
                hintText: label,
                hintStyle: const TextStyle(color: Colors.white54, fontSize: 16),
                border: InputBorder.none,
                isDense: true,
                contentPadding: EdgeInsets.zero,
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildDropdownField({
    required String label,
    required String? value,
    required List<String> items,
    required IconData icon,
    required void Function(String?) onChanged,
  }) {
    return Container(
      decoration: const BoxDecoration(
        border: Border(bottom: BorderSide(color: Colors.white38, width: 1.5)),
      ),
      padding: const EdgeInsets.only(bottom: 8),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.center,
        children: [
          FaIcon(icon, color: Colors.white70, size: 20),
          const SizedBox(width: 20),
          Expanded(
            child: DropdownButtonFormField<String>(
              value: value,
              dropdownColor: const Color(0xFF1A242B),
              icon: const Icon(Icons.keyboard_arrow_down, color: Colors.white70),
              style: const TextStyle(color: Colors.white, fontSize: 16),
              decoration: InputDecoration(
                hintText: label,
                hintStyle: const TextStyle(color: Colors.white54, fontSize: 16),
                border: InputBorder.none,
                isDense: true,
                contentPadding: EdgeInsets.zero,
              ),
              items: items.map((String item) {
                return DropdownMenuItem<String>(
                  value: item,
                  child: Text(item),
                );
              }).toList(),
              onChanged: onChanged,
            ),
          ),
        ],
      ),
    );
  }
}

class SlideToSaveButton extends StatefulWidget {
  final VoidCallback onCompleted;
  const SlideToSaveButton({super.key, required this.onCompleted});

  @override
  State<SlideToSaveButton> createState() => _SlideToSaveButtonState();
}

class _SlideToSaveButtonState extends State<SlideToSaveButton> with SingleTickerProviderStateMixin {
  late AnimationController _animController;
  double _dragValue = 0.0;
  bool _isSaved = false;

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
    if (_isSaved) return;
    setState(() {
      _dragValue += details.primaryDelta! / maxWidth;
      _dragValue = _dragValue.clamp(0.0, 1.0);
    });
  }

  void _onDragEnd(double maxWidth) {
    if (_isSaved) return;
    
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
    
    _animController.forward().then((_) {
      _animController.removeListener(listener);
      if (targetValue == 1.0) {
        setState(() => _isSaved = true);
        widget.onCompleted();
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(builder: (context, constraints) {
      double maxWidth = constraints.maxWidth;
      double handleWidth = maxWidth * 0.65; // Handle contains text, so it's wider

      return GestureDetector(
        onHorizontalDragUpdate: (details) => _onDragUpdate(details, maxWidth - handleWidth),
        onHorizontalDragEnd: (_) => _onDragEnd(maxWidth - handleWidth),
        child: Container(
          height: 65,
          width: maxWidth,
          decoration: BoxDecoration(
            gradient: const LinearGradient(
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
              colors: [
                Color(0xFF212C33), 
                Color(0xFF384955), 
              ],
            ),
            borderRadius: BorderRadius.circular(35),
            border: Border.all(
              color: Colors.white.withOpacity(0.08),
              width: 1.5,
            ),
            boxShadow: [
              BoxShadow(
                color: Colors.black.withOpacity(0.5),
                blurRadius: 20,
                offset: const Offset(0, 8),
              ),
            ],
          ),
          child: Stack(
            children: [
              // Track Arrow (appears on the right)
              Align(
                alignment: Alignment.centerRight,
                child: Padding(
                  padding: const EdgeInsets.only(right: 25.0),
                  child: Icon(Icons.arrow_forward, color: Colors.white.withOpacity(0.5), size: 24),
                ),
              ),
              
              // Movable Handle
              Positioned(
                left: _dragValue * (maxWidth - handleWidth),
                child: Container(
                  height: 65,
                  width: handleWidth,
                  decoration: BoxDecoration(
                    borderRadius: BorderRadius.circular(35),
                    gradient: const LinearGradient(
                      begin: Alignment.topLeft,
                      end: Alignment.bottomRight,
                      colors: [
                        Color(0xFF384955), // Lighter top-left
                        Color(0xFF212C33), // Darker middle
                        Color(0xFF182227), // Deep dark bottom-right
                      ],
                    ),
                    border: Border.all(
                      color: Colors.white.withOpacity(0.25), // Stronger glass finish shine
                      width: 1.5,
                    ),
                    boxShadow: [
                      BoxShadow(
                        color: Colors.black.withOpacity(0.6),
                        blurRadius: 15,
                        offset: const Offset(6, 0),
                      ),
                    ],
                  ),
                  child: Center(
                    child: _isSaved
                        ? const Text(
                            'Saved',
                            style: TextStyle(
                              color: Colors.white,
                              fontSize: 18,
                              fontWeight: FontWeight.bold,
                            ),
                          )
                        : Shimmer.fromColors(
                            baseColor: Colors.white,
                            highlightColor: Colors.white.withOpacity(0.4),
                            period: const Duration(milliseconds: 2000),
                            child: const Text(
                              'Slide to save',
                              style: TextStyle(
                                color: Colors.white,
                                fontSize: 18,
                                fontWeight: FontWeight.bold,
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
    });
  }
}

class RoadLinesPainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..color = Colors.white.withOpacity(0.15)
      ..style = PaintingStyle.fill;

    const double lineThickness = 30.0;
    const double spacing = 60.0;

    for (double i = -size.width; i < size.width * 2; i += spacing) {
      Path path = Path();
      path.moveTo(i, size.height);
      path.lineTo(i + lineThickness, size.height);
      path.lineTo(i + lineThickness + 100, 0);
      path.lineTo(i + 100, 0);
      path.close();
      canvas.drawPath(path, paint);
    }
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}


