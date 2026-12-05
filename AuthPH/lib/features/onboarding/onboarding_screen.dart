import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:mavis/core/platform/hardware_crypto_channel.dart';
import 'package:mavis/core/state/app_providers.dart';
import 'package:mavis/ui/theme/mavis_theme.dart';
import 'package:mavis/ui/widgets/mavis_logo.dart';

class OnboardingScreen extends ConsumerStatefulWidget {
  const OnboardingScreen({super.key});

  @override
  ConsumerState<OnboardingScreen> createState() => _OnboardingScreenState();
}

class _OnboardingScreenState extends ConsumerState<OnboardingScreen> {
  final PageController _pageController = PageController();
  int _pageIndex = 0;
  bool _creating = false;
  String? _error;

  static const _cards = [
    _OnboardingCardData(
      icon: Icons.camera_alt_outlined,
      title: 'Proof at the moment of capture.',
      body: 'Photos taken in MAVIS are hashed and sealed immediately after the shutter fires.',
    ),
    _OnboardingCardData(
      icon: Icons.memory_rounded,
      title: 'Signed inside your device hardware.',
      body: 'Your private P-256 key is generated inside StrongBox, TEE, or Secure Enclave and never leaves.',
    ),
    _OnboardingCardData(
      icon: Icons.verified_outlined,
      title: 'Unchanged since capture — offline first.',
      body: 'Nothing leaves your phone unless you share it. Any edit after signing breaks verification.',
    ),
  ];

  @override
  void dispose() {
    _pageController.dispose();
    super.dispose();
  }

  Future<void> _createKey() async {
    setState(() {
      _creating = true;
      _error = null;
    });
    try {
      await ref.read(appBootstrapProvider.notifier).createFirstSigningKey();
    } on HardwareCryptoException catch (e) {
      if (mounted) {
        setState(() => _error = e.message);
      }
    } catch (e) {
      if (mounted) {
        setState(() => _error = 'Could not initialize signing key: $e');
      }
    } finally {
      if (mounted) {
        setState(() => _creating = false);
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final capabilities = ref.watch(appBootstrapProvider).capabilities;

    return Scaffold(
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 20),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Row(
                children: [
                  const MavisLogo(size: 36),
                  const SizedBox(width: 10),
                  const Text(
                    'MAVIS',
                    style: TextStyle(
                      fontSize: 18,
                      fontWeight: FontWeight.w800,
                      letterSpacing: 2.2,
                    ),
                  ),
                  const Spacer(),
                  if (_pageIndex < _cards.length - 1)
                    TextButton(
                      onPressed: () {
                        final reduceMotion = MediaQuery.disableAnimationsOf(context);
                        _pageController.animateToPage(
                          _cards.length - 1,
                          duration: reduceMotion
                              ? Duration.zero
                              : const Duration(milliseconds: 260),
                          curve: Curves.easeOut,
                        );
                      },
                      child: const Text('Skip'),
                    ),
                ],
              ),
              Expanded(
                child: PageView.builder(
                  controller: _pageController,
                  itemCount: _cards.length,
                  onPageChanged: (index) => setState(() => _pageIndex = index),
                  itemBuilder: (context, index) {
                    final card = _cards[index];
                    return Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Container(
                          width: 120,
                          height: 120,
                          decoration: BoxDecoration(
                            color: MavisColors.surface,
                            borderRadius: BorderRadius.circular(28),
                            border: Border.all(color: MavisColors.border),
                          ),
                          child: Icon(
                            card.icon,
                            size: 52,
                            color: MavisColors.accent,
                          ),
                        ),
                        const SizedBox(height: 32),
                        Text(
                          card.title,
                          textAlign: TextAlign.center,
                          style: const TextStyle(
                            fontSize: 22,
                            fontWeight: FontWeight.w700,
                            height: 1.25,
                          ),
                        ),
                        const SizedBox(height: 12),
                        Text(
                          card.body,
                          textAlign: TextAlign.center,
                          style: const TextStyle(
                            fontSize: 14.5,
                            color: MavisColors.textSecondary,
                            height: 1.5,
                          ),
                        ),
                      ],
                    );
                  },
                ),
              ),
              Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: List.generate(_cards.length, (i) {
                  final active = i == _pageIndex;
                  return AnimatedContainer(
                    duration: const Duration(milliseconds: 200),
                    margin: const EdgeInsets.symmetric(horizontal: 4),
                    width: active ? 22 : 8,
                    height: 8,
                    decoration: BoxDecoration(
                      color: active ? MavisColors.accent : MavisColors.border,
                      borderRadius: BorderRadius.circular(999),
                    ),
                  );
                }),
              ),
              const SizedBox(height: 24),
              if (!capabilities.biometricEnrolled)
                Container(
                  margin: const EdgeInsets.only(bottom: 14),
                  padding: const EdgeInsets.all(12),
                  decoration: BoxDecoration(
                    color: MavisColors.warning.withValues(alpha: 0.12),
                    borderRadius: BorderRadius.circular(12),
                    border: Border.all(
                      color: MavisColors.warning.withValues(alpha: 0.4),
                    ),
                  ),
                  child: const Text(
                    'No biometric enrollment detected. MAVIS will use device passcode or clearly-labeled fallback key protection.',
                    style: TextStyle(
                      color: MavisColors.textPrimary,
                      fontSize: 12.5,
                    ),
                  ),
                ),
              if (_error != null)
                Padding(
                  padding: const EdgeInsets.only(bottom: 12),
                  child: Text(
                    _error!,
                    textAlign: TextAlign.center,
                    style: const TextStyle(color: MavisColors.danger, fontSize: 13),
                  ),
                ),
              if (_pageIndex < _cards.length - 1)
                FilledButton(
                  onPressed: () {
                    _pageController.nextPage(
                      duration: const Duration(milliseconds: 250),
                      curve: Curves.easeOut,
                    );
                  },
                  child: const Text('Continue'),
                )
              else
                FilledButton.icon(
                  onPressed: _creating ? null : _createKey,
                  icon: _creating
                      ? const SizedBox(
                          width: 18,
                          height: 18,
                          child: CircularProgressIndicator(strokeWidth: 2),
                        )
                      : const Icon(Icons.key_rounded),
                  label: Text(
                    _creating ? 'Generating key…' : 'Create my signing key',
                  ),
                ),
            ],
          ),
        ),
      ),
    );
  }
}

class _OnboardingCardData {
  const _OnboardingCardData({
    required this.icon,
    required this.title,
    required this.body,
  });

  final IconData icon;
  final String title;
  final String body;
}
