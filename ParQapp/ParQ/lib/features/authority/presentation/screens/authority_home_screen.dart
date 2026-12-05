import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import '../../../../core/widgets/wavy_bottom_nav_bar.dart';

class AuthorityHomeScreen extends StatefulWidget {
  const AuthorityHomeScreen({super.key});

  @override
  State<AuthorityHomeScreen> createState() => _AuthorityHomeScreenState();
}

class _AuthorityHomeScreenState extends State<AuthorityHomeScreen> {
  int _currentIndex = 2;

  final List<Map<String, dynamic>> chartData = [
    {"month": "JAN", "value": "₹2350", "height": 88.0},
    {"month": "FEB", "value": "₹3450", "height": 132.0},
    {"month": "MAR", "value": "₹1450", "height": 66.0},
    {"month": "APR", "value": "₹1150", "height": 52.0},
    {"month": "MAY", "value": "₹3850", "height": 145.0},
  ];

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      extendBody: true,
      backgroundColor: const Color(0xff1b2730),
      body: Container(
        decoration: const BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
            colors: [
              Color(0xff2f4350),
              Color(0xff1f2c35),
              Color(0xff151d23),
            ],
          ),
        ),
        child: SafeArea(
          bottom: false,
          child: Stack(
            children: [
              SingleChildScrollView(
                physics: const BouncingScrollPhysics(),
                padding: const EdgeInsets.fromLTRB(12, 12, 12, 120),
                child: Column(
                  children: [
                    // MAIN GLASS CARD
                    _glassContainer(
                      padding: const EdgeInsets.all(18),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          // HEADER
                          Row(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            mainAxisAlignment: MainAxisAlignment.spaceBetween,
                            children: [
                              Expanded(
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    const Text(
                                      "Hello Hari",
                                      style: TextStyle(
                                        color: Colors.white,
                                        fontSize: 23,
                                        fontWeight: FontWeight.w700,
                                        letterSpacing: -.5,
                                      ),
                                    ),
                                    const SizedBox(height: 2),
                                    Text(
                                      "Welcome to ParQ Parking",
                                      style: TextStyle(
                                        color: Colors.white.withOpacity(.55),
                                        fontSize: 13,
                                        fontWeight: FontWeight.w400,
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                              _glassIconButton(),
                            ],
                          ),
                          const SizedBox(height: 22),

                          // BAR GRAPH
                          SizedBox(
                            height: 200,
                            child: Row(
                              mainAxisAlignment: MainAxisAlignment.spaceBetween,
                              crossAxisAlignment: CrossAxisAlignment.end,
                              children: chartData.map((e) {
                                return Expanded(
                                  child: Padding(
                                    padding: const EdgeInsets.symmetric(horizontal: 3),
                                    child: Column(
                                      mainAxisAlignment: MainAxisAlignment.end,
                                      children: [
                                        Text(
                                          e['value'],
                                          style: TextStyle(
                                            color: Colors.white.withOpacity(.35),
                                            fontSize: 10,
                                            fontWeight: FontWeight.w500,
                                          ),
                                        ),
                                        const SizedBox(height: 5),
                                        // OUTER BAR
                                        Container(
                                          width: 50,
                                          height: 145,
                                          decoration: BoxDecoration(
                                            borderRadius: BorderRadius.circular(18),
                                            gradient: LinearGradient(
                                              begin: Alignment.topLeft,
                                              end: Alignment.bottomRight,
                                              colors: [
                                                Colors.white.withOpacity(.06),
                                                Colors.black.withOpacity(.2),
                                              ],
                                            ),
                                            border: Border.all(
                                              color: Colors.white.withOpacity(.08),
                                              width: 1,
                                            ),
                                          ),
                                          child: Align(
                                            alignment: Alignment.bottomCenter,
                                            child: Container(
                                              width: 50,
                                              height: (e['height'] as double).clamp(0, 145),
                                              decoration: BoxDecoration(
                                                borderRadius: BorderRadius.circular(18),
                                                gradient: LinearGradient(
                                                  begin: Alignment.topCenter,
                                                  end: Alignment.bottomCenter,
                                                  colors: [
                                                    const Color(0xff4d6270).withOpacity(.9),
                                                    const Color(0xff24343f).withOpacity(.95),
                                                  ],
                                                ),
                                                border: Border.all(
                                                  color: Colors.white.withOpacity(.08),
                                                ),
                                              ),
                                            ),
                                          ),
                                        ),
                                        const SizedBox(height: 6),
                                        Text(
                                          e['month'],
                                          style: TextStyle(
                                            color: Colors.white.withOpacity(.5),
                                            fontSize: 12,
                                            fontWeight: FontWeight.w500,
                                          ),
                                        ),
                                      ],
                                    ),
                                  ),
                                );
                              }).toList(),
                            ),
                          ),
                          const SizedBox(height: 24),

                          // EARNING ROW
                          Row(
                            children: [
                              Expanded(
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Text(
                                      "Today's\nEarning",
                                      style: TextStyle(
                                        height: 1.2,
                                        color: Colors.white.withOpacity(.55),
                                        fontSize: 14,
                                      ),
                                    ),
                                    const SizedBox(height: 8),
                                    const Text(
                                      "₹ 400",
                                      style: TextStyle(
                                        color: Colors.white,
                                        fontSize: 28,
                                        fontWeight: FontWeight.w800,
                                      ),
                                    ),
                                    const SizedBox(height: 12),
                                    Container(
                                      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                                      decoration: BoxDecoration(
                                        color: const Color(0xff4caf50).withOpacity(.18),
                                        borderRadius: BorderRadius.circular(9),
                                        border: Border.all(
                                          color: const Color(0xff4caf50).withOpacity(.2),
                                        ),
                                      ),
                                      child: Row(
                                        mainAxisSize: MainAxisSize.min,
                                        children: [
                                          const Icon(Icons.arrow_upward, size: 10, color: Color(0xff78ff8b)),
                                          const SizedBox(width: 5),
                                          Text(
                                            "2.5 %",
                                            style: TextStyle(
                                              color: Colors.white.withOpacity(.7),
                                              fontSize: 11,
                                              fontWeight: FontWeight.w600,
                                            ),
                                          ),
                                        ],
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                              Expanded(
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Text(
                                      "Total\nEarning",
                                      style: TextStyle(
                                        height: 1.2,
                                        color: Colors.white.withOpacity(.55),
                                        fontSize: 14,
                                      ),
                                    ),
                                    const SizedBox(height: 8),
                                    const Text(
                                      "₹ 22,023",
                                      style: TextStyle(
                                        color: Colors.white,
                                        fontSize: 28,
                                        fontWeight: FontWeight.w800,
                                      ),
                                    ),
                                    const SizedBox(height: 18),
                                    GestureDetector(
                                      onTap: () => context.go('/device-dashboard'),
                                      child: Row(
                                        children: [
                                          Text(
                                            "Get Detailed",
                                            style: TextStyle(
                                              color: Colors.white.withOpacity(.5),
                                              fontSize: 13,
                                            ),
                                          ),
                                          const SizedBox(width: 6),
                                          Container(
                                            height: 18,
                                            width: 18,
                                            decoration: BoxDecoration(
                                              shape: BoxShape.circle,
                                              border: Border.all(color: Colors.white.withOpacity(.15)),
                                            ),
                                            child: const Icon(Icons.arrow_forward_ios, color: Colors.white70, size: 9),
                                          ),
                                        ],
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                            ],
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(height: 22),

                    // DEVICE CARD
                    _glassContainer(
                      padding: const EdgeInsets.all(18),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Row(
                            mainAxisAlignment: MainAxisAlignment.spaceBetween,
                            children: [
                              Text(
                                "Total Devices",
                                style: TextStyle(
                                  color: Colors.white.withOpacity(.72),
                                  fontSize: 17,
                                  fontWeight: FontWeight.w500,
                                ),
                              ),
                              Container(
                                height: 34,
                                width: 34,
                                decoration: BoxDecoration(
                                  shape: BoxShape.circle,
                                  color: Colors.white,
                                  boxShadow: [
                                    BoxShadow(
                                      color: Colors.black.withOpacity(.35),
                                      blurRadius: 12,
                                    ),
                                  ],
                                ),
                                child: const Icon(Icons.add, color: Colors.black, size: 20),
                              ),
                            ],
                          ),
                          const SizedBox(height: 18),
                          Wrap(
                            spacing: 10,
                            runSpacing: 10,
                            children: [
                              _chip("ID: PQ2426"),
                              _chip("ID: PQ2526"),
                              _chip("ID: PQ2626"),
                            ],
                          ),
                          const SizedBox(height: 16),
                          Text(
                            "Status",
                            style: TextStyle(
                              color: Colors.white.withOpacity(.72),
                              fontSize: 17,
                              fontWeight: FontWeight.w500,
                            ),
                          ),
                          const SizedBox(height: 14),
                          Wrap(
                            spacing: 10,
                            runSpacing: 10,
                            children: [
                              _chip("ID: PQ2426"),
                              _chip("ID: PQ2526"),
                              _chip("ID: PQ2626"),
                            ],
                          ),
                          const SizedBox(height: 16),
                          Wrap(
                            spacing: 16,
                            runSpacing: 8,
                            children: [
                              _legendDot(const Color(0xff76ff7a), "Available"),
                              _legendDot(Colors.redAccent, "Occupied"),
                              _legendDot(Colors.redAccent, "Occupied"),
                            ],
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(height: 22),

                    // LIVE STATUS
                    _glassContainer(
                      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 18),
                      child: Column(
                        children: [
                          const Text(
                            "Live Status",
                            style: TextStyle(
                              color: Colors.white,
                              fontSize: 22,
                              fontWeight: FontWeight.w700,
                            ),
                          ),
                          const SizedBox(height: 10),
                          Divider(color: Colors.white.withOpacity(.12)),
                          const SizedBox(height: 10),
                          _statusTile(id: "PQ2526", vehicle: "MH28 U6888"),
                          const SizedBox(height: 10),
                          _statusTile(id: "PQ2626", vehicle: "MH14 KY0365"),
                        ],
                      ),
                    ),
                  ],
                ),
              ),

              // Wavy Bottom Nav Bar
              WavyBottomNavBar(
                currentIndex: _currentIndex,
                onTap: (index) {
                  if (index == 0) context.go('/device-dashboard');
                  if (index == 1) context.go('/qr-scan');
                  if (index == 2) return;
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

  // Glass container without BackdropFilter for performance
  Widget _glassContainer({required Widget child, required EdgeInsets padding}) {
    return Container(
      width: double.infinity,
      padding: padding,
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(34),
        gradient: LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [
            Colors.white.withOpacity(.08),
            Colors.white.withOpacity(.03),
          ],
        ),
        border: Border.all(color: Colors.white.withOpacity(.09), width: 1),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(.4),
            blurRadius: 24,
            offset: const Offset(8, 12),
          ),
        ],
      ),
      child: child,
    );
  }

  Widget _glassIconButton() {
    return Container(
      height: 48,
      width: 48,
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(15),
        gradient: LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [
            Colors.white.withOpacity(.09),
            Colors.black.withOpacity(.12),
          ],
        ),
        border: Border.all(color: Colors.white.withOpacity(.08)),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(.4),
            blurRadius: 12,
            offset: const Offset(3, 4),
          ),
        ],
      ),
      child: Icon(Icons.notifications_none_rounded, color: Colors.white.withOpacity(.85)),
    );
  }

  Widget _chip(String text) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(30),
        gradient: LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [
            Colors.white.withOpacity(.07),
            Colors.black.withOpacity(.22),
          ],
        ),
        border: Border.all(color: Colors.white.withOpacity(.08)),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(.35),
            blurRadius: 8,
            offset: const Offset(3, 4),
          ),
        ],
      ),
      child: Text(
        text,
        style: TextStyle(
          color: Colors.white.withOpacity(.65),
          fontSize: 11,
          fontWeight: FontWeight.w500,
        ),
      ),
    );
  }

  Widget _legendDot(Color color, String text) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Container(
          height: 7,
          width: 7,
          decoration: BoxDecoration(shape: BoxShape.circle, color: color),
        ),
        const SizedBox(width: 5),
        Text(
          text,
          style: TextStyle(color: Colors.white.withOpacity(.52), fontSize: 11),
        ),
      ],
    );
  }

  Widget _statusTile({required String id, required String vehicle}) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 10),
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(20),
        color: Colors.black.withOpacity(.12),
        border: Border.all(color: Colors.white.withOpacity(.05)),
      ),
      child: Column(
        children: [
          Row(
            children: [
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
                decoration: BoxDecoration(
                  borderRadius: BorderRadius.circular(20),
                  gradient: LinearGradient(
                    begin: Alignment.topLeft,
                    end: Alignment.bottomRight,
                    colors: [
                      Colors.white.withOpacity(.07),
                      Colors.black.withOpacity(.22),
                    ],
                  ),
                  border: Border.all(color: Colors.white.withOpacity(.08)),
                ),
                child: Text(
                  "ID: $id",
                  style: TextStyle(
                    color: Colors.white.withOpacity(.65),
                    fontSize: 10,
                    fontWeight: FontWeight.w500,
                  ),
                ),
              ),
              const SizedBox(width: 8),
              Text(
                vehicle,
                style: const TextStyle(
                  color: Colors.white,
                  fontWeight: FontWeight.w700,
                  fontSize: 13,
                ),
              ),
              const Spacer(),
              Icon(Icons.access_time_filled_rounded, color: Colors.white.withOpacity(.6), size: 13),
              const SizedBox(width: 3),
              Text(
                "1:54 pm to 2:54 pm",
                style: TextStyle(color: Colors.white.withOpacity(.55), fontSize: 9),
              ),
            ],
          ),
        ],
      ),
    );
  }
}
