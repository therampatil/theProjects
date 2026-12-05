import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:sheti_vaidya/models/models.dart';
import 'package:sheti_vaidya/screens/home_screen.dart';
import 'package:sheti_vaidya/screens/profile_setup_screen.dart';
import 'package:sheti_vaidya/services/sheti_vaidya_repository.dart';
import 'package:sheti_vaidya/theme/app_theme.dart';
import 'package:sheti_vaidya/widgets/minimal_ui.dart';

/// Unified mobile number + OTP verification screen.
/// Routes existing users straight to Home, and new users to Profile Setup.
class AuthScreen extends StatefulWidget {
  const AuthScreen({
    super.key,
    required this.repository,
  });

  final ShetiVaidyaRepository repository;

  @override
  State<AuthScreen> createState() => _AuthScreenState();
}

class _AuthScreenState extends State<AuthScreen> {
  final _formKey = GlobalKey<FormState>();
  final _phoneController = TextEditingController();
  final _otpController = TextEditingController();

  bool _otpSent = false;
  bool _isSubmitting = false;

  @override
  void dispose() {
    _phoneController.dispose();
    _otpController.dispose();
    super.dispose();
  }

  void _handleSendOtp() {
    if (!_formKey.currentState!.validate()) return;
    setState(() => _otpSent = true);
  }

  Future<void> _handleVerifyOtp() async {
    if (!_formKey.currentState!.validate()) return;
    setState(() => _isSubmitting = true);

    try {
      final phone = _phoneController.text.trim();
      final otp = _otpController.text.trim();
      final existingUser = await widget.repository.verifyOtpAndFetchFarmer(
        phone: phone,
        otp: otp,
      );

      if (!mounted) return;
      if (existingUser != null) {
        final farmerNotifier = ValueNotifier<FarmerUser>(existingUser);
        Navigator.of(context).pushAndRemoveUntil(
          MaterialPageRoute<void>(
            builder: (_) => HomeScreen(
              repository: widget.repository,
              farmerNotifier: farmerNotifier,
            ),
          ),
          (route) => false,
        );
      } else {
        Navigator.of(context).push(
          MaterialPageRoute<void>(
            builder: (_) => ProfileSetupScreen(
              repository: widget.repository,
              phone: phone,
            ),
          ),
        );
      }
    } finally {
      if (mounted) {
        setState(() => _isSubmitting = false);
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('शेतीवैद्य'),
      ),
      body: ResponsiveShell(
        child: SafeArea(
          child: Form(
            key: _formKey,
            child: Column(
              children: [
                Expanded(
                  child: SingleChildScrollView(
                    padding: const EdgeInsets.fromLTRB(
                      AppSpacing.lg,
                      AppSpacing.md,
                      AppSpacing.lg,
                      AppSpacing.md,
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const StatusPill(
                          label: 'मोबाईल पडताळणी',
                          icon: Icons.verified_user_outlined,
                        ),
                        const SizedBox(height: AppSpacing.md),
                        Text(
                          _otpSent ? 'ओटीपी पडताळणी' : 'मोबाईल क्रमांक टाका',
                          style: const TextStyle(
                            fontSize: 25,
                            fontWeight: FontWeight.w800,
                            color: AppColors.textPrimary,
                          ),
                        ),
                        const SizedBox(height: 6),
                        Text(
                          _otpSent
                              ? 'तुमच्या मोबाईलवर आलेला ४ अंकी ओटीपी खाली टाका.'
                              : 'सुरू करण्यासाठी तुमचा १० अंकी मोबाईल क्रमांक टाका.',
                          style: const TextStyle(
                            fontSize: 13.5,
                            color: AppColors.textSecondary,
                            height: 1.5,
                          ),
                        ),
                        const SizedBox(height: AppSpacing.lg),
                        const Padding(
                          padding: EdgeInsets.only(bottom: 6, left: 4),
                          child: Text(
                            'मोबाईल क्रमांक',
                            style: TextStyle(
                              fontSize: 13,
                              fontWeight: FontWeight.w600,
                              color: AppColors.textPrimary,
                            ),
                          ),
                        ),
                        TextFormField(
                          controller: _phoneController,
                          enabled: !_otpSent,
                          keyboardType: TextInputType.phone,
                          style: AppTheme.displayFont(
                            fontSize: 15.5,
                            fontWeight: FontWeight.w600,
                            color: AppColors.textPrimary,
                          ),
                          inputFormatters: [
                            FilteringTextInputFormatter.digitsOnly,
                            LengthLimitingTextInputFormatter(10),
                          ],
                          decoration: InputDecoration(
                            hintText: '१० अंकी मोबाईल क्रमांक',
                            prefixText: '+91  ',
                            prefixStyle: AppTheme.displayFont(
                              color: AppColors.primary,
                              fontWeight: FontWeight.w700,
                              fontSize: 15.5,
                            ),
                            prefixIcon: const Icon(Icons.phone_outlined),
                          ),
                          validator: (value) {
                            final digits = value?.trim() ?? '';
                            if (digits.length != 10) {
                              return 'कृपया १० अंकी मोबाईल क्रमांक टाका';
                            }
                            return null;
                          },
                        ),
                        if (!_otpSent) ...[
                          const SizedBox(height: 14),
                          MinimalCard(
                            backgroundColor: AppColors.surfaceFaint,
                            radius: 18,
                            softShadow: false,
                            padding: const EdgeInsets.symmetric(
                              horizontal: 14,
                              vertical: 12,
                            ),
                            child: const Row(
                              children: [
                                Icon(
                                  Icons.info_outline_rounded,
                                  size: 18,
                                  color: AppColors.primary,
                                ),
                                SizedBox(width: 10),
                                Expanded(
                                  child: Text(
                                    'डेमो: 9876543210 (जुने खाते) किंवा कोणताही नवीन क्रमांक टाका.',
                                    style: TextStyle(
                                      fontSize: 12,
                                      color: AppColors.textSecondary,
                                    ),
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ],
                        if (_otpSent) ...[
                          const SizedBox(height: AppSpacing.lg),
                          MinimalCard(
                            backgroundColor: AppColors.surfaceFaint,
                            radius: 22,
                            softShadow: false,
                            padding: const EdgeInsets.symmetric(
                              horizontal: 14,
                              vertical: 12,
                            ),
                            child: Row(
                              children: [
                                Container(
                                  width: 36,
                                  height: 36,
                                  decoration: BoxDecoration(
                                    color: AppColors.background,
                                    shape: BoxShape.circle,
                                    border: Border.all(
                                      color: AppColors.border,
                                      width: 1.3,
                                    ),
                                  ),
                                  child: const Icon(
                                    Icons.mark_chat_read_outlined,
                                    color: AppColors.primary,
                                    size: 18,
                                  ),
                                ),
                                const SizedBox(width: 10),
                                Expanded(
                                  child: Text(
                                    '+91 ${_phoneController.text} वर ओटीपी पाठवला आहे. (डेमो: 1234)',
                                    style: const TextStyle(
                                      fontSize: 12.5,
                                      color: AppColors.textSecondary,
                                      height: 1.4,
                                    ),
                                  ),
                                ),
                                TextButton(
                                  onPressed: _isSubmitting
                                      ? null
                                      : () => setState(() {
                                            _otpSent = false;
                                            _otpController.clear();
                                          }),
                                  child: Text(
                                    'Edit',
                                    style: AppTheme.displayFont(
                                      fontWeight: FontWeight.w600,
                                      color: AppColors.primary,
                                    ),
                                  ),
                                ),
                              ],
                            ),
                          ),
                          const SizedBox(height: AppSpacing.md),
                          const Padding(
                            padding: EdgeInsets.only(bottom: 6, left: 4),
                            child: Text(
                              'ओटीपी (OTP)',
                              style: TextStyle(
                                fontSize: 13,
                                fontWeight: FontWeight.w600,
                                color: AppColors.textPrimary,
                              ),
                            ),
                          ),
                          TextFormField(
                            controller: _otpController,
                            autofocus: true,
                            keyboardType: TextInputType.number,
                            style: AppTheme.displayFont(
                              fontSize: 18,
                              fontWeight: FontWeight.w700,
                              letterSpacing: 6,
                              color: AppColors.textPrimary,
                            ),
                            inputFormatters: [
                              FilteringTextInputFormatter.digitsOnly,
                              LengthLimitingTextInputFormatter(4),
                            ],
                            decoration: const InputDecoration(
                              hintText: '४ अंकी ओटीपी (1234)',
                              prefixIcon: Icon(Icons.lock_outline_rounded),
                            ),
                            validator: (value) {
                              if (!_otpSent) return null;
                              if ((value?.trim().length ?? 0) != 4) {
                                return 'कृपया ४ अंकी ओटीपी टाका';
                              }
                              return null;
                            },
                          ),
                          const SizedBox(height: 8),
                          Wrap(
                            alignment: WrapAlignment.spaceBetween,
                            crossAxisAlignment: WrapCrossAlignment.center,
                            children: [
                              const Text(
                                'ओटीपी मिळाला नाही?',
                                style: TextStyle(
                                  fontSize: 12,
                                  color: AppColors.textSecondary,
                                ),
                              ),
                              TextButton(
                                onPressed: _isSubmitting
                                    ? null
                                    : () {
                                        ScaffoldMessenger.of(context).showSnackBar(
                                          const SnackBar(
                                            content: Text(
                                              'ओटीपी पुन्हा पाठवला आहे: 1234',
                                            ),
                                          ),
                                        );
                                      },
                                style: TextButton.styleFrom(
                                  padding: const EdgeInsets.symmetric(
                                    horizontal: 6,
                                  ),
                                  minimumSize: const Size(50, 32),
                                ),
                                child: Text(
                                  'Resend OTP',
                                  style: AppTheme.displayFont(
                                    fontWeight: FontWeight.w700,
                                    fontSize: 12.5,
                                    color: AppColors.primary,
                                  ),
                                ),
                              ),
                            ],
                          ),
                        ],
                      ],
                    ),
                  ),
                ),
                Padding(
                  padding: const EdgeInsets.fromLTRB(
                    AppSpacing.lg,
                    AppSpacing.sm,
                    AppSpacing.lg,
                    AppSpacing.lg,
                  ),
                  child: PrimaryButton(
                    label: _otpSent ? 'Verify OTP' : 'Send OTP',
                    isLoading: _isSubmitting,
                    onPressed: _otpSent ? _handleVerifyOtp : _handleSendOtp,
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
