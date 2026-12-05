import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../core/theme/nez_colors.dart';
import '../../../core/theme/nez_typography.dart';
import '../../../shared/widgets/nez_ui.dart';
import '../data/auth_provider.dart';

class LoginScreen extends ConsumerStatefulWidget {
  const LoginScreen({super.key});

  @override
  ConsumerState<LoginScreen> createState() => _LoginScreenState();
}

class _LoginScreenState extends ConsumerState<LoginScreen>
    with SingleTickerProviderStateMixin {
  late final AnimationController _animCtrl;
  late final Animation<double> _fadeAnim;
  late final Animation<Offset> _slideAnim;

  final _emailCtrl = TextEditingController();
  final _passwordCtrl = TextEditingController();

  @override
  void initState() {
    super.initState();
    _animCtrl = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 900),
    );
    _fadeAnim = CurvedAnimation(parent: _animCtrl, curve: Curves.easeOutCubic);
    _slideAnim = Tween<Offset>(
      begin: Offset(0, 0.06),
      end: Offset.zero,
    ).animate(CurvedAnimation(parent: _animCtrl, curve: Curves.easeOutCubic));
    _animCtrl.forward();
  }

  @override
  void dispose() {
    _animCtrl.dispose();
    _emailCtrl.dispose();
    _passwordCtrl.dispose();
    super.dispose();
  }

  Future<void> _onLogin() async {
    final email = _emailCtrl.text.trim();
    final password = _passwordCtrl.text;
    if (email.isEmpty || password.isEmpty) return;

    ref.read(authProvider.notifier).clearError();
    await ref.read(authProvider.notifier).login(email: email, password: password);

    if (!mounted) return;
    
    final auth = ref.read(authProvider);
    if (auth.isAuthenticated) {
      context.go('/home');
    }
  }

  void _showForgotPasswordDialog() {
    final resetEmailCtrl = TextEditingController(text: _emailCtrl.text.trim());
    String? dialogError;
    bool isSubmitting = false;

    showDialog<void>(
      context: context,
      builder: (ctx) => StatefulBuilder(
        builder: (ctx, setDialogState) => Dialog(
          backgroundColor: context.colors.canvas,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(28),
            side: BorderSide(color: context.colors.strokeInk, width: 2),
          ),
          insetPadding: EdgeInsets.symmetric(horizontal: 28, vertical: 40),
          child: Padding(
            padding: EdgeInsets.fromLTRB(24, 28, 24, 24),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Reset Password',
                  style: NezTextStyle.displayLarge(fontSize: 22, color: context.colors.ink),
                ),
                SizedBox(height: 6),
                Text(
                  'Enter your email address and we will send you a link to reset your password.',
                  style: NezTextStyle.subtitle(fontSize: 14, color: context.colors.muted),
                ),
                SizedBox(height: 20),
                if (dialogError != null) ...[
                  NezErrorBlock(message: dialogError!),
                  SizedBox(height: 14),
                ],
                NezBoldInput(
                  label: 'Email Address',
                  hint: 'you@email.com',
                  controller: resetEmailCtrl,
                  keyboardType: TextInputType.emailAddress,
                  textInputAction: TextInputAction.done,
                ),
                SizedBox(height: 24),
                NezPrimaryButton(
                  label: 'SEND RESET LINK',
                  isLoading: isSubmitting,
                  onPressed: isSubmitting
                      ? null
                      : () async {
                          final targetEmail = resetEmailCtrl.text.trim();
                          if (targetEmail.isEmpty) {
                            setDialogState(() => dialogError = 'Please enter your email address.');
                            return;
                          }
                          setDialogState(() {
                            isSubmitting = true;
                            dialogError = null;
                          });

                          final canvasColor = context.colors.canvas;
                          final inkColor = context.colors.ink;
                          final err = await ref
                              .read(authProvider.notifier)
                              .sendPasswordResetEmail(email: targetEmail);

                          if (!ctx.mounted) return;

                          if (err != null) {
                            setDialogState(() {
                              isSubmitting = false;
                              dialogError = err;
                            });
                          } else {
                            Navigator.of(ctx).pop();
                            if (!mounted) return;
                            ScaffoldMessenger.of(context).showSnackBar(
                              SnackBar(
                                content: Text(
                                  'Password reset link sent to $targetEmail',
                                  style: NezTextStyle.bodySmall(color: canvasColor),
                                ),
                                backgroundColor: inkColor,
                                behavior: SnackBarBehavior.floating,
                                shape: RoundedRectangleBorder(
                                  borderRadius: BorderRadius.circular(20),
                                ),
                                duration: const Duration(seconds: 4),
                              ),
                            );
                          }
                        },
                ),
                SizedBox(height: 10),
                NezOutlineButton(
                  label: 'CANCEL',
                  onPressed: () => Navigator.of(ctx).pop(),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: context.colors.canvas,
      body: FadeTransition(
        opacity: _fadeAnim,
        child: SlideTransition(
          position: _slideAnim,
          child: SafeArea(
            child: LayoutBuilder(
              builder: (context, constraints) {
                return SingleChildScrollView(
                  physics: BouncingScrollPhysics(),
                  child: ConstrainedBox(
                    constraints: BoxConstraints(
                      minHeight: constraints.maxHeight,
                    ),
                    child: Center(
                      child: ConstrainedBox(
                        constraints: BoxConstraints(maxWidth: 430),
                        child: Column(
                          children: [
                            // ── Form ─────────────────────────────────────
                            Container(
                              width: double.infinity,
                              color: context.colors.canvas,
                              padding: EdgeInsets.fromLTRB(
                                24,
                                28,
                                24,
                                36,
                              ),
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  NezSectionChip(label: 'LOG IN'),
                                  SizedBox(height: 10),
                                  Text(
                                    'Welcome back to\nNez.',
                                    style: NezTextStyle.displayLarge(),
                                  ),
                                  SizedBox(height: 6),
                                  Text(
                                    'Glad to see you again.',
                                    style: NezTextStyle.subtitle(),
                                  ),
                                  SizedBox(height: 26),
                                  _feedbackBlock(),
                                  NezBoldInput(
                                    label: 'Email',
                                    hint: 'you@email.com',
                                    controller: _emailCtrl,
                                    keyboardType: TextInputType.emailAddress,
                                    textInputAction: TextInputAction.next,
                                    autofillHints: [AutofillHints.email],
                                  ),
                                  SizedBox(height: 16),
                                  NezBoldInput(
                                    label: 'Password',
                                    hint: '••••••••',
                                    controller: _passwordCtrl,
                                    obscureText: true,
                                    textInputAction: TextInputAction.done,
                                  ),
                                  SizedBox(height: 10),
                                  Align(
                                    alignment: Alignment.centerRight,
                                    child: GestureDetector(
                                      onTap: _showForgotPasswordDialog,
                                      child: Text(
                                        'Forgot password?',
                                        style: NezTextStyle.bodySmall(
                                          color: context.colors.ink,
                                        ).copyWith(
                                          fontWeight: FontWeight.w700,
                                          decoration: TextDecoration.underline,
                                        ),
                                      ),
                                    ),
                                  ),
                                  SizedBox(height: 20),
                                  Builder(
                                    builder: (context) {
                                      final isLoading = ref.watch(
                                        authProvider.select((s) => s.isLoading),
                                      );
                                      return NezPrimaryButton(
                                        label: 'CONTINUE',
                                        isLoading: isLoading,
                                        onPressed: isLoading ? null : _onLogin,
                                      );
                                    },
                                  ),
                                  SizedBox(height: 24),
                                  NezDivider(label: 'or continue with'),
                                  SizedBox(height: 20),
                                  _SocialRow(),
                                  SizedBox(height: 24),
                                  NezPromptCard(
                                    prefix: "Don't have an account? ",
                                    action: 'Sign up',
                                    onTap: () => context.go('/signup'),
                                  ),
                                ],
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                  ),
                );
              },
            ),
          ),
        ),
      ),
    );
  }

  Widget _feedbackBlock() {
    final error = ref.watch(authProvider.select((s) => s.errorMessage));
    if (error == null) return SizedBox.shrink();
    return NezErrorBlock(message: error);
  }
}

// ─── Social Row ───────────────────────────────────────────────────────────────

class _SocialRow extends ConsumerWidget {
  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final isLoading = ref.watch(authProvider.select((s) => s.isLoading));

    return Row(
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        NezSocialButton(
          label: 'Google',
          icon: Image.asset(
            'assets/images/googleicon.png',
            width: 22,
            height: 22,
            fit: BoxFit.contain,
          ),
          onTap: isLoading
              ? null
              : () {
                  ref.read(authProvider.notifier).signInWithGoogle().then((_) {
                    if (context.mounted) {
                      final auth = ref.read(authProvider);
                      if (auth.isAuthenticated) context.go('/home');
                    }
                  });
                },
        ),
        SizedBox(width: 14),
        NezSocialButton(
          label: 'Apple',
          icon: Icon(Icons.apple_rounded, size: 24, color: context.colors.ink),
          onTap: () {
            showNezComingSoonDialog(
              context,
              title: 'Coming Soon!',
              message: 'Sign in with Apple will be available in an upcoming update.',
              icon: Icons.apple_rounded,
            );
          },
        ),
      ],
    );
  }
}
