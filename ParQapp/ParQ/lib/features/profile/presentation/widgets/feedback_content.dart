import 'package:flutter/material.dart';
import 'package:shimmer/shimmer.dart';

class FeedbackContent extends StatelessWidget {
  const FeedbackContent({super.key});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 20.0, vertical: 25.0),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.center,
        children: [
          // Illustration
          Center(
            child: Image.asset(
              'assets/feedback.png',
              height: 130,
              errorBuilder: (c, e, s) => const Icon(Icons.groups, color: Colors.white70, size: 80),
            ),
          ),
          
          const SizedBox(height: 25),
          
          // Body Text
          Text(
            'Your experience matters to us. At Parq, we are constantly working to make parking easier, safer, and smarter for every user. Your suggestions, complaints, and appreciation help us improve and grow. Whether you had a great experience or faced any inconvenience while using our platform, we want to hear from you.',
            style: TextStyle(
              color: Colors.white.withOpacity(0.85),
              fontSize: 10.5,
              height: 1.5,
            ),
            textAlign: TextAlign.justify,
          ),
          
          const Spacer(),
          
          // Feedback Field Area
          const Text(
            'Please give us your feedback',
            style: TextStyle(color: Colors.white70, fontSize: 11),
          ),
          const SizedBox(height: 8),
          
          Container(
            height: 110,
            decoration: BoxDecoration(
              color: const Color(0xFFC4C4C4).withOpacity(0.9), // Light grey matching image
              borderRadius: BorderRadius.circular(10),
            ),
            padding: const EdgeInsets.all(10),
            child: Stack(
              children: [
                TextField(
                  maxLines: 4,
                  style: const TextStyle(color: Colors.black87, fontSize: 13),
                  decoration: const InputDecoration(
                    hintText: 'Your Feedback...',
                    hintStyle: TextStyle(color: Colors.black54, fontSize: 12),
                    border: InputBorder.none,
                    isDense: true,
                    contentPadding: EdgeInsets.zero,
                  ),
                ),
                const Positioned(
                  bottom: 0,
                  right: 0,
                  child: Icon(Icons.image_outlined, color: Colors.black54, size: 20),
                ),
              ],
            ),
          ),
          
          const SizedBox(height: 20),
          
          // Submit Button
          Center(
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
                  'Submit Feedback',
                  style: TextStyle(
                    color: Colors.white,
                    fontWeight: FontWeight.bold,
                    fontSize: 12,
                  ),
                ),
              ),
            ),
          ),
          const SizedBox(height: 10),
        ],
      ),
    );
  }
}
