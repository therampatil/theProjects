import 'package:flutter/material.dart';

import '../../../core/theme/nez_colors.dart';
import '../../../core/theme/nez_typography.dart';

// ── FAQ Data ───────────────────────────────────────────────────────────────────

const _faqAccount = [
  (
    q: 'How do I reset my email?',
    a:
        'Go to Settings → Account Settings → Change Email. Enter your new email address '
            'and confirm it. A verification link will be sent to your new address.',
  ),
  (
    q: 'How do I reset my password?',
    a:
        'Go to Settings → Account Settings → Change Password. Enter your current password '
            'and then type your new password twice to confirm.',
  ),
  (
    q: 'How do I log out of Nez?',
    a:
        "Open the side drawer from the home screen and scroll to the bottom where "
            "you'll find the \"Log Out\" option.",
  ),
];

const _faqPersonalization = [
  (
    q: 'How do I change my interests?',
    a:
        'Visit your Profile screen and tap "Edit Preferences". You can select or '
            'deselect categories to customise your feed at any time.',
  ),
  (
    q: 'How does Nez personalise my news?',
    a:
        'Nez uses the categories you selected during onboarding, combined with your '
            'reading history and bookmarks, to surface the most relevant stories for you.',
  ),
  (
    q: 'Is my reading data private?',
    a:
        'Yes. Your reading activity is stored locally and is never sold to third parties. '
            'See our full Privacy Policy in Settings → Data & Privacy.',
  ),
];

// ── Help Screen ────────────────────────────────────────────────────────────────

class HelpScreen extends StatelessWidget {
  const HelpScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: context.colors.canvas,
      body: SafeArea(
        child: SingleChildScrollView(
          physics: BouncingScrollPhysics(),
          padding: EdgeInsets.only(bottom: 48),
          child: Padding(
            padding: EdgeInsets.symmetric(horizontal: 24),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                SizedBox(height: 20),
                // ── Header ─────────────────────────────────────────────────
                Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    GestureDetector(
                      onTap: () => Navigator.pop(context),
                      child: Container(
                        width: 42,
                        height: 42,
                        margin: EdgeInsets.only(top: 4, right: 16),
                        decoration: BoxDecoration(
                          color: context.colors.card,
                          borderRadius: BorderRadius.circular(14),
                          border: Border.all(color: context.colors.strokeLight, width: 1.5),
                        ),
                        child: Icon(Icons.arrow_back_rounded, color: context.colors.ink, size: 20),
                      ),
                    ),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            'SUPPORT',
                            style: NezTextStyle.eyebrow(
                                color: context.colors.muted, fontSize: 10),
                          ),
                          SizedBox(height: 2),
                          Text('Help',
                              style: NezTextStyle.displayLarge(fontSize: 32)),
                        ],
                      ),
                    ),
                  ],
                ),

                SizedBox(height: 28),

                // ── Account FAQs ───────────────────────────────────────────
                _FaqSection(
                  section: 'Account',
                  items: _faqAccount,
                ),
                SizedBox(height: 20),

                // ── Personalisation FAQs ───────────────────────────────────
                _FaqSection(
                  section: 'Personalisation',
                  items: _faqPersonalization,
                ),

                SizedBox(height: 40),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

// ── FAQ Section ───────────────────────────────────────────────────────────────

class _FaqSection extends StatelessWidget {
  const _FaqSection({required this.section, required this.items});

  final String section;
  final List<({String q, String a})> items;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        // Section header
        Row(
          children: [
            Container(
              padding: EdgeInsets.symmetric(
                  horizontal: 12, vertical: 6),
              decoration: BoxDecoration(
                color: context.colors.yellow,
                borderRadius: BorderRadius.circular(40),
                border: Border.all(
                    color: context.colors.strokeInk, width: 1.5),
              ),
              child: Text(
                section.toUpperCase(),
                style: NezTextStyle.chipLabel(fontSize: 10),
              ),
            ),
          ],
        ),
        SizedBox(height: 12),
        // FAQ Card
        Container(
          decoration: BoxDecoration(
            color: context.colors.card,
            borderRadius: BorderRadius.circular(20),
            border: Border.all(color: context.colors.strokeLight, width: 1.5),
            boxShadow: [
              BoxShadow(
                color: context.colors.ink.withValues(alpha: 0.04),
                blurRadius: 14,
                offset: Offset(0, 4),
              ),
            ],
          ),
          child: Column(
            children: items.asMap().entries.map((entry) {
              final isLast = entry.key == items.length - 1;
              return Column(
                children: [
                  _FaqTile(question: entry.value.q, answer: entry.value.a),
                  if (!isLast)
                    Padding(
                      padding: EdgeInsets.symmetric(horizontal: 18),
                      child: Container(
                          height: 1, color: context.colors.strokeLight),
                    ),
                ],
              );
            }).toList(),
          ),
        ),
      ],
    );
  }
}

// ── Expandable FAQ Tile ────────────────────────────────────────────────────────

class _FaqTile extends StatefulWidget {
  const _FaqTile({required this.question, required this.answer});

  final String question;
  final String answer;

  @override
  State<_FaqTile> createState() => _FaqTileState();
}

class _FaqTileState extends State<_FaqTile>
    with SingleTickerProviderStateMixin {
  bool _expanded = false;
  late final AnimationController _ctrl;
  late final Animation<double> _expand;

  @override
  void initState() {
    super.initState();
    _ctrl = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 220),
    );
    _expand = CurvedAnimation(parent: _ctrl, curve: Curves.easeInOut);
  }

  @override
  void dispose() {
    _ctrl.dispose();
    super.dispose();
  }

  void _toggle() {
    setState(() {
      _expanded = !_expanded;
      if (_expanded) {
        _ctrl.forward();
      } else {
        _ctrl.reverse();
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        // Question row
        GestureDetector(
          onTap: _toggle,
          behavior: HitTestBehavior.opaque,
          child: Padding(
            padding: EdgeInsets.fromLTRB(18, 16, 18, 14),
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Expanded(
                  child: Text(
                    widget.question,
                    style: NezTextStyle.body(fontSize: 14).copyWith(
                      fontWeight: FontWeight.w900,
                    ),
                    softWrap: true,
                  ),
                ),
                SizedBox(width: 12),
                AnimatedRotation(
                  turns: _expanded ? 0.5 : 0.0,
                  duration: const Duration(milliseconds: 220),
                  child: Icon(
                    Icons.keyboard_arrow_down_rounded,
                    size: 22,
                    color: context.colors.muted,
                  ),
                ),
              ],
            ),
          ),
        ),

        // Answer — animated expand
        SizeTransition(
          sizeFactor: _expand,
          axisAlignment: -1,
          child: Padding(
            padding: EdgeInsets.fromLTRB(18, 0, 18, 16),
            child: Text(
              widget.answer,
              style: NezTextStyle.subtitle(fontSize: 13)
                  .copyWith(height: 1.55),
            ),
          ),
        ),
      ],
    );
  }
}
