import 'dart:convert';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:uuid/uuid.dart';
import '../models/user.dart';
import '../models/post.dart';

class DataService {
  static const String _usersKey = 'users';
  static const String _postsKey = 'posts';
  static const String _currentUserKey = 'currentUser';

  late SharedPreferences _prefs;

  Future<void> init() async {
    _prefs = await SharedPreferences.getInstance();
    _initializeDemoData();
  }

  void _initializeDemoData() {
    if (_prefs.getStringList(_usersKey) == null) {
      final demoUsers = [
        User(
          id: 'user1',
          username: 'john_doe',
          email: 'john@example.com',
          bio: 'Photography enthusiast 📸',
          following: ['user2', 'user3'],
          followers: ['user2', 'user3', 'user4'],
          postCount: 2,
        ),
        User(
          id: 'user2',
          username: 'jane_smith',
          email: 'jane@example.com',
          bio: 'Travel lover ✈️',
          following: ['user1', 'user4'],
          followers: ['user1', 'user3'],
          postCount: 3,
        ),
        User(
          id: 'user3',
          username: 'mike_jones',
          email: 'mike@example.com',
          bio: 'Tech enthusiast 💻',
          following: ['user1'],
          followers: ['user1', 'user2'],
          postCount: 1,
        ),
        User(
          id: 'user4',
          username: 'sarah_wilson',
          email: 'sarah@example.com',
          bio: 'Food blogger 🍕',
          following: [],
          followers: ['user2'],
          postCount: 4,
        ),
      ];

      for (var user in demoUsers) {
        final json = jsonEncode(user.toJson());
        _prefs.setString('${_usersKey}_${user.id}', json);
      }

      final demoPosts = [
        Post(
          id: 'post1',
          userId: 'user1',
          username: 'john_doe',
          caption: 'Beautiful sunset at the beach! 🌅',
          likedBy: ['user2', 'user3'],
          comments: [
            Comment(
              id: 'comment1',
              userId: 'user2',
              username: 'jane_smith',
              text: 'Amazing shot!',
              createdAt: DateTime.now().subtract(Duration(hours: 2)),
            ),
          ],
          createdAt: DateTime.now().subtract(Duration(hours: 5)),
        ),
        Post(
          id: 'post2',
          userId: 'user2',
          username: 'jane_smith',
          caption: 'Exploring new places every day! ✈️',
          likedBy: ['user1', 'user4'],
          comments: [],
          createdAt: DateTime.now().subtract(Duration(hours: 12)),
        ),
        Post(
          id: 'post3',
          userId: 'user4',
          username: 'sarah_wilson',
          caption: 'Trying this new recipe! 👨‍🍳',
          likedBy: ['user1', 'user2', 'user3'],
          comments: [
            Comment(
              id: 'comment2',
              userId: 'user1',
              username: 'john_doe',
              text: 'Looks delicious!',
              createdAt: DateTime.now().subtract(Duration(hours: 1)),
            ),
          ],
          createdAt: DateTime.now().subtract(Duration(hours: 8)),
        ),
      ];

      for (var post in demoPosts) {
        final json = jsonEncode(post.toJson());
        _prefs.setString('${_postsKey}_${post.id}', json);
      }

      // Set default current user
      final defaultUser = demoUsers[0];
      final userJson = jsonEncode(defaultUser.toJson());
      _prefs.setString(_currentUserKey, userJson);
    }
  }

  // User operations
  Future<bool> registerUser(String username, String email) async {
    final userId = const Uuid().v4();
    final user = User(id: userId, username: username, email: email);

    final json = jsonEncode(user.toJson());
    _prefs.setString('${_usersKey}_$userId', json);

    final userJson = jsonEncode(user.toJson());
    await _prefs.setString(_currentUserKey, userJson);

    return true;
  }

  Future<bool> loginUser(String username) async {
    final keys = _prefs.getKeys();
    for (var key in keys) {
      if (key.startsWith('${_usersKey}_')) {
        final userJson = _prefs.getString(key);
        if (userJson != null) {
          final user = User.fromJson(jsonDecode(userJson));
          if (user.username == username) {
            await _prefs.setString(_currentUserKey, userJson);
            return true;
          }
        }
      }
    }
    return false;
  }

  User? getCurrentUser() {
    final userJson = _prefs.getString(_currentUserKey);
    if (userJson != null) {
      return User.fromJson(jsonDecode(userJson));
    }
    return null;
  }

  User? getUserById(String userId) {
    final userJson = _prefs.getString('${_usersKey}_$userId');
    if (userJson != null) {
      return User.fromJson(jsonDecode(userJson));
    }
    return null;
  }

  List<User> getAllUsers() {
    final users = <User>[];
    final keys = _prefs.getKeys();
    for (var key in keys) {
      if (key.startsWith('${_usersKey}_')) {
        final userJson = _prefs.getString(key);
        if (userJson != null) {
          users.add(User.fromJson(jsonDecode(userJson)));
        }
      }
    }
    return users;
  }

  Future<void> updateUser(User user) async {
    final json = jsonEncode(user.toJson());
    _prefs.setString('${_usersKey}_${user.id}', json);

    // Update current user if it's the same
    final currentUser = getCurrentUser();
    if (currentUser?.id == user.id) {
      await _prefs.setString(_currentUserKey, json);
    }
  }

  // Post operations
  Future<void> createPost(Post post) async {
    final json = jsonEncode(post.toJson());
    _prefs.setString('${_postsKey}_${post.id}', json);

    // Update user's post count
    final user = getUserById(post.userId);
    if (user != null) {
      await updateUser(user.copyWith(postCount: user.postCount + 1));
    }
  }

  List<Post> getAllPosts() {
    final posts = <Post>[];
    final keys = _prefs.getKeys();
    for (var key in keys) {
      if (key.startsWith('${_postsKey}_')) {
        final postJson = _prefs.getString(key);
        if (postJson != null) {
          posts.add(Post.fromJson(jsonDecode(postJson)));
        }
      }
    }
    posts.sort((a, b) => b.createdAt.compareTo(a.createdAt));
    return posts;
  }

  List<Post> getUserPosts(String userId) {
    return getAllPosts().where((post) => post.userId == userId).toList();
  }

  Post? getPostById(String postId) {
    final postJson = _prefs.getString('${_postsKey}_$postId');
    if (postJson != null) {
      return Post.fromJson(jsonDecode(postJson));
    }
    return null;
  }

  Future<void> updatePost(Post post) async {
    final json = jsonEncode(post.toJson());
    _prefs.setString('${_postsKey}_${post.id}', json);
  }

  Future<void> likePost(String postId, String userId) async {
    final post = getPostById(postId);
    if (post != null) {
      final likedBy = List<String>.from(post.likedBy);
      if (!likedBy.contains(userId)) {
        likedBy.add(userId);
        await updatePost(post.copyWith(likedBy: likedBy));
      }
    }
  }

  Future<void> unlikePost(String postId, String userId) async {
    final post = getPostById(postId);
    if (post != null) {
      final likedBy = List<String>.from(post.likedBy);
      likedBy.remove(userId);
      await updatePost(post.copyWith(likedBy: likedBy));
    }
  }

  Future<void> addComment(String postId, Comment comment) async {
    final post = getPostById(postId);
    if (post != null) {
      final comments = List<Comment>.from(post.comments)..add(comment);
      await updatePost(post.copyWith(comments: comments));
    }
  }

  Future<void> followUser(String followerId, String followingId) async {
    final follower = getUserById(followerId);
    final following = getUserById(followingId);

    if (follower != null && following != null) {
      final followerFollowing = List<String>.from(follower.following);
      if (!followerFollowing.contains(followingId)) {
        followerFollowing.add(followingId);
      }

      final followingFollowers = List<String>.from(following.followers);
      if (!followingFollowers.contains(followerId)) {
        followingFollowers.add(followerId);
      }

      await updateUser(follower.copyWith(following: followerFollowing));
      await updateUser(following.copyWith(followers: followingFollowers));
    }
  }

  Future<void> unfollowUser(String followerId, String followingId) async {
    final follower = getUserById(followerId);
    final following = getUserById(followingId);

    if (follower != null && following != null) {
      final followerFollowing = List<String>.from(follower.following);
      followerFollowing.remove(followingId);

      final followingFollowers = List<String>.from(following.followers);
      followingFollowers.remove(followerId);

      await updateUser(follower.copyWith(following: followerFollowing));
      await updateUser(following.copyWith(followers: followingFollowers));
    }
  }
}
