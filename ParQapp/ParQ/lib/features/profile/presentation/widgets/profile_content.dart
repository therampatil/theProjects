import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:shimmer/shimmer.dart';

class ProfileContent extends StatelessWidget {
  const ProfileContent({super.key});



  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.all(20.0),
      child: Column(
        children: [
          // Header Card (Profile Avatar & Name)
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
            decoration: BoxDecoration(
              color: Colors.white.withOpacity(0.03),
              borderRadius: BorderRadius.circular(20),
              border: Border.all(color: Colors.white.withOpacity(0.05)),
              gradient: LinearGradient(
                colors: [
                  Colors.white.withOpacity(0.08),
                  Colors.transparent,
                ],
              ),
            ),
            child: Row(
              children: [
                const CircleAvatar(
                  radius: 22,
                  backgroundColor: Color(0xFF4C5B65),
                  child: Icon(Icons.person, color: Colors.white, size: 28),
                ),
                const SizedBox(width: 12),
                const Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'Hariom Kashtikar',
                        style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold, fontSize: 16),
                      ),
                      Text(
                        'Rohan Anand Parking',
                        style: TextStyle(color: Colors.white54, fontSize: 10),
                      ),
                    ],
                  ),
                ),
                Icon(Icons.edit_outlined, color: Colors.white.withOpacity(0.7), size: 18),
              ],
            ),
          ),
          
          const SizedBox(height: 12),
          
          // Manage Host Devices Action Card
          GestureDetector(
            onTap: () => context.push('/device-dashboard'),
            child: Container(
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
              decoration: BoxDecoration(
                color: Colors.white.withOpacity(0.04),
                borderRadius: BorderRadius.circular(20),
                border: Border.all(color: Colors.white.withOpacity(0.08)),
                gradient: LinearGradient(
                  colors: [
                    const Color(0xFF00E5FF).withOpacity(0.12),
                    Colors.white.withOpacity(0.02),
                  ],
                ),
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
                  Container(
                    padding: const EdgeInsets.all(8),
                    decoration: BoxDecoration(
                      color: const Color(0xFF00E5FF).withOpacity(0.15),
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: const Icon(
                      Icons.dashboard_customize_outlined,
                      color: Color(0xFF00E5FF),
                      size: 20,
                    ),
                  ),
                  const SizedBox(width: 14),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const Text(
                          'Manage Host Devices',
                          style: TextStyle(
                            color: Colors.white,
                            fontWeight: FontWeight.bold,
                            fontSize: 13,
                          ),
                        ),
                        const SizedBox(height: 3),
                        Text(
                          'Configure slots, view earnings & diagnostics',
                          style: TextStyle(
                            color: Colors.white.withOpacity(0.5),
                            fontSize: 10,
                          ),
                        ),
                      ],
                    ),
                  ),
                  Icon(
                    Icons.arrow_forward_ios,
                    color: Colors.white.withOpacity(0.5),
                    size: 14,
                  ),
                ],
              ),
            ),
          ),
          
          const SizedBox(height: 25),
          
          // Alternating Data Columns
          Expanded(
            child: SingleChildScrollView(
              physics: const BouncingScrollPhysics(),
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // Left Column
                  Expanded(
                    flex: 5,
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const Text(
                          'Phone\nNumber',
                          style: TextStyle(color: Colors.white, fontSize: 19, fontWeight: FontWeight.w300, height: 1.2),
                        ),
                        const SizedBox(height: 20),
                        Text(
                          'Block A , Rohan\nAnand Parking ,\nSomatane Phata,Pune\nMH ,410506',
                          style: TextStyle(color: Colors.white.withOpacity(0.6), fontSize: 11, height: 1.4),
                        ),
                        const SizedBox(height: 25),
                        const Text(
                          'Parking\nType',
                          style: TextStyle(color: Colors.white, fontSize: 19, fontWeight: FontWeight.w300, height: 1.2),
                        ),
                        const SizedBox(height: 20),
                        Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            _buildBulletPoint('CCTV'),
                            const SizedBox(height: 4),
                            _buildBulletPoint('Security Guard'),
                            const SizedBox(height: 4),
                            _buildBulletPoint('SUV , XUV ,\nSEDAN'),
                          ],
                        ),
                      ],
                    ),
                  ),
                  
                  // Right Column
                  Expanded(
                    flex: 4,
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.end,
                      children: [
                        const SizedBox(height: 5), // Slight vertical offset to match Figma baseline
                        Text(
                          '7066598804',
                          style: TextStyle(color: Colors.white.withOpacity(0.6), fontSize: 11),
                        ),
                        const SizedBox(height: 25),
                        const Text(
                          'Parking\nAddress',
                          textAlign: TextAlign.right,
                          style: TextStyle(color: Colors.white, fontSize: 19, fontWeight: FontWeight.w300, height: 1.2),
                        ),
                        const SizedBox(height: 30),
                        Text(
                          'Covered',
                          style: TextStyle(color: Colors.white.withOpacity(0.6), fontSize: 11),
                        ),
                        const SizedBox(height: 25),
                        const Text(
                          'Parking\nDetails',
                          textAlign: TextAlign.right,
                          style: TextStyle(color: Colors.white, fontSize: 19, fontWeight: FontWeight.w300, height: 1.2),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          ),
          
          const SizedBox(height: 15),
          
          // Get Your Card Button
          Center(
            child: GestureDetector(
              onTap: () => context.push('/host-listing'),
              child: Container(
                padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 12),
                decoration: BoxDecoration(
                  gradient: const LinearGradient(
                    begin: Alignment.topLeft,
                    end: Alignment.bottomRight,
                    colors: [
                      Color(0xFF384954), 
                      Color(0xFF1E2830),
                    ],
                  ),
                  borderRadius: BorderRadius.circular(20),
                  border: Border.all(color: Colors.white.withOpacity(0.15)),
                  boxShadow: [
                    BoxShadow(color: Colors.black.withOpacity(0.3), blurRadius: 10, offset: const Offset(0, 5)),
                  ],
                ),
                child: Shimmer.fromColors(
                  baseColor: Colors.white,
                  highlightColor: Colors.white.withOpacity(0.4),
                  period: const Duration(milliseconds: 2500),
                  child: const Text(
                    'Get Your Card',
                    style: TextStyle(
                      color: Colors.white,
                      fontWeight: FontWeight.bold,
                      fontSize: 13,
                    ),
                  ),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildBulletPoint(String text) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Container(
          margin: const EdgeInsets.only(top: 4, right: 8),
          height: 5,
          width: 5,
          decoration: const BoxDecoration(
            color: Colors.white70,
            shape: BoxShape.circle,
          ),
        ),
        Expanded(
          child: Text(
            text,
            style: TextStyle(color: Colors.white.withOpacity(0.6), fontSize: 11, height: 1.4),
          ),
        ),
      ],
    );
  }
}
