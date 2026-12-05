import 'package:flutter/material.dart';
import 'package:shimmer/shimmer.dart';

class FeedbackContent extends StatefulWidget {
  const FeedbackContent({super.key});

  @override
  State<FeedbackContent> createState() => _FeedbackContentState();
}

class _FeedbackContentState extends State<FeedbackContent> {
  final _feedbackController = TextEditingController();
  bool _isSubmitting = false;

  @override
  void dispose() {
    _feedbackController.dispose();
    super.dispose();
  }

  Future<void> _handleSubmit() async {
    final text = _feedbackController.text.trim();
    if (text.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Please write your feedback before submitting'),
          backgroundColor: Colors.redAccent,
          behavior: SnackBarBehavior.floating,
        ),
      );
      return;
    }

    setState(() => _isSubmitting = true);
    await Future.delayed(const Duration(milliseconds: 500));
    if (!mounted) return;
    setState(() => _isSubmitting = false);

    _feedbackController.clear();
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(
        content: Text('Thank you! Your feedback has been submitted to ParQ Team.'),
        backgroundColor: Colors.teal,
        behavior: SnackBarBehavior.floating,
      ),
    );
  }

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
              errorBuilder: (c, e, s) =>
                  const Icon(Icons.groups, color: Colors.white70, size: 80),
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
              color: const Color(0xFFC4C4C4).withOpacity(0.9),
              borderRadius: BorderRadius.circular(10),
            ),
            padding: const EdgeInsets.all(10),
            child: Stack(
              children: [
                TextField(
                  controller: _feedbackController,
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
                  child:
                      Icon(Icons.image_outlined, color: Colors.black54, size: 20),
                ),
              ],
            ),
          ),

          const SizedBox(height: 20),

          // Submit Button
          Center(
            child: GestureDetector(
              onTap: _isSubmitting ? null : _handleSubmit,
              child: Container(
                padding:
                    const EdgeInsets.symmetric(horizontal: 24, vertical: 12),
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
                    BoxShadow(
                        color: Colors.black.withOpacity(0.3),
                        blurRadius: 10,
                        offset: const Offset(0, 5)),
                  ],
                ),
                child: _isSubmitting
                    ? const SizedBox(
                        width: 16,
                        height: 16,
                        child: CircularProgressIndicator(
                          color: Colors.white,
                          strokeWidth: 2,
                        ),
                      )
                    : Shimmer.fromColors(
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
          ),
          const SizedBox(height: 10),
        ],
      ),
    );
  }
}
