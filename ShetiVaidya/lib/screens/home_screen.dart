import 'package:flutter/material.dart';
import 'package:sheti_vaidya/models/models.dart';
import 'package:sheti_vaidya/screens/match_expert_screen.dart';
import 'package:sheti_vaidya/screens/profile_screen.dart';
import 'package:sheti_vaidya/screens/wallet_screen.dart';
import 'package:sheti_vaidya/screens/welcome_screen.dart';
import 'package:sheti_vaidya/services/sheti_vaidya_repository.dart';
import 'package:sheti_vaidya/theme/app_theme.dart';
import 'package:sheti_vaidya/widgets/crop_photo_widgets.dart';
import 'package:sheti_vaidya/widgets/minimal_ui.dart';

enum _HomeTab { newConsultation, history }

/// Farmer Home screen with crop selection, pre-call photos, and past consultations.
class HomeScreen extends StatefulWidget {
  const HomeScreen({
    super.key,
    required this.repository,
    required this.farmerNotifier,
  });

  final ShetiVaidyaRepository repository;
  final ValueNotifier<FarmerUser> farmerNotifier;

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  static const List<String> _quickIssues = [
    'पाने पिवळी पडत आहेत',
    'अळी / कीड दिसते',
    'बुरशी / डाग आहेत',
    'खत व पाणी नियोजन',
  ];

  final TextEditingController _noteController = TextEditingController();
  late Future<List<Crop>> _cropsFuture;
  late Future<List<ConsultationRecord>> _historyFuture;

  _HomeTab _activeTab = _HomeTab.newConsultation;
  Crop? _selectedCrop;
  String? _selectedQuickIssue;
  final List<CropPhotoDraft> _attachedPhotos = [];

  @override
  void initState() {
    super.initState();
    _cropsFuture = widget.repository.fetchCrops();
    _historyFuture = widget.repository.fetchConsultationHistory();
  }

  @override
  void dispose() {
    _noteController.dispose();
    super.dispose();
  }

  void _refreshHistory() {
    setState(() {
      _historyFuture = widget.repository.fetchConsultationHistory();
    });
  }

  void _logout() {
    Navigator.of(context).pushAndRemoveUntil(
      MaterialPageRoute<void>(
        builder: (_) => WelcomeScreen(repository: widget.repository),
      ),
      (route) => false,
    );
  }

  Future<void> _pickPreCallPhoto() async {
    if (_attachedPhotos.length >= 3) return;
    final picked = await showCropPhotoPickerSheet(
      context: context,
      options: widget.repository.sampleCropPhotos,
    );
    if (picked == null || !mounted) return;
    setState(() {
      _attachedPhotos.add(picked);
    });
  }

  Future<void> _openWallet() async {
    await Navigator.of(context).push(
      MaterialPageRoute<void>(
        builder: (_) => WalletScreen(
          repository: widget.repository,
          farmerNotifier: widget.farmerNotifier,
        ),
      ),
    );
  }

  Future<void> _openProfile() async {
    await Navigator.of(context).push(
      MaterialPageRoute<void>(
        builder: (_) => ProfileScreen(
          repository: widget.repository,
          farmerNotifier: widget.farmerNotifier,
        ),
      ),
    );
  }

  void _showConsultationDetail(ConsultationRecord record) {
    showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (ctx) => _ConsultationDetailSheet(
        record: record,
        onConsultAgain: () {
          Navigator.of(ctx).pop();
          setState(() {
            _selectedCrop = record.crop;
            _activeTab = _HomeTab.newConsultation;
          });
        },
      ),
    );
  }

  Future<void> _findExpert() async {
    final crop = _selectedCrop;
    if (crop == null) return;

    final noteParts = <String>[
      ?_selectedQuickIssue,
      if (_noteController.text.trim().isNotEmpty) _noteController.text.trim(),
    ];

    await Navigator.of(context).push(
      MaterialPageRoute<void>(
        builder: (_) => MatchExpertScreen(
          repository: widget.repository,
          farmerNotifier: widget.farmerNotifier,
          crop: crop,
          issueNote: noteParts.isEmpty ? null : noteParts.join(' • '),
          attachedPhotos: List<CropPhotoDraft>.from(_attachedPhotos),
        ),
      ),
    );

    if (mounted) {
      _refreshHistory();
    }
  }

  @override
  Widget build(BuildContext context) {
    final pricing = widget.repository.defaultPricing;

    return Scaffold(
      body: ResponsiveShell(
        child: SafeArea(
          child: Column(
            children: [
              Padding(
                padding: const EdgeInsets.fromLTRB(
                  AppSpacing.md,
                  AppSpacing.sm,
                  AppSpacing.md,
                  AppSpacing.sm,
                ),
                child: Column(
                  children: [
                    _HomeHeader(
                      farmerNotifier: widget.farmerNotifier,
                      onOpenWallet: _openWallet,
                      onOpenProfile: _openProfile,
                      onLogout: _logout,
                    ),
                    const SizedBox(height: 12),
                    PillSegmentedToggle<_HomeTab>(
                      options: const [
                        (value: _HomeTab.newConsultation, label: 'नवीन सल्ला'),
                        (value: _HomeTab.history, label: 'मागील सल्ले'),
                      ],
                      selectedValue: _activeTab,
                      onChanged: (tab) {
                        setState(() => _activeTab = tab);
                        if (tab == _HomeTab.history) {
                          _refreshHistory();
                        }
                      },
                    ),
                  ],
                ),
              ),
              Expanded(
                child: _activeTab == _HomeTab.newConsultation
                    ? _buildNewConsultationView()
                    : _buildHistoryView(),
              ),
              if (_activeTab == _HomeTab.newConsultation)
                _BottomActionBar(
                  selectedCrop: _selectedCrop,
                  pricing: pricing,
                  onFindExpert: _selectedCrop == null ? null : _findExpert,
                ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildNewConsultationView() {
    return FutureBuilder<List<Crop>>(
      future: _cropsFuture,
      builder: (context, snapshot) {
        if (!snapshot.hasData) {
          return const Center(
            child: CircularProgressIndicator(color: AppColors.primary),
          );
        }

        final crops = snapshot.data!;
        return ListView(
          padding: const EdgeInsets.fromLTRB(
            AppSpacing.lg,
            AppSpacing.sm,
            AppSpacing.lg,
            AppSpacing.lg,
          ),
          children: [
            const Text(
              'तुमचे पीक निवडा',
              style: TextStyle(
                fontSize: 23,
                fontWeight: FontWeight.w800,
                color: AppColors.textPrimary,
              ),
            ),
            const SizedBox(height: 4),
            const Text(
              'सल्ल्यासाठी खालीलपैकी एक पीक निवडा आणि तज्ज्ञ शोधा.',
              style: TextStyle(
                fontSize: 13.5,
                color: AppColors.textSecondary,
              ),
            ),
            const SizedBox(height: AppSpacing.md),
            GridView.builder(
              shrinkWrap: true,
              physics: const NeverScrollableScrollPhysics(),
              itemCount: crops.length,
              gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                crossAxisCount: 2,
                crossAxisSpacing: 12,
                mainAxisSpacing: 12,
                mainAxisExtent: 118,
              ),
              itemBuilder: (context, index) {
                final crop = crops[index];
                final selected = _selectedCrop?.id == crop.id;
                return _CropCard(
                  crop: crop,
                  selected: selected,
                  onTap: () => setState(() => _selectedCrop = crop),
                );
              },
            ),
            const SizedBox(height: AppSpacing.lg),
            const Text(
              'पिकाची समस्या (ऐच्छिक)',
              style: TextStyle(
                fontSize: 14,
                fontWeight: FontWeight.w700,
                color: AppColors.textPrimary,
              ),
            ),
            const SizedBox(height: 10),
            Wrap(
              spacing: 8,
              runSpacing: 8,
              children: _quickIssues.map((issue) {
                final isSelected = _selectedQuickIssue == issue;
                return ChoiceChip(
                  label: Text(issue),
                  selected: isSelected,
                  onSelected: (value) {
                    setState(() {
                      _selectedQuickIssue = value ? issue : null;
                    });
                  },
                  showCheckmark: false,
                  backgroundColor: AppColors.background,
                  selectedColor: AppColors.surfaceMuted,
                  padding: const EdgeInsets.symmetric(
                    horizontal: 10,
                    vertical: 8,
                  ),
                  side: BorderSide(
                    color: isSelected ? AppColors.primary : AppColors.border,
                    width: isSelected ? 1.8 : 1.4,
                  ),
                  labelStyle: TextStyle(
                    fontSize: 12.5,
                    fontWeight: isSelected ? FontWeight.w600 : FontWeight.w500,
                    color:
                        isSelected ? AppColors.primary : AppColors.textSecondary,
                  ),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(AppRadii.pill),
                  ),
                );
              }).toList(),
            ),
            const SizedBox(height: 14),
            TextField(
              controller: _noteController,
              maxLines: 2,
              minLines: 1,
              decoration: const InputDecoration(
                hintText: 'अधिक माहिती लिहा (ऐच्छिक)...',
              ),
            ),
            const SizedBox(height: AppSpacing.lg),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                const Expanded(
                  child: Text(
                    'पिकाचे फोटो जोडा (ऐच्छिक)',
                    style: TextStyle(
                      fontSize: 14,
                      fontWeight: FontWeight.w700,
                      color: AppColors.textPrimary,
                    ),
                  ),
                ),
                Text(
                  '${_attachedPhotos.length}/3',
                  style: AppTheme.displayFont(
                    fontSize: 12,
                    fontWeight: FontWeight.w600,
                    color: AppColors.textSecondary,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 10),
            SizedBox(
              height: 96,
              child: ListView(
                scrollDirection: Axis.horizontal,
                clipBehavior: Clip.none,
                children: [
                  for (var i = 0; i < _attachedPhotos.length; i++) ...[
                    CropPhotoThumbnail(
                      photo: _attachedPhotos[i],
                      onTap: () => showCropPhotoPreview(
                        context: context,
                        photo: _attachedPhotos[i],
                        cropNameMarathi: _selectedCrop?.nameMarathi,
                      ),
                      onRemove: () =>
                          setState(() => _attachedPhotos.removeAt(i)),
                    ),
                    const SizedBox(width: 10),
                  ],
                  if (_attachedPhotos.length < 3)
                    InkWell(
                      onTap: _pickPreCallPhoto,
                      borderRadius: BorderRadius.circular(18),
                      child: Container(
                        width: 112,
                        height: 88,
                        decoration: BoxDecoration(
                          color: AppColors.surfaceFaint,
                          borderRadius: BorderRadius.circular(18),
                          border: Border.all(
                            color: AppColors.border,
                            width: 1.4,
                          ),
                        ),
                        child: Column(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            const Icon(
                              Icons.add_a_photo_outlined,
                              size: 22,
                              color: AppColors.primary,
                            ),
                            const SizedBox(height: 6),
                            Text(
                              'Add Photo',
                              style: AppTheme.displayFont(
                                fontSize: 12,
                                fontWeight: FontWeight.w600,
                                color: AppColors.primary,
                              ),
                            ),
                          ],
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

  Widget _buildHistoryView() {
    return FutureBuilder<List<ConsultationRecord>>(
      future: _historyFuture,
      builder: (context, snapshot) {
        if (!snapshot.hasData) {
          return const Center(
            child: CircularProgressIndicator(color: AppColors.primary),
          );
        }

        final records = snapshot.data!;
        if (records.isEmpty) {
          return Center(
            child: Padding(
              padding: const EdgeInsets.all(AppSpacing.xl),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Container(
                    width: 68,
                    height: 68,
                    decoration: BoxDecoration(
                      color: AppColors.surfaceFaint,
                      shape: BoxShape.circle,
                      border: Border.all(color: AppColors.border),
                    ),
                    child: const Icon(
                      Icons.history_rounded,
                      size: 30,
                      color: AppColors.primary,
                    ),
                  ),
                  const SizedBox(height: 14),
                  const Text(
                    'अद्याप कोणतेही मागील सल्ले नाहीत',
                    style: TextStyle(
                      fontSize: 16,
                      fontWeight: FontWeight.w700,
                      color: AppColors.textPrimary,
                    ),
                  ),
                  const SizedBox(height: 6),
                  const Text(
                    'तुम्ही घेतलेले सर्व सल्ले व तज्ज्ञांच्या टिपा येथे जतन राहतील.',
                    textAlign: TextAlign.center,
                    style: TextStyle(
                      fontSize: 13,
                      color: AppColors.textSecondary,
                    ),
                  ),
                ],
              ),
            ),
          );
        }

        return ListView.separated(
          padding: const EdgeInsets.fromLTRB(
            AppSpacing.lg,
            AppSpacing.sm,
            AppSpacing.lg,
            AppSpacing.lg,
          ),
          itemCount: records.length,
          separatorBuilder: (_, _) => const SizedBox(height: 14),
          itemBuilder: (context, index) {
            final record = records[index];
            return _HistoryRecordCard(
              record: record,
              onTap: () => _showConsultationDetail(record),
              onConsultAgain: () {
                setState(() {
                  _selectedCrop = record.crop;
                  _activeTab = _HomeTab.newConsultation;
                });
              },
            );
          },
        );
      },
    );
  }
}

class _HistoryRecordCard extends StatelessWidget {
  const _HistoryRecordCard({
    required this.record,
    required this.onConsultAgain,
    this.onTap,
  });

  final ConsultationRecord record;
  final VoidCallback onConsultAgain;
  final VoidCallback? onTap;

  String _formatDateMarathi(DateTime date) {
    final now = DateTime.now();
    final diffDays = DateTime(now.year, now.month, now.day)
        .difference(DateTime(date.year, date.month, date.day))
        .inDays;
    if (diffDays == 0) return 'आज';
    if (diffDays == 1) return 'काल';
    return '${date.day}/${date.month}/${date.year}';
  }

  @override
  Widget build(BuildContext context) {
    return MinimalCard(
      onTap: onTap,
      radius: 24,
      padding: const EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Flexible(
                child: StatusPill(
                  label: record.crop.nameMarathi,
                  icon: record.crop.icon,
                ),
              ),
              const SizedBox(width: 8),
              StatusPill(
                label: _formatDateMarathi(record.completedAt),
                backgroundColor: AppColors.surfaceFaint,
                textColor: AppColors.textSecondary,
              ),
              const Spacer(),
              Text(
                '₹${record.feePaid}',
                style: AppTheme.displayFont(
                  fontSize: 15,
                  fontWeight: FontWeight.w800,
                  color: AppColors.primary,
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),
          Row(
            children: [
              CircleAvatar(
                radius: 18,
                backgroundColor: AppColors.surfaceMuted,
                child: Text(
                  record.expert.initials,
                  style: const TextStyle(
                    fontSize: 11.5,
                    fontWeight: FontWeight.w700,
                    color: AppColors.primary,
                  ),
                ),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      record.expert.nameMarathi,
                      style: const TextStyle(
                        fontSize: 14.5,
                        fontWeight: FontWeight.w700,
                        color: AppColors.textPrimary,
                      ),
                    ),
                    Text(
                      'वेळ: ${formatClockDuration(record.usedDuration)} • ${record.rating} ★',
                      style: const TextStyle(
                        fontSize: 12,
                        color: AppColors.textSecondary,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),
          Container(
            width: double.infinity,
            padding: const EdgeInsets.all(12),
            decoration: BoxDecoration(
              color: AppColors.surfaceFaint,
              borderRadius: BorderRadius.circular(16),
              border: Border.all(color: AppColors.border),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text(
                  'तज्ज्ञांचा सल्ला',
                  style: TextStyle(
                    fontSize: 12,
                    fontWeight: FontWeight.w700,
                    color: AppColors.primary,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  record.adviceSummaryMarathi,
                  style: const TextStyle(
                    fontSize: 12.5,
                    color: AppColors.textPrimary,
                    height: 1.45,
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 10),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              TextButton.icon(
                onPressed: onTap,
                icon: const Icon(Icons.info_outline_rounded, size: 15),
                label: const Text(
                  'तपशील पहा',
                  style: TextStyle(fontSize: 11.5, fontWeight: FontWeight.w600),
                ),
                style: TextButton.styleFrom(
                  foregroundColor: AppColors.textSecondary,
                  padding: const EdgeInsets.symmetric(horizontal: 4),
                  minimumSize: const Size(40, 32),
                ),
              ),
              OutlinedButton(
                onPressed: onConsultAgain,
                style: OutlinedButton.styleFrom(
                  foregroundColor: AppColors.primary,
                  side: const BorderSide(color: AppColors.border),
                  shape: const StadiumBorder(),
                  padding:
                      const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                ),
                child: Text(
                  'Consult Again',
                  style: AppTheme.displayFont(
                    fontSize: 12,
                    fontWeight: FontWeight.w600,
                    color: AppColors.primary,
                  ),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class _HomeHeader extends StatelessWidget {
  const _HomeHeader({
    required this.farmerNotifier,
    required this.onOpenWallet,
    required this.onOpenProfile,
    required this.onLogout,
  });

  final ValueNotifier<FarmerUser> farmerNotifier;
  final VoidCallback onOpenWallet;
  final VoidCallback onOpenProfile;
  final VoidCallback onLogout;

  @override
  Widget build(BuildContext context) {
    return ValueListenableBuilder<FarmerUser>(
      valueListenable: farmerNotifier,
      builder: (context, farmer, _) {
        return MinimalCard(
          backgroundColor: AppColors.surfaceFaint,
          radius: AppRadii.lg,
          softShadow: false,
          padding: const EdgeInsets.fromLTRB(10, 8, 6, 8),
          child: Row(
            children: [
              InkWell(
                onTap: onOpenProfile,
                borderRadius: BorderRadius.circular(AppRadii.pill),
                child: const AppBrandLogo(size: 40),
              ),
              const SizedBox(width: 8),
              Expanded(
                child: InkWell(
                  onTap: onOpenProfile,
                  borderRadius: BorderRadius.circular(8),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'नमस्कार, ${farmer.name}',
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: const TextStyle(
                          fontSize: 14.5,
                          fontWeight: FontWeight.w700,
                          color: AppColors.textPrimary,
                        ),
                      ),
                      const SizedBox(height: 1),
                      Row(
                        children: [
                          const Icon(
                            Icons.location_on_outlined,
                            size: 12,
                            color: AppColors.textSecondary,
                          ),
                          const SizedBox(width: 2),
                          Flexible(
                            child: Text(
                              farmer.village,
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: const TextStyle(
                                fontSize: 11.5,
                                color: AppColors.textSecondary,
                              ),
                            ),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
              ),
              Tooltip(
                message: 'Wallet & Payments',
                child: InkWell(
                  onTap: onOpenWallet,
                  borderRadius: BorderRadius.circular(AppRadii.pill),
                  child: StatusPill(
                    label: '₹${farmer.walletBalance}',
                    icon: Icons.account_balance_wallet_outlined,
                    backgroundColor: AppColors.background,
                  ),
                ),
              ),
              const SizedBox(width: 4),
              IconButton(
                onPressed: onOpenProfile,
                tooltip: 'माझी प्रोफाइल',
                style: IconButton.styleFrom(
                  backgroundColor: AppColors.background,
                  padding: const EdgeInsets.all(6),
                  minimumSize: const Size(34, 34),
                  shape: const CircleBorder(
                    side: BorderSide(color: AppColors.border, width: 1.4),
                  ),
                ),
                icon: const Icon(
                  Icons.person_outline_rounded,
                  size: 17,
                  color: AppColors.primary,
                ),
              ),
              const SizedBox(width: 2),
              IconButton(
                onPressed: onLogout,
                tooltip: 'Logout',
                style: IconButton.styleFrom(
                  backgroundColor: AppColors.background,
                  padding: const EdgeInsets.all(6),
                  minimumSize: const Size(34, 34),
                  shape: const CircleBorder(
                    side: BorderSide(color: AppColors.border, width: 1.4),
                  ),
                ),
                icon: const Icon(
                  Icons.logout_rounded,
                  size: 17,
                  color: AppColors.textSecondary,
                ),
              ),
            ],
          ),
        );
      },
    );
  }
}

class _CropCard extends StatelessWidget {
  const _CropCard({
    required this.crop,
    required this.selected,
    required this.onTap,
  });

  final Crop crop;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return MinimalCard(
      onTap: onTap,
      radius: AppRadii.lg,
      softShadow: !selected,
      backgroundColor:
          selected ? AppColors.surfaceMuted : AppColors.background,
      borderColor: selected ? AppColors.primary : AppColors.border,
      borderWidth: selected ? 1.8 : 1,
      padding: const EdgeInsets.all(14),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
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
                  crop.icon,
                  size: 20,
                  color: AppColors.primary,
                ),
              ),
              AnimatedScale(
                duration: const Duration(milliseconds: 160),
                scale: selected ? 1.0 : 0.0,
                child: const Icon(
                  Icons.check_circle_rounded,
                  size: 22,
                  color: AppColors.primary,
                ),
              ),
            ],
          ),
          Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                crop.nameMarathi,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: TextStyle(
                  fontSize: 15.5,
                  fontWeight: FontWeight.w700,
                  color: selected ? AppColors.primary : AppColors.textPrimary,
                ),
              ),
              const SizedBox(height: 2),
              Text(
                crop.focusMarathi,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: const TextStyle(
                  fontSize: 11.5,
                  color: AppColors.textSecondary,
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class _BottomActionBar extends StatelessWidget {
  const _BottomActionBar({
    required this.selectedCrop,
    required this.pricing,
    required this.onFindExpert,
  });

  final Crop? selectedCrop;
  final ConsultationPricing pricing;
  final VoidCallback? onFindExpert;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.fromLTRB(
        AppSpacing.lg,
        16,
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
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Expanded(
                child: Text(
                  selectedCrop == null
                      ? 'कृपया वरीलपैकी एक पीक निवडा'
                      : 'पीक: ${selectedCrop!.nameMarathi}',
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: TextStyle(
                    fontSize: 13.5,
                    fontWeight: selectedCrop == null
                        ? FontWeight.w500
                        : FontWeight.w700,
                    color: selectedCrop == null
                        ? AppColors.textSecondary
                        : AppColors.textPrimary,
                  ),
                ),
              ),
              const SizedBox(width: 8),
              StatusPill(
                label:
                    'किमान ₹${pricing.feeInRupees} • ${pricing.duration.inMinutes} मि.',
                backgroundColor: AppColors.surfaceFaint,
              ),
            ],
          ),
          const SizedBox(height: 12),
          PrimaryButton(
            label: 'Find Expert',
            icon: Icons.video_call_rounded,
            onPressed: onFindExpert,
          ),
        ],
      ),
    );
  }
}

class _ConsultationDetailSheet extends StatelessWidget {
  const _ConsultationDetailSheet({
    required this.record,
    required this.onConsultAgain,
  });

  final ConsultationRecord record;
  final VoidCallback onConsultAgain;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(AppSpacing.lg),
      decoration: const BoxDecoration(
        color: AppColors.background,
        borderRadius: BorderRadius.vertical(top: Radius.circular(28)),
      ),
      child: SingleChildScrollView(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          mainAxisSize: MainAxisSize.min,
          children: [
            Center(
              child: Container(
                width: 44,
                height: 4,
                decoration: BoxDecoration(
                  color: AppColors.border,
                  borderRadius: BorderRadius.circular(2),
                ),
              ),
            ),
            const SizedBox(height: 18),
            Row(
              children: [
                StatusPill(
                  label: record.crop.nameMarathi,
                  icon: record.crop.icon,
                ),
                const SizedBox(width: 8),
                StatusPill(
                  label: 'शुल्क: ₹${record.feePaid}',
                  backgroundColor: AppColors.surfaceFaint,
                  textColor: AppColors.primary,
                ),
                const Spacer(),
                IconButton(
                  icon: const Icon(Icons.close_rounded),
                  onPressed: () => Navigator.of(context).pop(),
                ),
              ],
            ),
            const SizedBox(height: 14),
            // Expert Card
            MinimalCard(
              backgroundColor: AppColors.surfaceFaint,
              radius: 20,
              padding: const EdgeInsets.all(14),
              child: Row(
                children: [
                  CircleAvatar(
                    radius: 24,
                    backgroundColor: AppColors.surfaceMuted,
                    child: Text(
                      record.expert.initials,
                      style: const TextStyle(
                        fontSize: 14,
                        fontWeight: FontWeight.w700,
                        color: AppColors.primary,
                      ),
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          record.expert.nameMarathi,
                          style: const TextStyle(
                            fontSize: 15,
                            fontWeight: FontWeight.w700,
                            color: AppColors.textPrimary,
                          ),
                        ),
                        Text(
                          record.expert.qualificationMarathi,
                          style: const TextStyle(
                            fontSize: 12,
                            color: AppColors.textSecondary,
                          ),
                        ),
                        const SizedBox(height: 2),
                        Text(
                          '${record.rating} ★ • सल्ला वेळ: ${formatClockDuration(record.usedDuration)}',
                          style: const TextStyle(
                            fontSize: 12,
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
            if (record.issueNote != null) ...[
              const SizedBox(height: 14),
              const Text(
                'शेतकऱ्याची समस्या / नोंद',
                style: TextStyle(
                  fontSize: 13.5,
                  fontWeight: FontWeight.w700,
                  color: AppColors.textPrimary,
                ),
              ),
              const SizedBox(height: 6),
              Container(
                width: double.infinity,
                padding: const EdgeInsets.all(12),
                decoration: BoxDecoration(
                  color: AppColors.surfaceFaint,
                  borderRadius: BorderRadius.circular(14),
                  border: Border.all(color: AppColors.border),
                ),
                child: Text(
                  record.issueNote!,
                  style: const TextStyle(
                    fontSize: 13,
                    color: AppColors.textPrimary,
                  ),
                ),
              ),
            ],
            const SizedBox(height: 14),
            const Text(
              'तज्ज्ञांचा सल्ला व मार्गदर्शन',
              style: TextStyle(
                fontSize: 13.5,
                fontWeight: FontWeight.w700,
                color: AppColors.textPrimary,
              ),
            ),
            const SizedBox(height: 6),
            Container(
              width: double.infinity,
              padding: const EdgeInsets.all(14),
              decoration: BoxDecoration(
                color: AppColors.surfaceMuted,
                borderRadius: BorderRadius.circular(16),
                border: Border.all(color: AppColors.borderStrong),
              ),
              child: Text(
                record.adviceSummaryMarathi,
                style: const TextStyle(
                  fontSize: 13.5,
                  color: AppColors.textPrimary,
                  height: 1.5,
                ),
              ),
            ),
            const SizedBox(height: 16),
            Row(
              children: [
                Expanded(
                  child: OutlinedButton.icon(
                    onPressed: () {
                      ScaffoldMessenger.of(context).showSnackBar(
                        const SnackBar(
                          content: Text('सल्ला व माहिती कॉपी करण्यात आली!'),
                        ),
                      );
                    },
                    icon: const Icon(Icons.share_outlined, size: 16),
                    label: const Text('Share Advice'),
                    style: OutlinedButton.styleFrom(
                      foregroundColor: AppColors.primary,
                      side: const BorderSide(color: AppColors.border),
                      shape: const StadiumBorder(),
                      padding: const EdgeInsets.symmetric(
                        horizontal: 8,
                        vertical: 10,
                      ),
                    ),
                  ),
                ),
                const SizedBox(width: 8),
                Expanded(
                  child: PrimaryButton(
                    label: 'Consult Again',
                    icon: Icons.refresh_rounded,
                    onPressed: onConsultAgain,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 10),
          ],
        ),
      ),
    );
  }
}
