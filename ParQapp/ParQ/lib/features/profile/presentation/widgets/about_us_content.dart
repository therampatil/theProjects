import 'package:flutter/material.dart';
import 'package:font_awesome_flutter/font_awesome_flutter.dart';

class AboutUsContent extends StatelessWidget {
  const AboutUsContent({super.key});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 20.0, vertical: 25.0),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.center,
        children: [
          // Logo Area
          Image.asset('assets/Parq.png', height: 100, errorBuilder: (c, e, s) => const Text('ParQ', style: TextStyle(color: Colors.white, fontSize: 45, fontWeight: FontWeight.bold))),
          const SizedBox(height: 5),
          const Text(
            'It Is More Than Just Parking',
            style: TextStyle(color: Colors.white, fontSize: 11, fontWeight: FontWeight.bold),
          ),
          
          const SizedBox(height: 30),
          
          // Main Content
          Expanded(
            child: Stack(
              children: [
                // Illustration Placeholder (Street Lamp)
                Positioned(
                  left: -20,
                  top: -10,
                  child: Image.asset(
                    'assets/lamp.png',
                    height: 220,
                    errorBuilder: (context, error, stackTrace) => Container(width: 25, height: 220, color: Colors.white38),
                  ),
                ),
                
                // Text Body
                Positioned(
                  left: 45, // Overlap the lamp image's light cone
                  right: 0,
                  top: 0,
                  bottom: 0,
                  child: SingleChildScrollView(
                    physics: const BouncingScrollPhysics(),
                    child: Padding(
                      padding: const EdgeInsets.only(top: 35.0),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            'Parking spaces are valuable assets, yet most go unused or generate no returns. ParQ helps you earn from your parking effortlessly. By turning available slots into bookable spaces, ParQ enables authorities to generate consistent income while maintaining full control. With real-time monitoring, automated access, and transparent payouts, your parking works for you every day.',
                            style: TextStyle(color: Colors.white.withOpacity(0.8), fontSize: 11, height: 1.6),
                            textAlign: TextAlign.justify,
                          ),
                          const SizedBox(height: 10),
                          const Align(
                            alignment: Alignment.centerRight,
                            child: Text(
                              '-Team ParQ',
                              style: TextStyle(color: Colors.white, fontSize: 11, fontStyle: FontStyle.italic),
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
          
          // Social Icons
          Row(
            mainAxisAlignment: MainAxisAlignment.end,
            children: [
              Icon(FontAwesomeIcons.linkedin, color: Colors.white.withOpacity(0.8), size: 16),
              const SizedBox(width: 12),
              Icon(FontAwesomeIcons.youtube, color: Colors.white.withOpacity(0.8), size: 16),
              const SizedBox(width: 12),
              Icon(FontAwesomeIcons.xTwitter, color: Colors.white.withOpacity(0.8), size: 16),
              const SizedBox(width: 12),
              Icon(FontAwesomeIcons.instagram, color: Colors.white.withOpacity(0.8), size: 16),
            ],
          ),
          
          const SizedBox(height: 15),
          
          // Copyright
          Text(
            '©2026 ParQ Pvt Ltd',
            style: TextStyle(color: Colors.white.withOpacity(0.5), fontSize: 9),
          ),
        ],
      ),
    );
  }
}
