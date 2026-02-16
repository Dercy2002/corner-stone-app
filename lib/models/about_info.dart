class AboutInfo {
  final String id;
  final Map<String, String> title; // 'fr', 'rn', 'en'
  final Map<String, String> content; // 'fr', 'rn', 'en'
  final String updatedAt;

  AboutInfo({
    required this.id,
    required this.title,
    required this.content,
    required this.updatedAt,
  });

  factory AboutInfo.fromJson(Map<String, dynamic> json) {
    return AboutInfo(
      id: json['id'],
      title: Map<String, String>.from(json['title'] ?? {}),
      content: Map<String, String>.from(json['content'] ?? {}),
      updatedAt: json['updatedAt'],
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'title': title,
      'content': content,
      'updatedAt': updatedAt,
    };
  }

  // Getters for specific languages
  String getTitle(String languageCode) {
    return title[languageCode] ?? title['fr'] ?? '';
  }

  String getContent(String languageCode) {
    return content[languageCode] ?? content['fr'] ?? '';
  }
}
