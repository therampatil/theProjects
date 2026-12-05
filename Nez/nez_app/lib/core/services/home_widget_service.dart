import 'dart:io';
import 'package:dio/dio.dart';
import 'package:flutter/material.dart';
import 'package:home_widget/home_widget.dart';
import 'package:path_provider/path_provider.dart';
import '../../features/feed/data/feed_provider.dart';

class NezHomeWidgetService {
  static const String appGroupId = 'group.com.example.nez_app';
  static const String androidWidgetName = 'NezHeadlineWidgetProvider';
  static const String iOSWidgetName = 'NezHeadlineWidget';

  static Future<void> initialize() async {
    try {
      await HomeWidget.setAppGroupId(appGroupId);
    } catch (e) {
      debugPrint('[NezHomeWidgetService] init error: $e');
    }
  }

  static String _formatTimeAgo(DateTime? date) {
    if (date == null) return 'Just now';
    final diff = DateTime.now().difference(date.toLocal());
    if (diff.inDays > 0) return '${diff.inDays}d ago';
    if (diff.inHours > 0) return '${diff.inHours}h ago';
    if (diff.inMinutes > 0) return '${diff.inMinutes}m ago';
    return 'Just now';
  }

  static Future<String?> _cacheWidgetImage(String? url, int? articleId) async {
    if (url == null || url.trim().isEmpty) return null;
    final cleanUrl = url.trim();
    try {
      final dir = await getApplicationSupportDirectory();
      final urlHash = cleanUrl.hashCode.abs().toRadixString(36);
      final filename = 'w_art_${articleId ?? 0}_$urlHash.jpg';
      final targetFile = File('${dir.path}/$filename');
      if (await targetFile.exists() && (await targetFile.length()) > 500) {
        return targetFile.path;
      }
      final dio = Dio();
      await dio.download(
        cleanUrl,
        targetFile.path,
        options: Options(receiveTimeout: const Duration(seconds: 4)),
      );
      if (await targetFile.exists() && (await targetFile.length()) > 500) {
        return targetFile.path;
      }
      return null;
    } catch (_) {
      return null;
    }
  }

  static Future<void> updateHeadlineWidget(ApiArticle article) async {
    await updateWithHeadlines([article], initialIndex: 0, feedType: 'top');
  }

  static Future<void> updateWithHeadlines(
    List<ApiArticle> articles, {
    int initialIndex = 0,
    String feedType = 'top',
  }) async {
    if (articles.isEmpty) return;
    try {
      final total = articles.length.clamp(1, 12);
      final activeIndex = initialIndex.clamp(0, total - 1);
      final prefix = feedType == 'maharashtra' ? 'mh_' : 'top_';

      await HomeWidget.saveWidgetData<int>('articles_count', total);
      await HomeWidget.saveWidgetData<int>('current_headline_index', activeIndex);
      await HomeWidget.saveWidgetData<String>('widget_feed_type', feedType);
      await HomeWidget.saveWidgetData<int>('${prefix}articles_count', total);

      for (int i = 0; i < total; i++) {
        final a = articles[i];
        final cleanTitle = a.title.replaceAll(RegExp(r'\s+'), ' ').trim();
        final summary = (a.overview != null && a.overview!.trim().isNotEmpty)
            ? a.overview!.trim()
            : ((a.whyThisMatters != null && a.whyThisMatters!.trim().isNotEmpty)
                ? a.whyThisMatters!.trim()
                : 'Tap to read full 360° coverage on Nez.');
        final cat = feedType == 'maharashtra'
            ? 'MAHARASHTRA'
            : (a.category ?? 'TOP STORY').toUpperCase();
        final timeStr = _formatTimeAgo(a.publishedAt);
        final sourceStr = a.source ?? 'Nez Wire';
        final idStr = a.id.toString();

        // Download/cache image file path uniquely for this article
        final imagePath = await _cacheWidgetImage(a.imageUrl, a.id);
        final safeImagePath = imagePath ?? '';
        final safeImageUrl = a.imageUrl?.trim() ?? '';

        // Active slots
        await HomeWidget.saveWidgetData<String>('article_${i}_title', cleanTitle);
        await HomeWidget.saveWidgetData<String>('article_${i}_summary', summary);
        await HomeWidget.saveWidgetData<String>('article_${i}_category', cat);
        await HomeWidget.saveWidgetData<String>('article_${i}_source', sourceStr);
        await HomeWidget.saveWidgetData<String>('article_${i}_time', timeStr);
        await HomeWidget.saveWidgetData<String>('article_${i}_id', idStr);
        await HomeWidget.saveWidgetData<String>('article_${i}_image_path', safeImagePath);
        await HomeWidget.saveWidgetData<String>('article_${i}_image_url', safeImageUrl);

        // Deck-specific slots
        await HomeWidget.saveWidgetData<String>('${prefix}article_${i}_title', cleanTitle);
        await HomeWidget.saveWidgetData<String>('${prefix}article_${i}_summary', summary);
        await HomeWidget.saveWidgetData<String>('${prefix}article_${i}_category', cat);
        await HomeWidget.saveWidgetData<String>('${prefix}article_${i}_source', sourceStr);
        await HomeWidget.saveWidgetData<String>('${prefix}article_${i}_time', timeStr);
        await HomeWidget.saveWidgetData<String>('${prefix}article_${i}_id', idStr);
        await HomeWidget.saveWidgetData<String>('${prefix}article_${i}_image_path', safeImagePath);
        await HomeWidget.saveWidgetData<String>('${prefix}article_${i}_image_url', safeImageUrl);
      }

      // Backward-compatible fallback keys
      final activeArticle = articles[activeIndex];
      final activeSummary = (activeArticle.overview != null && activeArticle.overview!.trim().isNotEmpty)
          ? activeArticle.overview!.trim()
          : ((activeArticle.whyThisMatters != null && activeArticle.whyThisMatters!.trim().isNotEmpty)
              ? activeArticle.whyThisMatters!.trim()
              : 'Tap to read full 360° coverage on Nez.');
      final activeCat = feedType == 'maharashtra'
          ? 'MAHARASHTRA'
          : (activeArticle.category ?? 'TOP STORY').toUpperCase();
      final activeImagePath = await _cacheWidgetImage(activeArticle.imageUrl, activeArticle.id);

      await HomeWidget.saveWidgetData<String>('headline_title', activeArticle.title.replaceAll(RegExp(r'\s+'), ' ').trim());
      await HomeWidget.saveWidgetData<String>('headline_summary', activeSummary);
      await HomeWidget.saveWidgetData<String>('headline_category', activeCat);
      await HomeWidget.saveWidgetData<String>('headline_source', activeArticle.source ?? 'Nez Wire');
      await HomeWidget.saveWidgetData<String>('headline_time', _formatTimeAgo(activeArticle.publishedAt));
      await HomeWidget.saveWidgetData<String>('article_id', activeArticle.id.toString());
      await HomeWidget.saveWidgetData<String>('headline_image_path', activeImagePath ?? '');

      await HomeWidget.updateWidget(
        name: androidWidgetName,
        androidName: androidWidgetName,
        iOSName: iOSWidgetName,
      );
      debugPrint('[NezHomeWidgetService] Saved $total $feedType headlines to home widget (index $activeIndex)');
    } catch (e) {
      debugPrint('[NezHomeWidgetService] update error: $e');
    }
  }

  static Future<void> updateWithTopHeadlines(List<ApiArticle> articles, {int initialIndex = 0}) async {
    await updateWithHeadlines(articles, initialIndex: initialIndex, feedType: 'top');
  }

  static Future<void> updateWithMaharashtraHeadlines(List<ApiArticle> articles, {int initialIndex = 0}) async {
    await updateWithHeadlines(articles, initialIndex: initialIndex, feedType: 'maharashtra');
  }

  static Future<bool> pinHeadlineWidget(
    BuildContext context, {
    ApiArticle? article,
    List<ApiArticle>? allArticles,
    String feedType = 'top',
  }) async {
    try {
      // 1. Sync all available headlines
      if (allArticles != null && allArticles.isNotEmpty) {
        int targetIdx = 0;
        if (article != null) {
          final found = allArticles.indexWhere((a) => a.id == article.id);
          if (found >= 0) targetIdx = found;
        }
        await updateWithHeadlines(allArticles, initialIndex: targetIdx, feedType: feedType);
      } else if (article != null) {
        await updateWithHeadlines([article], initialIndex: 0, feedType: feedType);
      }

      // 2. Request Android OS to pin the widget to the home screen
      await HomeWidget.requestPinWidget(
        name: androidWidgetName,
        androidName: androidWidgetName,
      );

      if (context.mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Row(
              children: [
                const Icon(Icons.widgets_rounded, color: Colors.white, size: 20),
                const SizedBox(width: 10),
                const Expanded(
                  child: Text(
                    'Headline pinned to Home Screen Widget! Check your home screen.',
                    style: TextStyle(fontSize: 13, color: Colors.white),
                  ),
                ),
              ],
            ),
            backgroundColor: const Color(0xFF1F1F24),
            behavior: SnackBarBehavior.floating,
            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
            duration: const Duration(seconds: 3),
          ),
        );
      }
      return true;
    } catch (e) {
      debugPrint('[NezHomeWidgetService] pin error: $e');
      if (context.mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text(
              'Headline saved to widget! You can also long-press your phone home screen to add the Nez widget.',
              style: TextStyle(fontSize: 12.5),
            ),
            backgroundColor: Color(0xFF1F1F24),
          ),
        );
      }
      return false;
    }
  }
}
