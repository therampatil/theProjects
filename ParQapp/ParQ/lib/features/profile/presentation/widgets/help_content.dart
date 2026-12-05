import 'package:flutter/material.dart';

class HelpContent extends StatelessWidget {
  const HelpContent({super.key});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 22.0, vertical: 30.0),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // HELP Bubble Illustration
          Center(
            child: Image.asset(
              'assets/help.png',
              height: 80,
              errorBuilder: (c, e, s) => Container(
                padding: const EdgeInsets.symmetric(horizontal: 30, vertical: 15),
                decoration: BoxDecoration(
                  color: Colors.white.withOpacity(0.9),
                  borderRadius: BorderRadius.circular(15),
                ),
                child: const Text(
                  'HELP',
                  style: TextStyle(color: Color(0xFF1E2833), fontSize: 26, fontWeight: FontWeight.bold),
                ),
              ),
            ),
          ),
          
          const SizedBox(height: 35),
          
          // Body Text
          Expanded(
            child: SingleChildScrollView(
              physics: const BouncingScrollPhysics(),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'At ParQ, we believe that parking should never feel confusing or stressful. The Help Center is always ready for you. You can browse FAQs, explore troubleshooting guides, or raise a support request directly from this page.',
                    style: TextStyle(
                      color: Colors.white.withOpacity(0.85),
                      fontSize: 11,
                      height: 1.5,
                    ),
                    textAlign: TextAlign.justify,
                  ),
                  const SizedBox(height: 15),
                  Text(
                    'And to make support even faster, we have introduced the ParQ Smart Chatbot, available 24x7 to answer your queries instantly. Just type your question, and the chatbot will guide you step-by-step with the right solution. If your issue needs deeper attention, our support team will take over personally and resolve it as quickly as possible.',
                    style: TextStyle(
                      color: Colors.white.withOpacity(0.85),
                      fontSize: 11,
                      height: 1.5,
                    ),
                    textAlign: TextAlign.justify,
                  ),
                  
                  const SizedBox(height: 35),
                  
                  // ParQ Bot Section
                  const Text(
                    'ParQ Bot',
                    style: TextStyle(
                      color: Colors.white,
                      fontSize: 22,
                      fontWeight: FontWeight.w300,
                    ),
                  ),
                  Container(
                    margin: const EdgeInsets.only(top: 8, bottom: 20),
                    height: 1,
                    color: Colors.white.withOpacity(0.2),
                  ),
                  
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            const Text(
                              'Ask me anything',
                              style: TextStyle(color: Colors.white70, fontSize: 12),
                            ),
                            const SizedBox(height: 4),
                            Row(
                              children: [
                                const Text(
                                  'Start a chat now.',
                                  style: TextStyle(color: Colors.white, fontSize: 13, fontWeight: FontWeight.w500),
                                ),
                                const SizedBox(width: 5),
                                Icon(Icons.arrow_forward_ios, color: Colors.white.withOpacity(0.8), size: 12),
                              ],
                            ),
                          ],
                        ),
                      ),
                      
                      // ParQ Bot Icon
                      Image.asset(
                        'assets/parqbot_notify.png',
                        height: 80,
                        errorBuilder: (c, e, s) => const Icon(Icons.smart_toy, color: Colors.white, size: 45),
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}
