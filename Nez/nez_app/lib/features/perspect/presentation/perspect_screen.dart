import 'package:flutter/material.dart';
import '../../../core/theme/nez_colors.dart';

class PerspectScreen extends StatelessWidget {
  const PerspectScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: context.colors.canvas,
      body: Center(
        child: Text('Perspect (Empty)'),
      ),
    );
  }
}
