import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'features/youtube/data/youtube_providers.dart';
import 'features/youtube/presentation/youtube_explore_screen.dart';

/// Test app for YouTube Data API integration
/// 
/// Run this to quickly test if the YouTube integration is working:
/// flutter run lib/youtube_test_app.dart --dart-define=YOUTUBE_API_KEY=YOUR_KEY
/// 
/// Or use the setup script:
/// ./configure_youtube.sh YOUR_KEY
/// Then run: flutter run lib/youtube_test_app.dart

void main() {
  runApp(
    ProviderScope(
      child: YouTubeTestApp(),
    ),
  );
}

class YouTubeTestApp extends StatelessWidget {
  const YouTubeTestApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'YouTube API Test',
      theme: ThemeData.dark(),
      home: YouTubeTestHome(),
    );
  }
}

class YouTubeTestHome extends ConsumerWidget {
  const YouTubeTestHome({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return Scaffold(
      appBar: AppBar(
        title: Text('YouTube API Integration Test'),
        backgroundColor: Colors.black,
      ),
      body: ListView(
        padding: EdgeInsets.all(16),
        children: [
          const _StatusCard(),
          SizedBox(height: 16),
          _TestCard(
            title: 'Full Demo Screen',
            description: 'Opens the complete YouTube explore screen with trending and search',
            buttonText: 'Open Demo',
            onPressed: () {
              Navigator.of(context).push(
                MaterialPageRoute(
                  builder: (context) => YouTubeExploreScreen(),
                ),
              );
            },
          ),
          SizedBox(height: 12),
          _TestCard(
            title: 'Test Trending Videos',
            description: 'Loads trending videos for India region',
            buttonText: 'Test Trending',
            onPressed: () {
              Navigator.of(context).push(
                MaterialPageRoute(
                  builder: (context) => const _TrendingTestScreen(),
                ),
              );
            },
          ),
          SizedBox(height: 12),
          _TestCard(
            title: 'Test Search',
            description: 'Searches for "flutter tutorial" videos',
            buttonText: 'Test Search',
            onPressed: () {
              Navigator.of(context).push(
                MaterialPageRoute(
                  builder: (context) => const _SearchTestScreen(),
                ),
              );
            },
          ),
          SizedBox(height: 16),
          const _InstructionsCard(),
        ],
      ),
    );
  }
}

class _StatusCard extends ConsumerWidget {
  const _StatusCard();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final service = ref.watch(youtubeApiServiceProvider);
    final hasApiKey = service.apiKey != 'YOUR_YOUTUBE_API_KEY_HERE';

    return Card(
      color: hasApiKey ? Colors.green.shade900 : Colors.red.shade900,
      child: Padding(
        padding: EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Icon(
                  hasApiKey ? Icons.check_circle : Icons.error,
                  color: Colors.white,
                ),
                SizedBox(width: 8),
                Text(
                  hasApiKey ? 'API Key Configured' : 'API Key Missing',
                  style: TextStyle(
                    fontSize: 18,
                    fontWeight: FontWeight.bold,
                    color: Colors.white,
                  ),
                ),
              ],
            ),
            if (!hasApiKey) ...[
              SizedBox(height: 8),
              Text(
                'Please configure your YouTube API key:',
                style: TextStyle(color: Colors.white70),
              ),
              SizedBox(height: 4),
              Text(
                '1. Run: ./configure_youtube.sh YOUR_API_KEY',
                style: TextStyle(
                  color: Colors.white,
                  fontFamily: 'monospace',
                  fontSize: 12,
                ),
              ),
              Text(
                '2. Or use: flutter run --dart-define=YOUTUBE_API_KEY=YOUR_KEY',
                style: TextStyle(
                  color: Colors.white,
                  fontFamily: 'monospace',
                  fontSize: 12,
                ),
              ),
            ],
          ],
        ),
      ),
    );
  }
}

class _TestCard extends StatelessWidget {
  const _TestCard({
    required this.title,
    required this.description,
    required this.buttonText,
    required this.onPressed,
  });

  final String title;
  final String description;
  final String buttonText;
  final VoidCallback onPressed;

  @override
  Widget build(BuildContext context) {
    return Card(
      child: Padding(
        padding: EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              title,
              style: TextStyle(
                fontSize: 16,
                fontWeight: FontWeight.bold,
              ),
            ),
            SizedBox(height: 8),
            Text(
              description,
              style: TextStyle(
                color: Colors.grey.shade400,
                fontSize: 14,
              ),
            ),
            SizedBox(height: 12),
            ElevatedButton(
              onPressed: onPressed,
              style: ElevatedButton.styleFrom(
                backgroundColor: Colors.blue,
                foregroundColor: Colors.white,
              ),
              child: Text(buttonText),
            ),
          ],
        ),
      ),
    );
  }
}

class _InstructionsCard extends StatelessWidget {
  const _InstructionsCard();

  @override
  Widget build(BuildContext context) {
    return Card(
      color: Colors.blue.shade900.withValues(alpha: 0.3),
      child: Padding(
        padding: EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Icon(Icons.info_outline, color: Colors.blue),
                SizedBox(width: 8),
                Text(
                  'Quick Guide',
                  style: TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ],
            ),
            SizedBox(height: 12),
            _buildInstruction('1', 'Get your API key from Google Cloud Console'),
            _buildInstruction('2', 'Enable YouTube Data API v3'),
            _buildInstruction('3', 'Run: ./configure_youtube.sh YOUR_KEY'),
            _buildInstruction('4', 'Test using the buttons above'),
            SizedBox(height: 8),
            Divider(),
            SizedBox(height: 8),
            Text(
              'Documentation:',
              style: TextStyle(fontWeight: FontWeight.bold),
            ),
            SizedBox(height: 4),
            _buildDocLink('• YOUTUBE_QUICKSTART.md'),
            _buildDocLink('• lib/features/youtube/README.md'),
            _buildDocLink('• lib/features/youtube/youtube_integration_examples.dart'),
          ],
        ),
      ),
    );
  }

  Widget _buildInstruction(String number, String text) {
    return Padding(
      padding: EdgeInsets.only(bottom: 4),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          SizedBox(
            width: 24,
            child: Text(
              number,
              style: TextStyle(fontWeight: FontWeight.bold),
            ),
          ),
          Expanded(child: Text(text)),
        ],
      ),
    );
  }

  Widget _buildDocLink(String text) {
    return Padding(
      padding: EdgeInsets.only(bottom: 2),
      child: Text(
        text,
        style: TextStyle(
          color: Colors.blue.shade200,
          fontSize: 12,
        ),
      ),
    );
  }
}

class _TrendingTestScreen extends ConsumerWidget {
  const _TrendingTestScreen();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final trendingAsync = ref.watch(trendingVideosProvider('IN'));

    return Scaffold(
      appBar: AppBar(
        title: Text('Trending Videos Test'),
      ),
      body: trendingAsync.when(
        loading: () => Center(
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              CircularProgressIndicator(),
              SizedBox(height: 16),
              Text('Loading trending videos...'),
            ],
          ),
        ),
        error: (error, _) => Center(
          child: Padding(
            padding: EdgeInsets.all(32),
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Icon(Icons.error, size: 64, color: Colors.red),
                SizedBox(height: 16),
                Text(
                  'Error Loading Videos',
                  style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
                ),
                SizedBox(height: 8),
                Text(
                  error.toString(),
                  textAlign: TextAlign.center,
                  style: TextStyle(color: Colors.red),
                ),
                SizedBox(height: 16),
                ElevatedButton(
                  onPressed: () => ref.invalidate(trendingVideosProvider),
                  child: Text('Retry'),
                ),
              ],
            ),
          ),
        ),
        data: (videos) => videos.isEmpty
            ? Center(child: Text('No videos found'))
            : ListView.builder(
                itemCount: videos.length,
                padding: EdgeInsets.all(16),
                itemBuilder: (context, index) {
                  final video = videos[index];
                  return Card(
                    margin: EdgeInsets.only(bottom: 12),
                    child: ListTile(
                      leading: Image.network(
                        video.thumbnailUrl,
                        width: 100,
                        fit: BoxFit.cover,
                      ),
                      title: Text(video.title),
                      subtitle: Text('${video.channelTitle}\n${video.viewCount} views'),
                      isThreeLine: true,
                    ),
                  );
                },
              ),
      ),
    );
  }
}

class _SearchTestScreen extends ConsumerWidget {
  const _SearchTestScreen();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final searchAsync = ref.watch(youtubeSearchProvider('flutter tutorial'));

    return Scaffold(
      appBar: AppBar(
        title: Text('Search Test'),
      ),
      body: searchAsync.when(
        loading: () => Center(
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              CircularProgressIndicator(),
              SizedBox(height: 16),
              Text('Searching for "flutter tutorial"...'),
            ],
          ),
        ),
        error: (error, _) => Center(
          child: Padding(
            padding: EdgeInsets.all(32),
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Icon(Icons.error, size: 64, color: Colors.red),
                SizedBox(height: 16),
                Text(
                  'Search Failed',
                  style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
                ),
                SizedBox(height: 8),
                Text(
                  error.toString(),
                  textAlign: TextAlign.center,
                  style: TextStyle(color: Colors.red),
                ),
                SizedBox(height: 16),
                ElevatedButton(
                  onPressed: () => ref.invalidate(youtubeSearchProvider),
                  child: Text('Retry'),
                ),
              ],
            ),
          ),
        ),
        data: (result) {
          final videos = result['videos'] as List;
          return videos.isEmpty
              ? Center(child: Text('No results found'))
              : ListView.builder(
                  itemCount: videos.length,
                  padding: EdgeInsets.all(16),
                  itemBuilder: (context, index) {
                    final video = videos[index];
                    return Card(
                      margin: EdgeInsets.only(bottom: 12),
                      child: ListTile(
                        leading: Image.network(
                          video.thumbnailUrl,
                          width: 100,
                          fit: BoxFit.cover,
                        ),
                        title: Text(video.title),
                        subtitle: Text(video.channelTitle),
                      ),
                    );
                  },
                );
        },
      ),
    );
  }
}
