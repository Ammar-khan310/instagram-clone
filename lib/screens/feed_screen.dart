import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:uuid/uuid.dart';
import '../models/post.dart';
import '../services/data_service.dart';

class FeedScreen extends StatefulWidget {
  final DataService dataService;

  const FeedScreen({Key? key, required this.dataService}) : super(key: key);

  @override
  State<FeedScreen> createState() => _FeedScreenState();
}

class _FeedScreenState extends State<FeedScreen> {
  late List<Post> posts;
  late String currentUserId;

  @override
  void initState() {
    super.initState();
    _loadPosts();
    currentUserId = widget.dataService.getCurrentUser()?.id ?? '';
  }

  void _loadPosts() {
    posts = widget.dataService.getAllPosts();
  }

  void _toggleLike(Post post) async {
    if (post.likedBy.contains(currentUserId)) {
      await widget.dataService.unlikePost(post.id, currentUserId);
    } else {
      await widget.dataService.likePost(post.id, currentUserId);
    }
    setState(() {
      _loadPosts();
    });
  }

  void _addComment(Post post) {
    showDialog(
      context: context,
      builder: (context) => CommentDialog(
        post: post,
        dataService: widget.dataService,
        onCommentAdded: () {
          setState(() {
            _loadPosts();
          });
          Navigator.pop(context);
        },
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        elevation: 0,
        backgroundColor: Colors.white,
        title: Text(
          'Instagram',
          style: TextStyle(
            color: Colors.black,
            fontSize: 28,
            fontWeight: FontWeight.bold,
            fontFamily: 'Billabong',
          ),
        ),
        actions: [
          IconButton(
            icon: Icon(Icons.favorite_border, color: Colors.black),
            onPressed: () {},
          ),
          IconButton(
            icon: Icon(Icons.messenger_outline, color: Colors.black),
            onPressed: () {},
          ),
        ],
      ),
      body: RefreshIndicator(
        onRefresh: () async {
          setState(() {
            _loadPosts();
          });
        },
        child: ListView.builder(
          itemCount: posts.length,
          itemBuilder: (context, index) {
            final post = posts[index];
            final isLiked = post.likedBy.contains(currentUserId);

            return Column(
              children: [
                // Post header
                Padding(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 12,
                    vertical: 8,
                  ),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Row(
                        children: [
                          CircleAvatar(
                            radius: 20,
                            backgroundColor: Colors.grey[300],
                            child: Icon(Icons.person, color: Colors.grey[600]),
                          ),
                          SizedBox(width: 12),
                          Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                post.username,
                                style: TextStyle(fontWeight: FontWeight.bold),
                              ),
                              Text(
                                DateFormat('MMM d').format(post.createdAt),
                                style: TextStyle(
                                  color: Colors.grey,
                                  fontSize: 12,
                                ),
                              ),
                            ],
                          ),
                        ],
                      ),
                      IconButton(icon: Icon(Icons.more_vert), onPressed: () {}),
                    ],
                  ),
                ),
                // Post image
                if (post.imageUrl != null)
                  Container(
                    width: double.infinity,
                    color: Colors.grey[300],
                    child: AspectRatio(
                      aspectRatio: 1,
                      child: Icon(Icons.image, size: 80),
                    ),
                  )
                else
                  Container(
                    width: double.infinity,
                    color: Colors.grey[300],
                    child: AspectRatio(
                      aspectRatio: 1,
                      child: Icon(Icons.image, size: 80),
                    ),
                  ),
                // Post actions
                Padding(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 8,
                    vertical: 8,
                  ),
                  child: Row(
                    children: [
                      IconButton(
                        icon: Icon(
                          isLiked ? Icons.favorite : Icons.favorite_border,
                          color: isLiked ? Colors.red : Colors.black,
                        ),
                        onPressed: () => _toggleLike(post),
                      ),
                      IconButton(
                        icon: Icon(Icons.comment_outlined),
                        onPressed: () => _addComment(post),
                      ),
                      IconButton(
                        icon: Icon(Icons.share_outlined),
                        onPressed: () {},
                      ),
                      Spacer(),
                      IconButton(
                        icon: Icon(Icons.bookmark_outline),
                        onPressed: () {},
                      ),
                    ],
                  ),
                ),
                // Likes count
                Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 16),
                  child: Align(
                    alignment: Alignment.centerLeft,
                    child: Text(
                      '${post.likedBy.length} likes',
                      style: TextStyle(fontWeight: FontWeight.bold),
                    ),
                  ),
                ),
                // Caption
                Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 16),
                  child: Align(
                    alignment: Alignment.centerLeft,
                    child: RichText(
                      text: TextSpan(
                        children: [
                          TextSpan(
                            text: post.username,
                            style: TextStyle(
                              fontWeight: FontWeight.bold,
                              color: Colors.black,
                            ),
                          ),
                          TextSpan(
                            text: ' ${post.caption}',
                            style: TextStyle(color: Colors.black),
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
                // Comments
                if (post.comments.isNotEmpty)
                  Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 16),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: post.comments.take(2).map((comment) {
                        return Padding(
                          padding: const EdgeInsets.symmetric(vertical: 4),
                          child: RichText(
                            text: TextSpan(
                              children: [
                                TextSpan(
                                  text: comment.username,
                                  style: TextStyle(
                                    fontWeight: FontWeight.bold,
                                    color: Colors.black,
                                  ),
                                ),
                                TextSpan(
                                  text: ' ${comment.text}',
                                  style: TextStyle(color: Colors.black),
                                ),
                              ],
                            ),
                          ),
                        );
                      }).toList(),
                    ),
                  ),
                if (post.comments.isNotEmpty)
                  Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 16),
                    child: Align(
                      alignment: Alignment.centerLeft,
                      child: Text(
                        'View all ${post.comments.length} comments',
                        style: TextStyle(color: Colors.grey, fontSize: 12),
                      ),
                    ),
                  ),
                SizedBox(height: 8),
              ],
            );
          },
        ),
      ),
    );
  }
}

class CommentDialog extends StatefulWidget {
  final Post post;
  final DataService dataService;
  final Function onCommentAdded;

  const CommentDialog({
    Key? key,
    required this.post,
    required this.dataService,
    required this.onCommentAdded,
  }) : super(key: key);

  @override
  State<CommentDialog> createState() => _CommentDialogState();
}

class _CommentDialogState extends State<CommentDialog> {
  late TextEditingController _controller;
  late String currentUserId;

  @override
  void initState() {
    super.initState();
    _controller = TextEditingController();
    currentUserId = widget.dataService.getCurrentUser()?.id ?? '';
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Dialog(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Padding(
            padding: const EdgeInsets.all(16),
            child: Text(
              'Comments',
              style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
            ),
          ),
          Divider(),
          Expanded(
            child: ListView.builder(
              shrinkWrap: true,
              itemCount: widget.post.comments.length,
              itemBuilder: (context, index) {
                final comment = widget.post.comments[index];
                return Padding(
                  padding: const EdgeInsets.all(12),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        children: [
                          CircleAvatar(
                            radius: 16,
                            backgroundColor: Colors.grey[300],
                            child: Icon(
                              Icons.person,
                              size: 16,
                              color: Colors.grey[600],
                            ),
                          ),
                          SizedBox(width: 8),
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  comment.username,
                                  style: TextStyle(fontWeight: FontWeight.bold),
                                ),
                                Text(comment.text),
                              ],
                            ),
                          ),
                        ],
                      ),
                    ],
                  ),
                );
              },
            ),
          ),
          Divider(),
          Padding(
            padding: const EdgeInsets.all(8),
            child: Row(
              children: [
                CircleAvatar(
                  radius: 16,
                  backgroundColor: Colors.grey[300],
                  child: Icon(Icons.person, size: 16, color: Colors.grey[600]),
                ),
                SizedBox(width: 8),
                Expanded(
                  child: TextField(
                    controller: _controller,
                    decoration: InputDecoration(
                      hintText: 'Add a comment...',
                      border: InputBorder.none,
                    ),
                  ),
                ),
                IconButton(
                  icon: Icon(Icons.send, color: Colors.blue),
                  onPressed: () {
                    if (_controller.text.isNotEmpty) {
                      final currentUser = widget.dataService.getCurrentUser();
                      if (currentUser != null) {
                        final comment = Comment(
                          id: const Uuid().v4(),
                          userId: currentUser.id,
                          username: currentUser.username,
                          text: _controller.text,
                          createdAt: DateTime.now(),
                        );
                        widget.dataService.addComment(widget.post.id, comment);
                        widget.onCommentAdded();
                      }
                    }
                  },
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
