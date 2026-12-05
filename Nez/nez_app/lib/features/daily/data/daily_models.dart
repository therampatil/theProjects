class DailyTopic {
  final String id;
  final String name;
  final String emoji;
  final String group;

  DailyTopic({
    required this.id,
    required this.name,
    required this.emoji,
    required this.group,
  });

  factory DailyTopic.fromJson(Map<String, dynamic> json) {
    return DailyTopic(
      id: json['id'] as String? ?? '',
      name: json['name'] as String? ?? '',
      emoji: json['emoji'] as String? ?? '📰',
      group: json['group'] as String? ?? 'General',
    );
  }
}

class DailyStory {
  final int id;
  final String title;
  final String? overview;
  final String category;
  final String? source;
  final String? url;
  final String? imageUrl;
  final int readTimeMinutes;
  final List<String> keyTakeaways;
  final bool isLead;

  DailyStory({
    required this.id,
    required this.title,
    this.overview,
    required this.category,
    this.source,
    this.url,
    this.imageUrl,
    required this.readTimeMinutes,
    required this.keyTakeaways,
    required this.isLead,
  });

  factory DailyStory.fromJson(Map<String, dynamic> json) {
    return DailyStory(
      id: json['id'] as int? ?? 0,
      title: json['title'] as String? ?? '',
      overview: json['overview'] as String?,
      category: json['category'] as String? ?? 'General',
      source: json['source'] as String?,
      url: json['url'] as String?,
      imageUrl: json['image_url'] as String?,
      readTimeMinutes: json['read_time_minutes'] as int? ?? 3,
      keyTakeaways: (json['key_takeaways'] as List<dynamic>?)
              ?.map((e) => e.toString())
              .toList() ??
          [],
      isLead: json['is_lead'] as bool? ?? false,
    );
  }
}

class DailyEdition {
  final int issueNumber;
  final String dateStr;
  final String weatherSummary;
  final String editorNote;
  final DailyStory? leadStory;
  final List<DailyStory> stories;
  final List<String> userTopics;
  final int totalEditionReadTime;

  DailyEdition({
    required this.issueNumber,
    required this.dateStr,
    required this.weatherSummary,
    required this.editorNote,
    this.leadStory,
    required this.stories,
    required this.userTopics,
    required this.totalEditionReadTime,
  });

  factory DailyEdition.fromJson(Map<String, dynamic> json) {
    return DailyEdition(
      issueNumber: json['issue_number'] as int? ?? 1,
      dateStr: json['date_str'] as String? ?? '',
      weatherSummary: json['weather_summary'] as String? ?? '',
      editorNote: json['editor_note'] as String? ?? '',
      leadStory: json['lead_story'] != null
          ? DailyStory.fromJson(json['lead_story'] as Map<String, dynamic>)
          : null,
      stories: (json['stories'] as List<dynamic>?)
              ?.map((e) => DailyStory.fromJson(e as Map<String, dynamic>))
              .toList() ??
          [],
      userTopics: (json['user_topics'] as List<dynamic>?)
              ?.map((e) => e.toString())
              .toList() ??
          [],
      totalEditionReadTime: json['total_edition_read_time'] as int? ?? 8,
    );
  }
}
