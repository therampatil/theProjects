import 'package:flutter/material.dart';
import '../../../core/theme/app_theme.dart';

abstract final class BrutalAuthPalette {
  static const Color ink = Color(0xFF121212);
  static const Color paper = Color(0xFFFFF9E9);
  static const Color cream = Color(0xFFFFF2C7);
  static const Color sky = Color(0xFF8DD8FF);
  static const Color lemon = Color(0xFFFFD84D);
  static const Color coral = Color(0xFFFF6D5A);
  static const Color mint = Color(0xFFB8F3C7);
}

class BrutalAuthBackground extends StatelessWidget {
  const BrutalAuthBackground({super.key, required this.child});

  final Widget child;

  @override
  Widget build(BuildContext context) {
    return Container(
      color: Color(0xFFFFF2C7),
      child: Stack(
        children: [
          Positioned(
            top: -42,
            right: -26,
            child: _Shape(color: BrutalAuthPalette.coral, size: 124),
          ),
          Positioned(
            left: -20,
            bottom: 88,
            child: _Shape(color: BrutalAuthPalette.sky, size: 112),
          ),
          Positioned(
            right: 34,
            bottom: 30,
            child: _Shape(color: BrutalAuthPalette.mint, size: 68),
          ),
          child,
        ],
      ),
    );
  }
}

class _Shape extends StatelessWidget {
  const _Shape({required this.color, required this.size});

  final Color color;
  final double size;

  @override
  Widget build(BuildContext context) {
    return Transform.rotate(
      angle: 0.25,
      child: Container(
        width: size,
        height: size,
        decoration: BoxDecoration(
          color: color,
          border: Border.all(color: BrutalAuthPalette.ink, width: 3),
          boxShadow: [
            BoxShadow(
              color: BrutalAuthPalette.ink,
              offset: Offset(6, 6),
              blurRadius: 0,
            ),
          ],
        ),
      ),
    );
  }
}

class BrutalAuthCard extends StatelessWidget {
  const BrutalAuthCard({super.key, required this.child, this.padding});

  final Widget child;
  final EdgeInsets? padding;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: padding ?? EdgeInsets.fromLTRB(20, 24, 20, 22),
      decoration: BoxDecoration(
        color: BrutalAuthPalette.paper,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: BrutalAuthPalette.ink, width: 3),
        boxShadow: [
          BoxShadow(
            color: BrutalAuthPalette.ink,
            offset: Offset(8, 8),
            blurRadius: 0,
          ),
        ],
      ),
      child: child,
    );
  }
}

class BrutalBadge extends StatelessWidget {
  const BrutalBadge({
    super.key,
    required this.label,
    this.background = BrutalAuthPalette.sky,
    this.foreground = BrutalAuthPalette.ink,
  });

  final String label;
  final Color background;
  final Color foreground;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: EdgeInsets.symmetric(horizontal: 10, vertical: 6),
      decoration: BoxDecoration(
        color: background,
        border: Border.all(color: BrutalAuthPalette.ink, width: 2),
        borderRadius: BorderRadius.circular(10),
      ),
      child: Text(
        label,
        style: AppTextStyles.labelSmall.copyWith(
          color: foreground,
          fontWeight: FontWeight.w700,
          letterSpacing: 0.4,
        ),
      ),
    );
  }
}

class BrutalAuthInput extends StatefulWidget {
  const BrutalAuthInput({
    super.key,
    required this.label,
    this.controller,
    this.keyboardType,
    this.textInputAction,
    this.autofillHints,
    this.obscureText = false,
  });

  final String label;
  final TextEditingController? controller;
  final TextInputType? keyboardType;
  final TextInputAction? textInputAction;
  final Iterable<String>? autofillHints;
  final bool obscureText;

  @override
  State<BrutalAuthInput> createState() => _BrutalAuthInputState();
}

class _BrutalAuthInputState extends State<BrutalAuthInput> {
  late bool _obscured;
  bool _isFocused = false;

  @override
  void initState() {
    super.initState();
    _obscured = widget.obscureText;
  }

  @override
  Widget build(BuildContext context) {
    final fillColor = _isFocused ? BrutalAuthPalette.cream : Colors.white;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          widget.label.toUpperCase(),
          style: AppTextStyles.labelSmall.copyWith(
            color: BrutalAuthPalette.ink,
            fontWeight: FontWeight.w700,
            letterSpacing: 0.7,
          ),
        ),
        SizedBox(height: 6),
        Focus(
          onFocusChange: (focused) => setState(() => _isFocused = focused),
          child: Container(
            decoration: BoxDecoration(
              color: fillColor,
              borderRadius: BorderRadius.circular(10),
              border: Border.all(color: BrutalAuthPalette.ink, width: 2),
              boxShadow: [
                BoxShadow(
                  color: BrutalAuthPalette.ink,
                  offset: Offset(4, 4),
                  blurRadius: 0,
                ),
              ],
            ),
            child: TextFormField(
              controller: widget.controller,
              obscureText: _obscured,
              keyboardType: widget.keyboardType,
              textInputAction: widget.textInputAction,
              autofillHints: widget.autofillHints,
              style: AppTextStyles.bodyLarge.copyWith(
                color: BrutalAuthPalette.ink,
                fontWeight: FontWeight.w700,
                height: 1.2,
              ),
              cursorColor: BrutalAuthPalette.ink,
              decoration: InputDecoration(
                isDense: true,
                hintText: null,
                contentPadding: EdgeInsets.symmetric(
                  horizontal: 14,
                  vertical: 14,
                ),
                border: InputBorder.none,
                enabledBorder: InputBorder.none,
                focusedBorder: InputBorder.none,
                errorBorder: InputBorder.none,
                focusedErrorBorder: InputBorder.none,
                suffixIcon: widget.obscureText
                    ? IconButton(
                        onPressed: () => setState(() => _obscured = !_obscured),
                        icon: Icon(
                          _obscured ? Icons.visibility_off : Icons.visibility,
                          color: BrutalAuthPalette.ink,
                        ),
                      )
                    : null,
              ),
            ),
          ),
        ),
      ],
    );
  }
}

class BrutalAuthButton extends StatelessWidget {
  const BrutalAuthButton({
    super.key,
    required this.label,
    required this.onPressed,
    this.isLoading = false,
    this.background = BrutalAuthPalette.lemon,
  });

  final String label;
  final VoidCallback? onPressed;
  final bool isLoading;
  final Color background;

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: double.infinity,
      height: 52,
      child: ElevatedButton(
        onPressed: isLoading ? null : onPressed,
        style: ElevatedButton.styleFrom(
          backgroundColor: background,
          foregroundColor: BrutalAuthPalette.ink,
          disabledBackgroundColor: Color(0xFFCECECE),
          elevation: 0,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(12),
            side: BorderSide(color: BrutalAuthPalette.ink, width: 2.5),
          ),
          shadowColor: Colors.transparent,
        ),
        child: Transform.translate(
          offset: Offset(-2, -2),
          child: isLoading
              ? SizedBox(
                  width: 20,
                  height: 20,
                  child: CircularProgressIndicator(
                    strokeWidth: 2.2,
                    color: BrutalAuthPalette.ink,
                  ),
                )
              : Text(
                  label.toUpperCase(),
                  style: AppTextStyles.labelLarge.copyWith(
                    color: BrutalAuthPalette.ink,
                    fontWeight: FontWeight.w700,
                    letterSpacing: 0.9,
                  ),
                ),
        ),
      ),
    );
  }
}

class BrutalOutlineAction extends StatelessWidget {
  const BrutalOutlineAction({
    super.key,
    required this.child,
    required this.onTap,
    this.background = Colors.white,
  });

  final Widget child;
  final VoidCallback? onTap;
  final Color background;

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(12),
      child: Container(
        padding: EdgeInsets.symmetric(horizontal: 18, vertical: 12),
        decoration: BoxDecoration(
          color: background,
          borderRadius: BorderRadius.circular(12),
          border: Border.all(color: BrutalAuthPalette.ink, width: 2),
          boxShadow: [
            BoxShadow(
              color: BrutalAuthPalette.ink,
              offset: Offset(4, 4),
              blurRadius: 0,
            ),
          ],
        ),
        child: child,
      ),
    );
  }
}

class BrutalOrDivider extends StatelessWidget {
  const BrutalOrDivider({super.key, required this.label});
  final String label;

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Expanded(
          child: Divider(color: BrutalAuthPalette.ink, thickness: 2),
        ),
        Padding(
          padding: EdgeInsets.symmetric(horizontal: 10),
          child: BrutalBadge(
            label: label.toUpperCase(),
            background: BrutalAuthPalette.mint,
          ),
        ),
        Expanded(
          child: Divider(color: BrutalAuthPalette.ink, thickness: 2),
        ),
      ],
    );
  }
}

class BrutalSocialButton extends StatelessWidget {
  const BrutalSocialButton({
    super.key,
    required this.child,
    required this.onTap,
    this.background = Colors.white,
  });

  final Widget child;
  final VoidCallback? onTap;
  final Color background;

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(12),
      child: Container(
        width: 60,
        height: 60,
        decoration: BoxDecoration(
          color: background,
          borderRadius: BorderRadius.circular(12),
          border: Border.all(color: BrutalAuthPalette.ink, width: 2.5),
          boxShadow: [
            BoxShadow(
              color: BrutalAuthPalette.ink,
              offset: Offset(5, 5),
              blurRadius: 0,
            ),
          ],
        ),
        child: Center(child: child),
      ),
    );
  }
}
