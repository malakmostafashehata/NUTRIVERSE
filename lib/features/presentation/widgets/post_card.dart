import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/material.dart';

import '../../../../core/theme/app_colors.dart';
import '../../community/data/models/post_model.dart';
import '../../community/data/services/community_service.dart';

class PostCard extends StatefulWidget {
  final PostModel post;
  final String currentUserId;
  final CommunityService service;

  const PostCard({
    super.key,
    required this.post,
    required this.currentUserId,
    required this.service,
  });

  @override
  State<PostCard> createState() => _PostCardState();
}

class _PostCardState extends State<PostCard> {
  final TextEditingController _commentController = TextEditingController();

  bool _showComments = false;
  bool _sendingComment = false;
  bool _liking = false;

  @override
  void dispose() {
    _commentController.dispose();
    super.dispose();
  }

  Future<void> _toggleLike() async {
    if (_liking) return;

    setState(() => _liking = true);

    try {
      await widget.service.toggleLike(widget.post);
    } catch (e) {
      if (!mounted) return;

      ScaffoldMessenger.of(context)
          .showSnackBar(SnackBar(content: Text(e.toString())));
    } finally {
      if (mounted) {
        setState(() => _liking = false);
      }
    }
  }

  Future<void> _sendComment() async {
    final text = _commentController.text.trim();

    if (text.isEmpty || _sendingComment) return;

    setState(() => _sendingComment = true);

    try {
      await widget.service.addComment(widget.post.id, text);

      if (!mounted) return;

      _commentController.clear();
      FocusScope.of(context).unfocus();
    } catch (e) {
      if (!mounted) return;

      ScaffoldMessenger.of(context)
          .showSnackBar(SnackBar(content: Text(e.toString())));
    } finally {
      if (mounted) {
        setState(() => _sendingComment = false);
      }
    }
  }

  String _formatDate(DateTime date) {
    final difference = DateTime.now().difference(date);

    if (difference.isNegative || difference.inMinutes < 1) {
      return 'Just now';
    }

    if (difference.inHours < 1) {
      return '${difference.inMinutes}m ago';
    }

    if (difference.inDays < 1) {
      return '${difference.inHours}h ago';
    }

    if (difference.inDays < 7) {
      return '${difference.inDays}d ago';
    }

    return '${date.day}/${date.month}/${date.year}';
  }

  @override
  Widget build(BuildContext context) {
    final likes = widget.post.likes;
    final isLiked = likes.contains(widget.currentUserId);

    return Card(
      color: AppColors.white,
      elevation: 2,
      shadowColor: AppColors.darkText.withValues(alpha: 0.06),
      margin: const EdgeInsets.only(bottom: 16),
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(22)),
      child: Padding(
        padding: const EdgeInsets.all(17),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // User information
            Row(
              children: [
                CircleAvatar(
                  radius: 23,
                  backgroundColor: AppColors.sage,
                  child: Icon(
                    Icons.person_rounded,
                    color: AppColors.white,
                    size: 25,
                  ),
                ),

                const SizedBox(width: 11),

                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        widget.post.userName.isNotEmpty
                            ? widget.post.userName
                            : 'NUTRIVERSE User',
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: Theme.of(context).textTheme.titleSmall?.copyWith(
                          color: AppColors.darkText,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      const SizedBox(height: 3),
                      Row(
                        children: [
                          Icon(
                            Icons.access_time_rounded,
                            size: 12,
                            color: AppColors.sage,
                          ),
                          const SizedBox(width: 4),
                          Text(
                            _formatDate(widget.post.createdAt),
                            style: Theme.of(context).textTheme.bodySmall
                                ?.copyWith(
                                  color: Colors.grey.shade600,
                                  fontSize: 11,
                                ),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),

                IconButton(
                  onPressed: () {},
                  icon: Icon(Icons.more_horiz_rounded, color: AppColors.forest),
                ),
              ],
            ),

            const SizedBox(height: 17),

            // Post text
            Text(
              widget.post.text,
              style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                color: AppColors.darkText,
                height: 1.6,
                fontSize: 14,
              ),
            ),

            const SizedBox(height: 17),

            // Engagement summary
            Row(
              children: [
                Icon(Icons.favorite_rounded, color: AppColors.peach, size: 15),
                const SizedBox(width: 5),
                Text(
                  '${likes.length} likes',
                  style: TextStyle(
                    color: AppColors.darkText.withValues(alpha: 0.65),
                    fontSize: 11,
                  ),
                ),
                const Spacer(),
                StreamBuilder<QuerySnapshot<Map<String, dynamic>>>(
                  stream: widget.service.getComments(widget.post.id),
                  builder: (context, snapshot) {
                    final count = snapshot.data?.docs.length ?? 0;

                    return Text(
                      '$count comments',
                      style: TextStyle(
                        color: AppColors.darkText.withValues(alpha: 0.65),
                        fontSize: 11,
                      ),
                    );
                  },
                ),
              ],
            ),

            const SizedBox(height: 10),
            Divider(color: AppColors.sage.withValues(alpha: 0.3)),
            const SizedBox(height: 4),

            // Like and comment actions
            Row(
              children: [
                Expanded(
                  child: TextButton.icon(
                    onPressed: _liking ? null : _toggleLike,
                    icon: _liking
                        ? SizedBox(
                            width: 17,
                            height: 17,
                            child: CircularProgressIndicator(
                              strokeWidth: 2,
                              color: AppColors.forest,
                            ),
                          )
                        : Icon(
                            isLiked
                                ? Icons.favorite_rounded
                                : Icons.favorite_border_rounded,
                            color: isLiked ? AppColors.peach : AppColors.forest,
                            size: 20,
                          ),
                    label: Text(
                      'Like',
                      style: TextStyle(
                        color: isLiked ? AppColors.peach : AppColors.darkText,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ),
                ),

                Expanded(
                  child: TextButton.icon(
                    onPressed: () {
                      setState(() {
                        _showComments = !_showComments;
                      });
                    },
                    icon: Icon(
                      Icons.chat_bubble_outline_rounded,
                      color: AppColors.forest,
                      size: 19,
                    ),
                    label: Text(
                      'Comment',
                      style: TextStyle(
                        color: AppColors.darkText,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ),
                ),

                IconButton(
                  onPressed: () {
                    ScaffoldMessenger.of(context).showSnackBar(
                      const SnackBar(
                        content: Text('Save Post will be available soon!'),
                      ),
                    );
                  },
                  icon: Icon(
                    Icons.bookmark_border_rounded,
                    color: AppColors.forest,
                  ),
                ),
              ],
            ),

            // Comments section
            if (_showComments) ...[
              const SizedBox(height: 8),
              Divider(color: AppColors.sage.withValues(alpha: 0.3)),
              const SizedBox(height: 8),

              StreamBuilder<QuerySnapshot<Map<String, dynamic>>>(
                stream: widget.service.getComments(widget.post.id),
                builder: (context, snapshot) {
                  if (snapshot.hasError) {
                    return const Padding(
                      padding: EdgeInsets.all(8),
                      child: Text('Could not load comments.'),
                    );
                  }

                  if (snapshot.connectionState == ConnectionState.waiting) {
                    return Padding(
                      padding: const EdgeInsets.all(12),
                      child: Center(
                        child: CircularProgressIndicator(
                          color: AppColors.forest,
                        ),
                      ),
                    );
                  }

                  final comments = snapshot.data?.docs ?? [];

                  if (comments.isEmpty) {
                    return Padding(
                      padding: const EdgeInsets.symmetric(vertical: 12),
                      child: Text(
                        'No comments yet. Be the first! 🌿',
                        style: TextStyle(
                          color: AppColors.darkText.withValues(alpha: 0.65),
                          fontSize: 12,
                        ),
                      ),
                    );
                  }

                  return Column(
                    children: comments.map((doc) {
                      final data = doc.data();

                      final userName = data['userName'] is String
                          ? data['userName'] as String
                          : 'NUTRIVERSE User';

                      final commentText = data['text'] is String
                          ? data['text'] as String
                          : '';

                      return Container(
                        margin: const EdgeInsets.only(bottom: 10),
                        padding: const EdgeInsets.all(11),
                        decoration: BoxDecoration(
                          color: AppColors.cream,
                          borderRadius: BorderRadius.circular(15),
                        ),
                        child: Row(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            CircleAvatar(
                              radius: 16,
                              backgroundColor: AppColors.sage,
                              child: Icon(
                                Icons.person_rounded,
                                size: 17,
                                color: AppColors.white,
                              ),
                            ),

                            const SizedBox(width: 9),

                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(
                                    userName,
                                    style: TextStyle(
                                      color: AppColors.forest,
                                      fontWeight: FontWeight.bold,
                                      fontSize: 12,
                                    ),
                                  ),
                                  const SizedBox(height: 4),
                                  Text(
                                    commentText,
                                    style: TextStyle(
                                      color: AppColors.darkText,
                                      fontSize: 12,
                                      height: 1.4,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          ],
                        ),
                      );
                    }).toList(),
                  );
                },
              ),

              const SizedBox(height: 8),

              // Add comment
              Row(
                children: [
                  Expanded(
                    child: TextField(
                      controller: _commentController,
                      minLines: 1,
                      maxLines: 3,
                      decoration: InputDecoration(
                        hintText: 'Write a comment...',
                        hintStyle: TextStyle(
                          fontSize: 12,
                          color: AppColors.darkText.withValues(alpha: 0.5),
                        ),
                        filled: true,
                        fillColor: AppColors.cream,
                        contentPadding: const EdgeInsets.symmetric(
                          horizontal: 15,
                          vertical: 12,
                        ),
                        border: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(25),
                          borderSide: BorderSide.none,
                        ),
                      ),
                    ),
                  ),

                  const SizedBox(width: 7),

                  CircleAvatar(
                    backgroundColor: AppColors.forest,
                    child: IconButton(
                      onPressed: _sendingComment ? null : _sendComment,
                      icon: _sendingComment
                          ? const SizedBox(
                              width: 16,
                              height: 16,
                              child: CircularProgressIndicator(
                                color: Colors.white,
                                strokeWidth: 2,
                              ),
                            )
                          : const Icon(
                              Icons.send_rounded,
                              color: Colors.white,
                              size: 18,
                            ),
                    ),
                  ),
                ],
              ),
            ],
          ],
        ),
      ),
    );
  }
}
