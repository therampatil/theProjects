import 'package:flutter/material.dart';
import 'package:sheti_vaidya/models/models.dart';
import 'package:sheti_vaidya/screens/consultation_screen.dart';
import 'package:sheti_vaidya/screens/upi_payment_screen.dart';
import 'package:sheti_vaidya/screens/wallet_screen.dart';
import 'package:sheti_vaidya/services/sheti_vaidya_repository.dart';
import 'package:sheti_vaidya/theme/app_theme.dart';
import 'package:sheti_vaidya/widgets/minimal_ui.dart';

/// Matches an expert for the selected crop and confirms the per-connect fee & time limit.
class MatchExpertScreen extends StatefulWidget {
  const MatchExpertScreen({
    super.key,
    required this.repository,
    required this.farmerNotifier,
    required this.crop,
    this.issueNote,
    this.attachedPhotos = const [],
  });

  final ShetiVaidyaRepository repository;
  final ValueNotifier<FarmerUser> farmerNotifier;
  final Crop crop;
  final String? issueNote;
  final List<CropPhotoDraft> attachedPhotos;

  @override
  State<MatchExpertScreen> createState() => _MatchExpertScreenState();
}

class _MatchExpertScreenState extends State<MatchExpertScreen> {
  Expert? _matchedExpert;
  PaymentMethod _paymentMethod = PaymentMethod.wallet;
  int _selectedMinutes = 5;
  bool _isConnecting = false;
  bool _expertsBusy = false;
  String? _errorMessage;

  int get _effectiveFee =>
      ConsultationPricing.calculateDynamicFee(_selectedMinutes);

  Duration get _effectiveDuration {
    final baseDuration = widget.repository.defaultPricing.duration;
    if (baseDuration >= const Duration(minutes: 5)) {
      return Duration(minutes: _selectedMinutes);
    }
    final blockMultiplier = (_selectedMinutes / 5).round();
    return baseDuration * blockMultiplier;
  }

  @override
  void initState() {
    super.initState();
    final hasBalance = widget.farmerNotifier.value.walletBalance >= _effectiveFee;
    if (!hasBalance) {
      _paymentMethod = PaymentMethod.upi;
    }
    _findExpert();
  }

  void _updateDuration(int minutes) {
    if (minutes < 5) return;
    setState(() {
      _selectedMinutes = minutes;
      if (_paymentMethod == PaymentMethod.wallet &&
          widget.farmerNotifier.value.walletBalance < _effectiveFee) {
        _paymentMethod = PaymentMethod.upi;
      }
    });
  }

  Future<void> _findExpert() async {
    setState(() {
      _expertsBusy = false;
      _errorMessage = null;
    });

    try {
      final expert = await widget.repository.matchExpertForCrop(widget.crop);
      if (!mounted) return;
      setState(() => _matchedExpert = expert);
    } on ExpertBusyException catch (e) {
      if (!mounted) return;
      setState(() {
        _expertsBusy = true;
        _errorMessage = e.message;
      });
    } catch (_) {
      if (!mounted) return;
      setState(() {
        _errorMessage = 'तज्ज्ञ शोधताना अडचण आली. कृपया पुन्हा प्रयत्न करा.';
      });
    }
  }

  Future<void> _payAndConnect() async {
    final expert = _matchedExpert;
    if (expert == null || _isConnecting) return;

    setState(() {
      _isConnecting = true;
      _errorMessage = null;
    });

    try {
      final farmer = widget.farmerNotifier.value;

      if (_paymentMethod == PaymentMethod.upi) {
        final paid = await Navigator.of(context).push<bool>(
          MaterialPageRoute<bool>(
            builder: (_) => UpiPaymentScreen(
              amount: _effectiveFee,
              titleMarathi:
                  'तज्ज्ञ सल्ला शुल्क ($_selectedMinutes मि.) • ${widget.crop.nameMarathi}',
              subtitleMarathi: expert.nameMarathi,
            ),
          ),
        );
        if (paid != true) {
          if (mounted) {
            setState(() => _isConnecting = false);
          }
          return;
        }
      }

      final session = await widget.repository.startPaidConsultation(
        farmer: farmer,
        crop: widget.crop,
        expert: expert,
        paymentMethod: _paymentMethod,
        customDuration: _effectiveDuration,
        customFee: _effectiveFee,
        issueNote: widget.issueNote,
        attachedPhotos: widget.attachedPhotos,
      );

      if (_paymentMethod == PaymentMethod.wallet) {
        widget.farmerNotifier.value = farmer.copyWith(
          walletBalance: farmer.walletBalance - session.feePaid,
        );
      }

      if (!mounted) return;
      Navigator.of(context).pushReplacement(
        MaterialPageRoute<void>(
          builder: (_) => ConsultationScreen(
            repository: widget.repository,
            farmerNotifier: widget.farmerNotifier,
            session: session,
          ),
        ),
      );
    } catch (e) {
      if (!mounted) return;
      setState(() {
        _isConnecting = false;
        _errorMessage = e.toString().replaceFirst('Bad state: ', '');
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    final pricing = widget.repository.defaultPricing;

    return Scaffold(
      appBar: AppBar(
        title: const Text('तज्ज्ञ शोध'),
      ),
      body: ResponsiveShell(
        child: SafeArea(
          child: AnimatedSwitcher(
            duration: const Duration(milliseconds: 260),
            child: _matchedExpert == null
                ? _MatchingIndicator(
                    key: const ValueKey('matching'),
                    crop: widget.crop,
                    expertsBusy: _expertsBusy,
                    errorMessage: _errorMessage,
                    onRetry: _findExpert,
                    onCancel: () => Navigator.of(context).pop(),
                  )
                : _MatchedExpertConfirmation(
                    key: const ValueKey('matched'),
                    crop: widget.crop,
                    expert: _matchedExpert!,
                    pricing: pricing,
                    selectedMinutes: _selectedMinutes,
                    effectiveFee: _effectiveFee,
                    onMinutesChanged: _updateDuration,
                    farmerNotifier: widget.farmerNotifier,
                    paymentMethod: _paymentMethod,
                    isConnecting: _isConnecting,
                    errorMessage: _errorMessage,
                    issueNote: widget.issueNote,
                    attachedPhotoCount: widget.attachedPhotos.length,
                    onOpenWallet: () async {
                      await Navigator.of(context).push(
                        MaterialPageRoute<void>(
                          builder: (_) => WalletScreen(
                            repository: widget.repository,
                            farmerNotifier: widget.farmerNotifier,
                          ),
                        ),
                      );
                      if (!mounted) return;
                      setState(() {});
                    },
                    onPaymentChanged: (method) =>
                        setState(() => _paymentMethod = method),
                    onConnect: _payAndConnect,
                    onCancel: () => Navigator.of(context).pop(),
                  ),
          ),
        ),
      ),
    );
  }
}

class _MatchingIndicator extends StatefulWidget {
  const _MatchingIndicator({
    super.key,
    required this.crop,
    required this.expertsBusy,
    required this.errorMessage,
    required this.onRetry,
    required this.onCancel,
  });

  final Crop crop;
  final bool expertsBusy;
  final String? errorMessage;
  final VoidCallback onRetry;
  final VoidCallback onCancel;

  @override
  State<_MatchingIndicator> createState() => _MatchingIndicatorState();
}

class _MatchingIndicatorState extends State<_MatchingIndicator>
    with SingleTickerProviderStateMixin {
  late final AnimationController _pulseController;

  @override
  void initState() {
    super.initState();
    _pulseController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 1400),
    );
    if (widget.errorMessage == null) {
      _pulseController.repeat(reverse: true);
    }
  }

  @override
  void didUpdateWidget(covariant _MatchingIndicator oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (widget.errorMessage != null && _pulseController.isAnimating) {
      _pulseController.stop();
    } else if (widget.errorMessage == null && !_pulseController.isAnimating) {
      _pulseController.repeat(reverse: true);
    }
  }

  @override
  void dispose() {
    _pulseController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    if (widget.errorMessage != null) {
      return Center(
        child: Padding(
          padding: const EdgeInsets.all(AppSpacing.lg),
          child: MinimalCard(
            radius: 28,
            backgroundColor: AppColors.surfaceFaint,
            softShadow: false,
            padding: const EdgeInsets.all(24),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Container(
                  width: 72,
                  height: 72,
                  decoration: BoxDecoration(
                    color: widget.expertsBusy
                        ? AppColors.warningBg
                        : AppColors.dangerBg,
                    shape: BoxShape.circle,
                  ),
                  child: Icon(
                    widget.expertsBusy
                        ? Icons.schedule_rounded
                        : Icons.wifi_off_rounded,
                    size: 32,
                    color: widget.expertsBusy
                        ? AppColors.warningText
                        : AppColors.danger,
                  ),
                ),
                const SizedBox(height: 16),
                Text(
                  widget.expertsBusy
                      ? 'सध्या सर्व कृषी तज्ज्ञ व्यस्त आहेत'
                      : 'तज्ज्ञ जोडण्यात अडचण आली',
                  textAlign: TextAlign.center,
                  style: const TextStyle(
                    fontSize: 18,
                    fontWeight: FontWeight.w700,
                    color: AppColors.textPrimary,
                  ),
                ),
                const SizedBox(height: 8),
                Text(
                  widget.errorMessage!,
                  textAlign: TextAlign.center,
                  style: const TextStyle(
                    fontSize: 13.5,
                    color: AppColors.textSecondary,
                    height: 1.45,
                  ),
                ),
                const SizedBox(height: 20),
                PrimaryButton(
                  label: 'Retry',
                  icon: Icons.refresh_rounded,
                  onPressed: widget.onRetry,
                ),
                const SizedBox(height: 10),
                SecondaryButton(
                  label: 'Back',
                  onPressed: widget.onCancel,
                ),
              ],
            ),
          ),
        ),
      );
    }

    return Center(
      child: Padding(
        padding: const EdgeInsets.all(AppSpacing.xl),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            AnimatedBuilder(
              animation: _pulseController,
              builder: (context, child) {
                final scale = 0.94 + (_pulseController.value * 0.12);
                return Transform.scale(
                  scale: scale,
                  child: Container(
                    width: 112,
                    height: 112,
                    decoration: BoxDecoration(
                      color: AppColors.surfaceFaint,
                      shape: BoxShape.circle,
                      border: Border.all(color: AppColors.border),
                    ),
                    padding: const EdgeInsets.all(14),
                    child: Container(
                      decoration: BoxDecoration(
                        color: AppColors.surfaceMuted,
                        shape: BoxShape.circle,
                        border: Border.all(color: AppColors.border),
                      ),
                      child: child,
                    ),
                  ),
                );
              },
              child: const Center(
                child: SizedBox(
                  width: 34,
                  height: 34,
                  child: CircularProgressIndicator(
                    strokeWidth: 2.8,
                    color: AppColors.primary,
                  ),
                ),
              ),
            ),
            const SizedBox(height: AppSpacing.lg),
            StatusPill(
              label: widget.crop.nameMarathi,
              icon: widget.crop.icon,
              backgroundColor: AppColors.surfaceFaint,
            ),
            const SizedBox(height: 14),
            Text(
              '${widget.crop.nameMarathi} पिकासाठी तज्ज्ञ शोधत आहोत...',
              textAlign: TextAlign.center,
              style: const TextStyle(
                fontSize: 18.5,
                fontWeight: FontWeight.w700,
                color: AppColors.textPrimary,
              ),
            ),
            const SizedBox(height: 8),
            const Text(
              'कृपया थोडा वेळ थांबा, उपलब्ध कृषी तज्ज्ञ जोडले जात आहेत.',
              textAlign: TextAlign.center,
              style: TextStyle(
                fontSize: 13.5,
                color: AppColors.textSecondary,
                height: 1.5,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _MatchedExpertConfirmation extends StatelessWidget {
  const _MatchedExpertConfirmation({
    super.key,
    required this.crop,
    required this.expert,
    required this.pricing,
    required this.selectedMinutes,
    required this.effectiveFee,
    required this.onMinutesChanged,
    required this.farmerNotifier,
    required this.paymentMethod,
    required this.isConnecting,
    required this.errorMessage,
    required this.issueNote,
    required this.attachedPhotoCount,
    required this.onOpenWallet,
    required this.onPaymentChanged,
    required this.onConnect,
    required this.onCancel,
  });

  final Crop crop;
  final Expert expert;
  final ConsultationPricing pricing;
  final int selectedMinutes;
  final int effectiveFee;
  final ValueChanged<int> onMinutesChanged;
  final ValueNotifier<FarmerUser> farmerNotifier;
  final PaymentMethod paymentMethod;
  final bool isConnecting;
  final String? errorMessage;
  final String? issueNote;
  final int attachedPhotoCount;
  final VoidCallback onOpenWallet;
  final ValueChanged<PaymentMethod> onPaymentChanged;
  final VoidCallback onConnect;
  final VoidCallback onCancel;

  @override
  Widget build(BuildContext context) {
    return ValueListenableBuilder<FarmerUser>(
      valueListenable: farmerNotifier,
      builder: (context, farmer, _) {
        final canUseWallet = farmer.walletBalance >= effectiveFee;

        return Column(
      children: [
        Expanded(
          child: ListView(
            padding: const EdgeInsets.all(AppSpacing.lg),
            children: [
              const Align(
                alignment: Alignment.centerLeft,
                child: StatusPill(
                  label: 'कृषी तज्ज्ञ उपलब्ध आहेत',
                  dotColor: AppColors.onlineDot,
                ),
              ),
              const SizedBox(height: 14),
              MinimalCard(
                radius: 26,
                padding: const EdgeInsets.all(18),
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Container(
                      padding: const EdgeInsets.all(3),
                      decoration: BoxDecoration(
                        shape: BoxShape.circle,
                        border: Border.all(
                          color: AppColors.onlineDot.withValues(alpha: 0.6),
                          width: 1.5,
                        ),
                      ),
                      child: CircleAvatar(
                        radius: 28,
                        backgroundColor: AppColors.surfaceMuted,
                        child: Text(
                          expert.initials,
                          style: const TextStyle(
                            fontSize: 16,
                            fontWeight: FontWeight.w700,
                            color: AppColors.primary,
                          ),
                        ),
                      ),
                    ),
                    const SizedBox(width: 14),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            expert.nameMarathi,
                            style: const TextStyle(
                              fontSize: 17.5,
                              fontWeight: FontWeight.w700,
                              color: AppColors.textPrimary,
                            ),
                          ),
                          const SizedBox(height: 3),
                          Text(
                            expert.specialtyMarathi,
                            style: const TextStyle(
                              fontSize: 13,
                              fontWeight: FontWeight.w600,
                              color: AppColors.primary,
                            ),
                          ),
                          const SizedBox(height: 4),
                          Text(
                            expert.qualificationMarathi,
                            style: const TextStyle(
                              fontSize: 12,
                              color: AppColors.textSecondary,
                            ),
                          ),
                          const SizedBox(height: 10),
                          Wrap(
                            spacing: 8,
                            runSpacing: 6,
                            children: [
                              StatusPill(
                                label: '${expert.experienceYears} वर्षे अनुभव',
                                backgroundColor: AppColors.surfaceFaint,
                                textColor: AppColors.textPrimary,
                              ),
                              StatusPill(
                                label: '${expert.rating} ★',
                                backgroundColor: AppColors.surfaceFaint,
                                textColor: AppColors.primary,
                              ),
                            ],
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: AppSpacing.md),
              // Dynamic Timing & Fee Card
              MinimalCard(
                backgroundColor: AppColors.surfaceFaint,
                radius: AppRadii.lg,
                softShadow: false,
                padding: const EdgeInsets.all(18),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        const Expanded(
                          child: Text(
                            'सल्ला वेळ व शुल्क',
                            style: TextStyle(
                              fontSize: 14.5,
                              fontWeight: FontWeight.w700,
                              color: AppColors.textPrimary,
                            ),
                          ),
                        ),
                        const SizedBox(width: 8),
                        StatusPill(
                          label: 'दर: ₹15 / 5 मि.',
                          backgroundColor: AppColors.background,
                          textColor: AppColors.primary,
                        ),
                      ],
                    ),
                    const SizedBox(height: 12),
                    // Stepper: [-] [ 5 मिनिटे ] [+]
                    Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 10,
                        vertical: 8,
                      ),
                      decoration: BoxDecoration(
                        color: AppColors.background,
                        borderRadius: BorderRadius.circular(16),
                        border: Border.all(color: AppColors.border),
                      ),
                      child: Row(
                        children: [
                          _DurationStepButton(
                            icon: Icons.remove_rounded,
                            tooltip: 'वेळ कमी करा (किमान ५ मि.)',
                            enabled: selectedMinutes > 5,
                            onPressed: () =>
                                onMinutesChanged(selectedMinutes - 5),
                          ),
                          Expanded(
                            child: Column(
                              children: [
                                Text(
                                  '$selectedMinutes मिनिटे',
                                  style: AppTheme.displayFont(
                                    fontSize: 18,
                                    fontWeight: FontWeight.w800,
                                    color: AppColors.textPrimary,
                                  ),
                                ),
                                const SizedBox(height: 2),
                                Text(
                                  selectedMinutes == 5
                                      ? 'किमान ५ मिनिटे आवश्यक'
                                      : 'गरजेनुसार वाढवता येईल',
                                  style: TextStyle(
                                    fontSize: 11,
                                    color: selectedMinutes == 5
                                        ? AppColors.primary
                                        : AppColors.textHint,
                                    fontWeight: FontWeight.w500,
                                  ),
                                ),
                              ],
                            ),
                          ),
                          _DurationStepButton(
                            icon: Icons.add_rounded,
                            tooltip: '५ मिनिटे वाढवा',
                            enabled: true,
                            onPressed: () =>
                                onMinutesChanged(selectedMinutes + 5),
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(height: 12),
                    // Quick Preset Chips
                    SingleChildScrollView(
                      scrollDirection: Axis.horizontal,
                      child: Row(
                        children: [
                          for (final preset in const [5, 10, 15, 20, 30])
                            Padding(
                              padding: const EdgeInsets.only(right: 8),
                              child: _DurationPresetChip(
                                minutes: preset,
                                fee: ConsultationPricing.calculateDynamicFee(
                                  preset,
                                ),
                                isSelected: selectedMinutes == preset,
                                onTap: () => onMinutesChanged(preset),
                              ),
                            ),
                        ],
                      ),
                    ),
                    const Divider(height: 24),
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              const Text(
                                'एकूण सल्ला शुल्क',
                                style: TextStyle(
                                  fontSize: 14,
                                  fontWeight: FontWeight.w700,
                                  color: AppColors.textPrimary,
                                ),
                              ),
                              Text(
                                '$selectedMinutes मिनिटांसाठी (₹3 प्रति मिनिट)',
                                style: const TextStyle(
                                  fontSize: 11.5,
                                  color: AppColors.textSecondary,
                                ),
                              ),
                            ],
                          ),
                        ),
                        const SizedBox(width: 12),
                        Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 16,
                            vertical: 6,
                          ),
                          decoration: BoxDecoration(
                            color: AppColors.background,
                            borderRadius: BorderRadius.circular(14),
                            border: Border.all(
                              color: AppColors.primary.withValues(alpha: 0.3),
                            ),
                          ),
                          child: Text(
                            '₹$effectiveFee',
                            style: AppTheme.displayFont(
                              fontSize: 20,
                              fontWeight: FontWeight.w800,
                              color: AppColors.primary,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
              const SizedBox(height: AppSpacing.md),
              MinimalCard(
                backgroundColor: AppColors.surfaceFaint,
                radius: AppRadii.lg,
                softShadow: false,
                padding: const EdgeInsets.all(18),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Text(
                      'सल्ला तपशील',
                      style: TextStyle(
                        fontSize: 14.5,
                        fontWeight: FontWeight.w700,
                        color: AppColors.textPrimary,
                      ),
                    ),
                    const SizedBox(height: 12),
                    _DetailRow(label: 'निवडलेले पीक', value: crop.nameMarathi),
                    if (issueNote != null) ...[
                      const SizedBox(height: 8),
                      _DetailRow(label: 'समस्या', value: issueNote!),
                    ],
                    if (attachedPhotoCount > 0) ...[
                      const SizedBox(height: 8),
                      _DetailRow(
                        label: 'जोडलेले फोटो',
                        value: '$attachedPhotoCount फोटो',
                      ),
                    ],
                    const SizedBox(height: 8),
                    const _DetailRow(
                      label: 'संपर्क प्रकार',
                      value: 'व्हिडिओ कॉल + थेट चॅट',
                    ),
                    const SizedBox(height: 8),
                    _DetailRow(
                      label: 'निवडलेली वेळ मर्यादा',
                      value: '$selectedMinutes मिनिटे',
                    ),
                  ],
                ),
              ),
              const SizedBox(height: AppSpacing.md),
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  const Expanded(
                    child: Text(
                      'पेमेंट पद्धत निवडा',
                      style: TextStyle(
                        fontSize: 14,
                        fontWeight: FontWeight.w700,
                        color: AppColors.textPrimary,
                      ),
                    ),
                  ),
                  TextButton(
                    onPressed: onOpenWallet,
                    child: Text(
                      'Add Money',
                      style: AppTheme.displayFont(
                        fontSize: 13,
                        fontWeight: FontWeight.w700,
                        color: AppColors.primary,
                      ),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 6),
              _PaymentOptionCard(
                title: 'शेतीवैद्य वॉलेट',
                subtitle: canUseWallet
                    ? 'उपलब्ध शिल्लक: ₹${farmer.walletBalance}'
                    : 'अपुरी शिल्लक (₹${farmer.walletBalance} • आवश्यक: ₹$effectiveFee)',
                icon: Icons.account_balance_wallet_outlined,
                selected: paymentMethod == PaymentMethod.wallet,
                enabled: canUseWallet,
                onTap: () => onPaymentChanged(PaymentMethod.wallet),
              ),
              const SizedBox(height: 10),
              _PaymentOptionCard(
                title: 'UPI पेमेंट',
                subtitle: 'Google Pay / PhonePe / BHIM UPI',
                icon: Icons.qr_code_2_rounded,
                selected: paymentMethod == PaymentMethod.upi,
                enabled: true,
                onTap: () => onPaymentChanged(PaymentMethod.upi),
              ),
              if (errorMessage != null) ...[
                const SizedBox(height: 12),
                Text(
                  errorMessage!,
                  style: const TextStyle(color: AppColors.danger, fontSize: 13),
                ),
              ],
            ],
          ),
        ),
        Container(
          padding: const EdgeInsets.fromLTRB(
            AppSpacing.lg,
            14,
            AppSpacing.lg,
            AppSpacing.md,
          ),
          decoration: BoxDecoration(
            color: AppColors.background,
            borderRadius: const BorderRadius.vertical(
              top: Radius.circular(AppRadii.xl),
            ),
            border: const Border(top: BorderSide(color: AppColors.border)),
            boxShadow: [
              BoxShadow(
                color: AppColors.primary.withValues(alpha: 0.05),
                blurRadius: 18,
                offset: const Offset(0, -6),
              ),
            ],
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              PrimaryButton(
                label: 'Pay ₹$effectiveFee & Connect',
                icon: Icons.videocam_rounded,
                isLoading: isConnecting,
                onPressed: onConnect,
              ),
              const SizedBox(height: 6),
              SizedBox(
                width: double.infinity,
                child: TextButton(
                  onPressed: isConnecting ? null : onCancel,
                  style: TextButton.styleFrom(shape: const StadiumBorder()),
                  child: Text(
                    'Cancel',
                    style: AppTheme.displayFont(
                      color: AppColors.textSecondary,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ),
              ),
            ],
          ),
        ),
      ],
    );
      },
    );
  }
}

class _DetailRow extends StatelessWidget {
  const _DetailRow({required this.label, required this.value});

  final String label;
  final String value;

  @override
  Widget build(BuildContext context) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Expanded(
          child: Text(
            label,
            style: const TextStyle(fontSize: 13, color: AppColors.textSecondary),
          ),
        ),
        const SizedBox(width: 12),
        Flexible(
          child: Text(
            value,
            textAlign: TextAlign.end,
            style: const TextStyle(
              fontSize: 13,
              fontWeight: FontWeight.w600,
              color: AppColors.textPrimary,
            ),
          ),
        ),
      ],
    );
  }
}

class _PaymentOptionCard extends StatelessWidget {
  const _PaymentOptionCard({
    required this.title,
    required this.subtitle,
    required this.icon,
    required this.selected,
    required this.enabled,
    required this.onTap,
  });

  final String title;
  final String subtitle;
  final IconData icon;
  final bool selected;
  final bool enabled;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Opacity(
      opacity: enabled ? 1 : 0.5,
      child: MinimalCard(
        onTap: enabled ? onTap : null,
        radius: 22,
        softShadow: !selected,
        backgroundColor:
            selected ? AppColors.surfaceMuted : AppColors.background,
        borderColor: selected ? AppColors.primary : AppColors.border,
        borderWidth: selected ? 1.6 : 1,
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 13),
        child: Row(
          children: [
            Container(
              width: 38,
              height: 38,
              decoration: BoxDecoration(
                color: selected ? AppColors.background : AppColors.surfaceFaint,
                shape: BoxShape.circle,
                border: Border.all(color: AppColors.border),
              ),
              child: Icon(icon, size: 19, color: AppColors.primary),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    title,
                    style: const TextStyle(
                      fontSize: 14,
                      fontWeight: FontWeight.w700,
                      color: AppColors.textPrimary,
                    ),
                  ),
                  Text(
                    subtitle,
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
              color: selected ? AppColors.primary : AppColors.textHint,
              size: 21,
            ),
          ],
        ),
      ),
    );
  }
}

class _DurationStepButton extends StatelessWidget {
  const _DurationStepButton({
    required this.icon,
    required this.tooltip,
    required this.enabled,
    required this.onPressed,
  });

  final IconData icon;
  final String tooltip;
  final bool enabled;
  final VoidCallback onPressed;

  @override
  Widget build(BuildContext context) {
    return Material(
      color: enabled ? AppColors.surfaceMuted : AppColors.surfaceFaint,
      shape: const CircleBorder(),
      child: InkWell(
        customBorder: const CircleBorder(),
        onTap: enabled ? onPressed : null,
        child: Tooltip(
          message: tooltip,
          child: Padding(
            padding: const EdgeInsets.all(8),
            child: Icon(
              icon,
              size: 20,
              color: enabled ? AppColors.primary : AppColors.textHint,
            ),
          ),
        ),
      ),
    );
  }
}

class _DurationPresetChip extends StatelessWidget {
  const _DurationPresetChip({
    required this.minutes,
    required this.fee,
    required this.isSelected,
    required this.onTap,
  });

  final int minutes;
  final int fee;
  final bool isSelected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(12),
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
        decoration: BoxDecoration(
          color: isSelected ? AppColors.primary : AppColors.background,
          borderRadius: BorderRadius.circular(12),
          border: Border.all(
            color: isSelected ? AppColors.primary : AppColors.border,
            width: isSelected ? 1.5 : 1,
          ),
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(
              '$minutes मि.',
              style: TextStyle(
                fontSize: 12,
                fontWeight: FontWeight.w700,
                color: isSelected ? Colors.white : AppColors.textPrimary,
              ),
            ),
            const SizedBox(width: 4),
            Text(
              '₹$fee',
              style: TextStyle(
                fontSize: 11,
                fontWeight: FontWeight.w600,
                color: isSelected
                    ? Colors.white.withValues(alpha: 0.9)
                    : AppColors.primary,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
