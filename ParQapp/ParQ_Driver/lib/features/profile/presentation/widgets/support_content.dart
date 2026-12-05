import 'package:flutter/material.dart';

class SupportContent extends StatelessWidget {
  const SupportContent({super.key});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 24.0, vertical: 30.0),
      child: SingleChildScrollView(
        physics: const BouncingScrollPhysics(),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.center,
          children: [
          // Illustration
          Center(
            child: Image.asset(
              'assets/men.png',
              height: 180,
              errorBuilder: (c, e, s) => const Icon(Icons.support_agent, color: Colors.white70, size: 80),
            ),
          ),
          
          const SizedBox(height: 30),
          
          // Body Text
          Text(
            'Need assistance or want to share feedback? Our support team is here to ensure you get the best out of ParQ. From account issues to parking concerns or general inquiries, we respond with clarity and care.',
            style: TextStyle(
              color: Colors.white.withOpacity(0.85),
              fontSize: 13,
              height: 1.5,
              fontWeight: FontWeight.w400,
            ),
            textAlign: TextAlign.justify,
          ),
          
          const SizedBox(height: 20),
          
          // Contact Information
          Column(
            children: [
              const Icon(
                Icons.email,
                color: Colors.white,
                size: 40,
              ),
              const SizedBox(height: 8),
              Text(
                'myparq@gmail.com',
                style: TextStyle(
                  color: Colors.white.withOpacity(0.9),
                  fontSize: 14,
                  fontWeight: FontWeight.bold,
                ),
              ),
            ],
          ),
          const SizedBox(height: 20),
        ],
      ),
      ),
    );
  }
}
