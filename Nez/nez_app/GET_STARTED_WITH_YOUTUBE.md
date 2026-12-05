# 🎥 Get Started with YouTube Integration

Your YouTube Data API integration is ready! Follow these simple steps:

## 📋 Prerequisites

1. A Google Cloud Console account
2. 5 minutes of your time

## 🚀 Quick Start (3 Steps)

### Step 1: Get YouTube API Key (2 minutes)

1. Visit https://console.cloud.google.com/
2. Create a new project or select existing
3. Click **"Enable APIs and Services"**
4. Search for **"YouTube Data API v3"** and enable it
5. Go to **Credentials** → **Create Credentials** → **API Key**
6. Copy your API key

### Step 2: Configure the API Key (30 seconds)

```bash
cd nez_app
./configure_youtube.sh YOUR_API_KEY_HERE
```

This script will:
- ✅ Save your API key securely
- ✅ Configure VS Code automatically
- ✅ Add .env to .gitignore

### Step 3: Test It! (1 minute)

#### Option A: Run the test app
```bash
flutter run lib/youtube_test_app.dart
```

#### Option B: Run your main app
```bash
flutter run
# Then navigate to YouTubeExploreScreen
```

## 📱 Integration Examples

### Add to Your App

#### Example 1: Add as a new screen
```dart
// In your navigation
Navigator.push(
  context,
  MaterialPageRoute(
    builder: (context) => const YouTubeExploreScreen(),
  ),
);
```

#### Example 2: Show trending videos
```dart
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'features/youtube/data/youtube_providers.dart';
import 'features/youtube/presentation/youtube_widgets.dart';

class MyVideoScreen extends ConsumerWidget {
  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final videos = ref.watch(trendingVideosProvider('IN'));
    
    return videos.when(
      data: (list) => YouTubeVideoList(videos: list),
      loading: () => CircularProgressIndicator(),
      error: (e, _) => Text('Error: $e'),
    );
  }
}
```

#### Example 3: Search for videos
```dart
final searchResults = ref.watch(youtubeSearchProvider('news'));
```

#### Example 4: Play a video
```dart
import 'features/youtube/presentation/youtube_widgets.dart';

YouTubeVideoPlayer(
  videoId: 'dQw4w9WgXcQ',
  autoPlay: true,
)
```

## 📚 What's Available

### ✅ Complete Features
- Search videos
- Trending/popular videos
- Channel videos
- Related videos
- Video details (views, likes, etc.)
- Embedded video player
- Pagination support
- Error handling

### 🎨 Pre-built Widgets
- `YouTubeVideoPlayer` - Video player
- `YouTubeVideoList` - List of videos
- `YouTubeVideoCard` - Video card
- `YouTubeSearchBar` - Search bar
- `YouTubeExploreScreen` - Complete screen

### 📊 Riverpod Providers
- `trendingVideosProvider`
- `youtubeSearchProvider`
- `videoDetailsProvider`
- `channelVideosProvider`
- `relatedVideosProvider`
- `videoSearchNotifierProvider` (with pagination)

## 🧪 Testing

### Test Command
```bash
flutter run lib/youtube_test_app.dart
```

This opens a test app with:
- API key status check
- Trending videos test
- Search test
- Full demo screen

### Manual Test
1. Run your app
2. Navigate to `YouTubeExploreScreen`
3. Try the Trending tab
4. Try searching for videos
5. Click a video to play it

## 📖 Documentation

### Quick References
- **Quick Start**: `YOUTUBE_QUICKSTART.md`
- **Full API Docs**: `lib/features/youtube/README.md`
- **Code Examples**: `lib/features/youtube/youtube_integration_examples.dart`
- **Test App**: `lib/youtube_test_app.dart`

### Files Structure
```
lib/features/youtube/
├── data/
│   ├── youtube_api_service.dart    # Core API methods
│   └── youtube_providers.dart      # Riverpod providers
├── domain/
│   └── youtube_video.dart          # Video model
├── presentation/
│   ├── youtube_explore_screen.dart # Complete example screen
│   └── youtube_widgets.dart        # Reusable widgets
└── youtube_integration_examples.dart # 8+ examples
```

## 🔧 Configuration Options

### Option 1: Setup Script (Recommended)
```bash
./configure_youtube.sh YOUR_API_KEY
```

### Option 2: Command Line
```bash
flutter run --dart-define=YOUTUBE_API_KEY=YOUR_KEY
```

### Option 3: VS Code
Add to `.vscode/launch.json`:
```json
{
  "configurations": [{
    "args": ["--dart-define=YOUTUBE_API_KEY=YOUR_KEY"]
  }]
}
```

## 💡 Pro Tips

1. **Region Codes**: Use `'IN'` for India, `'US'` for USA, etc.
2. **Quota Management**: Default is 10,000 units/day (search = 100 units)
3. **Caching**: Consider caching results to save quota
4. **Error Handling**: All widgets have built-in error handling
5. **Customization**: All widgets use your app's theme (AppColors, AppTextStyles)

## ⚠️ Common Issues

### "API key not valid"
- Check if YouTube Data API v3 is enabled
- Verify the API key is correct
- Check restrictions in Google Cloud Console

### "Quota exceeded"
- Monitor usage in Google Cloud Console
- Implement caching
- Request quota increase if needed

### Videos not loading
- Check internet connection
- Verify API key configuration
- Check console for error messages

## 🎯 Next Steps

1. ✅ Get your API key from Google Cloud
2. ✅ Run `./configure_youtube.sh YOUR_KEY`
3. ✅ Test with `flutter run lib/youtube_test_app.dart`
4. ✅ Integrate into your app using examples
5. ✅ Customize as needed

## 🔗 Useful Links

- [YouTube Data API Docs](https://developers.google.com/youtube/v3)
- [Google Cloud Console](https://console.cloud.google.com/)
- [API Quota Info](https://developers.google.com/youtube/v3/getting-started#quota)
- [Region Codes](https://en.wikipedia.org/wiki/ISO_3166-1_alpha-2)

## 🆘 Need Help?

Check these files:
1. `YOUTUBE_QUICKSTART.md` - Quick reference
2. `lib/features/youtube/README.md` - Full documentation
3. `lib/features/youtube/youtube_integration_examples.dart` - Code examples
4. `YOUTUBE_INTEGRATION_SUMMARY.md` - What was added

---

**You're all set!** 🎉 The YouTube integration is production-ready and waiting for your API key.
