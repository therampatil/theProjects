import 'dart:async';
import 'package:flutter/material.dart';
import 'package:sheti_vaidya/theme/app_theme.dart';
import 'package:sheti_vaidya/widgets/minimal_ui.dart';

enum _PaymentStep { selectApp, processing, success }

/// Represents an installed UPI application option.
class _UpiAppOption {
  const _UpiAppOption({
    required this.id,
    required this.name,
    required this.subtitle,
    required this.icon,
    required this.brandColor,
  });

  final String id;
  final String name;
  final String subtitle;
  final IconData icon;
  final Color brandColor;
}

/// Dedicated UPI Payment screen simulating real Indian UPI apps and VPA flows.
class UpiPaymentScreen extends StatefulWidget {
  const UpiPaymentScreen({
    super.key,
    required this.amount,
    required this.titleMarathi,
    required this.subtitleMarathi,
    this.merchantName = 'शेतीवैद्य ॲग्रो सर्व्हिसेस',
  });

  final int amount;
  final String titleMarathi;
  final String subtitleMarathi;
  final String merchantName;

  @override
  State<UpiPaymentScreen> createState() => _UpiPaymentScreenState();
}

class _UpiPaymentScreenState extends State<UpiPaymentScreen> {
  static const List<_UpiAppOption> _upiApps = [
    _UpiAppOption(
      id: 'gpay',
      name: 'Google Pay (GPay)',
      subtitle: 'झटपट व सुरक्षित पेमेंट',
      icon: Icons.account_balance_wallet_rounded,
      brandColor: Color(0xFF1A73E8),
    ),
    _UpiAppOption(
      id: 'phonepe',
      name: 'PhonePe',
      subtitle: 'BHIM UPI थेट खात्यातून',
      icon: Icons.flash_on_rounded,
      brandColor: Color(0xFF5F259F),
    ),
    _UpiAppOption(
      id: 'paytm',
      name: 'Paytm UPI',
      subtitle: 'पेटीएम बँक / UPI खाते',
      icon: Icons.payments_rounded,
      brandColor: Color(0xFF00B9F1),
    ),
    _UpiAppOption(
      id: 'bhim',
      name: 'BHIM UPI',
      subtitle: 'NPCI अधिकृत सरकारी माध्यम',
      icon: Icons.verified_user_rounded,
      brandColor: Color(0xFFE65100),
    ),
  ];

  final TextEditingController _vpaController = TextEditingController();
  _PaymentStep _step = _PaymentStep.selectApp;
  String _selectedAppId = 'gpay';
  bool _useCustomVpa = false;
  String? _verifiedVpaName;
  bool _isVerifyingVpa = false;

  Timer? _countdownTimer;
  Timer? _autoApproveTimer;
  int _remainingSeconds = 300; // 5 minutes UPI timer
  late final String _txnId;
  late final String _utrNumber;

  @override
  void initState() {
    super.initState();
    final now = DateTime.now();
    _txnId = 'UPI${now.year}${now.month.toString().padLeft(2, '0')}${now.day.toString().padLeft(2, '0')}${now.millisecond}${now.microsecond % 1000}';
    _utrNumber = '9${now.millisecondsSinceEpoch.toString().substring(3)}';
  }

  @override
  void dispose() {
    _countdownTimer?.cancel();
    _autoApproveTimer?.cancel();
    _vpaController.dispose();
    super.dispose();
  }

  void _verifyVpa() {
    final vpa = _vpaController.text.trim();
    if (!vpa.contains('@') || vpa.length < 5) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('कृपया योग्य UPI ID टाका (उदा. 9876543210@upi)'),
        ),
      );
      return;
    }

    setState(() => _isVerifyingVpa = true);
    Future<void>.delayed(const Duration(milliseconds: 300), () {
      if (!mounted) return;
      setState(() {
        _isVerifyingVpa = false;
        _verifiedVpaName = 'शेतकरी खाते (SBI) पडताळले ✓';
      });
    });
  }

  void _startPaymentFlow() {
    if (_useCustomVpa) {
      final vpa = _vpaController.text.trim();
      if (!vpa.contains('@') || vpa.length < 5) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('कृपया प्रथम वैध UPI ID टाका.'),
          ),
        );
        return;
      }
    }

    setState(() {
      _step = _PaymentStep.processing;
      _remainingSeconds = 300;
    });

    _countdownTimer = Timer.periodic(const Duration(seconds: 1), (timer) {
      if (!mounted || _step != _PaymentStep.processing) {
        timer.cancel();
        return;
      }
      if (_remainingSeconds <= 1) {
        timer.cancel();
        _cancelPayment();
        return;
      }
      setState(() => _remainingSeconds--);
    });

    // Auto-approve after 2 seconds for a realistic smooth transition
    _autoApproveTimer = Timer(const Duration(milliseconds: 2200), () {
      if (mounted && _step == _PaymentStep.processing) {
        _completePayment();
      }
    });
  }

  void _completePayment() {
    _countdownTimer?.cancel();
    _autoApproveTimer?.cancel();
    if (!mounted) return;
    setState(() => _step = _PaymentStep.success);
  }

  void _cancelPayment() {
    _countdownTimer?.cancel();
    _autoApproveTimer?.cancel();
    if (!mounted) return;
    Navigator.of(context).pop(false);
  }

  String _formatTimer(int totalSeconds) {
    final m = totalSeconds ~/ 60;
    final s = totalSeconds % 60;
    return '${m.toString().padLeft(2, '0')}:${s.toString().padLeft(2, '0')}';
  }

  String get _chosenAppLabel {
    if (_useCustomVpa) {
      return 'UPI VPA (${_vpaController.text.trim()})';
    }
    final app = _upiApps.firstWhere(
      (a) => a.id == _selectedAppId,
      orElse: () => _upiApps.first,
    );
    return app.name;
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(
          _step == _PaymentStep.success ? 'पेमेंट पावती' : 'UPI पेमेंट',
        ),
        leading: _step == _PaymentStep.processing
            ? IconButton(
                icon: const Icon(Icons.close_rounded),
                onPressed: () {
                  showDialog<bool>(
                    context: context,
                    builder: (ctx) => AlertDialog(
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(20),
                      ),
                      title: const Text('पेमेंट रद्द करायचे का?'),
                      content: const Text(
                        'तुम्ही पेमेंट रद्द केल्यास व्यवहार अपूर्ण राहील.',
                      ),
                      actions: [
                        TextButton(
                          onPressed: () => Navigator.of(ctx).pop(false),
                          child: const Text('नाही'),
                        ),
                        TextButton(
                          onPressed: () {
                            Navigator.of(ctx).pop(true);
                            _cancelPayment();
                          },
                          child: const Text(
                            'होय, रद्द करा',
                            style: TextStyle(color: Colors.red),
                          ),
                        ),
                      ],
                    ),
                  );
                },
              )
            : null,
      ),
      body: ResponsiveShell(
        child: SafeArea(
          child: AnimatedSwitcher(
            duration: const Duration(milliseconds: 250),
            child: switch (_step) {
              _PaymentStep.selectApp => _buildSelectAppView(),
              _PaymentStep.processing => _buildProcessingView(),
              _PaymentStep.success => _buildSuccessView(),
            },
          ),
        ),
      ),
    );
  }

  Widget _buildSelectAppView() {
    return Column(
      key: const ValueKey('select_app'),
      children: [
        Expanded(
          child: ListView(
            padding: const EdgeInsets.fromLTRB(
              AppSpacing.lg,
              AppSpacing.sm,
              AppSpacing.lg,
              AppSpacing.md,
            ),
            children: [
              // Order Summary Card
              MinimalCard(
                backgroundColor: AppColors.surfaceFaint,
                borderColor: AppColors.borderStrong,
                borderWidth: 1.6,
                radius: AppRadii.lg,
                padding: const EdgeInsets.all(16),
                child: Column(
                  children: [
                    Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Container(
                          width: 44,
                          height: 44,
                          decoration: BoxDecoration(
                            color: AppColors.surfaceMuted,
                            shape: BoxShape.circle,
                            border: Border.all(color: AppColors.border),
                          ),
                          child: const Icon(
                            Icons.receipt_long_outlined,
                            color: AppColors.primary,
                            size: 22,
                          ),
                        ),
                        const SizedBox(width: 12),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                widget.titleMarathi,
                                style: const TextStyle(
                                  fontSize: 15,
                                  fontWeight: FontWeight.w700,
                                  color: AppColors.textPrimary,
                                ),
                              ),
                              const SizedBox(height: 2),
                              Text(
                                widget.subtitleMarathi,
                                style: const TextStyle(
                                  fontSize: 12.5,
                                  color: AppColors.textSecondary,
                                ),
                              ),
                              const SizedBox(height: 4),
                              Row(
                                children: [
                                  const Icon(
                                    Icons.verified_rounded,
                                    size: 13,
                                    color: AppColors.primary,
                                  ),
                                  const SizedBox(width: 4),
                                  Expanded(
                                    child: Text(
                                      widget.merchantName,
                                      maxLines: 1,
                                      overflow: TextOverflow.ellipsis,
                                      style: const TextStyle(
                                        fontSize: 11.5,
                                        fontWeight: FontWeight.w600,
                                        color: AppColors.primary,
                                      ),
                                    ),
                                  ),
                                ],
                              ),
                            ],
                          ),
                        ),
                        Column(
                          crossAxisAlignment: CrossAxisAlignment.end,
                          children: [
                            const Text(
                              'एकूण देय',
                              style: TextStyle(
                                fontSize: 11,
                                color: AppColors.textSecondary,
                              ),
                            ),
                            Text(
                              '₹${widget.amount}',
                              style: AppTheme.displayFont(
                                fontSize: 24,
                                fontWeight: FontWeight.w800,
                                color: AppColors.primary,
                              ),
                            ),
                          ],
                        ),
                      ],
                    ),
                  ],
                ),
              ),
              const SizedBox(height: AppSpacing.lg),
              const Text(
                'UPI ॲप निवडा',
                style: TextStyle(
                  fontSize: 15,
                  fontWeight: FontWeight.w700,
                  color: AppColors.textPrimary,
                ),
              ),
              const SizedBox(height: 10),
              ..._upiApps.map((app) {
                final selected = !_useCustomVpa && _selectedAppId == app.id;
                return Padding(
                  padding: const EdgeInsets.only(bottom: 10),
                  child: MinimalCard(
                    onTap: () {
                      setState(() {
                        _useCustomVpa = false;
                        _selectedAppId = app.id;
                      });
                    },
                    radius: 20,
                    softShadow: !selected,
                    backgroundColor: selected
                        ? AppColors.surfaceMuted
                        : AppColors.background,
                    borderColor:
                        selected ? AppColors.primary : AppColors.border,
                    borderWidth: selected ? 1.8 : 1.4,
                    padding: const EdgeInsets.symmetric(
                      horizontal: 14,
                      vertical: 12,
                    ),
                    child: Row(
                      children: [
                        Container(
                          width: 40,
                          height: 40,
                          decoration: BoxDecoration(
                            color: selected
                                ? AppColors.background
                                : AppColors.surfaceFaint,
                            shape: BoxShape.circle,
                            border: Border.all(color: AppColors.border),
                          ),
                          child: Icon(
                            app.icon,
                            color: app.brandColor,
                            size: 22,
                          ),
                        ),
                        const SizedBox(width: 12),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                app.name,
                                style: const TextStyle(
                                  fontSize: 14,
                                  fontWeight: FontWeight.w700,
                                  color: AppColors.textPrimary,
                                ),
                              ),
                              Text(
                                app.subtitle,
                                style: const TextStyle(
                                  fontSize: 12,
                                  color: AppColors.textSecondary,
                                ),
                              ),
                            ],
                          ),
                        ),
                        Icon(
                          selected
                              ? Icons.radio_button_checked_rounded
                              : Icons.radio_button_off_rounded,
                          color: selected
                              ? AppColors.primary
                              : AppColors.textHint,
                        ),
                      ],
                    ),
                  ),
                );
              }),
              const SizedBox(height: 6),
              // Custom UPI ID (VPA)
              MinimalCard(
                onTap: () => setState(() => _useCustomVpa = true),
                radius: 20,
                softShadow: !_useCustomVpa,
                backgroundColor: _useCustomVpa
                    ? AppColors.surfaceMuted
                    : AppColors.background,
                borderColor:
                    _useCustomVpa ? AppColors.primary : AppColors.border,
                borderWidth: _useCustomVpa ? 1.8 : 1.4,
                padding: const EdgeInsets.all(14),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        Container(
                          width: 40,
                          height: 40,
                          decoration: BoxDecoration(
                            color: _useCustomVpa
                                ? AppColors.background
                                : AppColors.surfaceFaint,
                            shape: BoxShape.circle,
                            border: Border.all(color: AppColors.border),
                          ),
                          child: const Icon(
                            Icons.alternate_email_rounded,
                            color: AppColors.primary,
                            size: 20,
                          ),
                        ),
                        const SizedBox(width: 12),
                        const Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                'इतर UPI ID (VPA) टाका',
                                style: TextStyle(
                                  fontSize: 14,
                                  fontWeight: FontWeight.w700,
                                  color: AppColors.textPrimary,
                                ),
                              ),
                              Text(
                                'उदा. 9876543210@upi किंवा name@okhdfcbank',
                                style: TextStyle(
                                  fontSize: 12,
                                  color: AppColors.textSecondary,
                                ),
                              ),
                            ],
                          ),
                        ),
                        Icon(
                          _useCustomVpa
                              ? Icons.radio_button_checked_rounded
                              : Icons.radio_button_off_rounded,
                          color: _useCustomVpa
                              ? AppColors.primary
                              : AppColors.textHint,
                        ),
                      ],
                    ),
                    if (_useCustomVpa) ...[
                      const SizedBox(height: 12),
                      Row(
                        children: [
                          Expanded(
                            child: TextField(
                              controller: _vpaController,
                              keyboardType: TextInputType.emailAddress,
                              decoration: const InputDecoration(
                                hintText: 'UPI ID टाका (उदा. mobile@upi)',
                                contentPadding: EdgeInsets.symmetric(
                                  horizontal: 14,
                                  vertical: 10,
                                ),
                              ),
                            ),
                          ),
                          const SizedBox(width: 8),
                          ElevatedButton(
                            onPressed: _isVerifyingVpa ? null : _verifyVpa,
                            style: ElevatedButton.styleFrom(
                              backgroundColor: AppColors.surfaceFaint,
                              foregroundColor: AppColors.primary,
                              elevation: 0,
                              side: const BorderSide(color: AppColors.border),
                              shape: RoundedRectangleBorder(
                                borderRadius: BorderRadius.circular(14),
                              ),
                              padding: const EdgeInsets.symmetric(
                                horizontal: 12,
                                vertical: 12,
                              ),
                            ),
                            child: _isVerifyingVpa
                                ? const SizedBox(
                                    width: 16,
                                    height: 16,
                                    child: CircularProgressIndicator(
                                      strokeWidth: 2,
                                      color: AppColors.primary,
                                    ),
                                  )
                                : const Text(
                                    'Verify',
                                    style: TextStyle(
                                      fontSize: 12.5,
                                      fontWeight: FontWeight.w700,
                                    ),
                                  ),
                          ),
                        ],
                      ),
                      if (_verifiedVpaName != null) ...[
                        const SizedBox(height: 6),
                        Row(
                          children: [
                            const Icon(
                              Icons.check_circle_rounded,
                              size: 14,
                              color: AppColors.primary,
                            ),
                            const SizedBox(width: 4),
                            Text(
                              _verifiedVpaName!,
                              style: const TextStyle(
                                fontSize: 12,
                                fontWeight: FontWeight.w600,
                                color: AppColors.primary,
                              ),
                            ),
                          ],
                        ),
                      ],
                    ],
                  ],
                ),
              ),
              const SizedBox(height: AppSpacing.lg),
              // NPCI and Security assurance
              Container(
                padding: const EdgeInsets.all(12),
                decoration: BoxDecoration(
                  color: AppColors.surfaceFaint,
                  borderRadius: BorderRadius.circular(16),
                  border: Border.all(color: AppColors.border),
                ),
                child: const Row(
                  children: [
                    Icon(
                      Icons.security_rounded,
                      color: AppColors.primary,
                      size: 20,
                    ),
                    SizedBox(width: 10),
                    Expanded(
                      child: Text(
                        '१००% सुरक्षित व्यवहार • NPCI BHIM UPI मानकानुसार २६-बिट कूटबद्ध.',
                        style: TextStyle(
                          fontSize: 11.5,
                          color: AppColors.textSecondary,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ],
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
            label: 'Pay ₹${widget.amount} via $_chosenAppLabel',
            icon: Icons.lock_outline_rounded,
            onPressed: _startPaymentFlow,
          ),
        ),
      ],
    );
  }

  Widget _buildProcessingView() {
    return Column(
      key: const ValueKey('processing'),
      children: [
        Expanded(
          child: SingleChildScrollView(
            padding: const EdgeInsets.symmetric(
              horizontal: AppSpacing.lg,
              vertical: AppSpacing.md,
            ),
            child: Column(
              children: [
                const SizedBox(height: 8),
                Stack(
                  alignment: Alignment.center,
                  children: [
                    SizedBox(
                      width: 86,
                      height: 86,
                      child: CircularProgressIndicator(
                        value: _remainingSeconds / 300,
                        strokeWidth: 4.5,
                        backgroundColor: AppColors.surfaceMuted,
                        color: AppColors.primary,
                      ),
                    ),
                    Column(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Text(
                          _formatTimer(_remainingSeconds),
                          style: AppTheme.displayFont(
                            fontSize: 18,
                            fontWeight: FontWeight.w800,
                            color: AppColors.primary,
                          ),
                        ),
                        const Text(
                          'वेळ शिल्लक',
                          style: TextStyle(
                            fontSize: 10.5,
                            color: AppColors.textSecondary,
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
                const SizedBox(height: 14),
                const Text(
                  'UPI पेमेंट प्रक्रिया सुरू आहे',
                  style: TextStyle(
                    fontSize: 19,
                    fontWeight: FontWeight.w800,
                    color: AppColors.textPrimary,
                  ),
                ),
                const SizedBox(height: 6),
                Text(
                  'तुमच्या $_chosenAppLabel ॲपवर पेमेंट विनंती पाठवली आहे. कृपया ॲप उघडून UPI पिन टाका.',
                  textAlign: TextAlign.center,
                  style: const TextStyle(
                    fontSize: 13,
                    color: AppColors.textSecondary,
                    height: 1.4,
                  ),
                ),
                const SizedBox(height: 12),
                OutlinedButton.icon(
                  onPressed: _completePayment,
                  icon: const Icon(
                    Icons.check_circle_outline_rounded,
                    size: 18,
                  ),
                  label: const Text('Simulate Instant Approval'),
                  style: OutlinedButton.styleFrom(
                    foregroundColor: AppColors.primary,
                    side: const BorderSide(color: AppColors.borderStrong),
                    shape: const StadiumBorder(),
                    padding: const EdgeInsets.symmetric(
                      horizontal: 16,
                      vertical: 8,
                    ),
                  ),
                ),
                const SizedBox(height: 14),
                MinimalCard(
                  backgroundColor: AppColors.surfaceFaint,
                  radius: 18,
                  padding: const EdgeInsets.all(14),
                  child: Column(
                    children: [
                      _ReceiptLine(label: 'रक्कम', value: '₹${widget.amount}'),
                      const Divider(height: 14),
                      _ReceiptLine(
                        label: 'व्यापारी',
                        value: widget.merchantName,
                      ),
                      const Divider(height: 14),
                      _ReceiptLine(label: 'माध्यम', value: _chosenAppLabel),
                      const Divider(height: 14),
                      _ReceiptLine(label: 'व्यवहार आयडी', value: _txnId),
                    ],
                  ),
                ),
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
          child: OutlinedButton(
            onPressed: _cancelPayment,
            style: OutlinedButton.styleFrom(
              minimumSize: const Size(double.infinity, 50),
              foregroundColor: Colors.red.shade700,
              side: BorderSide(color: Colors.red.shade200),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(AppRadii.pill),
              ),
            ),
            child: const Text(
              'Cancel Payment',
              style: TextStyle(fontWeight: FontWeight.w600),
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildSuccessView() {
    return Column(
      key: const ValueKey('success'),
      children: [
        Expanded(
          child: SingleChildScrollView(
            padding: const EdgeInsets.all(AppSpacing.xl),
            child: Column(
              children: [
                const SizedBox(height: 16),
                Container(
                  width: 88,
                  height: 88,
                  decoration: BoxDecoration(
                    color: AppColors.surfaceMuted,
                    shape: BoxShape.circle,
                    border: Border.all(color: AppColors.borderStrong, width: 2),
                  ),
                  child: const Icon(
                    Icons.check_circle_rounded,
                    size: 56,
                    color: AppColors.primary,
                  ),
                ),
                const SizedBox(height: 16),
                const Text(
                  'पेमेंट यशस्वी झाले!',
                  style: TextStyle(
                    fontSize: 24,
                    fontWeight: FontWeight.w800,
                    color: AppColors.textPrimary,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  '₹${widget.amount} चे UPI पेमेंट यशस्वीरित्या पूर्ण झाले आहे.',
                  textAlign: TextAlign.center,
                  style: const TextStyle(
                    fontSize: 13.5,
                    color: AppColors.textSecondary,
                  ),
                ),
                const SizedBox(height: 24),
                MinimalCard(
                  backgroundColor: AppColors.surfaceFaint,
                  borderColor: AppColors.borderStrong,
                  borderWidth: 1.5,
                  radius: 24,
                  padding: const EdgeInsets.all(18),
                  child: Column(
                    children: [
                      _ReceiptLine(
                        label: 'भरलेली रक्कम',
                        value: '₹${widget.amount}',
                        isBold: true,
                      ),
                      const Divider(height: 18),
                      _ReceiptLine(
                        label: 'सल्ला / सेवा',
                        value: widget.titleMarathi,
                      ),
                      const Divider(height: 18),
                      _ReceiptLine(
                        label: 'पेमेंट ॲप',
                        value: _chosenAppLabel,
                      ),
                      const Divider(height: 18),
                      _ReceiptLine(label: 'व्यवहार आयडी', value: _txnId),
                      const Divider(height: 18),
                      _ReceiptLine(label: 'UTR नंबर', value: _utrNumber),
                      const Divider(height: 18),
                      _ReceiptLine(
                        label: 'तारीख व वेळ',
                        value:
                            '${DateTime.now().day}/${DateTime.now().month}/${DateTime.now().year}  ${DateTime.now().hour.toString().padLeft(2, '0')}:${DateTime.now().minute.toString().padLeft(2, '0')}',
                      ),
                    ],
                  ),
                ),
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
            label: 'Continue',
            icon: Icons.arrow_forward_rounded,
            onPressed: () => Navigator.of(context).pop(true),
          ),
        ),
      ],
    );
  }
}

class _ReceiptLine extends StatelessWidget {
  const _ReceiptLine({
    required this.label,
    required this.value,
    this.isBold = false,
  });

  final String label;
  final String value;
  final bool isBold;

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Text(
          label,
          style: const TextStyle(
            fontSize: 13,
            color: AppColors.textSecondary,
          ),
        ),
        const SizedBox(width: 8),
        Flexible(
          child: Text(
            value,
            textAlign: TextAlign.end,
            style: TextStyle(
              fontSize: 13,
              fontWeight: isBold ? FontWeight.w800 : FontWeight.w600,
              color: isBold ? AppColors.primary : AppColors.textPrimary,
            ),
          ),
        ),
      ],
    );
  }
}
