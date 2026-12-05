import 'dart:io';
import 'dart:ui' as ui;
import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter/services.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:path_provider/path_provider.dart';
import 'package:share_plus/share_plus.dart';

import '../../../core/theme/nez_colors.dart';
import '../../../core/theme/nez_typography.dart';
import '../../features/feed/data/feed_provider.dart';
import 'home_screen_widget_sheet.dart';

/// Modern Instagram Story & Social Share Sheet for Nez news articles.
/// Renders an editorial 9:16 Story format with headline, image, overview, and branding.
class NezStoryShareSheet extends StatefulWidget {
  const NezStoryShareSheet({
    super.key,
    required this.article,
  });

  final ApiArticle article;

  /// Convenience method to open the share sheet modal.
  static Future<void> show(BuildContext context, {required ApiArticle article}) {
    return showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (_) => NezStoryShareSheet(article: article),
    );
  }

  @override
  State<NezStoryShareSheet> createState() => _NezStoryShareSheetState();
}

class _NezStoryShareSheetState extends State<NezStoryShareSheet> {
  final GlobalKey _storyCardKey = GlobalKey();
  bool _isGenerating = false;

  String get _overviewText {
    final overview = widget.article.overview?.trim() ?? '';
    if (overview.isNotEmpty) return overview;
    final bullets = widget.article.whyItMattersBullets;
    if (bullets.isNotEmpty) return bullets.join(' • ');
    final whyMatters = widget.article.whyThisMatters?.trim() ?? '';
    if (whyMatters.isNotEmpty) return whyMatters;
    return widget.article.title;
  }

  Future<String?> _captureStoryPng() async {
    try {
      // Precache article image if available to ensure it paints in the capture
      final imageUrl = widget.article.imageUrl?.trim();
      if (imageUrl != null && imageUrl.isNotEmpty) {
        try {
          await precacheImage(NetworkImage(imageUrl), context);
        } catch (_) {
          // Continue even if precache fails
        }
      }

      await Future<void>.delayed(const Duration(milliseconds: 100));

      final boundary = _storyCardKey.currentContext?.findRenderObject()
          as RenderRepaintBoundary?;
      if (boundary == null) return null;

      final ui.Image image = await boundary.toImage(pixelRatio: 3.0);
      final ByteData? byteData =
          await image.toByteData(format: ui.ImageByteFormat.png);
      if (byteData == null) return null;

      final Uint8List pngBytes = byteData.buffer.asUint8List();
      final tempDir = await getTemporaryDirectory();
      final filePath =
          '${tempDir.path}/nez_story_${widget.article.id}_${DateTime.now().millisecondsSinceEpoch}.png';
      final file = File(filePath);
      await file.writeAsBytes(pngBytes);
      return filePath;
    } catch (e) {
      debugPrint('[NezStoryShare] Capture failed: $e');
      return null;
    }
  }

  Future<void> _shareToInstagramStory() async {
    setState(() => _isGenerating = true);
    final filePath = await _captureStoryPng();
    if (!mounted) return;
    setState(() => _isGenerating = false);

    final deepLink = 'nez://article/${widget.article.id}';
    final shareCaption =
        '${widget.article.title}\n\nRead the full 360° story on Nez 👇\n$deepLink';

    // Copy link to clipboard so the user can easily paste it as a link sticker
    await Clipboard.setData(ClipboardData(text: deepLink));

    if (mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            'Link copied! Add it as a Link Sticker on Instagram Story 🔗',
            style: NezTextStyle.bodySmall(color: Colors.white),
          ),
          backgroundColor: const Color(0xFFE1306C),
          behavior: SnackBarBehavior.floating,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(16),
          ),
          duration: const Duration(seconds: 3),
        ),
      );
    }

    if (!mounted) return;
    final box = context.findRenderObject() as RenderBox?;
    final sharePositionOrigin =
        box != null ? box.localToGlobal(Offset.zero) & box.size : null;

    if (filePath != null) {
      await Share.shareXFiles(
        [XFile(filePath)],
        text: shareCaption,
        subject: widget.article.title,
        sharePositionOrigin: sharePositionOrigin,
      );
    } else {
      await Share.share(
        shareCaption,
        subject: widget.article.title,
        sharePositionOrigin: sharePositionOrigin,
      );
    }
  }

  Future<void> _shareGeneralImage() async {
    setState(() => _isGenerating = true);
    final filePath = await _captureStoryPng();
    if (!mounted) return;
    setState(() => _isGenerating = false);

    final deepLink = 'nez://article/${widget.article.id}';
    final shareCaption =
        '${widget.article.title}\n\nRead this on Nez 👇\n$deepLink';

    if (!mounted) return;
    final box = context.findRenderObject() as RenderBox?;
    final sharePositionOrigin =
        box != null ? box.localToGlobal(Offset.zero) & box.size : null;

    if (filePath != null) {
      await Share.shareXFiles(
        [XFile(filePath)],
        text: shareCaption,
        subject: widget.article.title,
        sharePositionOrigin: sharePositionOrigin,
      );
    } else {
      await Share.share(
        shareCaption,
        subject: widget.article.title,
        sharePositionOrigin: sharePositionOrigin,
      );
    }
  }

  Future<void> _copyTextSummary() async {
    final deepLink = 'nez://article/${widget.article.id}';
    final summaryText =
        '${widget.article.title}\n\nOVERVIEW:\n$_overviewText\n\nRead more on Nez: $deepLink';
    await Clipboard.setData(ClipboardData(text: summaryText));

    if (mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            'Headline and Overview copied to clipboard!',
            style: NezTextStyle.bodySmall(color: Colors.white),
          ),
          backgroundColor: context.colors.ink,
          behavior: SnackBarBehavior.floating,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(16),
          ),
          duration: const Duration(seconds: 2),
        ),
      );
      Navigator.of(context).pop();
    }
  }

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    final mediaQuery = MediaQuery.of(context);

    return Container(
      constraints: BoxConstraints(
        maxHeight: mediaQuery.size.height * 0.92,
      ),
      decoration: BoxDecoration(
        color: colors.card,
        borderRadius: const BorderRadius.vertical(top: Radius.circular(28)),
        border: Border.all(color: colors.strokeLight, width: 1.5),
      ),
      padding: EdgeInsets.fromLTRB(
        20,
        14,
        20,
        mediaQuery.padding.bottom + 16,
      ),
      child: SingleChildScrollView(
        physics: const BouncingScrollPhysics(),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            // Drag handle
            Center(
              child: Container(
                width: 38,
                height: 4.5,
                decoration: BoxDecoration(
                  color: colors.strokeLight,
                  borderRadius: BorderRadius.circular(3),
                ),
              ),
            ),
          const SizedBox(height: 16),

          // Header
          Row(
            children: [
              Container(
                padding: const EdgeInsets.all(8),
                decoration: BoxDecoration(
                  gradient: const LinearGradient(
                    colors: [
                      Color(0xFF833AB4),
                      Color(0xFFFD1D1D),
                      Color(0xFFFCB045),
                    ],
                    begin: Alignment.topLeft,
                    end: Alignment.bottomRight,
                  ),
                  borderRadius: BorderRadius.circular(12),
                ),
                child: const Icon(
                  Icons.auto_stories_rounded,
                  size: 18,
                  color: Colors.white,
                ),
              ),
              const SizedBox(width: 12),
              Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'Share Story Card',
                    style: NezTextStyle.displayLarge(
                      fontSize: 17,
                      color: colors.ink,
                    ),
                  ),
                  Text(
                    'Optimized for Instagram Story & WhatsApp status',
                    style: NezTextStyle.subtitle(fontSize: 11),
                  ),
                ],
              ),
              const Spacer(),
              IconButton(
                icon: Icon(Icons.close_rounded, size: 20, color: colors.muted),
                onPressed: () => Navigator.of(context).pop(),
                splashRadius: 20,
              ),
            ],
          ),
          const SizedBox(height: 18),

          // Visual Story Card Preview (scaled to fit modal)
          Center(
            child: Container(
              constraints: const BoxConstraints(maxHeight: 330),
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(20),
                boxShadow: [
                  BoxShadow(
                    color: Colors.black.withValues(alpha: 0.25),
                    blurRadius: 18,
                    offset: const Offset(0, 8),
                  ),
                ],
              ),
              child: ClipRRect(
                borderRadius: BorderRadius.circular(20),
                child: AspectRatio(
                  aspectRatio: 9 / 16,
                  child: FittedBox(
                    fit: BoxFit.contain,
                    child: RepaintBoundary(
                      key: _storyCardKey,
                      child: _InstagramStoryGraphic(
                        article: widget.article,
                        overviewText: _overviewText,
                      ),
                    ),
                  ),
                ),
              ),
            ),
          ),
          const SizedBox(height: 20),

          // Action Buttons
          if (_isGenerating)
            Padding(
              padding: const EdgeInsets.symmetric(vertical: 12),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  SizedBox(
                    width: 18,
                    height: 18,
                    child: CircularProgressIndicator(
                      strokeWidth: 2,
                      color: colors.coral,
                    ),
                  ),
                  const SizedBox(width: 12),
                  Text(
                    'Rendering high-res Story image...',
                    style: NezTextStyle.bodySmall(color: colors.ink),
                  ),
                ],
              ),
            )
          else ...[
            // Share to Instagram Story Primary Button
            GestureDetector(
              onTap: _shareToInstagramStory,
              child: Container(
                width: double.infinity,
                padding: const EdgeInsets.symmetric(vertical: 14),
                decoration: BoxDecoration(
                  gradient: const LinearGradient(
                    colors: [
                      Color(0xFF833AB4),
                      Color(0xFFE1306C),
                      Color(0xFFFD1D1D),
                      Color(0xFFF77737),
                    ],
                    begin: Alignment.centerLeft,
                    end: Alignment.centerRight,
                  ),
                  borderRadius: BorderRadius.circular(16),
                  boxShadow: [
                    BoxShadow(
                      color: const Color(0xFFE1306C).withValues(alpha: 0.35),
                      blurRadius: 12,
                      offset: const Offset(0, 4),
                    ),
                  ],
                ),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    const Icon(
                      Icons.camera_alt_outlined,
                      size: 20,
                      color: Colors.white,
                    ),
                    const SizedBox(width: 8),
                    Text(
                      'Share to Instagram Story',
                      style: GoogleFonts.nunito(
                        fontSize: 14.5,
                        fontWeight: FontWeight.w800,
                        color: Colors.white,
                        letterSpacing: 0.3,
                      ),
                    ),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 10),

            // Secondary Buttons: Share Image Card / Copy Summary
            Row(
              children: [
                Expanded(
                  child: OutlinedButton.icon(
                    onPressed: _shareGeneralImage,
                    icon: Icon(
                      Icons.share_rounded,
                      size: 16,
                      color: colors.ink,
                    ),
                    label: Text(
                      'Share Image',
                      style: NezTextStyle.chipLabel(
                        fontSize: 12,
                        color: colors.ink,
                      ),
                    ),
                    style: OutlinedButton.styleFrom(
                      side: BorderSide(color: colors.strokeLight, width: 1.5),
                      padding: const EdgeInsets.symmetric(vertical: 12),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(14),
                      ),
                    ),
                  ),
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: OutlinedButton.icon(
                    onPressed: _copyTextSummary,
                    icon: Icon(
                      Icons.copy_rounded,
                      size: 16,
                      color: colors.ink,
                    ),
                    label: Text(
                      'Copy Text',
                      style: NezTextStyle.chipLabel(
                        fontSize: 12,
                        color: colors.ink,
                      ),
                    ),
                    style: OutlinedButton.styleFrom(
                      side: BorderSide(color: colors.strokeLight, width: 1.5),
                      padding: const EdgeInsets.symmetric(vertical: 12),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(14),
                      ),
                    ),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 10),
            SizedBox(
              width: double.infinity,
              child: OutlinedButton.icon(
                onPressed: () {
                  Navigator.of(context).pop();
                  showHomeScreenWidgetSheet(context, article: widget.article);
                },
                icon: Icon(
                  Icons.widgets_rounded,
                  size: 16,
                  color: colors.coral,
                ),
                label: Text(
                  'Pin to Mobile Home Screen Widget',
                  style: NezTextStyle.chipLabel(
                    fontSize: 12.5,
                    color: colors.coral,
                  ).copyWith(fontWeight: FontWeight.bold),
                ),
                style: OutlinedButton.styleFrom(
                  side: BorderSide(color: colors.coral.withValues(alpha: 0.5), width: 1.5),
                  padding: const EdgeInsets.symmetric(vertical: 12),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(14),
                  ),
                ),
              ),
            ),
          ],
        ],
      ),
      ),
    );
  }
}

/// The high-definition 9:16 Story Graphic rendered to PNG.
class _InstagramStoryGraphic extends StatelessWidget {
  const _InstagramStoryGraphic({
    required this.article,
    required this.overviewText,
  });

  final ApiArticle article;
  final String overviewText;

  @override
  Widget build(BuildContext context) {
    final imageUrl = (article.imageUrl?.trim().isNotEmpty ?? false)
        ? article.imageUrl!.trim()
        : null;

    final isMarathi = article.language == 'mr' ||
        (article.category ?? '').trim().toLowerCase() == 'maharashtra';

    final cleanTitle = article.title.replaceAll(RegExp(r'\s+'), ' ').trim();
    final titleLength = cleanTitle.length;

    // Dynamically scale typography & image so the headline is ALWAYS 100% visible
    // and never truncated or clipped, while maintaining optimal aesthetic balance.
    final double titleFontSize;
    final double titleHeight;
    final double imageHeight;

    if (titleLength <= 60) {
      titleFontSize = 17.0;
      titleHeight = 1.25;
      imageHeight = 125.0;
    } else if (titleLength <= 100) {
      titleFontSize = 15.2;
      titleHeight = 1.22;
      imageHeight = 115.0;
    } else if (titleLength <= 150) {
      titleFontSize = 13.8;
      titleHeight = 1.20;
      imageHeight = 100.0;
    } else {
      titleFontSize = 12.8;
      titleHeight = 1.18;
      imageHeight = 88.0;
    }

    // Standard 9:16 logical canvas: 360 x 640 (scales to 1080x1920 at 3.0 ratio)
    return Container(
      width: 360,
      height: 640,
      decoration: const BoxDecoration(
        gradient: LinearGradient(
          colors: [
            Color(0xFF0D0D14),
            Color(0xFF141422),
            Color(0xFF0F0F1A),
          ],
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
        ),
      ),
      child: Stack(
        children: [
          // Background ambient aesthetic glow circles
          Positioned(
            top: -40,
            right: -40,
            child: Container(
              width: 180,
              height: 180,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                color: const Color(0xFFFF5238).withValues(alpha: 0.15),
              ),
            ),
          ),
          Positioned(
            bottom: 40,
            left: -40,
            child: Container(
              width: 200,
              height: 200,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                color: const Color(0xFF8B85FF).withValues(alpha: 0.12),
              ),
            ),
          ),

          // Story Card Container
          Padding(
            padding: const EdgeInsets.fromLTRB(20, 26, 20, 22),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // Top Editorial Bar
                Row(
                  crossAxisAlignment: CrossAxisAlignment.center,
                  children: [
                    Image.asset(
                      'assets/images/nez_logo.png',
                      height: 22,
                      fit: BoxFit.contain,
                    ),
                    const SizedBox(width: 8),
                    Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 8,
                        vertical: 3,
                      ),
                      decoration: BoxDecoration(
                        color: const Color(0xFFFF5238).withValues(alpha: 0.15),
                        borderRadius: BorderRadius.circular(6),
                        border: Border.all(
                          color: const Color(0xFFFF5238).withValues(alpha: 0.4),
                          width: 1,
                        ),
                      ),
                      child: Text(
                        isMarathi ? 'NEZ विशेष' : '360° INTELLIGENCE',
                        style: GoogleFonts.nunito(
                          fontSize: 9,
                          fontWeight: FontWeight.w900,
                          color: const Color(0xFFFF5238),
                          letterSpacing: 0.8,
                        ),
                      ),
                    ),
                    const Spacer(),
                    Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 9,
                        vertical: 4,
                      ),
                      decoration: BoxDecoration(
                        color: Colors.white.withValues(alpha: 0.08),
                        borderRadius: BorderRadius.circular(8),
                      ),
                      child: Text(
                        '#${(article.category ?? 'News').toUpperCase()}',
                        style: GoogleFonts.nunito(
                          fontSize: 9.5,
                          fontWeight: FontWeight.w800,
                          color: Colors.white70,
                          letterSpacing: 0.5,
                        ),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 16),

                // Headline with vertical accent line (Full title guaranteed - never cut off)
                IntrinsicHeight(
                  child: Row(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      Container(
                        width: 3.5,
                        decoration: BoxDecoration(
                          color: const Color(0xFFFF5238),
                          borderRadius: BorderRadius.circular(2),
                        ),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: Text(
                          cleanTitle,
                          style: GoogleFonts.syne(
                            fontSize: titleFontSize,
                            fontWeight: FontWeight.w800,
                            color: Colors.white,
                            height: titleHeight,
                          ),
                          softWrap: true,
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 14),

                // Featured Image (if available)
                if (imageUrl != null) ...[
                  ClipRRect(
                    borderRadius: BorderRadius.circular(14),
                    child: Container(
                      width: double.infinity,
                      height: imageHeight,
                      decoration: BoxDecoration(
                        border: Border.all(
                          color: Colors.white.withValues(alpha: 0.12),
                          width: 1,
                        ),
                      ),
                      child: Image.network(
                        imageUrl,
                        fit: BoxFit.cover,
                        errorBuilder: (_, _, _) => const SizedBox(),
                      ),
                    ),
                  ),
                  const SizedBox(height: 14),
                ],

                // ── The Overview Card (Requested Feature) ───────────────────
                Expanded(
                  child: Container(
                    width: double.infinity,
                    padding: const EdgeInsets.all(14),
                    decoration: BoxDecoration(
                      color: const Color(0xFF1E1E2C).withValues(alpha: 0.85),
                      borderRadius: BorderRadius.circular(16),
                      border: Border.all(
                        color: Colors.white.withValues(alpha: 0.1),
                        width: 1.2,
                      ),
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          children: [
                            const Icon(
                              Icons.article_outlined,
                              size: 14,
                              color: Color(0xFFFF5238),
                            ),
                            const SizedBox(width: 6),
                            Text(
                              isMarathi ? 'वृत्त सारांश (OVERVIEW)' : 'STORY OVERVIEW',
                              style: GoogleFonts.nunito(
                                fontSize: 10,
                                fontWeight: FontWeight.w900,
                                color: const Color(0xFFFF5238),
                                letterSpacing: 0.8,
                              ),
                            ),
                            const Spacer(),
                            if ((article.source ?? '').isNotEmpty)
                              Text(
                                article.source!,
                                style: GoogleFonts.nunito(
                                  fontSize: 10,
                                  color: Colors.white54,
                                  fontWeight: FontWeight.w600,
                                ),
                              ),
                          ],
                        ),
                        const SizedBox(height: 8),
                        Expanded(
                          child: Text(
                            overviewText,
                            style: GoogleFonts.nunito(
                              fontSize: 12.5,
                              color: Colors.white.withValues(alpha: 0.92),
                              height: 1.45,
                              fontWeight: FontWeight.w500,
                            ),
                            maxLines: imageUrl != null ? (titleLength > 100 ? 5 : 7) : 12,
                            overflow: TextOverflow.ellipsis,
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
                const SizedBox(height: 14),

                // Bottom Brand Tag
                Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 14,
                    vertical: 8,
                  ),
                  decoration: BoxDecoration(
                    color: Colors.white.withValues(alpha: 0.05),
                    borderRadius: BorderRadius.circular(30),
                    border: Border.all(
                      color: Colors.white.withValues(alpha: 0.08),
                    ),
                  ),
                  child: Row(
                    children: [
                      const Icon(
                        Icons.insights_rounded,
                        size: 14,
                        color: Color(0xFFFF5238),
                      ),
                      const SizedBox(width: 8),
                      Expanded(
                        child: Text(
                          isMarathi
                              ? 'सखोल विश्लेषण Nez ॲपवर वाचा'
                              : 'Read deep insights & timeline on Nez',
                          style: GoogleFonts.nunito(
                            fontSize: 10.5,
                            fontWeight: FontWeight.w700,
                            color: Colors.white70,
                          ),
                        ),
                      ),
                      Text(
                        'nez.news',
                        style: GoogleFonts.nunito(
                          fontSize: 10,
                          fontWeight: FontWeight.w900,
                          color: const Color(0xFFFF5238),
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
