/// ─── Nez Design System — Shared UI Components ────────────────────────────────
///
/// All reusable widgets used across the editorial auth + onboarding flow.
/// Import with:
///   import 'package:nez_app/shared/widgets/nez_ui.dart';
///
/// Components:
///   NezHeroPanel         — Lavender gradient top-section with floating headline
///   NezSectionChip       — Yellow pill badge ("STEP 1 OF 2", "WELCOME BACK")
///   NezBoldInput         — Styled text field with focus glow
///   NezPrimaryButton     — Coral pill CTA with press animation
///   NezOutlineButton     — Outlined back/secondary button
///   NezDivider           — Horizontal rule with centred label
///   NezSocialButton      — Pill-shaped Google / Apple button
///   NezCategoryChip      — Emoji + label chip for topic selection
///   NezOptionTile        — Radio-style selection tile for preferences2
///   NezQuestionLabel     — Numbered lavender badge + question text
///   NezDecorCircle       — Decorative coloured circle (hero background)
///   NezErrorBlock        — Coral-tinted error / info banner
/// ─────────────────────────────────────────────────────────────────────────────
library;

import 'package:flutter/material.dart';
import 'package:flutter/gestures.dart';
import 'package:go_router/go_router.dart';

import '../../core/theme/nez_colors.dart';
import '../../core/theme/nez_typography.dart';

// ─────────────────────────────────────────────────────────────────────────────
// NezHeroPanel
// ─────────────────────────────────────────────────────────────────────────────

/// Lavender gradient hero panel used at the top of every auth/onboarding screen.
///
/// Shows:
///  • [eyebrow] → small pill label ("ONLY THE BEST", "STEP 2 OF 3")
///  • [headline] → oversized yellow headline (multi-line, tight leading)
///  • [subLabel] → bottom-right animated label + coral arrow circle
///
/// The headline and a floating coral dot continuously animate (float).
class NezHeroPanel extends StatefulWidget {
  const NezHeroPanel({
    super.key,
    this.eyebrow = '',
    required this.headline,
    required this.subLabel,
    this.minHeight = 230,
  });

  final String eyebrow;
  final String headline;
  final String subLabel;
  final double minHeight;

  @override
  State<NezHeroPanel> createState() => _NezHeroPanelState();
}

class _NezHeroPanelState extends State<NezHeroPanel>
    with SingleTickerProviderStateMixin {
  late final AnimationController _floatCtrl;
  late final Animation<double> _floatAnim;

  @override
  void initState() {
    super.initState();
    _floatCtrl = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 2800),
    )..repeat(reverse: true);
    _floatAnim = Tween<double>(
      begin: -6,
      end: 6,
    ).animate(CurvedAnimation(parent: _floatCtrl, curve: Curves.easeInOut));
  }

  @override
  void dispose() {
    _floatCtrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      constraints: BoxConstraints(minHeight: widget.minHeight),
      decoration: BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [context.colors.lavender, context.colors.lavenderDark],
        ),
      ),
      child: Stack(
        children: [
          // ── Decorative background circles ────────────────────────────────
          Positioned(
            top: -30,
            right: -30,
            child: NezDecorCircle(size: 140, color: context.colors.whiteGlow07),
          ),
          Positioned(
            bottom: -20,
            left: -20,
            child: NezDecorCircle(size: 100, color: context.colors.whiteGlow06),
          ),
          Positioned(
            top: 55,
            right: 35,
            child: NezDecorCircle(size: 40, color: context.colors.yellowDecor),
          ),
          // ── Floating coral dot ────────────────────────────────────────────
          AnimatedBuilder(
            animation: _floatAnim,
            builder: (_, child) =>
                Positioned(top: 26 + _floatAnim.value, left: 24, child: child!),
            child: NezDecorCircle(size: 14, color: context.colors.coralDecor),
          ),
          // ── Content ───────────────────────────────────────────────────────
          Padding(
            padding: EdgeInsets.fromLTRB(28, 44, 28, 32),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // Eyebrow pill (render only when non-empty)
                if (widget.eyebrow.isNotEmpty) ...[
                  _EyebrowPill(label: widget.eyebrow),
                  SizedBox(height: 16),
                ],
                // Floating headline
                AnimatedBuilder(
                  animation: _floatAnim,
                  builder: (_, child) => Transform.translate(
                    offset: Offset(0, _floatAnim.value * 0.3),
                    child: child,
                  ),
                  child: Text(
                    widget.headline,
                    style: NezTextStyle.heroDisplay(),
                  ),
                ),
              ],
            ),
          ),
          // ── Sub-label (bottom-right) ──────────────────────────────────────
          Positioned(
            bottom: 18,
            right: 28,
            child: AnimatedBuilder(
              animation: _floatAnim,
              builder: (_, child) => Transform.translate(
                offset: Offset(_floatAnim.value * 0.5, 0),
                child: child,
              ),
              child: _SubLabelBadge(label: widget.subLabel),
            ),
          ),
        ],
      ),
    );
  }
}

class _EyebrowPill extends StatelessWidget {
  const _EyebrowPill({required this.label});
  final String label;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: EdgeInsets.symmetric(horizontal: 12, vertical: 5),
      decoration: BoxDecoration(
        color: context.colors.whiteGlow18,
        borderRadius: BorderRadius.circular(40),
        border: Border.all(color: context.colors.whiteGlow30),
      ),
      child: Text(label, style: NezTextStyle.eyebrow()),
    );
  }
}

class _SubLabelBadge extends StatelessWidget {
  const _SubLabelBadge({required this.label});
  final String label;

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Text(
          label,
          style: NezTextStyle.eyebrow(
            color: Colors.white.withValues(alpha: 0.7),
            fontSize: 11,
          ),
        ),
        SizedBox(width: 6),
        Container(
          width: 28,
          height: 28,
          decoration: BoxDecoration(
            color: context.colors.coral,
            borderRadius: BorderRadius.circular(40),
          ),
          child: Icon(
            Icons.arrow_forward_rounded,
            color: Colors.white,
            size: 15,
          ),
        ),
      ],
    );
  }
}

// ─────────────────────────────────────────────────────────────────────────────
// NezSectionChip
// ─────────────────────────────────────────────────────────────────────────────

/// Yellow pill badge label — placed above the page heading.
/// Example: `NezSectionChip(label: 'STEP 1 OF 2')`.
class NezSectionChip extends StatelessWidget {
  const NezSectionChip({super.key, required this.label});
  final String label;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: EdgeInsets.symmetric(horizontal: 14, vertical: 6),
      decoration: BoxDecoration(
        color: context.colors.yellow,
        borderRadius: BorderRadius.circular(40),
        border: Border.all(color: context.colors.strokeInk, width: 1.5),
      ),
      child: Text(label, style: NezTextStyle.chipLabel(color: const Color(0xFF1A1A2E))),
    );
  }
}

// ─────────────────────────────────────────────────────────────────────────────
// NezBoldInput
// ─────────────────────────────────────────────────────────────────────────────

/// Styled text field: floating label above, rounded container with lavender
/// border + glow on focus. Supports optional password obscure toggle.
class NezBoldInput extends StatefulWidget {
  const NezBoldInput({
    super.key,
    required this.label,
    required this.hint,
    this.controller,
    this.keyboardType,
    this.textInputAction,
    this.autofillHints,
    this.obscureText = false,
  });

  final String label;
  final String hint;
  final TextEditingController? controller;
  final TextInputType? keyboardType;
  final TextInputAction? textInputAction;
  final Iterable<String>? autofillHints;
  final bool obscureText;

  @override
  State<NezBoldInput> createState() => _NezBoldInputState();
}

class _NezBoldInputState extends State<NezBoldInput> {
  late bool _obscured;
  bool _isFocused = false;

  @override
  void initState() {
    super.initState();
    _obscured = widget.obscureText;
  }

  @override
  Widget build(BuildContext context) {
    final borderColor = _isFocused ? context.colors.lavender : context.colors.strokeLight;
    final borderWidth = _isFocused ? 2.0 : 1.5;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(widget.label.toUpperCase(), style: NezTextStyle.fieldLabel()),
        SizedBox(height: 8),
        Focus(
          onFocusChange: (f) => setState(() => _isFocused = f),
          child: AnimatedContainer(
            duration: const Duration(milliseconds: 180),
            decoration: BoxDecoration(
              color: context.colors.card,
              borderRadius: BorderRadius.circular(16),
              border: Border.all(color: borderColor, width: borderWidth),
              boxShadow: _isFocused
                  ? [
                      BoxShadow(
                        color: context.colors.lavenderGlow,
                        blurRadius: 12,
                        offset: Offset(0, 4),
                      ),
                    ]
                  : [],
            ),
            child: TextFormField(
              controller: widget.controller,
              obscureText: _obscured,
              keyboardType: widget.keyboardType,
              textInputAction: widget.textInputAction,
              autofillHints: widget.autofillHints,
              style: NezTextStyle.body(),
              cursorColor: context.colors.lavender,
              decoration: InputDecoration(
                hintText: widget.hint,
                hintStyle: NezTextStyle.hint(),
                contentPadding: EdgeInsets.symmetric(
                  horizontal: 18,
                  vertical: 16,
                ),
                border: InputBorder.none,
                enabledBorder: InputBorder.none,
                focusedBorder: InputBorder.none,
                suffixIcon: widget.obscureText
                    ? IconButton(
                        onPressed: () => setState(() => _obscured = !_obscured),
                        icon: Icon(
                          _obscured
                              ? Icons.visibility_off_outlined
                              : Icons.visibility_outlined,
                          color: context.colors.muted,
                          size: 20,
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

// ─────────────────────────────────────────────────────────────────────────────
// NezPrimaryButton
// ─────────────────────────────────────────────────────────────────────────────

/// Full-width coral pill button with loading spinner + press-scale animation.
/// Set [onPressed] to null to show disabled state automatically.
class NezPrimaryButton extends StatefulWidget {
  const NezPrimaryButton({
    super.key,
    required this.label,
    required this.onPressed,
    this.isLoading = false,
    this.height = 60,
  });

  final String label;
  final VoidCallback? onPressed;
  final bool isLoading;
  final double height;

  @override
  State<NezPrimaryButton> createState() => _NezPrimaryButtonState();
}

class _NezPrimaryButtonState extends State<NezPrimaryButton> {
  bool _pressed = false;

  @override
  Widget build(BuildContext context) {
    final enabled = widget.onPressed != null && !widget.isLoading;
    return GestureDetector(
      onTapDown: enabled ? (_) => setState(() => _pressed = true) : null,
      onTapUp: enabled
          ? (_) {
              setState(() => _pressed = false);
              widget.onPressed?.call();
            }
          : null,
      onTapCancel: () => setState(() => _pressed = false),
      child: AnimatedScale(
        scale: _pressed ? 0.97 : 1.0,
        duration: const Duration(milliseconds: 120),
        child: Container(
          width: double.infinity,
          height: widget.height,
          decoration: BoxDecoration(
            color: enabled
                ? context.colors.coral
                : context.colors.coral.withValues(alpha: 0.45),
            borderRadius: BorderRadius.circular(40),
            border: Border.all(color: context.colors.strokeInk, width: 1.5),
            boxShadow: enabled
                ? [
                    BoxShadow(
                      color: context.colors.coralGlow,
                      blurRadius: 18,
                      offset: Offset(0, 6),
                    ),
                  ]
                : [],
          ),
          child: Center(
            child: widget.isLoading
                ? SizedBox(
                    width: 22,
                    height: 22,
                    child: CircularProgressIndicator(
                      strokeWidth: 2.5,
                      color: Colors.white,
                    ),
                  )
                : Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Text(widget.label, style: NezTextStyle.button()),
                      SizedBox(width: 10),
                      Icon(
                        Icons.arrow_forward_rounded,
                        color: Colors.white,
                        size: 18,
                      ),
                    ],
                  ),
          ),
        ),
      ),
    );
  }
}

// ─────────────────────────────────────────────────────────────────────────────
// NezOutlineButton
// ─────────────────────────────────────────────────────────────────────────────

/// Outlined secondary/back button — light canvas surface, lavender-tinted border.
class NezOutlineButton extends StatefulWidget {
  const NezOutlineButton({
    super.key,
    required this.label,
    required this.onPressed,
    this.height = 58,
  });

  final String label;
  final VoidCallback? onPressed;
  final double height;

  @override
  State<NezOutlineButton> createState() => _NezOutlineButtonState();
}

class _NezOutlineButtonState extends State<NezOutlineButton> {
  bool _pressed = false;

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTapDown: (_) => setState(() => _pressed = true),
      onTapUp: (_) {
        setState(() => _pressed = false);
        widget.onPressed?.call();
      },
      onTapCancel: () => setState(() => _pressed = false),
      child: AnimatedScale(
        scale: _pressed ? 0.97 : 1.0,
        duration: const Duration(milliseconds: 120),
        child: Container(
          height: widget.height,
          padding: EdgeInsets.symmetric(horizontal: 22),
          decoration: BoxDecoration(
            color: context.colors.card,
            borderRadius: BorderRadius.circular(40),
            border: Border.all(color: context.colors.strokeLight, width: 1.8),
          ),
          child: Center(
            child: Text(
              widget.label,
              style: NezTextStyle.button(color: context.colors.muted, fontSize: 16),
            ),
          ),
        ),
      ),
    );
  }
}

// ─────────────────────────────────────────────────────────────────────────────
// NezDivider
// ─────────────────────────────────────────────────────────────────────────────

/// Horizontal rule with a centred italic text label.
/// Example: `NezDivider(label: 'or continue with')`.
class NezDivider extends StatelessWidget {
  const NezDivider({super.key, required this.label, this.italic = false});
  final String label;
  final bool italic;

  @override
  Widget build(BuildContext context) {
    final line = Container(height: 1.5, color: context.colors.strokeLight);
    return Row(
      children: [
        Expanded(child: line),
        Padding(
          padding: EdgeInsets.symmetric(horizontal: 14),
          child: Text(label, style: NezTextStyle.bodySmall(italic: italic)),
        ),
        Expanded(child: line),
      ],
    );
  }
}

// ─────────────────────────────────────────────────────────────────────────────
// NezSocialButton
// ─────────────────────────────────────────────────────────────────────────────

/// Pill-shaped social login button with icon + label (e.g. Google, Apple).
class NezSocialButton extends StatefulWidget {
  const NezSocialButton({
    super.key,
    required this.label,
    required this.icon,
    required this.onTap,
  });

  final String label;
  final Widget icon;
  final VoidCallback? onTap;

  @override
  State<NezSocialButton> createState() => _NezSocialButtonState();
}

class _NezSocialButtonState extends State<NezSocialButton> {
  bool _pressed = false;

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTapDown: (_) => setState(() => _pressed = true),
      onTapUp: (_) {
        setState(() => _pressed = false);
        widget.onTap?.call();
      },
      onTapCancel: () => setState(() => _pressed = false),
      child: AnimatedScale(
        scale: _pressed ? 0.95 : 1.0,
        duration: const Duration(milliseconds: 120),
        child: Container(
          height: 56,
          padding: EdgeInsets.symmetric(horizontal: 24),
          decoration: BoxDecoration(
            color: context.colors.card,
            borderRadius: BorderRadius.circular(40),
            border: Border.all(color: context.colors.strokeLight, width: 1.5),
            boxShadow: [
              BoxShadow(
                color: Colors.black.withValues(alpha: 0.05),
                blurRadius: 8,
                offset: Offset(0, 3),
              ),
            ],
          ),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              widget.icon,
              SizedBox(width: 8),
              Text(widget.label, style: NezTextStyle.socialButton(color: context.colors.ink)),
            ],
          ),
        ),
      ),
    );
  }
}

// ─────────────────────────────────────────────────────────────────────────────
// NezCategoryChip
// ─────────────────────────────────────────────────────────────────────────────

/// Emoji-tagged topic chip for the preferences screen.
/// Fills lavender + shows a check icon when selected.
class NezCategoryChip extends StatefulWidget {
  const NezCategoryChip({
    super.key,
    required this.label,
    required this.emoji,
    required this.isSelected,
    required this.onTap,
  });

  final String label;
  final String emoji;
  final bool isSelected;
  final VoidCallback onTap;

  @override
  State<NezCategoryChip> createState() => _NezCategoryChipState();
}

class _NezCategoryChipState extends State<NezCategoryChip> {
  bool _pressed = false;

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTapDown: (_) => setState(() => _pressed = true),
      onTapUp: (_) {
        setState(() => _pressed = false);
        widget.onTap();
      },
      onTapCancel: () => setState(() => _pressed = false),
      child: AnimatedScale(
        scale: _pressed ? 0.95 : 1.0,
        duration: const Duration(milliseconds: 120),
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 180),
          padding: EdgeInsets.symmetric(horizontal: 16, vertical: 10),
          decoration: BoxDecoration(
            color: widget.isSelected ? context.colors.lavender : context.colors.card,
            borderRadius: BorderRadius.circular(40),
            border: Border.all(
              color: widget.isSelected
                  ? context.colors.lavender
                  : context.colors.strokeLight,
              width: 1.8,
            ),
            boxShadow: widget.isSelected
                ? [
                    BoxShadow(
                      color: context.colors.lavenderGlow,
                      blurRadius: 10,
                      offset: Offset(0, 4),
                    ),
                  ]
                : [
                    BoxShadow(
                      color: Colors.black.withValues(alpha: 0.04),
                      blurRadius: 6,
                      offset: Offset(0, 2),
                    ),
                  ],
          ),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(widget.emoji, style: NezTextStyle.bodySmall(fontSize: 15)),
              SizedBox(width: 6),
              Text(
                widget.label,
                style: NezTextStyle.categoryChip(
                  color: widget.isSelected ? Colors.white : context.colors.ink,
                ),
              ),
              if (widget.isSelected) ...[
                SizedBox(width: 6),
                Icon(Icons.check_rounded, size: 14, color: Colors.white),
              ],
            ],
          ),
        ),
      ),
    );
  }
}

// ─────────────────────────────────────────────────────────────────────────────
// NezOptionTile
// ─────────────────────────────────────────────────────────────────────────────

/// Radio-style selection tile — used in preferences2 screen
/// for goal and field-of-interest options.
class NezOptionTile extends StatefulWidget {
  const NezOptionTile({
    super.key,
    required this.label,
    required this.isSelected,
    required this.onTap,
  });

  final String label;
  final bool isSelected;
  final VoidCallback onTap;

  @override
  State<NezOptionTile> createState() => _NezOptionTileState();
}

class _NezOptionTileState extends State<NezOptionTile> {
  bool _pressed = false;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: EdgeInsets.only(bottom: 10),
      child: GestureDetector(
        onTapDown: (_) => setState(() => _pressed = true),
        onTapUp: (_) {
          setState(() => _pressed = false);
          widget.onTap();
        },
        onTapCancel: () => setState(() => _pressed = false),
        child: AnimatedScale(
          scale: _pressed ? 0.98 : 1.0,
          duration: const Duration(milliseconds: 100),
          child: AnimatedContainer(
            duration: const Duration(milliseconds: 180),
            width: double.infinity,
            padding: EdgeInsets.symmetric(horizontal: 18, vertical: 14),
            decoration: BoxDecoration(
              color: widget.isSelected
                  ? context.colors.lavender.withValues(alpha: 0.10)
                  : context.colors.card,
              borderRadius: BorderRadius.circular(16),
              border: Border.all(
                color: widget.isSelected
                    ? context.colors.lavender
                    : context.colors.strokeLight,
                width: widget.isSelected ? 2.0 : 1.5,
              ),
              boxShadow: widget.isSelected
                  ? [
                      BoxShadow(
                        color: context.colors.lavenderGlow,
                        blurRadius: 10,
                        offset: Offset(0, 4),
                      ),
                    ]
                  : [
                      BoxShadow(
                        color: Colors.black.withValues(alpha: 0.03),
                        blurRadius: 6,
                        offset: Offset(0, 2),
                      ),
                    ],
            ),
            child: Row(
              children: [
                // Radio indicator
                AnimatedContainer(
                  duration: const Duration(milliseconds: 180),
                  width: 22,
                  height: 22,
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    color: widget.isSelected
                        ? context.colors.lavender
                        : Colors.transparent,
                    border: Border.all(
                      color: widget.isSelected
                          ? context.colors.lavender
                          : context.colors.strokeLight,
                      width: 2,
                    ),
                  ),
                  child: widget.isSelected
                      ? Icon(
                          Icons.check_rounded,
                          size: 13,
                          color: Colors.white,
                        )
                      : null,
                ),
                SizedBox(width: 14),
                Expanded(
                  child: Text(
                    widget.label,
                    style: NezTextStyle.optionTile(
                      color: widget.isSelected
                          ? context.colors.lavenderDark
                          : context.colors.ink,
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

// ─────────────────────────────────────────────────────────────────────────────
// NezQuestionLabel
// ─────────────────────────────────────────────────────────────────────────────

/// Numbered question row — lavender badge with number + question text beside it.
/// Example: `NezQuestionLabel(number: '01', text: 'What are you aiming for?')`.
class NezQuestionLabel extends StatelessWidget {
  const NezQuestionLabel({super.key, required this.number, required this.text});

  final String number;
  final String text;

  @override
  Widget build(BuildContext context) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Container(
          width: 30,
          height: 30,
          decoration: BoxDecoration(
            color: context.colors.lavender,
            borderRadius: BorderRadius.circular(10),
          ),
          child: Center(
            child: Text(
              number,
              style: NezTextStyle.chipLabel(color: Colors.white, fontSize: 12),
            ),
          ),
        ),
        SizedBox(width: 12),
        Expanded(
          child: Padding(
            padding: EdgeInsets.only(top: 5),
            child: Text(text, style: NezTextStyle.questionLabel(color: context.colors.ink)),
          ),
        ),
      ],
    );
  }
}

// ─────────────────────────────────────────────────────────────────────────────
// NezDecorCircle
// ─────────────────────────────────────────────────────────────────────────────

/// Simple filled circle used as hero panel background decoration.
class NezDecorCircle extends StatelessWidget {
  const NezDecorCircle({super.key, required this.size, required this.color});
  final double size;
  final Color color;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: size,
      height: size,
      decoration: BoxDecoration(shape: BoxShape.circle, color: color),
    );
  }
}

// ─────────────────────────────────────────────────────────────────────────────
// NezErrorBlock
// ─────────────────────────────────────────────────────────────────────────────

/// Tinted banner for error messages (coral) or info messages (lavender).
enum NezBlockType { error, info }

class NezErrorBlock extends StatelessWidget {
  const NezErrorBlock({
    super.key,
    required this.message,
    this.type = NezBlockType.error,
  });

  final String message;
  final NezBlockType type;

  @override
  Widget build(BuildContext context) {
    final bg = type == NezBlockType.error
        ? context.colors.coral.withValues(alpha: 0.10)
        : context.colors.lavender.withValues(alpha: 0.12);
    final border = type == NezBlockType.error
        ? context.colors.coral.withValues(alpha: 0.55)
        : context.colors.lavender.withValues(alpha: 0.50);
    final textColor = type == NezBlockType.error
        ? context.colors.coralDark
        : context.colors.lavenderDark;

    return Container(
      width: double.infinity,
      margin: EdgeInsets.only(bottom: 18),
      padding: EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: bg,
        borderRadius: BorderRadius.circular(18),
        border: Border.all(color: border, width: 2),
      ),
      child: Text(message, style: NezTextStyle.errorText(color: textColor)),
    );
  }
}

// ─────────────────────────────────────────────────────────────────────────────
// NezTermsRow
// ─────────────────────────────────────────────────────────────────────────────

/// Animated checkbox with "I agree to Terms of Service and Privacy Policy" text.
/// The checkbox fills lavender with a check when [agreed] is true.
class NezTermsRow extends StatelessWidget {
  const NezTermsRow({super.key, required this.agreed, required this.onToggle});

  final bool agreed;
  final VoidCallback onToggle;

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onToggle,
      behavior: HitTestBehavior.opaque,
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          AnimatedContainer(
            duration: const Duration(milliseconds: 180),
            width: 26,
            height: 26,
            margin: EdgeInsets.only(top: 1),
            decoration: BoxDecoration(
              color: agreed ? context.colors.lavender : context.colors.card,
              borderRadius: BorderRadius.circular(8),
              border: Border.all(
                color: agreed ? context.colors.lavender : context.colors.strokeLight,
                width: 2,
              ),
              boxShadow: agreed
                  ? [
                      BoxShadow(
                        color: context.colors.lavenderGlow,
                        blurRadius: 8,
                        offset: Offset(0, 3),
                      ),
                    ]
                  : [],
            ),
            child: agreed
                ? Icon(Icons.check_rounded, size: 16, color: Colors.white)
                : null,
          ),
          SizedBox(width: 12),
          Expanded(
            child: RichText(
              text: TextSpan(
                style: NezTextStyle.bodySmall(),
                children: [
                  TextSpan(text: 'I agree to the '),
                  TextSpan(
                    text: 'Terms of Service',
                    style: NezTextStyle.link(),
                    recognizer: TapGestureRecognizer()..onTap = () {
                      context.push('/terms-of-service');
                    },
                  ),
                  TextSpan(text: ' and '),
                  TextSpan(
                    text: 'Privacy Policy', 
                    style: NezTextStyle.link(),
                    recognizer: TapGestureRecognizer()..onTap = () {
                      context.push('/privacy-policy');
                    },
                  ),
                  TextSpan(text: '.'),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}

// ─────────────────────────────────────────────────────────────────────────────
// NezPromptCard
// ─────────────────────────────────────────────────────────────────────────────

/// Tappable yellow-bordered card for bottom signup/login cross-links.
/// Example: "New to Nez? Create account →" / "Already on Nez? Login →"
class NezPromptCard extends StatefulWidget {
  const NezPromptCard({
    super.key,
    required this.prefix,
    required this.action,
    required this.onTap,
    this.prefixStyle,
  });

  final String prefix;
  final TextStyle? prefixStyle;
  final String action;
  final VoidCallback onTap;

  @override
  State<NezPromptCard> createState() => _NezPromptCardState();
}

class _NezPromptCardState extends State<NezPromptCard> {
  bool _pressed = false;

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTapDown: (_) => setState(() => _pressed = true),
      onTapUp: (_) {
        setState(() => _pressed = false);
        widget.onTap();
      },
      onTapCancel: () => setState(() => _pressed = false),
      child: AnimatedScale(
        scale: _pressed ? 0.98 : 1.0,
        duration: const Duration(milliseconds: 120),
        child: Container(
          width: double.infinity,
          padding: EdgeInsets.symmetric(horizontal: 20, vertical: 18),
          decoration: BoxDecoration(
            color: context.colors.yellowMuted,
            borderRadius: BorderRadius.circular(20),
            border: Border.all(color: context.colors.yellow, width: 2),
          ),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Text(
                widget.prefix,
                style: widget.prefixStyle ?? NezTextStyle.body(fontSize: 15),
              ),
              Text(
                '${widget.action} →',
                style: NezTextStyle.button(
                  color: context.colors.ink,
                  fontSize: 15,
                ).copyWith(decoration: TextDecoration.underline),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

/// Displays a styled Nez modal popup for features that are coming soon.
void showNezComingSoonDialog(
  BuildContext context, {
  required String title,
  required String message,
  IconData icon = Icons.apple_rounded,
}) {
  showDialog<void>(
    context: context,
    builder: (ctx) => Dialog(
      backgroundColor: context.colors.canvas,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(28),
        side: BorderSide(color: context.colors.strokeInk, width: 2),
      ),
      insetPadding: EdgeInsets.symmetric(horizontal: 32, vertical: 40),
      child: Padding(
        padding: EdgeInsets.fromLTRB(24, 28, 24, 24),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Container(
              width: 60,
              height: 60,
              decoration: BoxDecoration(
                color: context.colors.yellow,
                shape: BoxShape.circle,
                border: Border.all(color: context.colors.strokeInk, width: 2),
              ),
              child: Icon(icon, size: 30, color: context.colors.ink),
            ),
            SizedBox(height: 18),
            Text(
              title,
              style: NezTextStyle.displayLarge(fontSize: 22),
              textAlign: TextAlign.center,
            ),
            SizedBox(height: 10),
            Text(
              message,
              style: NezTextStyle.subtitle(fontSize: 14),
              textAlign: TextAlign.center,
            ),
            SizedBox(height: 24),
            NezPrimaryButton(
              label: 'GOT IT',
              onPressed: () => Navigator.of(ctx).pop(),
            ),
          ],
        ),
      ),
    ),
  );
}
