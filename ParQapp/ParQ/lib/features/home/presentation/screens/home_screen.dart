import 'package:flutter/material.dart';
import 'package:font_awesome_flutter/font_awesome_flutter.dart';
import 'package:go_router/go_router.dart';
import 'package:shimmer/shimmer.dart';
import '../../../../core/widgets/wavy_bottom_nav_bar.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  final TextEditingController _searchController = TextEditingController();
  int _currentIndex = 2; // Home is at index 2

  final List<Map<String, String>> _parkingSpots = [
    {
      'title': 'Rohan Anand Parking',
      'location': 'Somatane Phata , Pune',
      'price': '₹ 50.00 /hr',
      'time': '5 min',
      'rating': '4.9',
      'image': 'assets/Parking_1.jpeg',
    },
    {
      'title': 'Laxmi Parking',
      'location': 'Somatane Phata , Pune',
      'price': '₹ 40.00 /hr',
      'time': '8 min',
      'rating': '4.8',
      'image': 'assets/Parking_2.jpeg',
    },
    {
      'title': 'Sai Parking',
      'location': 'Hinjewadi , Pune',
      'price': '₹ 60.00 /hr',
      'time': '12 min',
      'rating': '4.7',
      'image': 'assets/Parking_3.jpeg',
    },
  ];

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      extendBody: true, // Allows content to show behind the blurred bottom bar
      backgroundColor: const Color(0xFF161F25), // Very dark teal/blue background
      body: Container(
        decoration: const BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
            colors: [
              Color(0xFF212E36), // Top fade
              Color(0xFF131A1E), // Bottom dark
            ],
          ),
        ),
        child: SafeArea(
          bottom: false,
          child: Stack(
            children: [
              SingleChildScrollView(
                physics: const BouncingScrollPhysics(),
                padding: const EdgeInsets.symmetric(horizontal: 10.0), // Broaden horizontally
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const SizedBox(height: 10),
                    // Header Card
                    _buildHeaderCard(),
                    const SizedBox(height: 25),
                    
                    // Nearby Section Header
                    Padding(
                      padding: const EdgeInsets.symmetric(horizontal: 8.0),
                      child: Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          RichText(
                            text: const TextSpan(
                              style: TextStyle(color: Colors.white, fontSize: 17),
                              children: [
                                TextSpan(text: 'Nearby '),
                                TextSpan(
                                  text: 'ParQ',
                                  style: TextStyle(fontWeight: FontWeight.bold),
                                ),
                                TextSpan(text: ' Parking'),
                              ],
                            ),
                          ),
                          const Text(
                            'See All',
                            style: TextStyle(color: Colors.white70, fontSize: 13, fontWeight: FontWeight.w500),
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(height: 15),
                    
                    // Horizontal Parking List
                    SizedBox(
                      height: 330, // Increased slightly for internal nested containers
                      child: ListView.builder(
                        scrollDirection: Axis.horizontal,
                        physics: const BouncingScrollPhysics(),
                        itemCount: _parkingSpots.length,
                        itemBuilder: (context, index) {
                          return Padding(
                            padding: const EdgeInsets.only(right: 15, left: 8.0),
                            child: SizedBox(
                              width: 310, // Specific width
                              child: _buildParkingCard(_parkingSpots[index]),
                            ),
                          );
                        },
                      ),
                    ),
                    const SizedBox(height: 120), // Bottom padding for nav bar
                  ],
                ),
              ),
              
              // Wavy Bottom Nav Bar
              WavyBottomNavBar(
                currentIndex: _currentIndex,
                onTap: (index) {
                  if (index == 0) context.go('/saved-parking');
                  if (index == 2) context.go('/home');
                  if (index == 1) context.go('/qr-scan');
                  if (index == 3) context.go('/bookings');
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

  Widget _buildHeaderCard() {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(22), // Rectangle shape padding
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(40),
        border: Border.all(color: Colors.white.withOpacity(0.04)),
        gradient: const LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [
            Color(0xFF4B5A65), // Lighter frosted grey-blue top-left
            Color(0xFF2C3943), // Deeper bottom-right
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
                  onTap: () => context.push('/authority-home'),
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
                          const Icon(Icons.location_on, color: Colors.white, size: 22),
                          const SizedBox(width: 6),
                          const Flexible(
                            child: Text(
                              'Somatane Phata , Pune',
                              style: TextStyle(
                                color: Colors.white,
                                fontSize: 18,
                                fontWeight: FontWeight.w600,
                              ),
                              overflow: TextOverflow.ellipsis,
                            ),
                          ),
                          const SizedBox(width: 4),
                          const Icon(Icons.keyboard_arrow_down, color: Colors.white, size: 20),
                        ],
                      ),
                      const SizedBox(height: 3),
                      Text(
                        'Rain expected — covered parking recommended',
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
              // Notification Icon
              GestureDetector(
                onTap: () => context.go('/notifications'),
                child: Container(
                  height: 48,
                  width: 48,
                  decoration: BoxDecoration(
                    borderRadius: BorderRadius.circular(15),
                    color: const Color(0xFF5D6B75), // Light smooth frosted grey
                    boxShadow: [
                      BoxShadow(color: Colors.black.withOpacity(0.15), blurRadius: 10, offset: const Offset(0, 5)),
                    ],
                  ),
                  child: const Center(
                    child: Icon(Icons.notifications, color: Colors.white, size: 24),
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 25),
          // Search + Filter
          Row(
            children: [
              Expanded(
                child: Container(
                  height: 50,
                  decoration: BoxDecoration(
                    color: const Color(0xFF586771), // Lighter grey for search bar inside the card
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
                    style: const TextStyle(color: Colors.white, fontSize: 16),
                    decoration: InputDecoration(
                      hintText: 'Find Parking',
                      hintStyle: TextStyle(color: Colors.white.withOpacity(0.8), fontSize: 15),
                      prefixIcon: const Icon(Icons.search, color: Colors.white, size: 22),
                      suffixIcon: const Icon(Icons.mic, color: Colors.white, size: 22),
                      border: InputBorder.none,
                      contentPadding: const EdgeInsets.symmetric(vertical: 14),
                    ),
                  ),
                ),
              ),
              const SizedBox(width: 12),
              // Filter Button -> Temporarily Login Button
              GestureDetector(
                onTap: () => context.push('/login'),
                child: Container(
                  height: 50,
                  width: 50,
                  decoration: BoxDecoration(
                    borderRadius: BorderRadius.circular(15),
                    color: const Color(0xFF4C5B65),
                    boxShadow: [
                      BoxShadow(color: Colors.black.withOpacity(0.2), blurRadius: 5, offset: const Offset(0, 3)),
                    ],
                  ),
                  child: const Center(
                    child: Icon(Icons.tune, color: Colors.white, size: 24), // Three sliders icon equivalent
                  ),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildParkingCard(Map<String, String> data) {
    bool isRohanAnand = data['title'] == 'Rohan Anand Parking';
    
    return Container(
      // The Big Outer Container
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(30),
        border: Border.all(color: Colors.white.withOpacity(0.04)),
        gradient: isRohanAnand 
          ? const LinearGradient(
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
              colors: [
                Color(0xFF384955),
                Color(0xFF26333C),
              ],
            )
          : const LinearGradient(
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
              colors: [
                Color(0xFF26323A), 
                Color(0xFF1B242A),
              ],
            ),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.2),
            blurRadius: 15,
            offset: const Offset(0, 8),
          ),
        ]
      ),
      child: Stack(
        children: [
          Padding(
            padding: const EdgeInsets.all(12.0), // General padding within the big container
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                // 1. Separate Image Container
                Container(
                  height: 140,
                  width: double.infinity,
                  decoration: BoxDecoration(
                    borderRadius: BorderRadius.circular(20),
                    boxShadow: [
                      BoxShadow(color: Colors.black.withOpacity(0.2), blurRadius: 5, offset: const Offset(0, 5))
                    ],
                  ),
                  clipBehavior: Clip.antiAlias,
                  child: Image.asset(
                    data['image']!,
                    fit: BoxFit.cover,
                  ),
                ),
                
                const SizedBox(height: 12),
                
                // 2. Separate Information Container
                Container(
                  padding: const EdgeInsets.all(14),
                  decoration: BoxDecoration(
                    borderRadius: BorderRadius.circular(22),
                    gradient: const LinearGradient(
                      begin: Alignment.topLeft,
                      end: Alignment.bottomRight,
                      colors: [
                        Color(0xFF2E3D48), // Dedicated inner gradient finish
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
                              data['title']!,
                              style: const TextStyle(
                                color: Colors.white,
                                fontSize: 16,
                                fontWeight: FontWeight.bold,
                              ),
                              overflow: TextOverflow.ellipsis,
                            ),
                          ),
                          Row(
                            children: [
                              const Icon(Icons.access_time, color: Colors.white, size: 16),
                              const SizedBox(width: 4),
                              Text(
                                data['time']!,
                                style: const TextStyle(
                                  color: Colors.white,
                                  fontSize: 14,
                                  fontWeight: FontWeight.bold,
                                ),
                              ),
                            ],
                          ),
                        ],
                      ),
                      const SizedBox(height: 4),
                      Row(
                        children: [
                          const Icon(Icons.location_on, color: Colors.white70, size: 14),
                          const SizedBox(width: 4),
                          Text(
                            data['location']!,
                            style: const TextStyle(color: Colors.white70, fontSize: 11),
                          ),
                        ],
                      ),
                      const SizedBox(height: 15),
                      
                      // Bottom Pilled Buttons (Cost + Book Now)
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          // Price Pill
                          Container(
                            padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
                            decoration: BoxDecoration(
                              color: const Color(0xFF465662),
                              borderRadius: BorderRadius.circular(12),
                            ),
                            child: Text(
                              data['price']!,
                              style: const TextStyle(
                                color: Colors.white,
                                fontSize: 14,
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                          ),
                          
                          // Book Now Button with Gradient & Shimmer
                          Container(
                            padding: const EdgeInsets.symmetric(horizontal: 22, vertical: 8),
                            decoration: BoxDecoration(
                              gradient: const LinearGradient(
                                begin: Alignment.topLeft,
                                end: Alignment.bottomRight,
                                colors: [
                                  Color(0xFF384954), // Glass finish 
                                  Color(0xFF1E2830),
                                ],
                              ),
                              borderRadius: BorderRadius.circular(15),
                              border: Border.all(color: Colors.white.withOpacity(0.15)),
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
                                'Book Now',
                                style: TextStyle(
                                  color: Colors.white,
                                  fontSize: 13,
                                  fontWeight: FontWeight.bold,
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
          
          // Rating Badge stacked on top-left of the entire card corner
          Positioned(
            top: 0,
            left: 0,
            child: Container(
              padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
              decoration: const BoxDecoration(
                color: Color(0xFF4B5B66), // A bright distinct grey/blue
                borderRadius: BorderRadius.only(
                  topLeft: Radius.circular(30), // Match master card curvature
                  bottomRight: Radius.circular(15),
                ),
              ),
              child: Row(
                children: [
                  const Icon(Icons.star, color: Colors.white, size: 14),
                  const SizedBox(width: 4),
                  Text(
                    data['rating']!,
                    style: const TextStyle(color: Colors.white, fontWeight: FontWeight.bold, fontSize: 13),
                  ),
                ],
              ),
            ),
          ),

          // Bookmark Badge exactly mirroring Rating on top-right corner!
          Positioned(
            top: 0,
            right: 0,
            child: Container(
              padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
              decoration: const BoxDecoration(
                color: Color(0xFF4B5B66), 
                borderRadius: BorderRadius.only(
                  topRight: Radius.circular(30), // Match master card curvature
                  bottomLeft: Radius.circular(15), // Mirrored curve
                ),
              ),
              child: const FaIcon(
                FontAwesomeIcons.solidBookmark,
                color: Colors.white,
                size: 15,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

