class Post {
  final String id;
  final String userId;
  final String username;
  final String? userProfileImageUrl;
  final String caption;
  final String? imageUrl;
  final List<String> likedBy;
  final List<Comment> comments;
  final DateTime createdAt;

  Post({
    required this.id,
    required this.userId,
    required this.username,
    this.userProfileImageUrl,
    required this.caption,
    this.imageUrl,
    this.likedBy = const [],
    this.comments = const [],
    required this.createdAt,
  });

  bool get isLikedByCurrentUser => likedBy.isNotEmpty;

  Map<String, dynamic> toJson() => {
    'id': id,
    'userId': userId,
    'username': username,
    'userProfileImageUrl': userProfileImageUrl,
    'caption': caption,
    'imageUrl': imageUrl,
    'likedBy': likedBy,
    'comments': comments.map((c) => c.toJson()).toList(),
    'createdAt': createdAt.toIso8601String(),
  };

  factory Post.fromJson(Map<String, dynamic> json) => Post(
    id: json['id'] as String,
    userId: json['userId'] as String,
    username: json['username'] as String,
    userProfileImageUrl: json['userProfileImageUrl'] as String?,
    caption: json['caption'] as String,
    imageUrl: json['imageUrl'] as String?,
    likedBy: List<String>.from(json['likedBy'] as List? ?? []),
    comments: (json['comments'] as List? ?? [])
        .map((c) => Comment.fromJson(c as Map<String, dynamic>))
        .toList(),
    createdAt: DateTime.parse(json['createdAt'] as String),
  );

  Post copyWith({
    String? id,
    String? userId,
    String? username,
    String? userProfileImageUrl,
    String? caption,
    String? imageUrl,
    List<String>? likedBy,
    List<Comment>? comments,
    DateTime? createdAt,
  }) => Post(
    id: id ?? this.id,
    userId: userId ?? this.userId,
    username: username ?? this.username,
    userProfileImageUrl: userProfileImageUrl ?? this.userProfileImageUrl,
    caption: caption ?? this.caption,
    imageUrl: imageUrl ?? this.imageUrl,
    likedBy: likedBy ?? this.likedBy,
    comments: comments ?? this.comments,
    createdAt: createdAt ?? this.createdAt,
  );
}

class Comment {
  final String id;
  final String userId;
  final String username;
  final String text;
  final DateTime createdAt;

  Comment({
    required this.id,
    required this.userId,
    required this.username,
    required this.text,
    required this.createdAt,
  });

  Map<String, dynamic> toJson() => {
    'id': id,
    'userId': userId,
    'username': username,
    'text': text,
    'createdAt': createdAt.toIso8601String(),
  };

  factory Comment.fromJson(Map<String, dynamic> json) => Comment(
    id: json['id'] as String,
    userId: json['userId'] as String,
    username: json['username'] as String,
    text: json['text'] as String,
    createdAt: DateTime.parse(json['createdAt'] as String),
  );
}
