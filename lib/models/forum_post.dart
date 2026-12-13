class ForumPost {
  const ForumPost({
    required this.id,
    required this.pasarId,
    required this.userId,
    required this.authorName,
    required this.category,
    required this.content,
    required this.createdAt,
  });

  final String id;
  final String pasarId;
  final String userId;
  final String authorName;
  final String category;
  final String content;
  final String createdAt;

  factory ForumPost.fromJson(Map<String, dynamic> json) => ForumPost(
    id: json['id'] as String,
    pasarId: json['pasarId'] as String,
    userId: json['userId'] as String,
    authorName: json['authorName'] as String,
    category: json['category'] as String,
    content: json['content'] as String,
    createdAt: json['createdAt'] as String,
  );

  Map<String, dynamic> toJson() => {
    'id': id,
    'pasarId': pasarId,
    'userId': userId,
    'authorName': authorName,
    'category': category,
    'content': content,
    'createdAt': createdAt,
  };

  ForumPost copyWith({
    String? id,
    String? pasarId,
    String? userId,
    String? authorName,
    String? category,
    String? content,
    String? createdAt,
  }) => ForumPost(
    id: id ?? this.id,
    pasarId: pasarId ?? this.pasarId,
    userId: userId ?? this.userId,
    authorName: authorName ?? this.authorName,
    category: category ?? this.category,
    content: content ?? this.content,
    createdAt: createdAt ?? this.createdAt,
  );
}
