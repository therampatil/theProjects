import 'package:flutter/material.dart';
import 'package:sheti_vaidya/models/models.dart';
import 'package:sheti_vaidya/screens/wallet_screen.dart';
import 'package:sheti_vaidya/screens/welcome_screen.dart';
import 'package:sheti_vaidya/services/sheti_vaidya_repository.dart';
import 'package:sheti_vaidya/theme/app_theme.dart';
import 'package:sheti_vaidya/widgets/minimal_ui.dart';

/// Profile management screen for farmers to view/edit details, manage wallet,
/// and access helpline and app information.
class ProfileScreen extends StatefulWidget {
  const ProfileScreen({
    super.key,
    required this.repository,
    required this.farmerNotifier,
  });

  final ShetiVaidyaRepository repository;
  final ValueNotifier<FarmerUser> farmerNotifier;

  @override
  State<ProfileScreen> createState() => _ProfileScreenState();
}

class _ProfileScreenState extends State<ProfileScreen> {
  final _formKey = GlobalKey<FormState>();
  late final TextEditingController _nameController;
  late final TextEditingController _addressController;
  late final TextEditingController _talukaController;

  bool _isSaving = false;

  @override
  void initState() {
    super.initState();
    final farmer = widget.farmerNotifier.value;
    _nameController = TextEditingController(text: farmer.name);
    _addressController = TextEditingController(text: farmer.address);
    _talukaController = TextEditingController(text: farmer.taluka);
  }

  @override
  void dispose() {
    _nameController.dispose();
    _addressController.dispose();
    _talukaController.dispose();
    super.dispose();
  }

  Future<void> _saveProfile() async {
    if (!_formKey.currentState!.validate()) return;
    setState(() => _isSaving = true);

    try {
      final updated = await widget.repository.updateFarmerProfile(
        farmer: widget.farmerNotifier.value,
        name: _nameController.text,
        address: _addressController.text,
        taluka: _talukaController.text,
      );
      widget.farmerNotifier.value = updated;
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('प्रोफाइल माहिती यशस्वीरित्या जतन केली!'),
        ),
      );
    } finally {
      if (mounted) {
        setState(() => _isSaving = false);
      }
    }
  }

  void _openWallet() {
    Navigator.of(context).push(
      MaterialPageRoute<void>(
        builder: (_) => WalletScreen(
          repository: widget.repository,
          farmerNotifier: widget.farmerNotifier,
        ),
      ),
    );
  }

  void _showHelpCenterSheet() {
    showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (ctx) => Container(
        padding: const EdgeInsets.all(AppSpacing.lg),
        decoration: const BoxDecoration(
          color: AppColors.background,
          borderRadius: BorderRadius.vertical(top: Radius.circular(28)),
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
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
            const Row(
              children: [
                Icon(
                  Icons.support_agent_rounded,
                  color: AppColors.primary,
                  size: 26,
                ),
                SizedBox(width: 10),
                Expanded(
                  child: Text(
                    'शेतकरी मदत केंद्र',
                    style: TextStyle(
                      fontSize: 19,
                      fontWeight: FontWeight.w800,
                      color: AppColors.textPrimary,
                    ),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 12),
            const Text(
              'शासकीय कृषी मदत केंद्र व शेतीवैद्य तांत्रिक साहाय्य मिळवण्यासाठी खालील नंबर वापरा:',
              style: TextStyle(
                fontSize: 13.5,
                color: AppColors.textSecondary,
                height: 1.45,
              ),
            ),
            const SizedBox(height: 16),
            MinimalCard(
              backgroundColor: AppColors.surfaceFaint,
              radius: 18,
              padding: const EdgeInsets.all(14),
              child: const Row(
                children: [
                  Icon(
                    Icons.phone_in_talk_rounded,
                    color: AppColors.primary,
                    size: 24,
                  ),
                  SizedBox(width: 12),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          'किसान कॉल सेंटर (Kisan Call Center)',
                          style: TextStyle(
                            fontSize: 14,
                            fontWeight: FontWeight.w700,
                            color: AppColors.textPrimary,
                          ),
                        ),
                        SizedBox(height: 2),
                        Text(
                          'टोल-फ्री: 1800-180-1551 (२४/७ कृषी सल्ला)',
                          style: TextStyle(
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
            const SizedBox(height: 10),
            MinimalCard(
              backgroundColor: AppColors.surfaceFaint,
              radius: 18,
              padding: const EdgeInsets.all(14),
              child: const Row(
                children: [
                  Icon(
                    Icons.mail_outline_rounded,
                    color: AppColors.primary,
                    size: 24,
                  ),
                  SizedBox(width: 12),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          'शेतीवैद्य सपोर्ट ई-मेल',
                          style: TextStyle(
                            fontSize: 14,
                            fontWeight: FontWeight.w700,
                            color: AppColors.textPrimary,
                          ),
                        ),
                        SizedBox(height: 2),
                        Text(
                          'support@shetivaidya.in (सकाळी ९ ते संध्या. ७)',
                          style: TextStyle(
                            fontSize: 12.5,
                            color: AppColors.textSecondary,
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 18),
            PrimaryButton(
              label: 'Close',
              icon: Icons.check_rounded,
              onPressed: () => Navigator.of(ctx).pop(),
            ),
          ],
        ),
      ),
    );
  }

  void _showAboutDialog() {
    showDialog<void>(
      context: context,
      builder: (ctx) => AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(24)),
        title: const Row(
          children: [
            AppBrandLogo(size: 32),
            SizedBox(width: 10),
            Text(
              'शेतीवैद्य बद्दल',
              style: TextStyle(fontSize: 18, fontWeight: FontWeight.w800),
            ),
          ],
        ),
        content: const Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'आवृत्ती १.२.० (v1.2.0)',
              style: TextStyle(
                fontSize: 12,
                fontWeight: FontWeight.w600,
                color: AppColors.primary,
              ),
            ),
            SizedBox(height: 8),
            Text(
              'शेतीवैद्य हे महाराष्ट्रातील शेतकऱ्यांना घरबसल्या अनुभवी कृषी विद्यापीठ शास्त्रज्ञ आणि पीक संरक्षण तज्ज्ञांशी व्हिडिओ कॉल व चॅटद्वारे थेट जोडणारे डिजिटल व्यासपीठ आहे.',
              style: TextStyle(
                fontSize: 13,
                color: AppColors.textSecondary,
                height: 1.5,
              ),
            ),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(ctx).pop(),
            child: const Text('OK'),
          ),
        ],
      ),
    );
  }

  void _showTermsDialog() {
    showDialog<void>(
      context: context,
      builder: (ctx) => AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(24)),
        title: const Text(
          'नियम व गोपनीयता',
          style: TextStyle(fontSize: 18, fontWeight: FontWeight.w800),
        ),
        content: const SingleChildScrollView(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                '१. सल्ला मर्यादा',
                style: TextStyle(fontWeight: FontWeight.w700, fontSize: 13.5),
              ),
              Text(
                'सल्ला हा तज्ज्ञांच्या वैयक्तिक अनुभवानुसार व उपलब्ध माहितीनुसार दिला जातो.',
                style: TextStyle(fontSize: 12.5, color: AppColors.textSecondary),
              ),
              SizedBox(height: 8),
              Text(
                '२. डेटा सुरक्षितता',
                style: TextStyle(fontWeight: FontWeight.w700, fontSize: 13.5),
              ),
              Text(
                'तुमचा मोबाईल क्रमांक, नाव व पिकांचे फोटो पूर्णपणे सुरक्षित ठेवले जातात.',
                style: TextStyle(fontSize: 12.5, color: AppColors.textSecondary),
              ),
              SizedBox(height: 8),
              Text(
                '३. परतावा धोरण (Refund)',
                style: TextStyle(fontWeight: FontWeight.w700, fontSize: 13.5),
              ),
              Text(
                'तांत्रिक अडचण आल्यास सल्ला शुल्क त्वरित वॉलेटमध्ये परत जमा केले जाते.',
                style: TextStyle(fontSize: 12.5, color: AppColors.textSecondary),
              ),
            ],
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(ctx).pop(),
            child: const Text('OK'),
          ),
        ],
      ),
    );
  }

  void _confirmLogout() {
    showDialog<void>(
      context: context,
      builder: (ctx) => AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
        title: const Text('खाते लॉगआउट करायचे का?'),
        content: const Text(
          'तुम्ही बाहेर पडल्यास पुन्हा मोबाईल क्रमांक व ओटीपी टाकून लॉगिन करावे लागेल.',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(ctx).pop(),
            child: const Text('नाही'),
          ),
          TextButton(
            onPressed: () {
              Navigator.of(ctx).pop();
              Navigator.of(context).pushAndRemoveUntil(
                MaterialPageRoute<void>(
                  builder: (_) => WelcomeScreen(repository: widget.repository),
                ),
                (route) => false,
              );
            },
            child: const Text(
              'Logout',
              style: TextStyle(color: Colors.red, fontWeight: FontWeight.w700),
            ),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('माझी प्रोफाइल'),
      ),
      body: ResponsiveShell(
        child: SafeArea(
          child: ValueListenableBuilder<FarmerUser>(
            valueListenable: widget.farmerNotifier,
            builder: (context, farmer, _) {
              return ListView(
                padding: const EdgeInsets.fromLTRB(
                  AppSpacing.lg,
                  AppSpacing.sm,
                  AppSpacing.lg,
                  AppSpacing.xl,
                ),
                children: [
                  // Farmer Header Card
                  MinimalCard(
                    backgroundColor: AppColors.surfaceFaint,
                    borderColor: AppColors.borderStrong,
                    borderWidth: 1.5,
                    radius: AppRadii.xl,
                    padding: const EdgeInsets.all(18),
                    child: Column(
                      children: [
                        Stack(
                          alignment: Alignment.bottomRight,
                          children: [
                            Container(
                              width: 74,
                              height: 74,
                              decoration: BoxDecoration(
                                color: AppColors.surfaceMuted,
                                shape: BoxShape.circle,
                                border: Border.all(
                                  color: AppColors.primary,
                                  width: 2,
                                ),
                              ),
                              child: Center(
                                child: Text(
                                  farmer.name.trim().isNotEmpty
                                      ? farmer.name.trim().substring(0, 1)
                                      : 'शे',
                                  style: const TextStyle(
                                    fontSize: 32,
                                    fontWeight: FontWeight.w800,
                                    color: AppColors.primary,
                                  ),
                                ),
                              ),
                            ),
                            Container(
                              padding: const EdgeInsets.all(4),
                              decoration: const BoxDecoration(
                                color: AppColors.primary,
                                shape: BoxShape.circle,
                              ),
                              child: const Icon(
                                Icons.check_rounded,
                                size: 14,
                                color: Colors.white,
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 12),
                        Text(
                          farmer.name,
                          style: const TextStyle(
                            fontSize: 20,
                            fontWeight: FontWeight.w800,
                            color: AppColors.textPrimary,
                          ),
                        ),
                        const SizedBox(height: 4),
                        Text(
                          '+91 ${farmer.phone} • ${farmer.village}',
                          style: const TextStyle(
                            fontSize: 13,
                            color: AppColors.textSecondary,
                          ),
                        ),
                        const SizedBox(height: 10),
                        const StatusPill(
                          label: 'प्रमाणित शेतकरी खाते ✓',
                          backgroundColor: AppColors.background,
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: AppSpacing.lg),
                  // Wallet & Balance Overview Card
                  MinimalCard(
                    radius: AppRadii.lg,
                    padding: const EdgeInsets.all(14),
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              const Text(
                                'वॉलेट शिल्लक',
                                style: TextStyle(
                                  fontSize: 12.5,
                                  color: AppColors.textSecondary,
                                ),
                              ),
                              const SizedBox(height: 2),
                              Text(
                                '₹${farmer.walletBalance}',
                                style: AppTheme.displayFont(
                                  fontSize: 22,
                                  fontWeight: FontWeight.w800,
                                  color: AppColors.primary,
                                ),
                              ),
                            ],
                          ),
                        ),
                        const SizedBox(width: 8),
                        OutlinedButton.icon(
                          onPressed: _openWallet,
                          icon: const Icon(
                            Icons.account_balance_wallet_outlined,
                            size: 16,
                          ),
                          label: const Text('Open Wallet'),
                          style: OutlinedButton.styleFrom(
                            foregroundColor: AppColors.primary,
                            side: const BorderSide(color: AppColors.border),
                            shape: const StadiumBorder(),
                            padding: const EdgeInsets.symmetric(
                              horizontal: 12,
                              vertical: 8,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: AppSpacing.lg),
                  // Personal Information Form
                  const Text(
                    'वैयक्तिक माहिती बदला',
                    style: TextStyle(
                      fontSize: 16,
                      fontWeight: FontWeight.w800,
                      color: AppColors.textPrimary,
                    ),
                  ),
                  const SizedBox(height: 10),
                  Form(
                    key: _formKey,
                    child: MinimalCard(
                      radius: AppRadii.lg,
                      padding: const EdgeInsets.all(16),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          const _FieldLabel('पूर्ण नाव'),
                          TextFormField(
                            controller: _nameController,
                            decoration: const InputDecoration(
                              hintText: 'उदा. राम पाटील',
                              prefixIcon: Icon(Icons.person_outline_rounded),
                            ),
                            validator: (val) {
                              if (val == null || val.trim().length < 2) {
                                return 'नाव आवश्यक आहे';
                              }
                              return null;
                            },
                          ),
                          const SizedBox(height: 12),
                          const _FieldLabel('गाव / पत्ता'),
                          TextFormField(
                            controller: _addressController,
                            decoration: const InputDecoration(
                              hintText: 'उदा. माळेगाव बुद्रुक',
                              prefixIcon: Icon(Icons.home_outlined),
                            ),
                            validator: (val) {
                              if (val == null || val.trim().length < 2) {
                                return 'पत्ता आवश्यक आहे';
                              }
                              return null;
                            },
                          ),
                          const SizedBox(height: 12),
                          const _FieldLabel('तालुका'),
                          TextFormField(
                            controller: _talukaController,
                            decoration: const InputDecoration(
                              hintText: 'उदा. बारामती',
                              prefixIcon: Icon(Icons.location_on_outlined),
                            ),
                            validator: (val) {
                              if (val == null || val.trim().length < 2) {
                                return 'तालुका आवश्यक आहे';
                              }
                              return null;
                            },
                          ),
                          const SizedBox(height: 16),
                          PrimaryButton(
                            label: 'Save Profile',
                            icon: Icons.check_circle_outline_rounded,
                            isLoading: _isSaving,
                            onPressed: _saveProfile,
                          ),
                        ],
                      ),
                    ),
                  ),
                  const SizedBox(height: AppSpacing.lg),
                  // Settings & Support
                  const Text(
                    'सुविधा व मदत',
                    style: TextStyle(
                      fontSize: 16,
                      fontWeight: FontWeight.w800,
                      color: AppColors.textPrimary,
                    ),
                  ),
                  const SizedBox(height: 10),
                  MinimalCard(
                    radius: AppRadii.lg,
                    padding: EdgeInsets.zero,
                    child: Column(
                      children: [
                        _SettingsTile(
                          icon: Icons.language_rounded,
                          title: 'ॲपची भाषा',
                          subtitle: 'मराठी (Marathi)',
                          onTap: () {
                            ScaffoldMessenger.of(context).showSnackBar(
                              const SnackBar(
                                content: Text(
                                  'सध्या शेतीवैद्य केवळ मराठीत उपलब्ध आहे.',
                                ),
                              ),
                            );
                          },
                        ),
                        const Divider(height: 1),
                        _SettingsTile(
                          icon: Icons.support_agent_rounded,
                          title: 'शेतकरी मदत केंद्र (Helpline)',
                          subtitle: 'टोल-फ्री: 1800-180-1551',
                          onTap: _showHelpCenterSheet,
                        ),
                        const Divider(height: 1),
                        _SettingsTile(
                          icon: Icons.info_outline_rounded,
                          title: 'शेतीवैद्य बद्दल',
                          subtitle: 'आवृत्ती v1.2.0 माहिती',
                          onTap: _showAboutDialog,
                        ),
                        const Divider(height: 1),
                        _SettingsTile(
                          icon: Icons.privacy_tip_outlined,
                          title: 'नियम व गोपनीयता धोरण',
                          subtitle: 'अटी व परतावा नियम',
                          onTap: _showTermsDialog,
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: AppSpacing.lg),
                  // Logout Action
                  OutlinedButton.icon(
                    onPressed: _confirmLogout,
                    icon: const Icon(Icons.logout_rounded, size: 18),
                    label: const Text('Logout'),
                    style: OutlinedButton.styleFrom(
                      foregroundColor: Colors.red.shade700,
                      side: BorderSide(color: Colors.red.shade200, width: 1.4),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(AppRadii.pill),
                      ),
                      padding: const EdgeInsets.symmetric(vertical: 14),
                    ),
                  ),
                ],
              );
            },
          ),
        ),
      ),
    );
  }
}

class _FieldLabel extends StatelessWidget {
  const _FieldLabel(this.text);

  final String text;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 6, left: 4),
      child: Text(
        text,
        style: const TextStyle(
          fontSize: 13,
          fontWeight: FontWeight.w600,
          color: AppColors.textPrimary,
        ),
      ),
    );
  }
}

class _SettingsTile extends StatelessWidget {
  const _SettingsTile({
    required this.icon,
    required this.title,
    required this.subtitle,
    required this.onTap,
  });

  final IconData icon;
  final String title;
  final String subtitle;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return ListTile(
      leading: Container(
        width: 36,
        height: 36,
        decoration: BoxDecoration(
          color: AppColors.surfaceFaint,
          shape: BoxShape.circle,
          border: Border.all(color: AppColors.border),
        ),
        child: Icon(icon, color: AppColors.primary, size: 20),
      ),
      title: Text(
        title,
        style: const TextStyle(
          fontSize: 14,
          fontWeight: FontWeight.w700,
          color: AppColors.textPrimary,
        ),
      ),
      subtitle: Text(
        subtitle,
        style: const TextStyle(fontSize: 12, color: AppColors.textSecondary),
      ),
      trailing: const Icon(
        Icons.chevron_right_rounded,
        color: AppColors.textHint,
      ),
      onTap: onTap,
    );
  }
}
