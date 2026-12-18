import 'package:cloud_firestore/cloud_firestore.dart';

DateTime _ts(dynamic v) => v is Timestamp ? v.toDate() : DateTime.now();
int _int(dynamic v) => v is num ? v.toInt() : 0;
List<String> _list(dynamic v) =>
    v is List ? v.map((e) => '$e').toList() : const [];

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

class Recipe {
  final String id, title, description, imageUrl;
  final int calories, protein, minutes;
  final List<String> ingredients, steps;

  const Recipe({
    required this.id,
    required this.title,
    required this.description,
    required this.imageUrl,
    required this.calories,
    required this.protein,
    required this.minutes,
    required this.ingredients,
    required this.steps,
  });

  factory Recipe.fromDoc(DocumentSnapshot<Map<String, dynamic>> d) {
    final m = d.data() ?? {};
    return Recipe(
      id: d.id,
      title: m['title'] ?? '',
      description: m['description'] ?? '',
      imageUrl: m['imageUrl'] ?? '',
      calories: _int(m['calories']),
      protein: _int(m['protein']),
      minutes: _int(m['minutes']),
      ingredients: _list(m['ingredients']),
      steps: _list(m['steps']),
    );
  }
}

class Article {
  final String id, title, summary, coverUrl, body;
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
    );
  }
}