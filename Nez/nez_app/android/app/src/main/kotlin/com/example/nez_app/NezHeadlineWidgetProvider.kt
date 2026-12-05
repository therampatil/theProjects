package com.example.nez_app

import android.app.PendingIntent
import android.appwidget.AppWidgetManager
import android.content.ComponentName
import android.content.Context
import android.content.Intent
import android.content.SharedPreferences
import android.graphics.Bitmap
import android.graphics.BitmapFactory
import android.net.Uri
import android.util.Log
import android.view.View
import android.widget.RemoteViews
import es.antonborri.home_widget.HomeWidgetLaunchIntent
import es.antonborri.home_widget.HomeWidgetPlugin
import es.antonborri.home_widget.HomeWidgetProvider
import org.json.JSONArray
import java.io.File
import java.io.FileOutputStream
import java.net.HttpURLConnection
import java.net.URL
import java.text.SimpleDateFormat
import java.util.Locale
import java.util.TimeZone

class NezHeadlineWidgetProvider : HomeWidgetProvider() {

    companion object {
        private const val TAG = "NezHeadlineWidget"
        const val ACTION_NEXT_HEADLINE = "com.example.nez_app.ACTION_NEXT_HEADLINE"
        const val ACTION_PREV_HEADLINE = "com.example.nez_app.ACTION_PREV_HEADLINE"
        const val ACTION_TOGGLE_CATEGORY = "com.example.nez_app.ACTION_TOGGLE_CATEGORY"
        private const val BASE_API_URL = "https://nez-uudt.onrender.com"
        private const val MIN_FETCH_INTERVAL_MS = 10 * 60 * 1000L // 10 minutes

        private fun getSafeInt(prefs: SharedPreferences, key: String, default: Int): Int {
            return try {
                prefs.getInt(key, default)
            } catch (e: Exception) {
                try {
                    prefs.getLong(key, default.toLong()).toInt()
                } catch (e2: Exception) {
                    try {
                        prefs.getString(key, null)?.toIntOrNull() ?: default
                    } catch (e3: Exception) {
                        default
                    }
                }
            }
        }

        private fun formatIsoTimeAgo(isoString: String?): String {
            if (isoString.isNullOrEmpty()) return "Just now"
            return try {
                val format = SimpleDateFormat("yyyy-MM-dd'T'HH:mm:ss", Locale.US)
                format.timeZone = TimeZone.getTimeZone("UTC")
                val clean = isoString.split(".")[0].replace("Z", "")
                val date = format.parse(clean) ?: return "Just now"
                val diffMs = System.currentTimeMillis() - date.time
                val minutes = (diffMs / (1000 * 60)).toInt()
                val hours = (diffMs / (1000 * 60 * 60)).toInt()
                val days = (diffMs / (1000 * 60 * 60 * 24)).toInt()
                when {
                    days > 0 -> "${days}d ago"
                    hours > 0 -> "${hours}h ago"
                    minutes > 0 -> "${minutes}m ago"
                    else -> "Just now"
                }
            } catch (e: Exception) {
                "Just now"
            }
        }

        private fun downloadAndCacheImage(context: Context, imageUrl: String, articleId: String): String {
            return try {
                val urlHash = Math.abs(imageUrl.hashCode()).toString(36)
                val fileName = "w_art_${articleId}_$urlHash.jpg"
                val file = File(context.filesDir, fileName)
                if (file.exists() && file.length() > 500) {
                    return file.absolutePath
                }
                val url = URL(imageUrl)
                val conn = (url.openConnection() as HttpURLConnection).apply {
                    connectTimeout = 6000
                    readTimeout = 6000
                    instanceFollowRedirects = true
                    setRequestProperty("User-Agent", "NezApp-Widget/1.0")
                }
                if (conn.responseCode == 200) {
                    conn.inputStream.use { input ->
                        FileOutputStream(file).use { output ->
                            input.copyTo(output)
                        }
                    }
                    if (file.exists() && file.length() > 500) {
                        file.absolutePath
                    } else {
                        ""
                    }
                } else {
                    ""
                }
            } catch (e: Exception) {
                Log.w(TAG, "Failed to download image for article $articleId: ${e.message}")
                ""
            }
        }
    }

    override fun onReceive(context: Context, intent: Intent) {
        val action = intent.action
        Log.d(TAG, "onReceive action=$action")

        if (action == ACTION_NEXT_HEADLINE || action == ACTION_PREV_HEADLINE) {
            try {
                val widgetData = HomeWidgetPlugin.getData(context)
                val count = getSafeInt(widgetData, "articles_count", 1).coerceAtLeast(1)
                val currentIndex = getSafeInt(widgetData, "current_headline_index", 0)

                val newIndex = if (action == ACTION_NEXT_HEADLINE) {
                    (currentIndex + 1) % count
                } else {
                    (currentIndex - 1 + count) % count
                }

                widgetData.edit().putInt("current_headline_index", newIndex).apply()

                val appWidgetManager = AppWidgetManager.getInstance(context)
                val componentName = ComponentName(context, NezHeadlineWidgetProvider::class.java)
                val appWidgetIds = appWidgetManager.getAppWidgetIds(componentName)
                renderWidgetViews(context, appWidgetManager, appWidgetIds, widgetData)
            } catch (e: Exception) {
                Log.e(TAG, "Error in onReceive navigation: ", e)
            }
            return
        }

        if (action == ACTION_TOGGLE_CATEGORY) {
            try {
                val widgetData = HomeWidgetPlugin.getData(context)
                val currentType = widgetData.getString("widget_feed_type", "top") ?: "top"
                val nextType = if (currentType == "maharashtra") "top" else "maharashtra"
                val sourcePrefix = if (nextType == "maharashtra") "mh_" else "top_"

                val targetCount = getSafeInt(widgetData, "${sourcePrefix}articles_count", 0)
                val editor = widgetData.edit()
                editor.putString("widget_feed_type", nextType)

                if (targetCount > 0) {
                    editor.putInt("articles_count", targetCount)
                    editor.putInt("current_headline_index", 0)

                    for (i in 0 until targetCount) {
                        editor.putString("article_${i}_title", widgetData.getString("${sourcePrefix}article_${i}_title", ""))
                        editor.putString("article_${i}_summary", widgetData.getString("${sourcePrefix}article_${i}_summary", ""))
                        editor.putString("article_${i}_category", widgetData.getString("${sourcePrefix}article_${i}_category", ""))
                        editor.putString("article_${i}_source", widgetData.getString("${sourcePrefix}article_${i}_source", ""))
                        editor.putString("article_${i}_time", widgetData.getString("${sourcePrefix}article_${i}_time", ""))
                        editor.putString("article_${i}_id", widgetData.getString("${sourcePrefix}article_${i}_id", ""))
                        editor.putString("article_${i}_image_path", widgetData.getString("${sourcePrefix}article_${i}_image_path", ""))
                    }
                    editor.apply()

                    val appWidgetManager = AppWidgetManager.getInstance(context)
                    val componentName = ComponentName(context, NezHeadlineWidgetProvider::class.java)
                    val appWidgetIds = appWidgetManager.getAppWidgetIds(componentName)
                    renderWidgetViews(context, appWidgetManager, appWidgetIds, widgetData)
                } else {
                    editor.apply()
                    // If target deck is empty, trigger immediate live fetch for that category
                    triggerBackgroundRefresh(context, force = true)
                }
            } catch (e: Exception) {
                Log.e(TAG, "Error in onReceive toggle category: ", e)
            }
            return
        }

        super.onReceive(context, intent)
    }

    override fun onUpdate(
        context: Context,
        appWidgetManager: AppWidgetManager,
        appWidgetIds: IntArray,
        widgetData: SharedPreferences,
    ) {
        // 1. Immediately render cached data to keep widget responsive
        renderWidgetViews(context, appWidgetManager, appWidgetIds, widgetData)

        // 2. Automatically refresh headlines from server in background if interval elapsed
        triggerBackgroundRefresh(context, force = false)
    }

    private fun renderWidgetViews(
        context: Context,
        appWidgetManager: AppWidgetManager,
        appWidgetIds: IntArray,
        widgetData: SharedPreferences,
    ) {
        try {
            val count = getSafeInt(widgetData, "articles_count", 1).coerceAtLeast(1)
            val currentIndex = getSafeInt(widgetData, "current_headline_index", 0).coerceIn(0, count - 1)
            val currentType = widgetData.getString("widget_feed_type", "top") ?: "top"
            val isMaharashtra = currentType == "maharashtra"

            val title = widgetData.getString("article_${currentIndex}_title", null)?.takeIf { it.isNotBlank() }
                ?: widgetData.getString("headline_title", null)?.takeIf { it.isNotBlank() }
                ?: "Top Stories on Nez"

            val summary = widgetData.getString("article_${currentIndex}_summary", null)?.takeIf { it.isNotBlank() }
                ?: widgetData.getString("headline_summary", null)?.takeIf { it.isNotBlank() }
                ?: "Tap to explore the latest verified news and 360° perspectives."

            val category = widgetData.getString("article_${currentIndex}_category", null)?.takeIf { it.isNotBlank() }
                ?: widgetData.getString("headline_category", null)?.takeIf { it.isNotBlank() }
                ?: (if (isMaharashtra) "MAHARASHTRA" else "TOP STORY")

            val source = widgetData.getString("article_${currentIndex}_source", null)?.takeIf { it.isNotBlank() }
                ?: widgetData.getString("headline_source", null)?.takeIf { it.isNotBlank() }
                ?: "Nez Wire"

            val time = widgetData.getString("article_${currentIndex}_time", null)?.takeIf { it.isNotBlank() }
                ?: widgetData.getString("headline_time", null)?.takeIf { it.isNotBlank() }
                ?: "Just now"

            val articleId = widgetData.getString("article_${currentIndex}_id", null)?.takeIf { it.isNotBlank() }
                ?: widgetData.getString("article_id", null)?.takeIf { it.isNotBlank() }

            // ── Accurate image lookup: never fallback to slot 0 image for slots > 0 ──
            val rawSlotImg = widgetData.getString("article_${currentIndex}_image_path", null)?.trim()
            val imagePath = if (!rawSlotImg.isNullOrEmpty()) {
                rawSlotImg
            } else if (currentIndex == 0) {
                widgetData.getString("headline_image_path", null)?.trim()?.takeIf { it.isNotEmpty() }
            } else {
                null
            }

            val indexText = "${currentIndex + 1}/$count"
            val metaText = "$source • $time"
            val toggleButtonText = if (isMaharashtra) "🌐 TOP STORIES" else "⚡ MH NEWS"

            appWidgetIds.forEach { widgetId ->
                try {
                    val views = RemoteViews(context.packageName, R.layout.nez_headline_widget).apply {
                        setTextViewText(R.id.widget_title, title)
                        setTextViewText(R.id.widget_summary, summary)
                        setTextViewText(R.id.widget_category, category.uppercase())
                        setTextViewText(R.id.widget_index, indexText)
                        setTextViewText(R.id.widget_meta, metaText)
                        setTextViewText(R.id.btn_toggle_feed, toggleButtonText)

                        // ── Image Rendering ─────────────────────────────────
                        if (!imagePath.isNullOrEmpty()) {
                            try {
                                val file = File(imagePath)
                                if (file.exists() && file.canRead() && file.length() > 500) {
                                    val options = BitmapFactory.Options().apply {
                                        inJustDecodeBounds = true
                                    }
                                    BitmapFactory.decodeFile(imagePath, options)
                                    var sampleSize = 1
                                    while (options.outWidth / sampleSize > 480 || options.outHeight / sampleSize > 240) {
                                        sampleSize *= 2
                                    }
                                    val decodeOptions = BitmapFactory.Options().apply {
                                        inSampleSize = sampleSize
                                    }
                                    val bitmap = BitmapFactory.decodeFile(imagePath, decodeOptions)
                                    if (bitmap != null) {
                                        setImageViewBitmap(R.id.widget_image, bitmap)
                                        setViewVisibility(R.id.widget_image, View.VISIBLE)
                                    } else {
                                        setViewVisibility(R.id.widget_image, View.GONE)
                                    }
                                } else {
                                    setViewVisibility(R.id.widget_image, View.GONE)
                                }
                            } catch (e: Exception) {
                                setViewVisibility(R.id.widget_image, View.GONE)
                            }
                        } else {
                            setViewVisibility(R.id.widget_image, View.GONE)
                        }

                        // ── Open App Logo Intent ─────────────────────────────
                        val openAppIntent = HomeWidgetLaunchIntent.getActivity(
                            context,
                            MainActivity::class.java,
                            Uri.parse("nez://home")
                        )
                        setOnClickPendingIntent(R.id.btn_open_app, openAppIntent)

                        // ── Toggle Category Intent (Switch Top vs Maharashtra)
                        val toggleIntent = Intent(context, NezHeadlineWidgetProvider::class.java).apply {
                            this.action = ACTION_TOGGLE_CATEGORY
                            putExtra(AppWidgetManager.EXTRA_APPWIDGET_ID, widgetId)
                        }
                        val togglePendingIntent = PendingIntent.getBroadcast(
                            context,
                            widgetId * 10 + 3,
                            toggleIntent,
                            PendingIntent.FLAG_UPDATE_CURRENT or PendingIntent.FLAG_IMMUTABLE
                        )
                        setOnClickPendingIntent(R.id.btn_toggle_feed, togglePendingIntent)
                        setOnClickPendingIntent(R.id.widget_category, togglePendingIntent)

                        // ── Swap News Carousel Intents (Prev, Next, Index) ───
                        val prevIntent = Intent(context, NezHeadlineWidgetProvider::class.java).apply {
                            this.action = ACTION_PREV_HEADLINE
                            putExtra(AppWidgetManager.EXTRA_APPWIDGET_ID, widgetId)
                        }
                        val prevPendingIntent = PendingIntent.getBroadcast(
                            context,
                            widgetId * 10 + 1,
                            prevIntent,
                            PendingIntent.FLAG_UPDATE_CURRENT or PendingIntent.FLAG_IMMUTABLE
                        )
                        setOnClickPendingIntent(R.id.btn_prev, prevPendingIntent)

                        val nextIntent = Intent(context, NezHeadlineWidgetProvider::class.java).apply {
                            this.action = ACTION_NEXT_HEADLINE
                            putExtra(AppWidgetManager.EXTRA_APPWIDGET_ID, widgetId)
                        }
                        val nextPendingIntent = PendingIntent.getBroadcast(
                            context,
                            widgetId * 10 + 2,
                            nextIntent,
                            PendingIntent.FLAG_UPDATE_CURRENT or PendingIntent.FLAG_IMMUTABLE
                        )
                        setOnClickPendingIntent(R.id.btn_next, nextPendingIntent)
                        setOnClickPendingIntent(R.id.widget_index, nextPendingIntent)

                        // ── Open Article Deep Link Intent ────────────────────
                        val launchUri = if (!articleId.isNullOrEmpty()) {
                            Uri.parse("nez://article/$articleId")
                        } else {
                            Uri.parse("nez://home")
                        }

                        val openPendingIntent = HomeWidgetLaunchIntent.getActivity(
                            context,
                            MainActivity::class.java,
                            launchUri
                        )
                        setOnClickPendingIntent(R.id.card_body, openPendingIntent)
                        setOnClickPendingIntent(R.id.btn_read_story, openPendingIntent)
                    }

                    appWidgetManager.updateAppWidget(widgetId, views)
                } catch (e: Exception) {
                    Log.e(TAG, "Error updating single widget instance $widgetId: ", e)
                }
            }
        } catch (e: Exception) {
            Log.e(TAG, "Error in renderWidgetViews: ", e)
        }
    }

    private fun triggerBackgroundRefresh(context: Context, force: Boolean = false) {
        val widgetData = HomeWidgetPlugin.getData(context)
        val now = System.currentTimeMillis()
        val lastFetch = widgetData.getLong("last_background_fetch_time", 0L)

        if (!force && (now - lastFetch < MIN_FETCH_INTERVAL_MS)) {
            return
        }

        Thread {
            try {
                val currentType = widgetData.getString("widget_feed_type", "top") ?: "top"
                val isMaharashtra = currentType == "maharashtra"
                val endpoint = if (isMaharashtra) {
                    "$BASE_API_URL/headlines/latest?limit=10&category=maharashtra"
                } else {
                    "$BASE_API_URL/headlines/latest?limit=10"
                }

                val url = URL(endpoint)
                val conn = (url.openConnection() as HttpURLConnection).apply {
                    connectTimeout = 8000
                    readTimeout = 8000
                    requestMethod = "GET"
                    setRequestProperty("User-Agent", "NezApp-Widget/1.0")
                }

                if (conn.responseCode == 200) {
                    val responseText = conn.inputStream.bufferedReader().use { it.readText() }
                    val jsonArray = JSONArray(responseText)
                    if (jsonArray.length() > 0) {
                        val count = jsonArray.length().coerceAtMost(10)
                        val editor = widgetData.edit()
                        val prefix = if (isMaharashtra) "mh_" else "top_"

                        editor.putInt("articles_count", count)
                        editor.putInt("${prefix}articles_count", count)

                        for (i in 0 until count) {
                            val item = jsonArray.getJSONObject(i)
                            val id = item.optLong("id", 0L).toString()
                            val rawTitle = item.optString("headline", "").replace(Regex("\\s+"), " ").trim()
                            val summary = item.optString("overview", "").trim().ifEmpty {
                                "Tap to read full 360° coverage on Nez."
                            }
                            val category = if (isMaharashtra) "MAHARASHTRA" else item.optString("category", "TOP STORY").uppercase()
                            val source = item.optString("source", "Nez Wire")
                            val pubAt = item.optString("published_at", "")
                            val timeStr = formatIsoTimeAgo(pubAt)
                            val imageUrl = item.optString("image_url", "").trim()

                            var localImgPath = ""
                            if (imageUrl.isNotEmpty()) {
                                localImgPath = downloadAndCacheImage(context, imageUrl, id)
                            }

                            // Active slot
                            editor.putString("article_${i}_title", rawTitle)
                            editor.putString("article_${i}_summary", summary)
                            editor.putString("article_${i}_category", category)
                            editor.putString("article_${i}_source", source)
                            editor.putString("article_${i}_time", timeStr)
                            editor.putString("article_${i}_id", id)
                            editor.putString("article_${i}_image_path", localImgPath)

                            // Deck-specific slot
                            editor.putString("${prefix}article_${i}_title", rawTitle)
                            editor.putString("${prefix}article_${i}_summary", summary)
                            editor.putString("${prefix}article_${i}_category", category)
                            editor.putString("${prefix}article_${i}_source", source)
                            editor.putString("${prefix}article_${i}_time", timeStr)
                            editor.putString("${prefix}article_${i}_id", id)
                            editor.putString("${prefix}article_${i}_image_path", localImgPath)
                        }

                        // Fallback headline keys
                        val firstItem = jsonArray.getJSONObject(0)
                        val firstId = firstItem.optLong("id", 0L).toString()
                        val firstImg = firstItem.optString("image_url", "").trim()
                        var firstImgPath = ""
                        if (firstImg.isNotEmpty()) {
                            firstImgPath = downloadAndCacheImage(context, firstImg, firstId)
                        }
                        editor.putString("headline_title", firstItem.optString("headline", "").replace(Regex("\\s+"), " ").trim())
                        editor.putString("headline_summary", firstItem.optString("overview", "").trim())
                        editor.putString("headline_category", if (isMaharashtra) "MAHARASHTRA" else firstItem.optString("category", "TOP STORY").uppercase())
                        editor.putString("headline_source", firstItem.optString("source", "Nez Wire"))
                        editor.putString("headline_time", formatIsoTimeAgo(firstItem.optString("published_at", "")))
                        editor.putString("article_id", firstId)
                        editor.putString("headline_image_path", firstImgPath)

                        editor.putLong("last_background_fetch_time", System.currentTimeMillis())
                        editor.apply()

                        // Re-render widget on UI
                        val appWidgetManager = AppWidgetManager.getInstance(context)
                        val componentName = ComponentName(context, NezHeadlineWidgetProvider::class.java)
                        val appWidgetIds = appWidgetManager.getAppWidgetIds(componentName)
                        renderWidgetViews(context, appWidgetManager, appWidgetIds, widgetData)
                        Log.d(TAG, "Successfully auto-updated widget with $count headlines in background")
                    }
                }
            } catch (e: Exception) {
                Log.e(TAG, "Background auto-refresh failed: ", e)
            }
        }.start()
    }
}
