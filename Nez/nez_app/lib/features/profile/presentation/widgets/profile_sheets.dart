import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/theme/nez_colors.dart';
import '../../../../core/theme/nez_typography.dart';
import '../../../../shared/services/api_client.dart';
import '../../../auth/data/auth_provider.dart';
import '../../../onboarding/data/preferences_provider.dart';
import '../../../onboarding/presentation/preferences_screen.dart';

final kProfilePhotos = List.generate(
  36,
  (i) => 'assets/profile_photos/avatar_${(i + 1).toString().padLeft(2, '0')}.png',
);

// ── Pick Avatar Sheet ──────────────────────────────────────────────────────────

class PickAvatarSheet extends StatefulWidget {
  const PickAvatarSheet({required this.ref, super.key});
  final WidgetRef ref;

  @override
  State<PickAvatarSheet> createState() => _PickAvatarSheetState();
}

class _PickAvatarSheetState extends State<PickAvatarSheet> {
  late String _selected;

  @override
  void initState() {
    super.initState();
    _selected = widget.ref.read(authProvider).profilePhoto ??
        'assets/profile_photos/avatar_01.png';
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      constraints: BoxConstraints(
        maxHeight: MediaQuery.of(context).size.height * 0.85,
      ),
      padding: EdgeInsets.only(
        left: 24,
        right: 24,
        top: 28,
        bottom: MediaQuery.of(context).viewInsets.bottom + 32,
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text('Choose Photo',
                  style: NezTextStyle.displayLarge(fontSize: 24)),
              GestureDetector(
                onTap: () => Navigator.of(context).pop(),
                child: Container(
                  width: 36,
                  height: 36,
                  decoration: BoxDecoration(
                    color: context.colors.card,
                    borderRadius: BorderRadius.circular(12),
                    border: Border.all(
                        color: context.colors.strokeLight, width: 1.5),
                  ),
                  child: Icon(Icons.close_rounded,
                      size: 18, color: context.colors.ink),
                ),
              ),
            ],
          ),
          SizedBox(height: 4),
          Text('Select a profile picture.',
              style: NezTextStyle.subtitle()),
          SizedBox(height: 20),
          Flexible(
            child: GridView.count(
              crossAxisCount: 4,
              shrinkWrap: true,
              physics: const BouncingScrollPhysics(),
              crossAxisSpacing: 12,
              mainAxisSpacing: 12,
              children: kProfilePhotos.map((path) {
                final isSelected = _selected == path;
                return GestureDetector(
                  onTap: () => setState(() => _selected = path),
                  child: AnimatedContainer(
                    duration: const Duration(milliseconds: 150),
                    decoration: BoxDecoration(
                      shape: BoxShape.circle,
                      border: Border.all(
                        color: isSelected
                            ? context.colors.ink
                            : context.colors.strokeLight,
                        width: isSelected ? 3 : 1.5,
                      ),
                    ),
                    child: ClipOval(
                        child: Image.asset(path, fit: BoxFit.cover)),
                  ),
                );
              }).toList(),
            ),
          ),
          SizedBox(height: 24),
          GestureDetector(
            onTap: () {
              widget.ref
                  .read(authProvider.notifier)
                  .updateProfilePhoto(_selected);
              Navigator.of(context).pop();
            },
            child: Container(
              width: double.infinity,
              height: 56,
              decoration: BoxDecoration(
                color: context.colors.coral,
                borderRadius: BorderRadius.circular(40),
                border:
                    Border.all(color: context.colors.strokeInk, width: 1.5),
                boxShadow: [
                  BoxShadow(
                    color: context.colors.coralGlow,
                    blurRadius: 14,
                    offset: Offset(0, 6),
                  ),
                ],
              ),
              alignment: Alignment.center,
              child: Text('Save Photo', style: NezTextStyle.button()),
            ),
          ),
        ],
      ),
    );
  }
}

// ── Edit Username Sheet ────────────────────────────────────────────────────────

class EditUsernameSheet extends StatefulWidget {
  const EditUsernameSheet({
    required this.current,
    required this.ref,
    super.key,
  });

  final String current;
  final WidgetRef ref;

  @override
  State<EditUsernameSheet> createState() => _EditUsernameSheetState();
}

class _EditUsernameSheetState extends State<EditUsernameSheet> {
  late final TextEditingController _ctrl;
  bool _saving = false;
  String? _error;
  bool _isFocused = false;

  @override
  void initState() {
    super.initState();
    _ctrl = TextEditingController(text: widget.current);
  }

  @override
  void dispose() {
    _ctrl.dispose();
    super.dispose();
  }

  Future<void> _save() async {
    final name = _ctrl.text.trim();
    if (name.isEmpty) {
      setState(() => _error = 'Name cannot be empty.');
      return;
    }
    setState(() {
      _saving = true;
      _error = null;
    });
    final dio = widget.ref.read(apiClientProvider).client;
    final err = await widget.ref
        .read(authProvider.notifier)
        .updateUsername(dio, name);
    if (!mounted) return;
    if (err != null) {
      setState(() {
        _saving = false;
        _error = err;
      });
    } else {
      Navigator.of(context).pop();
    }
  }

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: EdgeInsets.only(
        left: 24,
        right: 24,
        top: 28,
        bottom: MediaQuery.of(context).viewInsets.bottom + 24,
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text('Edit Name',
                  style: NezTextStyle.displayLarge(fontSize: 24)),
              GestureDetector(
                onTap: () => Navigator.of(context).pop(),
                child: Container(
                  width: 36,
                  height: 36,
                  decoration: BoxDecoration(
                    color: context.colors.card,
                    borderRadius: BorderRadius.circular(12),
                    border: Border.all(
                        color: context.colors.strokeLight, width: 1.5),
                  ),
                  child: Icon(Icons.close_rounded,
                      size: 18, color: context.colors.ink),
                ),
              ),
            ],
          ),
          SizedBox(height: 16),
          Text('NAME', style: NezTextStyle.fieldLabel()),
          SizedBox(height: 8),
          Focus(
            onFocusChange: (f) => setState(() => _isFocused = f),
            child: AnimatedContainer(
              duration: const Duration(milliseconds: 180),
              decoration: BoxDecoration(
                color: context.colors.card,
                borderRadius: BorderRadius.circular(16),
                border: Border.all(
                  color: _isFocused
                      ? context.colors.lavender
                      : context.colors.strokeLight,
                  width: _isFocused ? 2.0 : 1.5,
                ),
                boxShadow: _isFocused
                    ? [
                        BoxShadow(
                          color: context.colors.lavenderGlow,
                          blurRadius: 12,
                          offset: Offset(0, 4),
                        ),
                      ]
                    : [],
              ),
              child: TextField(
                controller: _ctrl,
                autofocus: true,
                textInputAction: TextInputAction.done,
                onSubmitted: (_) => _save(),
                style: NezTextStyle.body(),
                cursorColor: context.colors.lavender,
                decoration: InputDecoration(
                  hintText: 'Your display name',
                  hintStyle: NezTextStyle.hint(),
                  border: InputBorder.none,
                  enabledBorder: InputBorder.none,
                  focusedBorder: InputBorder.none,
                  contentPadding: EdgeInsets.symmetric(
                      horizontal: 18, vertical: 16),
                  errorText: _error,
                ),
              ),
            ),
          ),
          SizedBox(height: 20),
          GestureDetector(
            onTap: _saving ? null : _save,
            child: Container(
              width: double.infinity,
              height: 56,
              decoration: BoxDecoration(
                color: _saving
                    ? context.colors.coral.withValues(alpha: 0.5)
                    : context.colors.coral,
                borderRadius: BorderRadius.circular(40),
                border:
                    Border.all(color: context.colors.strokeInk, width: 1.5),
              ),
              alignment: Alignment.center,
              child: _saving
                  ? SizedBox(
                      height: 22,
                      width: 22,
                      child: CircularProgressIndicator(
                          strokeWidth: 2.5, color: Colors.white),
                    )
                  : Text('Save Name', style: NezTextStyle.button()),
            ),
          ),
        ],
      ),
    );
  }
}

// ── Edit Preferences Sheet ─────────────────────────────────────────────────────

class EditPreferencesSheet extends StatefulWidget {
  const EditPreferencesSheet({
    required this.current,
    required this.ref,
    super.key,
  });

  final List<String> current;
  final WidgetRef ref;

  @override
  State<EditPreferencesSheet> createState() => _EditPreferencesSheetState();
}

class _EditPreferencesSheetState extends State<EditPreferencesSheet> {
  late Set<String> _selected;
  bool _saving = false;

  @override
  void initState() {
    super.initState();
    _selected = Set<String>.from(widget.current);
  }

  void _toggle(String category) {
    setState(() {
      if (_selected.contains(category)) {
        _selected.remove(category);
      } else {
        _selected.add(category);
      }
    });
  }

  Future<void> _save() async {
    setState(() => _saving = true);
    await widget.ref
        .read(preferencesProvider.notifier)
        .save(_selected.toList());
    if (mounted) Navigator.of(context).pop();
  }

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: EdgeInsets.only(
        left: 24,
        right: 24,
        top: 28,
        bottom: MediaQuery.of(context).viewInsets.bottom + 24,
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text('Edit Preferences',
                  style: NezTextStyle.displayLarge(fontSize: 24)),
              GestureDetector(
                onTap: () => Navigator.of(context).pop(),
                child: Container(
                  width: 36,
                  height: 36,
                  decoration: BoxDecoration(
                    color: context.colors.card,
                    borderRadius: BorderRadius.circular(12),
                    border: Border.all(
                        color: context.colors.strokeLight, width: 1.5),
                  ),
                  child: Icon(Icons.close_rounded,
                      size: 18, color: context.colors.ink),
                ),
              ),
            ],
          ),
          SizedBox(height: 4),
          Text('Pick the topics you care about.',
              style: NezTextStyle.subtitle()),
          SizedBox(height: 20),
          Wrap(
            spacing: 10,
            runSpacing: 10,
            children: kAvailableCategories.map((category) {
              final isSelected = _selected.contains(category);
              return GestureDetector(
                onTap: _saving ? null : () => _toggle(category),
                child: AnimatedContainer(
                  duration: const Duration(milliseconds: 150),
                  padding: EdgeInsets.symmetric(
                      horizontal: 14, vertical: 8),
                  decoration: BoxDecoration(
                    color: isSelected
                        ? context.colors.yellow
                        : context.colors.card,
                    border: Border.all(
                      color: isSelected
                          ? context.colors.strokeInk
                          : context.colors.strokeLight,
                      width: 1.5,
                    ),
                    borderRadius: BorderRadius.circular(40),
                  ),
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      if (isSelected) ...[
                        Icon(Icons.check_rounded,
                            size: 12, color: context.colors.ink),
                        SizedBox(width: 4),
                      ],
                      Text(
                        category.toUpperCase(),
                        style: NezTextStyle.chipLabel(
                          fontSize: 10,
                          color: isSelected
                              ? context.colors.ink
                              : context.colors.muted,
                        ),
                      ),
                    ],
                  ),
                ),
              );
            }).toList(),
          ),
          SizedBox(height: 28),
          GestureDetector(
            onTap: (_selected.isNotEmpty && !_saving) ? _save : null,
            child: Container(
              width: double.infinity,
              height: 56,
              decoration: BoxDecoration(
                color: (_selected.isNotEmpty && !_saving)
                    ? context.colors.coral
                    : context.colors.coral.withValues(alpha: 0.45),
                borderRadius: BorderRadius.circular(40),
                border:
                    Border.all(color: context.colors.strokeInk, width: 1.5),
              ),
              alignment: Alignment.center,
              child: _saving
                  ? SizedBox(
                      height: 22,
                      width: 22,
                      child: CircularProgressIndicator(
                          strokeWidth: 2.5, color: Colors.white),
                    )
                  : Text('Save Preferences',
                      style: NezTextStyle.button()),
            ),
          ),
        ],
      ),
    );
  }
}
