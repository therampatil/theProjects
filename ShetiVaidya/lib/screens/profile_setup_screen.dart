import 'package:flutter/material.dart';
import 'package:sheti_vaidya/models/models.dart';
import 'package:sheti_vaidya/screens/home_screen.dart';
import 'package:sheti_vaidya/services/sheti_vaidya_repository.dart';
import 'package:sheti_vaidya/theme/app_theme.dart';
import 'package:sheti_vaidya/widgets/minimal_ui.dart';

/// Profile completion screen shown only when a verified mobile number has no existing account.
class ProfileSetupScreen extends StatefulWidget {
  const ProfileSetupScreen({
    super.key,
    required this.repository,
    required this.phone,
  });

  final ShetiVaidyaRepository repository;
  final String phone;

  @override
  State<ProfileSetupScreen> createState() => _ProfileSetupScreenState();
}

class _ProfileSetupScreenState extends State<ProfileSetupScreen> {
  final _formKey = GlobalKey<FormState>();
  final _nameController = TextEditingController();
  final _addressController = TextEditingController();
  final _talukaController = TextEditingController();
  bool _isSaving = false;

  @override
  void dispose() {
    _nameController.dispose();
    _addressController.dispose();
    _talukaController.dispose();
    super.dispose();
  }

  Future<void> _saveAndContinue() async {
    if (!_formKey.currentState!.validate()) return;
    setState(() => _isSaving = true);

    try {
      final user = await widget.repository.registerFarmerProfile(
        phone: widget.phone,
        name: _nameController.text,
        address: _addressController.text,
        taluka: _talukaController.text,
      );
      if (!mounted) return;
      final farmerNotifier = ValueNotifier<FarmerUser>(user);
      Navigator.of(context).pushAndRemoveUntil(
        MaterialPageRoute<void>(
          builder: (_) => HomeScreen(
            repository: widget.repository,
            farmerNotifier: farmerNotifier,
          ),
        ),
        (route) => false,
      );
    } finally {
      if (mounted) {
        setState(() => _isSaving = false);
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('तुमची माहिती'),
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
                        StatusPill(
                          label: '+91 ${widget.phone} पडताळले',
                          dotColor: AppColors.onlineDot,
                        ),
                        const SizedBox(height: AppSpacing.md),
                        const Text(
                          'शेतकरी माहिती भरा',
                          style: TextStyle(
                            fontSize: 24,
                            fontWeight: FontWeight.w800,
                            color: AppColors.textPrimary,
                          ),
                        ),
                        const SizedBox(height: 6),
                        const Text(
                          'तुमच्या भागातील पिकांचा योग्य सल्ला देण्यासाठी नाव, पत्ता व तालुका भरा.',
                          style: TextStyle(
                            fontSize: 13.5,
                            color: AppColors.textSecondary,
                            height: 1.5,
                          ),
                        ),
                        const SizedBox(height: AppSpacing.lg),
                        const _Label('शेतकऱ्याचे नाव'),
                        TextFormField(
                          controller: _nameController,
                          textInputAction: TextInputAction.next,
                          decoration: const InputDecoration(
                            hintText: 'उदा. सुरेश शिंदे',
                            prefixIcon: Icon(Icons.person_outline_rounded),
                          ),
                          validator: (value) {
                            if (value == null || value.trim().length < 2) {
                              return 'कृपया तुमचे नाव टाका';
                            }
                            return null;
                          },
                        ),
                        const SizedBox(height: AppSpacing.md),
                        const _Label('पत्ता / गाव'),
                        TextFormField(
                          controller: _addressController,
                          textInputAction: TextInputAction.next,
                          decoration: const InputDecoration(
                            hintText: 'उदा. पिंपळगाव बसवंत',
                            prefixIcon: Icon(Icons.home_outlined),
                          ),
                          validator: (value) {
                            if (value == null || value.trim().length < 2) {
                              return 'कृपया पत्ता किंवा गावाचे नाव टाका';
                            }
                            return null;
                          },
                        ),
                        const SizedBox(height: AppSpacing.md),
                        const _Label('तालुका'),
                        TextFormField(
                          controller: _talukaController,
                          textInputAction: TextInputAction.done,
                          onFieldSubmitted: (_) => _saveAndContinue(),
                          decoration: const InputDecoration(
                            hintText: 'उदा. निफाड',
                            prefixIcon: Icon(Icons.location_on_outlined),
                          ),
                          validator: (value) {
                            if (value == null || value.trim().length < 2) {
                              return 'कृपया तालुका टाका';
                            }
                            return null;
                          },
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
                    label: 'Save & Continue',
                    isLoading: _isSaving,
                    onPressed: _saveAndContinue,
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

class _Label extends StatelessWidget {
  const _Label(this.text);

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

