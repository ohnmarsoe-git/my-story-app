class Story {
  final String title;
  final String content;

  Story({required this.title, required this.content});

  factory Story.fromJson(Map<String, dynamic> json) {
    return Story(
      title: json['title'] as String,
      content: json['content'] as String,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'title': title,
      'content': content,
    };
  }
}