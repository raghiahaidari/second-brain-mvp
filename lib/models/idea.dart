class Idea {
  final int? id;
  final String content;
  final String createdAt;

  Idea({
    this.id,
    required this.content,
    required this.createdAt,
  });

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'content': content,
      'createdAt': createdAt,
    };
  }
}