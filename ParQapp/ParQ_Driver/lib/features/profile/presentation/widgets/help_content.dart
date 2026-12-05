import 'package:flutter/material.dart';

class HelpContent extends StatelessWidget {
  const HelpContent({super.key});

  void _openChatBotModal(BuildContext context) {
    final messageController = TextEditingController();
    final List<Map<String, String>> messages = [
      {
        'sender': 'bot',
        'text':
            'Hello! I am ParQ Smart Assistant 🤖. How can I assist you with your parking today?'
      },
    ];

    showModalBottomSheet(
      context: context,
      backgroundColor: const Color(0xFF212C33),
      isScrollControlled: true,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(25)),
      ),
      builder: (ctx) {
        return StatefulBuilder(
          builder: (context, setModalState) {
            return Padding(
              padding: EdgeInsets.only(
                bottom: MediaQuery.of(context).viewInsets.bottom,
                left: 16,
                right: 16,
                top: 16,
              ),
              child: SizedBox(
                height: 480,
                child: Column(
                  children: [
                    // Handle Bar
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
                    const SizedBox(height: 14),
                    // Header
                    Row(
                      children: [
                        const CircleAvatar(
                          backgroundColor: Color(0xFF384954),
                          radius: 18,
                          child: Icon(Icons.smart_toy,
                              color: Color(0xFF00E5FF), size: 20),
                        ),
                        const SizedBox(width: 12),
                        const Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              'ParQ Support Bot',
                              style: TextStyle(
                                color: Colors.white,
                                fontWeight: FontWeight.bold,
                                fontSize: 16,
                              ),
                            ),
                            Text(
                              'Online 24/7 • Instant help',
                              style:
                                  TextStyle(color: Colors.tealAccent, fontSize: 11),
                            ),
                          ],
                        ),
                        const Spacer(),
                        IconButton(
                          icon:
                              const Icon(Icons.close, color: Colors.white70),
                          onPressed: () => Navigator.pop(ctx),
                        ),
                      ],
                    ),
                    const Divider(color: Colors.white12, height: 20),

                    // Quick prompt chips
                    SingleChildScrollView(
                      scrollDirection: Axis.horizontal,
                      child: Row(
                        children: [
                          _buildChip('Find Parking', () {
                            setModalState(() {
                              messages.add({
                                'sender': 'user',
                                'text': 'How do I find parking near me?'
                              });
                              messages.add({
                                'sender': 'bot',
                                'text':
                                    'Use the Home search bar to search localities, or tap the Map tab in the bottom bar to view nearby parking zones on the radar view.'
                              });
                            });
                          }),
                          const SizedBox(width: 8),
                          _buildChip('Get Directions', () {
                            setModalState(() {
                              messages.add({
                                'sender': 'user',
                                'text': 'How do I navigate to a parking spot?'
                              });
                              messages.add({
                                'sender': 'bot',
                                'text':
                                    'Select any parking spot card to open Parking Details, then tap the "Get Directions" button to launch navigation directly in your map app.'
                              });
                            });
                          }),
                          const SizedBox(width: 8),
                          _buildChip('Live Availability', () {
                            setModalState(() {
                              messages.add({
                                'sender': 'user',
                                'text': 'Are parking spaces guaranteed available?'
                              });
                              messages.add({
                                'sender': 'bot',
                                'text':
                                    'ParQ is a parking discovery platform. Spot details, rates, and facilities are published, but real-time slot availability is unconfirmed and depends on on-site conditions.'
                              });
                            });
                          }),
                        ],
                      ),
                    ),
                    const SizedBox(height: 10),

                    // Messages list
                    Expanded(
                      child: ListView.builder(
                        itemCount: messages.length,
                        itemBuilder: (context, idx) {
                          final msg = messages[idx];
                          final isBot = msg['sender'] == 'bot';
                          return Align(
                            alignment: isBot
                                ? Alignment.centerLeft
                                : Alignment.centerRight,
                            child: Container(
                              margin: const EdgeInsets.symmetric(vertical: 4),
                              padding: const EdgeInsets.symmetric(
                                  horizontal: 14, vertical: 10),
                              constraints: BoxConstraints(
                                maxWidth: MediaQuery.of(context).size.width * 0.75,
                              ),
                              decoration: BoxDecoration(
                                color: isBot
                                    ? const Color(0xFF2C3943)
                                    : const Color(0xFF00E5FF).withOpacity(0.2),
                                borderRadius: BorderRadius.circular(16),
                                border: Border.all(
                                  color: isBot
                                      ? Colors.white10
                                      : const Color(0xFF00E5FF).withOpacity(0.4),
                                ),
                              ),
                              child: Text(
                                msg['text'] ?? '',
                                style: const TextStyle(
                                    color: Colors.white, fontSize: 13),
                              ),
                            ),
                          );
                        },
                      ),
                    ),

                    // Input Row
                    Padding(
                      padding: const EdgeInsets.symmetric(vertical: 10.0),
                      child: Row(
                        children: [
                          Expanded(
                            child: Container(
                              padding:
                                  const EdgeInsets.symmetric(horizontal: 14),
                              decoration: BoxDecoration(
                                color: Colors.white.withOpacity(0.06),
                                borderRadius: BorderRadius.circular(20),
                              ),
                              child: TextField(
                                controller: messageController,
                                style: const TextStyle(color: Colors.white),
                                decoration: const InputDecoration(
                                  hintText: 'Type your message...',
                                  hintStyle: TextStyle(
                                      color: Colors.white38, fontSize: 13),
                                  border: InputBorder.none,
                                ),
                              ),
                            ),
                          ),
                          const SizedBox(width: 8),
                          CircleAvatar(
                            backgroundColor: const Color(0xFF00E5FF),
                            radius: 20,
                            child: IconButton(
                              icon: const Icon(Icons.send,
                                  color: Colors.black, size: 18),
                              onPressed: () {
                                final text = messageController.text.trim();
                                if (text.isNotEmpty) {
                                  setModalState(() {
                                    messages.add({'sender': 'user', 'text': text});
                                    messages.add({
                                      'sender': 'bot',
                                      'text':
                                          'Thank you for reaching out! A ParQ support officer is reviewing your query. You will also receive an in-app notification.'
                                    });
                                  });
                                  messageController.clear();
                                }
                              },
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
            );
          },
        );
      },
    );
  }

  Widget _buildChip(String label, VoidCallback onTap) {
    return ActionChip(
      backgroundColor: const Color(0xFF2E3D48),
      side: BorderSide.none,
      label: Text(label,
          style: const TextStyle(color: Colors.white70, fontSize: 11)),
      onPressed: onTap,
    );
  }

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
                padding:
                    const EdgeInsets.symmetric(horizontal: 30, vertical: 15),
                decoration: BoxDecoration(
                  color: Colors.white.withOpacity(0.9),
                  borderRadius: BorderRadius.circular(15),
                ),
                child: const Text(
                  'HELP',
                  style: TextStyle(
                      color: Color(0xFF1E2833),
                      fontSize: 26,
                      fontWeight: FontWeight.bold),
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

                  GestureDetector(
                    onTap: () => _openChatBotModal(context),
                    behavior: HitTestBehavior.opaque,
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              const Text(
                                'Ask me anything',
                                style: TextStyle(
                                    color: Colors.white70, fontSize: 12),
                              ),
                              const SizedBox(height: 4),
                              Row(
                                children: [
                                  const Text(
                                    'Start a chat now.',
                                    style: TextStyle(
                                      color: Color(0xFF00E5FF),
                                      fontSize: 13,
                                      fontWeight: FontWeight.w600,
                                    ),
                                  ),
                                  const SizedBox(width: 5),
                                  Icon(Icons.arrow_forward_ios,
                                      color: const Color(0xFF00E5FF)
                                          .withOpacity(0.8),
                                      size: 12),
                                ],
                              ),
                            ],
                          ),
                        ),

                        // ParQ Bot Icon
                        Image.asset(
                          'assets/parqbot_notify.png',
                          height: 80,
                          errorBuilder: (c, e, s) => const Icon(Icons.smart_toy,
                              color: Colors.white, size: 45),
                        ),
                      ],
                    ),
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
