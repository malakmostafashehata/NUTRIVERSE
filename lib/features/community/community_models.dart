import 'package:cloud_firestore/cloud_firestore.dart';

DateTime _ts(dynamic v) => v is Timestamp ? v.toDate() : DateTime.now();
int _int(dynamic v) => v is num ? v.toInt() : 0;

class Post {
  final String id, authorId, authorName, text;
  final int likeCount, commentCount;
  final DateTime createdAt;

  const Post({
    required this.id,
    required this.authorId,
    required this.authorName,
    required this.text,
    required this.likeCount,
    required this.commentCount,
    required this.createdAt,
  });

  factory Post.fromDoc(DocumentSnapshot<Map<String, dynamic>> d) {
    final m = d.data() ?? {};
    return Post(
      id: d.id,
      authorId: m['authorId'] ?? '',
      authorName: m['authorName'] ?? 'Member',
      text: m['text'] ?? '',
      likeCount: _int(m['likeCount']),
      commentCount: _int(m['commentCount']),
      createdAt: _ts(m['createdAt']),
    );
  }
}

class Comment {
  final String id, authorId, authorName, text;
  final DateTime createdAt;

  const Comment({
    required this.id,
    required this.authorId,
    required this.authorName,
    required this.text,
    required this.createdAt,
  });

  factory Comment.fromDoc(DocumentSnapshot<Map<String, dynamic>> d) {
    final m = d.data() ?? {};
    return Comment(
      id: d.id,
      authorId: m['authorId'] ?? '',
      authorName: m['authorName'] ?? 'Member',
      text: m['text'] ?? '',
      createdAt: _ts(m['createdAt']),
    );
  }
}

/// Categories an admin can choose for an article.
const List<String> kArticleCategories = [
  'Nutrition',
  'Fitness',
  'Recipes',
  'Wellness',
  'Mindset',
];

class Article {
  final String id, title, summary, coverUrl, body, category, author;
  final int readMinutes;
  final DateTime publishedAt;

  const Article({
    required this.id,
    required this.title,
    required this.summary,
    required this.coverUrl,
    required this.body,
    required this.readMinutes,
    required this.publishedAt,
    this.category = 'Nutrition',
    this.author = 'NUTRIVERSE Team',
  });

  factory Article.fromDoc(DocumentSnapshot<Map<String, dynamic>> d) {
    final m = d.data() ?? {};
    return Article(
      id: d.id,
      title: m['title'] ?? '',
      summary: m['summary'] ?? '',
      coverUrl: m['coverUrl'] ?? '',
      body: m['body'] ?? '',
      readMinutes: _int(m['readMinutes']),
      publishedAt: _ts(m['publishedAt']),
      category: (m['category'] as String?)?.trim().isNotEmpty == true
          ? m['category']
          : 'Nutrition',
      author: (m['author'] as String?)?.trim().isNotEmpty == true
          ? m['author']
          : 'NUTRIVERSE Team',
    );
  }
}