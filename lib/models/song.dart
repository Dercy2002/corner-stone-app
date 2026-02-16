class Song {
  final String id;
  final String title;
  final String lyrics;
  final String? audioUrl;
  final String? imageUrl;
  final String category;
  final String? description;

  Song({
    required this.id,
    required this.title,
    required this.lyrics,
    this.audioUrl,
    this.imageUrl,
    required this.category,
    this.description,
  });

  factory Song.fromJson(Map<String, dynamic> json) {
    return Song(
      id: json['id'],
      title: json['title'],
      lyrics: json['lyrics'],
      audioUrl: json['audioUrl'],
      imageUrl: json['imageUrl'],
      category: json['category'] ?? 'Hymne',
      description: json['description'],
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'title': title,
      'lyrics': lyrics,
      'audioUrl': audioUrl,
      'imageUrl': imageUrl,
      'category': category,
      'description': description,
    };
  }
}