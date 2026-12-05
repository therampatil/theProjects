import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../core/theme/nez_colors.dart';
import '../../../core/theme/nez_typography.dart';
import '../../../shared/widgets/nez_button.dart';
import '../../../shared/widgets/nez_logo.dart';
import '../data/auth_provider.dart';

class VerifyEmailScreen extends ConsumerStatefulWidget {
  const VerifyEmailScreen({super.key});

  @override
  ConsumerState<VerifyEmailScreen> createState() => _VerifyEmailScreenState();
}

class _VerifyEmailScreenState extends ConsumerState<VerifyEmailScreen>
    with SingleTickerProviderStateMixin {
  late final AnimationController _animCtrl;
  late final Animation<double> _fadeAnim;



  bool _isSendingAgain = false;
  bool _resentSuccess = false;
  String? _resendError;

  bool _isChecking = false;

  @override
  void initState() {
    super.initState();
    _animCtrl = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 600),
    );
    _fadeAnim = CurvedAnimation(parent: _animCtrl, curve: Curves.easeOut);
    _animCtrl.forward();
  }

  @override
  void dispose() {
    _animCtrl.dispose();
    super.dispose();
  }

  String get _email =>
      ref.read(authProvider).pendingVerificationEmail ?? 'your email';

  // ── Resend verification email ──────────────────────────────────────────────

  Future<void> _resend() async {
    setState(() {
      _isSendingAgain = true;
      _resentSuccess = false;
      _resendError = null;
    });

    await ref.read(authProvider.notifier).resendVerification();
    final error = ref.read(authProvider).errorMessage;

    if (!mounted) return;
    setState(() {
      _isSendingAgain = false;
      if (error == null) {
        _resentSuccess = true;
      } else {
        _resendError = error;
      }
    });

    if (error == null) {
      Future.delayed(const Duration(seconds: 4), () {
        if (mounted) setState(() => _resentSuccess = false);
      });
    }
  }

  // ── Verify OTP ─────────────────────────────────────────────────────────────

  Future<void> _checkStatus() async {
    setState(() => _isChecking = true);

    final password = ref.read(authProvider).pendingVerificationPassword;
    if (password == null) {
      ref.read(authProvider.notifier).clearPendingVerification();
      if (mounted) context.go('/login');
      return;
    }

    await ref.read(authProvider.notifier).login(email: _email, password: password);

    if (!mounted) return;
    setState(() => _isChecking = false);
  }

  // ── Navigate back to login ─────────────────────────────────────────────────

  void _goBack() {
    ref.read(authProvider.notifier).clearPendingVerification();
    context.go('/login');
  }

  @override
  Widget build(BuildContext context) {
    final authState = ref.watch(authProvider);

    return Scaffold(
      backgroundColor: context.colors.canvas,
      body: SafeArea(
        child: FadeTransition(
          opacity: _fadeAnim,
          child: SingleChildScrollView(
            padding: EdgeInsets.symmetric(horizontal: 24, vertical: 32),
            child: Center(
              child: ConstrainedBox(
                constraints: BoxConstraints(maxWidth: 420),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    // ── Logo ─────────────────────────────────────────────
                    Center(child: NezLogo(height: 52)),

                    SizedBox(height: 40),

                    // ── Envelope icon ─────────────────────────────────────
                    Center(
                      child: Container(
                        width: 86,
                        height: 86,
                        decoration: BoxDecoration(
                          color: context.colors.card,
                          borderRadius: BorderRadius.circular(24),
                          border: Border.all(
                            color: context.colors.strokeLight,
                            width: 1.5,
                          ),
                          boxShadow: [
                            BoxShadow(
                              color: context.colors.ink.withValues(alpha: 0.08),
                              blurRadius: 0,
                              offset: Offset(5, 5),
                            ),
                          ],
                        ),
                        child: Center(
                          child: Icon(
                            Icons.mark_email_unread_outlined,
                            size: 38,
                            color: context.colors.ink,
                          ),
                        ),
                      ),
                    ),

                    SizedBox(height: 32),

                    // ── Eyebrow + heading ─────────────────────────────────
                    Text(
                      'VERIFICATION',
                      style: NezTextStyle.eyebrow(
                        color: context.colors.muted,
                        fontSize: 10,
                      ),
                    ),
                    SizedBox(height: 6),
                    Text(
                      'Check your\ninbox',
                      style: NezTextStyle.displayLarge(fontSize: 36)
                          .copyWith(height: 1.1),
                    ),

                    SizedBox(height: 14),

                    // ── Body copy ─────────────────────────────────────────
                    RichText(
                      text: TextSpan(
                        style: NezTextStyle.subtitle(fontSize: 14)
                            .copyWith(height: 1.65),
                        children: [
                          TextSpan(
                            text: 'We sent a verification link and code to\n',
                          ),
                          TextSpan(
                            text: _email,
                            style: NezTextStyle.body(fontSize: 14).copyWith(
                              color: context.colors.ink,
                              fontWeight: FontWeight.w700,
                            ),
                          ),
                          TextSpan(
                            text:
                                '\n\nClick the link in that email to activate your account. Once done, tap the button below.',
                          ),
                        ],
                      ),
                    ),

                    SizedBox(height: 36),

                    // ── CTA ───────────────────────────────────────────────
                    NezButton(
                      label: "I've Verified My Email",
                      isLoading: _isChecking,
                      onPressed: _isChecking ? null : _checkStatus,
                    ),

                    if (authState.errorMessage != null) ...[
                      SizedBox(height: 12),
                      Row(
                        children: [
                          Icon(
                            Icons.error_outline_rounded,
                            size: 15,
                            color: context.colors.error,
                          ),
                          SizedBox(width: 6),
                          Expanded(
                            child: Text(
                              authState.errorMessage!,
                              style: NezTextStyle.subtitle(fontSize: 13)
                                  .copyWith(color: context.colors.error),
                            ),
                          ),
                        ],
                      ),
                    ],

                    SizedBox(height: 28),

                    // ── Divider ───────────────────────────────────────────
                    Container(
                      height: 1,
                      color: context.colors.strokeLight,
                    ),

                    SizedBox(height: 24),

                    // ── Resend section ────────────────────────────────────
                    Text(
                      "Didn't receive it?",
                      style: NezTextStyle.body(fontSize: 15),
                    ),

                    SizedBox(height: 6),

                    Text(
                      "Check your spam folder first. If it's not there, "
                      'tap below to resend.',
                      style: NezTextStyle.subtitle(fontSize: 13)
                          .copyWith(height: 1.5),
                    ),

                    SizedBox(height: 14),

                    // ── Resend button ─────────────────────────────────────
                    SizedBox(
                      width: double.infinity,
                      child: _isSendingAgain
                          ? Center(
                              child: SizedBox(
                                width: 22,
                                height: 22,
                                child: CircularProgressIndicator(
                                  strokeWidth: 2.5,
                                  color: context.colors.ink,
                                ),
                              ),
                            )
                          : GestureDetector(
                              onTap: _resend,
                              child: Container(
                                padding: EdgeInsets.symmetric(
                                  vertical: 15,
                                ),
                                decoration: BoxDecoration(
                                  color: context.colors.card,
                                  border: Border.all(
                                    color: context.colors.strokeLight,
                                    width: 1.5,
                                  ),
                                  borderRadius: BorderRadius.circular(16),
                                  boxShadow: [
                                    BoxShadow(
                                      color: context.colors.ink
                                          .withValues(alpha: 0.06),
                                      blurRadius: 0,
                                      offset: Offset(4, 4),
                                    ),
                                  ],
                                ),
                                child: Center(
                                  child: Text(
                                    'Resend code',
                                    style: NezTextStyle.body(fontSize: 14),
                                  ),
                                ),
                              ),
                            ),
                    ),

                    // ── Resend feedback ───────────────────────────────────
                    if (_resentSuccess) ...[
                      SizedBox(height: 12),
                      Container(
                        padding: EdgeInsets.symmetric(
                          horizontal: 14,
                          vertical: 10,
                        ),
                        decoration: BoxDecoration(
                          color: context.colors.success.withValues(alpha: 0.08),
                          borderRadius: BorderRadius.circular(12),
                          border: Border.all(
                            color: context.colors.success.withValues(alpha: 0.3),
                            width: 1.5,
                          ),
                        ),
                        child: Row(
                          children: [
                            Icon(
                              Icons.check_circle_outline_rounded,
                              size: 16,
                              color: context.colors.success,
                            ),
                            SizedBox(width: 8),
                            Text(
                              'Code sent!',
                              style: NezTextStyle.subtitle(fontSize: 13)
                                  .copyWith(color: context.colors.success),
                            ),
                          ],
                        ),
                      ),
                    ],

                    if (_resendError != null) ...[
                      SizedBox(height: 10),
                      Text(
                        _resendError!,
                        style: NezTextStyle.subtitle(fontSize: 13)
                            .copyWith(color: context.colors.error),
                      ),
                    ],

                    SizedBox(height: 32),

                    // ── Wrong email? go back ──────────────────────────────
                    Center(
                      child: GestureDetector(
                        onTap: _goBack,
                        child: Text(
                          'Wrong email? Go back',
                          style: NezTextStyle.subtitle(fontSize: 13).copyWith(
                            decoration: TextDecoration.underline,
                            decorationColor: context.colors.muted,
                          ),
                        ),
                      ),
                    ),

                    SizedBox(height: 20),
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
