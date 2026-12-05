import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../core/theme/nez_colors.dart';
import '../../../core/theme/nez_typography.dart';
import '../../../shared/widgets/nez_ui.dart';
import '../data/auth_provider.dart';

class SignupScreen extends ConsumerStatefulWidget {
  const SignupScreen({super.key});

  @override
  ConsumerState<SignupScreen> createState() => _SignupScreenState();
}

class _SignupScreenState extends ConsumerState<SignupScreen>
    with SingleTickerProviderStateMixin {
  late final AnimationController _animCtrl;
  late final Animation<double> _fadeAnim;
  late final Animation<Offset> _slideAnim;

  final _nameCtrl = TextEditingController();
  final _emailCtrl = TextEditingController();
  final _passwordCtrl = TextEditingController();
  final _confirmCtrl = TextEditingController();

  bool _agreedToTerms = false;
  String? _localError;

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
    _nameCtrl.dispose();
    _emailCtrl.dispose();
    _passwordCtrl.dispose();
    _confirmCtrl.dispose();
    super.dispose();
  }

  Future<void> _onSignup() async {
    setState(() => _localError = null);

    final email = _emailCtrl.text.trim();
    final password = _passwordCtrl.text;
    final confirm = _confirmCtrl.text;

    if (email.isEmpty || password.isEmpty) {
      setState(() => _localError = 'Email and password are required.');
      return;
    }
    if (password != confirm) {
      setState(() => _localError = 'Passwords do not match.');
      return;
    }
    if (!_agreedToTerms) {
      setState(() => _localError = 'Please agree to the Terms of Service.');
      return;
    }

    ref.read(authProvider.notifier).clearError();
    await ref
        .read(authProvider.notifier)
        .signup(email: email, password: password, name: _nameCtrl.text.trim());

    if (!mounted) return;
    final auth = ref.read(authProvider);

    if (auth.needsEmailVerification) {
      context.go('/verify-email');
      return;
    }

    if (auth.isAuthenticated) {
      ref.read(needsPreferencesProvider.notifier).state = true;
      context.go('/preferences');
    }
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
                    constraints:
                        BoxConstraints(minHeight: constraints.maxHeight),
                    child: Center(
                      child: ConstrainedBox(
                        constraints: BoxConstraints(maxWidth: 430),
                        child: Column(
                          children: [
                            // ── Form ─────────────────────────────────────
                            Container(
                              width: double.infinity,
                              color: context.colors.canvas,
                              padding:
                                  EdgeInsets.fromLTRB(24, 28, 24, 36),
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  NezSectionChip(label: 'SIGN UP'),
                                  SizedBox(height: 10),
                                  Text(
                                    'Create your\naccount.',
                                    style: NezTextStyle.displayLarge(),
                                  ),
                                  SizedBox(height: 6),
                                  Text(
                                    'Be a part of Nez ',
                                    style: NezTextStyle.subtitle(),
                                  ),
                                  SizedBox(height: 26),
                                  _buildErrorBlock(),
                                  NezBoldInput(
                                    label: 'Full Name',
                                    hint: 'Your name',
                                    controller: _nameCtrl,
                                    keyboardType: TextInputType.name,
                                    textInputAction: TextInputAction.next,
                                    autofillHints: [AutofillHints.name],
                                  ),
                                  SizedBox(height: 16),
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
                                    textInputAction: TextInputAction.next,
                                    autofillHints: [
                                      AutofillHints.newPassword,
                                    ],
                                  ),
                                  SizedBox(height: 16),
                                  NezBoldInput(
                                    label: 'Confirm Password',
                                    hint: '••••••••',
                                    controller: _confirmCtrl,
                                    obscureText: true,
                                    textInputAction: TextInputAction.done,
                                  ),
                                  SizedBox(height: 20),
                                  NezTermsRow(
                                    agreed: _agreedToTerms,
                                    onToggle: () => setState(
                                      () => _agreedToTerms = !_agreedToTerms,
                                    ),
                                  ),
                                  SizedBox(height: 24),
                                  Builder(
                                    builder: (context) {
                                      final isLoading = ref.watch(
                                        authProvider.select(
                                          (s) => s.isLoading,
                                        ),
                                      );
                                      return NezPrimaryButton(
                                        label: 'CREATE ACCOUNT',
                                        isLoading: isLoading,
                                        onPressed:
                                            isLoading ? null : _onSignup,
                                      );
                                    },
                                  ),
                                  SizedBox(height: 24),
                                  NezDivider(label: 'or sign up with'),
                                  SizedBox(height: 20),
                                  _SocialRow(),
                                  SizedBox(height: 24),
                                  NezPromptCard(
                                    prefix: 'Already on Nez? ',
                                    action: 'Login',
                                    onTap: () => context.go('/login'),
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

  Widget _buildErrorBlock() {
    final serverError = ref.watch(authProvider.select((s) => s.errorMessage));
    final msg = _localError ?? serverError;
    if (msg == null) return SizedBox.shrink();
    return NezErrorBlock(message: msg);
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
                      if (auth.isAuthenticated) context.go('/preferences');
                    }
                  });
                },
        ),
        SizedBox(width: 14),
        NezSocialButton(
          label: 'Apple',
          icon: Icon(
            Icons.apple_rounded,
            size: 24,
            color: context.colors.ink,
          ),
          onTap: () {
            showNezComingSoonDialog(
              context,
              title: 'Coming Soon!',
              message: 'Sign up with Apple will be available in an upcoming update.',
              icon: Icons.apple_rounded,
            );
          },
        ),
      ],
    );
  }
}
