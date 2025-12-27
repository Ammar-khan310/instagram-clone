class User {
  final String id;
  final String username;
  final String email;
  final String? bio;
  final String? profileImageUrl;
  final List<String> following;
  final List<String> followers;
  final int postCount;

  User({
    required this.id,
    required this.username,
    required this.email,
    this.bio = '',
    this.profileImageUrl,
    this.following = const [],
    this.followers = const [],
    this.postCount = 0,
  });

  Map<String, dynamic> toJson() => {
    'id': id,
    'username': username,
    'email': email,
    'bio': bio,
    'profileImageUrl': profileImageUrl,
    'following': following,
    'followers': followers,
    'postCount': postCount,
  };

  factory User.fromJson(Map<String, dynamic> json) => User(
    id: json['id'] as String,
    username: json['username'] as String,
    email: json['email'] as String,
    bio: json['bio'] as String?,
    profileImageUrl: json['profileImageUrl'] as String?,
    following: List<String>.from(json['following'] as List? ?? []),
    followers: List<String>.from(json['followers'] as List? ?? []),
    postCount: json['postCount'] as int? ?? 0,
  );

  User copyWith({
    String? id,
    String? username,
    String? email,
    String? bio,
    String? profileImageUrl,
    List<String>? following,
    List<String>? followers,
    int? postCount,
  }) => User(
    id: id ?? this.id,
    username: username ?? this.username,
    email: email ?? this.email,
    bio: bio ?? this.bio,
    profileImageUrl: profileImageUrl ?? this.profileImageUrl,
    following: following ?? this.following,
    followers: followers ?? this.followers,
    postCount: postCount ?? this.postCount,
  );
}
