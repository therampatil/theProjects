# YouTube Data API Integration

This package provides a complete integration with the YouTube Data API v3 for your Flutter application.

## Features

- 🔍 **Search Videos**: Search YouTube videos by query with pagination
- 📈 **Trending Videos**: Get trending/popular videos by region
- 📺 **Channel Videos**: Fetch videos from specific channels
- 🔗 **Related Videos**: Get related video recommendations
- 📊 **Video Details**: Fetch complete video metadata (views, likes, duration, etc.)
- 🎥 **Video Player**: Built-in YouTube video player widget
- ♻️ **State Management**: Riverpod-based providers for reactive state management

## Setup

### 1. Get YouTube Data API Key

1. Go to [Google Cloud Console](https://console.cloud.google.com/)
2. Create a new project or select an existing one
3. Enable the **YouTube Data API v3**
4. Go to **Credentials** → **Create Credentials** → **API Key**
5. Copy your API key

### 2. Configure API Key

You have two options to configure the API key:

#### Option A: Environment Variable (Recommended)
Run your app with the API key as an environment variable:

```bash
flutter run --dart-define=YOUTUBE_API_KEY=YOUR_API_KEY_HERE
```

Or add to your IDE run configuration:
- **VS Code**: Add to `launch.json`
  ```json
  {
    "configurations": [
      {
        "args": [
          "--dart-define=YOUTUBE_API_KEY=YOUR_API_KEY_HERE"
        ]
      }
    ]
  }
  ```

- **Android Studio**: Run → Edit Configurations → Additional run args:
  ```
  --dart-define=YOUTUBE_API_KEY=YOUR_API_KEY_HERE
  ```

#### Option B: Direct Configuration
Edit `lib/features/youtube/data/youtube_providers.dart`:

```dart
const String _youtubeApiKey = 'YOUR_ACTUAL_API_KEY_HERE';
```

⚠️ **Warning**: Don't commit API keys to version control!

### 3. Install Dependencies

Run:
```bash
flutter pub get
```

## Usage

### Basic Example

```dart
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'features/youtube/presentation/youtube_explore_screen.dart';

void main() {
  runApp(
    const ProviderScope(
      child: MyApp(),
    ),
  );
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      home: YouTubeExploreScreen(),
    );
  }
}
```

### Search Videos

```dart
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'features/youtube/data/youtube_providers.dart';

class SearchExample extends ConsumerWidget {
  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final searchAsync = ref.watch(youtubeSearchProvider('flutter tutorial'));
    
    return searchAsync.when(
      loading: () => CircularProgressIndicator(),
      error: (error, _) => Text('Error: $error'),
      data: (result) {
        final videos = result['videos'] as List<YouTubeVideo>;
        return ListView.builder(
          itemCount: videos.length,
          itemBuilder: (context, index) {
            return ListTile(
              title: Text(videos[index].title),
              subtitle: Text(videos[index].channelTitle),
            );
          },
        );
      },
    );
  }
}
```

### Get Trending Videos

```dart
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'features/youtube/data/youtube_providers.dart';

class TrendingExample extends ConsumerWidget {
  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final trendingAsync = ref.watch(trendingVideosProvider('US'));
    
    return trendingAsync.when(
      loading: () => CircularProgressIndicator(),
      error: (error, _) => Text('Error: $error'),
      data: (videos) {
        return YouTubeVideoList(videos: videos);
      },
    );
  }
}
```

### Play a Video

```dart
import 'features/youtube/presentation/youtube_widgets.dart';

class PlayerExample extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: YouTubeVideoPlayer(
        videoId: 'dQw4w9WgXcQ',
        autoPlay: true,
      ),
    );
  }
}
```

### Search with Pagination

```dart
class PaginatedSearchExample extends ConsumerWidget {
  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final notifier = ref.read(videoSearchNotifierProvider.notifier);
    final searchState = ref.watch(videoSearchNotifierProvider);
    
    return Column(
      children: [
        ElevatedButton(
          onPressed: () => notifier.search('music'),
          child: Text('Search Music'),
        ),
        searchState.when(
          loading: () => CircularProgressIndicator(),
          error: (error, _) => Text('Error: $error'),
          data: (videos) => ListView.builder(
            itemCount: videos.length,
            itemBuilder: (context, index) {
              if (index == videos.length - 1 && notifier.hasMore) {
                // Load more when reaching the end
                notifier.search('music');
              }
              return YouTubeVideoCard(video: videos[index]);
            },
          ),
        ),
      ],
    );
  }
}
```

## API Reference

### Providers

| Provider | Type | Description |
|----------|------|-------------|
| `youtubeApiServiceProvider` | `Provider<YouTubeApiService>` | Core API service |
| `youtubeSearchProvider` | `FutureProvider.family<Map, String>` | Search videos by query |
| `videoDetailsProvider` | `FutureProvider.family<List<YouTubeVideo>, String>` | Get video details by ID |
| `trendingVideosProvider` | `FutureProvider.family<List<YouTubeVideo>, String>` | Get trending videos by region |
| `channelVideosProvider` | `FutureProvider.family<Map, String>` | Get videos from a channel |
| `relatedVideosProvider` | `FutureProvider.family<List<YouTubeVideo>, String>` | Get related videos |
| `videoSearchNotifierProvider` | `StateNotifierProvider` | Paginated search with state management |

### Widgets

| Widget | Description |
|--------|-------------|
| `YouTubeVideoPlayer` | Video player widget |
| `YouTubeVideoList` | List of video cards |
| `YouTubeVideoCard` | Single video card |
| `YouTubeSearchBar` | Search input widget |
| `YouTubeExploreScreen` | Complete example screen |

### Models

#### YouTubeVideo

```dart
class YouTubeVideo {
  final String id;
  final String title;
  final String description;
  final String channelTitle;
  final String channelId;
  final String thumbnailUrl;
  final DateTime publishedAt;
  final int? viewCount;
  final int? likeCount;
  final int? commentCount;
  final String? duration;
}
```

## API Methods

### YouTubeApiService

```dart
// Search videos
await service.searchVideos(
  query: 'flutter',
  maxResults: 20,
  order: 'relevance', // date, rating, relevance, title, viewCount
  pageToken: 'NEXT_PAGE_TOKEN',
  regionCode: 'US',
);

// Get video details
await service.getVideoDetails('VIDEO_ID');
await service.getVideoDetails(['VIDEO_ID_1', 'VIDEO_ID_2']);

// Get trending videos
await service.getTrendingVideos(
  regionCode: 'US',
  maxResults: 20,
  categoryId: '10', // Optional: Music category
);

// Get channel videos
await service.getChannelVideos(
  channelId: 'CHANNEL_ID',
  maxResults: 20,
  order: 'date',
);

// Get related videos
await service.getRelatedVideos(
  videoId: 'VIDEO_ID',
  maxResults: 10,
);
```

## Region Codes

Common region codes for trending videos:
- `US` - United States
- `IN` - India
- `GB` - United Kingdom
- `CA` - Canada
- `AU` - Australia
- `DE` - Germany
- `FR` - France
- `JP` - Japan

## Category IDs

Common YouTube category IDs:
- `1` - Film & Animation
- `2` - Autos & Vehicles
- `10` - Music
- `15` - Pets & Animals
- `17` - Sports
- `19` - Travel & Events
- `20` - Gaming
- `22` - People & Blogs
- `23` - Comedy
- `24` - Entertainment
- `25` - News & Politics
- `26` - Howto & Style
- `27` - Education
- `28` - Science & Technology

## Error Handling

```dart
try {
  final videos = await service.searchVideos(query: 'flutter');
} catch (e) {
  if (e.toString().contains('403')) {
    // Quota exceeded or invalid API key
  } else if (e.toString().contains('400')) {
    // Bad request
  }
  print('Error: $e');
}
```

## API Quota

YouTube Data API has a quota limit:
- Default: 10,000 units/day
- Each search costs ~100 units
- Each video details request costs ~1 unit
- Monitor usage in Google Cloud Console

## Best Practices

1. **Cache Results**: Store frequently accessed data locally
2. **Pagination**: Use `pageToken` for large result sets
3. **Error Handling**: Always handle API errors gracefully
4. **Quota Management**: Monitor and optimize API usage
5. **Region Codes**: Use appropriate region codes for better results

## Testing

Run the example screen:
```dart
Navigator.push(
  context,
  MaterialPageRoute(
    builder: (context) => YouTubeExploreScreen(),
  ),
);
```

## Troubleshooting

### "API key not valid" error
- Check that you've enabled YouTube Data API v3
- Verify the API key is correct
- Check API key restrictions in Google Cloud Console

### "Quota exceeded" error
- Check your quota usage in Google Cloud Console
- Implement caching to reduce API calls
- Request quota increase if needed

### Videos not loading
- Check internet connection
- Verify the API response format hasn't changed
- Check for CORS issues on web platforms

## License

This integration is part of the Nez app project.

## Support

For issues or questions, please refer to the main project documentation.
