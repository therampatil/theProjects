# YouTube Data API - Quick Start Guide

## 🚀 Quick Setup (5 minutes)

### Step 1: Get Your API Key
1. Visit [Google Cloud Console](https://console.cloud.google.com/)
2. Create/select a project
3. Enable **YouTube Data API v3**
4. Create API Key under Credentials

### Step 2: Configure the API Key

#### Option A: Using the setup script (Recommended)
```bash
cd nez_app
./configure_youtube.sh YOUR_API_KEY_HERE
```

#### Option B: Manual setup
```bash
flutter run --dart-define=YOUTUBE_API_KEY=YOUR_API_KEY_HERE
```

### Step 3: Test the Integration
```dart
// Navigate to the YouTube explore screen
Navigator.push(
  context,
  MaterialPageRoute(
    builder: (context) => const YouTubeExploreScreen(),
  ),
);
```

## 📱 Quick Integration Examples

### Add to your existing screen
```dart
// In any ConsumerWidget
final videos = ref.watch(trendingVideosProvider('IN'));

videos.when(
  data: (list) => YouTubeVideoList(videos: list),
  loading: () => CircularProgressIndicator(),
  error: (e, _) => Text('Error: $e'),
);
```

### Search for videos
```dart
final searchResults = ref.watch(youtubeSearchProvider('news'));
```

### Play a video
```dart
YouTubeVideoPlayer(
  videoId: 'dQw4w9WgXcQ',
  autoPlay: true,
)
```

## 🔧 Available Components

### Providers
- `trendingVideosProvider` - Get trending videos
- `youtubeSearchProvider` - Search videos
- `videoDetailsProvider` - Get video details
- `channelVideosProvider` - Get channel videos
- `videoSearchNotifierProvider` - Paginated search

### Widgets
- `YouTubeVideoPlayer` - Video player
- `YouTubeVideoList` - List of videos
- `YouTubeVideoCard` - Single video card
- `YouTubeSearchBar` - Search input
- `YouTubeExploreScreen` - Complete example

## 📚 Documentation
- Full guide: `lib/features/youtube/README.md`
- Examples: `lib/features/youtube/youtube_integration_examples.dart`

## ⚠️ Common Issues

### API Key Error
- Ensure YouTube Data API v3 is enabled
- Check API key restrictions in Google Cloud

### Quota Exceeded
- Default limit: 10,000 units/day
- Each search ≈ 100 units
- Monitor usage in Google Cloud Console

### Videos Not Loading
- Check internet connection
- Verify API key is correctly set
- Check error messages in console

## 🎯 Region Codes
- `US` - United States
- `IN` - India
- `GB` - United Kingdom
- `CA` - Canada
- `AU` - Australia
- `JP` - Japan

## 📊 Usage Example
```dart
// Minimal working example
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'features/youtube/presentation/youtube_explore_screen.dart';

void main() {
  runApp(
    ProviderScope(
      child: MaterialApp(
        home: YouTubeExploreScreen(),
      ),
    ),
  );
}
```

## 🔗 Useful Links
- [YouTube Data API Docs](https://developers.google.com/youtube/v3)
- [Google Cloud Console](https://console.cloud.google.com/)
- [API Quota Information](https://developers.google.com/youtube/v3/getting-started#quota)

## 💡 Tips
- Cache results to save quota
- Use pagination for large result sets
- Test with different region codes
- Monitor API usage in Google Cloud Console

---

**Need help?** Check the full README at `lib/features/youtube/README.md`
