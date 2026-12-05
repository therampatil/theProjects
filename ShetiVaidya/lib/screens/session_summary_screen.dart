import 'package:flutter/material.dart';
import 'package:sheti_vaidya/models/models.dart';
import 'package:sheti_vaidya/services/sheti_vaidya_repository.dart';
import 'package:sheti_vaidya/theme/app_theme.dart';
import 'package:sheti_vaidya/widgets/minimal_ui.dart';

/// Displays consultation summary, expert takeaway advice, fee paid, and rating.
class SessionSummaryScreen extends StatefulWidget {
  const SessionSummaryScreen({
    super.key,
    required this.repository,
    required this.record,
    required this.endedByTimeout,
  });

  final ShetiVaidyaRepository repository;
  final ConsultationRecord record;
  final bool endedByTimeout;

  @override
  State<SessionSummaryScreen> createState() => _SessionSummaryScreenState();
}

class _SessionSummaryScreenState extends State<SessionSummaryScreen> {
  late int _rating;

  @override
  void initState() {
    super.initState();
    _rating = widget.record.rating;
  }

  String get _ratingLabel => switch (_rating) {
        5 => 'उत्कृष्ट सल्ला!',
        4 => 'खूप छान!',
        3 => 'समाधानकारक',
        _ => 'अभिप्रायाबद्दल धन्यवाद',
      };

  Future<void> _updateRating(int star) async {
    setState(() => _rating = star);
    await widget.repository.updateConsultationRating(
      recordId: widget.record.id,
      rating: star,
    );
  }

  @override
  Widget build(BuildContext context) {
    final record = widget.record;

    return Scaffold(
      body: ResponsiveShell(
        child: Container(
          decoration: const BoxDecoration(
            gradient: LinearGradient(
              begin: Alignment.topCenter,
              end: Alignment(0, 0.35),
              colors: [AppColors.surfaceGlow, AppColors.background],
            ),
          ),
          child: SafeArea(
            child: Column(
              children: [
                Expanded(
                  child: SingleChildScrollView(
                    padding: const EdgeInsets.fromLTRB(
                      AppSpacing.lg,
                      AppSpacing.xl,
                      AppSpacing.lg,
                      AppSpacing.md,
                    ),
                    child: Column(
                      children: [
                        Container(
                          width: 92,
                          height: 92,
                          padding: const EdgeInsets.all(10),
                          decoration: BoxDecoration(
                            color: AppColors.surfaceFaint,
                            shape: BoxShape.circle,
                            border: Border.all(color: AppColors.border),
                          ),
                          child: Container(
                            decoration: BoxDecoration(
                              color: AppColors.surfaceMuted,
                              shape: BoxShape.circle,
                              border: Border.all(color: AppColors.border),
                            ),
                            child: Icon(
                              widget.endedByTimeout
                                  ? Icons.timer_off_outlined
                                  : Icons.check_rounded,
                              size: 34,
                              color: AppColors.primary,
                            ),
                          ),
                        ),
                        const SizedBox(height: AppSpacing.md),
                        Text(
                          widget.endedByTimeout
                              ? 'सल्ला वेळ मर्यादा पूर्ण झाली'
                              : 'सल्लामसलत पूर्ण झाली',
                          textAlign: TextAlign.center,
                          style: const TextStyle(
                            fontSize: 23,
                            fontWeight: FontWeight.w800,
                            color: AppColors.textPrimary,
                          ),
                        ),
                        const SizedBox(height: 6),
                        Text(
                          widget.endedByTimeout
                              ? '${record.totalDuration.inMinutes >= 1 ? '${record.totalDuration.inMinutes} मिनिटांची' : '${record.totalDuration.inSeconds} सेकंदांची'} सल्ला वेळ पूर्ण झाल्यामुळे कॉल समाप्त झाला.'
                              : 'तुमचा कृषी सल्ला यशस्वीरित्या पूर्ण झाला आहे.',
                          textAlign: TextAlign.center,
                          style: const TextStyle(
                            fontSize: 13.5,
                            color: AppColors.textSecondary,
                            height: 1.5,
                          ),
                        ),
                        const SizedBox(height: AppSpacing.lg),
                        MinimalCard(
                          backgroundColor: AppColors.surfaceFaint,
                          radius: 26,
                          softShadow: false,
                          padding: const EdgeInsets.all(18),
                          child: Column(
                            children: [
                              _SummaryRow(
                                label: 'कृषी तज्ज्ञ',
                                value: record.expert.nameMarathi,
                              ),
                              const SizedBox(height: 10),
                              _SummaryRow(
                                label: 'निवडलेले पीक',
                                value: record.crop.nameMarathi,
                              ),
                              const SizedBox(height: 10),
                              _SummaryRow(
                                label: 'वापरलेला वेळ',
                                value:
                                    '${formatClockDuration(record.usedDuration)} / ${formatClockDuration(record.totalDuration)}',
                              ),
                              const SizedBox(height: 10),
                              _SummaryRow(
                                label: 'पेमेंट माध्यम',
                                value:
                                    record.paymentMethod == PaymentMethod.wallet
                                        ? 'शेतीवैद्य वॉलेट'
                                        : 'UPI पेमेंट',
                              ),
                              const Divider(height: 24),
                              Row(
                                mainAxisAlignment:
                                    MainAxisAlignment.spaceBetween,
                                children: [
                                  const Expanded(
                                    child: Text(
                                      'भरलेले शुल्क',
                                      style: TextStyle(
                                        fontSize: 14,
                                        fontWeight: FontWeight.w700,
                                        color: AppColors.textPrimary,
                                      ),
                                    ),
                                  ),
                                  const SizedBox(width: 12),
                                  Container(
                                    padding: const EdgeInsets.symmetric(
                                      horizontal: 14,
                                      vertical: 6,
                                    ),
                                    decoration: BoxDecoration(
                                      color: AppColors.background,
                                      borderRadius: BorderRadius.circular(14),
                                      border:
                                          Border.all(color: AppColors.border),
                                    ),
                                    child: Text(
                                      '₹${record.feePaid}',
                                      style: AppTheme.displayFont(
                                        fontSize: 18,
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
                          backgroundColor: AppColors.surfaceMuted,
                          radius: AppRadii.lg,
                          softShadow: false,
                          padding: const EdgeInsets.all(16),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              const Row(
                                children: [
                                  Icon(
                                    Icons.description_outlined,
                                    size: 18,
                                    color: AppColors.primary,
                                  ),
                                  SizedBox(width: 8),
                                  Text(
                                    'तज्ज्ञांचा सल्ला व टिप',
                                    style: TextStyle(
                                      fontSize: 13.5,
                                      fontWeight: FontWeight.w700,
                                      color: AppColors.primary,
                                    ),
                                  ),
                                ],
                              ),
                              const SizedBox(height: 8),
                              Text(
                                record.adviceSummaryMarathi,
                                style: const TextStyle(
                                  fontSize: 13,
                                  color: AppColors.textPrimary,
                                  height: 1.5,
                                ),
                              ),
                              const SizedBox(height: 10),
                              Align(
                                alignment: Alignment.centerRight,
                                child: TextButton.icon(
                                  onPressed: () {
                                    ScaffoldMessenger.of(context).showSnackBar(
                                      const SnackBar(
                                        content: Text(
                                          'सल्ला व औषध शिफारसी जतन करण्यात आल्या!',
                                        ),
                                      ),
                                    );
                                  },
                                  icon: const Icon(
                                    Icons.share_outlined,
                                    size: 16,
                                  ),
                                  label: const Text('Share Advice'),
                                  style: TextButton.styleFrom(
                                    foregroundColor: AppColors.primary,
                                    padding: const EdgeInsets.symmetric(
                                      horizontal: 10,
                                      vertical: 4,
                                    ),
                                  ),
                                ),
                              ),
                            ],
                          ),
                        ),
                        const SizedBox(height: AppSpacing.md),
                        MinimalCard(
                          radius: AppRadii.lg,
                          padding: const EdgeInsets.symmetric(
                            horizontal: 16,
                            vertical: 16,
                          ),
                          child: Column(
                            children: [
                              const Text(
                                'हा सल्ला कसा वाटला?',
                                style: TextStyle(
                                  fontSize: 14,
                                  fontWeight: FontWeight.w700,
                                  color: AppColors.textPrimary,
                                ),
                              ),
                              const SizedBox(height: 6),
                              Row(
                                mainAxisAlignment: MainAxisAlignment.center,
                                children: List.generate(5, (index) {
                                  final star = index + 1;
                                  return IconButton(
                                    onPressed: () => _updateRating(star),
                                    icon: Icon(
                                      star <= _rating
                                          ? Icons.star_rounded
                                          : Icons.star_outline_rounded,
                                      size: 32,
                                      color: star <= _rating
                                          ? AppColors.primary
                                          : AppColors.textHint,
                                    ),
                                  );
                                }),
                              ),
                              Text(
                                _ratingLabel,
                                style: const TextStyle(
                                  fontSize: 12.5,
                                  fontWeight: FontWeight.w600,
                                  color: AppColors.primary,
                                ),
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
                    label: 'Back to Home',
                    icon: Icons.home_outlined,
                    onPressed: () {
                      Navigator.of(context).popUntil((route) => route.isFirst);
                    },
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

class _SummaryRow extends StatelessWidget {
  const _SummaryRow({required this.label, required this.value});

  final String label;
  final String value;

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Flexible(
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
