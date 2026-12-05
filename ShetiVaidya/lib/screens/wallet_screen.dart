import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:sheti_vaidya/models/models.dart';
import 'package:sheti_vaidya/screens/upi_payment_screen.dart';
import 'package:sheti_vaidya/services/sheti_vaidya_repository.dart';
import 'package:sheti_vaidya/theme/app_theme.dart';
import 'package:sheti_vaidya/widgets/minimal_ui.dart';

/// Wallet top-up and payment transaction history screen.
class WalletScreen extends StatefulWidget {
  const WalletScreen({
    super.key,
    required this.repository,
    required this.farmerNotifier,
  });

  final ShetiVaidyaRepository repository;
  final ValueNotifier<FarmerUser> farmerNotifier;

  @override
  State<WalletScreen> createState() => _WalletScreenState();
}

class _WalletScreenState extends State<WalletScreen> {
  static const List<int> _presetAmounts = [50, 100, 200, 500];
  static const List<({String id, String title, String subtitle, IconData icon})>
      _paymentMethods = [
    (
      id: 'UPI',
      title: 'UPI पेमेंट',
      subtitle: 'Google Pay / PhonePe / BHIM UPI',
      icon: Icons.qr_code_2_rounded,
    ),
    (
      id: 'Card',
      title: 'डेबिट / RuPay कार्ड',
      subtitle: 'सर्व बँक कार्ड्स स्वीकारले जातात',
      icon: Icons.credit_card_rounded,
    ),
    (
      id: 'Net Banking',
      title: 'नेट बँकिंग',
      subtitle: 'SBI, HDFC, बँक ऑफ महाराष्ट्र इ.',
      icon: Icons.account_balance_outlined,
    ),
  ];

  final TextEditingController _customAmountController = TextEditingController();
  late Future<List<WalletTransaction>> _transactionsFuture;
  int _selectedPreset = 100;
  String _selectedMethod = 'UPI';
  bool _isAdding = false;

  @override
  void initState() {
    super.initState();
    _transactionsFuture = widget.repository.fetchWalletTransactions();
  }

  @override
  void dispose() {
    _customAmountController.dispose();
    super.dispose();
  }

  int get _effectiveAmount {
    final custom = int.tryParse(_customAmountController.text.trim());
    if (custom != null && custom > 0) return custom;
    return _selectedPreset;
  }

  Future<void> _addMoney() async {
    final amount = _effectiveAmount;
    if (amount < 10) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('कृपया किमान ₹10 रक्कम निवडा.')),
      );
      return;
    }

    if (_selectedMethod == 'UPI') {
      final success = await Navigator.of(context).push<bool>(
        MaterialPageRoute<bool>(
          builder: (_) => UpiPaymentScreen(
            amount: amount,
            titleMarathi: 'वॉलेट रिचार्ज',
            subtitleMarathi: 'UPI द्वारे शिल्लक जमा',
          ),
        ),
      );
      if (success != true) {
        return;
      }
    }

    setState(() => _isAdding = true);
    try {
      final updated = await widget.repository.topUpWallet(
        farmer: widget.farmerNotifier.value,
        amount: amount,
        methodLabel: _selectedMethod,
      );
      widget.farmerNotifier.value = updated;
      if (!mounted) return;
      _customAmountController.clear();
      setState(() {
        _isAdding = false;
        _transactionsFuture = widget.repository.fetchWalletTransactions();
      });
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('₹$amount वॉलेटमध्ये यशस्वीरित्या जमा झाले!'),
        ),
      );
    } finally {
      if (mounted) {
        setState(() => _isAdding = false);
      }
    }
  }

  String _formatDate(DateTime date) {
    final now = DateTime.now();
    final diff = DateTime(now.year, now.month, now.day)
        .difference(DateTime(date.year, date.month, date.day))
        .inDays;
    if (diff == 0) return 'आज';
    if (diff == 1) return 'काल';
    return '${date.day}/${date.month}/${date.year}';
  }

  @override
  Widget build(BuildContext context) {
    final pricing = widget.repository.defaultPricing;

    return Scaffold(
      appBar: AppBar(
        title: const Text('वॉलेट व पेमेंट'),
      ),
      body: ResponsiveShell(
        child: SafeArea(
          child: ListView(
            padding: const EdgeInsets.fromLTRB(
              AppSpacing.lg,
              AppSpacing.sm,
              AppSpacing.lg,
              AppSpacing.xl,
            ),
            children: [
              ValueListenableBuilder<FarmerUser>(
                valueListenable: widget.farmerNotifier,
                builder: (context, farmer, _) {
                  return MinimalCard(
                    backgroundColor: AppColors.surfaceFaint,
                    borderColor: AppColors.borderStrong,
                    borderWidth: 1.6,
                    radius: 26,
                    softShadow: false,
                    padding: const EdgeInsets.all(20),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            const Expanded(
                              child: Text(
                                'उपलब्ध वॉलेट शिल्लक',
                                style: TextStyle(
                                  fontSize: 13.5,
                                  fontWeight: FontWeight.w600,
                                  color: AppColors.textSecondary,
                                ),
                              ),
                            ),
                            const SizedBox(width: 8),
                            StatusPill(
                              label:
                                  '₹${pricing.feeInRupees} / ${pricing.duration.inMinutes} मि.',
                              backgroundColor: AppColors.background,
                            ),
                          ],
                        ),
                        const SizedBox(height: 8),
                        Text(
                          '₹${farmer.walletBalance}',
                          style: AppTheme.displayFont(
                            fontSize: 34,
                            fontWeight: FontWeight.w800,
                            color: AppColors.primary,
                          ),
                        ),
                        const SizedBox(height: 6),
                        const Text(
                          'सल्ला शुल्कासाठी झटपट पेमेंट करण्याकरिता वॉलेट वापरा.',
                          style: TextStyle(
                            fontSize: 12.5,
                            color: AppColors.textSecondary,
                          ),
                        ),
                      ],
                    ),
                  );
                },
              ),
              const SizedBox(height: AppSpacing.lg),
              const Text(
                'वॉलेटमध्ये पैसे जोडा',
                style: TextStyle(
                  fontSize: 16,
                  fontWeight: FontWeight.w700,
                  color: AppColors.textPrimary,
                ),
              ),
              const SizedBox(height: 10),
              Wrap(
                spacing: 10,
                runSpacing: 10,
                children: _presetAmounts.map((amt) {
                  final selected =
                      _customAmountController.text.trim().isEmpty &&
                          _selectedPreset == amt;
                  return ChoiceChip(
                    label: Text('+ ₹$amt'),
                    selected: selected,
                    onSelected: (_) {
                      setState(() {
                        _selectedPreset = amt;
                        _customAmountController.clear();
                      });
                    },
                    showCheckmark: false,
                    backgroundColor: AppColors.background,
                    selectedColor: AppColors.surfaceMuted,
                    side: BorderSide(
                      color: selected ? AppColors.primary : AppColors.border,
                      width: selected ? 1.8 : 1.4,
                    ),
                    labelStyle: AppTheme.displayFont(
                      fontSize: 13.5,
                      fontWeight: FontWeight.w700,
                      color: selected ? AppColors.primary : AppColors.textPrimary,
                    ),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(AppRadii.pill),
                    ),
                  );
                }).toList(),
              ),
              const SizedBox(height: 12),
              TextField(
                controller: _customAmountController,
                keyboardType: TextInputType.number,
                onChanged: (_) => setState(() {}),
                inputFormatters: [
                  FilteringTextInputFormatter.digitsOnly,
                  LengthLimitingTextInputFormatter(5),
                ],
                decoration: const InputDecoration(
                  hintText: 'इतर रक्कम टाका (उदा. 150)...',
                  prefixText: '₹ ',
                  prefixStyle: TextStyle(
                    fontWeight: FontWeight.w700,
                    color: AppColors.primary,
                    fontSize: 15,
                  ),
                ),
              ),
              const SizedBox(height: AppSpacing.md),
              const Text(
                'पेमेंट माध्यम निवडा',
                style: TextStyle(
                  fontSize: 14,
                  fontWeight: FontWeight.w700,
                  color: AppColors.textPrimary,
                ),
              ),
              const SizedBox(height: 10),
              ..._paymentMethods.map((method) {
                final selected = _selectedMethod == method.id;
                return Padding(
                  padding: const EdgeInsets.only(bottom: 10),
                  child: MinimalCard(
                    onTap: () => setState(() => _selectedMethod = method.id),
                    radius: 20,
                    softShadow: !selected,
                    backgroundColor: selected
                        ? AppColors.surfaceMuted
                        : AppColors.background,
                    borderColor: selected ? AppColors.primary : AppColors.border,
                    borderWidth: selected ? 1.8 : 1.4,
                    padding: const EdgeInsets.symmetric(
                      horizontal: 14,
                      vertical: 12,
                    ),
                    child: Row(
                      children: [
                        Container(
                          width: 38,
                          height: 38,
                          decoration: BoxDecoration(
                            color: selected
                                ? AppColors.background
                                : AppColors.surfaceFaint,
                            shape: BoxShape.circle,
                            border: Border.all(
                              color: AppColors.border,
                              width: 1.3,
                            ),
                          ),
                          child: Icon(
                            method.icon,
                            size: 19,
                            color: AppColors.primary,
                          ),
                        ),
                        const SizedBox(width: 12),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                method.title,
                                style: const TextStyle(
                                  fontSize: 14,
                                  fontWeight: FontWeight.w700,
                                  color: AppColors.textPrimary,
                                ),
                              ),
                              Text(
                                method.subtitle,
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
                          color:
                              selected ? AppColors.primary : AppColors.textHint,
                        ),
                      ],
                    ),
                  ),
                );
              }),
              const SizedBox(height: 6),
              PrimaryButton(
                label: 'Add ₹$_effectiveAmount',
                icon: Icons.add_circle_outline_rounded,
                isLoading: _isAdding,
                onPressed: _addMoney,
              ),
              const SizedBox(height: AppSpacing.xl),
              const Text(
                'पेमेंट व्यवहार',
                style: TextStyle(
                  fontSize: 16,
                  fontWeight: FontWeight.w700,
                  color: AppColors.textPrimary,
                ),
              ),
              const SizedBox(height: 10),
              FutureBuilder<List<WalletTransaction>>(
                future: _transactionsFuture,
                builder: (context, snapshot) {
                  if (!snapshot.hasData) {
                    return const Center(
                      child: Padding(
                        padding: EdgeInsets.all(20),
                        child: CircularProgressIndicator(
                          color: AppColors.primary,
                        ),
                      ),
                    );
                  }

                  final txns = snapshot.data!;
                  if (txns.isEmpty) {
                    return const MinimalCard(
                      backgroundColor: AppColors.surfaceFaint,
                      softShadow: false,
                      child: Text(
                        'अद्याप कोणतेही पेमेंट व्यवहार नाहीत.',
                        style: TextStyle(
                          fontSize: 13,
                          color: AppColors.textSecondary,
                        ),
                      ),
                    );
                  }

                  return Column(
                    children: txns.map((txn) {
                      return Padding(
                        padding: const EdgeInsets.only(bottom: 10),
                        child: MinimalCard(
                          radius: 20,
                          softShadow: false,
                          padding: const EdgeInsets.symmetric(
                            horizontal: 14,
                            vertical: 12,
                          ),
                          child: Row(
                            children: [
                              Container(
                                width: 38,
                                height: 38,
                                decoration: BoxDecoration(
                                  color: txn.isCredit
                                      ? AppColors.surfaceMuted
                                      : AppColors.surfaceFaint,
                                  shape: BoxShape.circle,
                                  border: Border.all(
                                    color: AppColors.border,
                                    width: 1.3,
                                  ),
                                ),
                                child: Icon(
                                  txn.isCredit
                                      ? Icons.south_west_rounded
                                      : Icons.north_east_rounded,
                                  size: 18,
                                  color: txn.isCredit
                                      ? AppColors.primary
                                      : AppColors.textSecondary,
                                ),
                              ),
                              const SizedBox(width: 12),
                              Expanded(
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Text(
                                      txn.titleMarathi,
                                      maxLines: 1,
                                      overflow: TextOverflow.ellipsis,
                                      style: const TextStyle(
                                        fontSize: 13.5,
                                        fontWeight: FontWeight.w700,
                                        color: AppColors.textPrimary,
                                      ),
                                    ),
                                    const SizedBox(height: 2),
                                    Text(
                                      '${txn.subtitleMarathi} • ${_formatDate(txn.timestamp)} • ${txn.methodLabel}',
                                      maxLines: 1,
                                      overflow: TextOverflow.ellipsis,
                                      style: const TextStyle(
                                        fontSize: 11.5,
                                        color: AppColors.textSecondary,
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                              const SizedBox(width: 8),
                              Text(
                                '${txn.isCredit ? '+' : '-'} ₹${txn.amount}',
                                style: AppTheme.displayFont(
                                  fontSize: 14.5,
                                  fontWeight: FontWeight.w800,
                                  color: txn.isCredit
                                      ? AppColors.primary
                                      : AppColors.textPrimary,
                                ),
                              ),
                            ],
                          ),
                        ),
                      );
                    }).toList(),
                  );
                },
              ),
            ],
          ),
        ),
      ),
    );
  }
}
