import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';

import 'package:nutriverse/core/theme/app_colors.dart';
import 'package:nutriverse/features/admin/sample_articles.dart';
import 'package:nutriverse/features/community/community_models.dart';
import 'package:nutriverse/features/community/community_page.dart'
    show ArticlePage, timeAgo;

final CollectionReference<Map<String, dynamic>> _articlesCol =
    FirebaseFirestore.instance.collection('articles');

void _toast(BuildContext context, String message, {bool error = false}) {
  ScaffoldMessenger.of(context)
    ..hideCurrentSnackBar()
    ..showSnackBar(
      SnackBar(
        content: Text(message),
        backgroundColor: error ? Colors.red.shade700 : null,
      ),
    );
}

// ====================================================================
// Articles list (a tab inside the Admin Dashboard)
// ====================================================================

class AdminArticlesTab extends StatelessWidget {
  const AdminArticlesTab({super.key});

  Future<void> _openEditor(BuildContext context, [Article? article]) {
    return Navigator.push(
      context,
      MaterialPageRoute(builder: (_) => ArticleEditorPage(article: article)),
    );
  }

  Future<void> _delete(BuildContext context, Article article) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: const Text('Delete article?'),
        content: Text(
          '"${article.title}" will be removed for all users. '
          'This cannot be undone.',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(dialogContext, false),
            child: const Text('Cancel'),
          ),
          FilledButton(
            style: FilledButton.styleFrom(backgroundColor: Colors.red),
            onPressed: () => Navigator.pop(dialogContext, true),
            child: const Text('Delete'),
          ),
        ],
      ),
    );

    if (confirmed != true) return;

    try {
      await _articlesCol.doc(article.id).delete();
      if (context.mounted) _toast(context, 'Article deleted');
    } catch (e) {
      debugPrint('DELETE ARTICLE ERROR: $e');
      if (context.mounted) {
        _toast(context, 'Could not delete the article.', error: true);
      }
    }
  }

  Future<void> _importSamples(BuildContext context) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: const Text('Import sample articles?'),
        content: Text(
          'This adds ${kSampleArticles.length} ready-made articles '
          '(nutrition, fitness, recipes, wellness and mindset). '
          'Running it again will not create duplicates, but it will restore '
          'the originals if you edited them.',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(dialogContext, false),
            child: const Text('Cancel'),
          ),
          FilledButton(
            style: FilledButton.styleFrom(backgroundColor: Citrus.forest),
            onPressed: () => Navigator.pop(dialogContext, true),
            child: const Text('Import'),
          ),
        ],
      ),
    );

    if (confirmed != true) return;

    try {
      final uid = FirebaseAuth.instance.currentUser?.uid ?? '';
      final now = DateTime.now();
      final batch = FirebaseFirestore.instance.batch();

      for (var i = 0; i < kSampleArticles.length; i++) {
        final a = kSampleArticles[i];
        final words = a['body']!
            .trim()
            .split(RegExp(r'\s+'))
            .where((w) => w.isNotEmpty)
            .length;
        final minutes = (words / 200).ceil();

        batch.set(_articlesCol.doc(a['id']), {
          'title': a['title'],
          'summary': a['summary'],
          'category': a['category'],
          'coverUrl': a['cover'],
          'body': a['body']!.trim(),
          'author': 'NUTRIVERSE Team',
          'authorId': uid,
          'readMinutes': minutes < 1 ? 1 : minutes,
          // Spread over the past weeks so the list looks natural.
          'publishedAt': Timestamp.fromDate(now.subtract(Duration(days: i * 2 + 1))),
          'updatedAt': FieldValue.serverTimestamp(),
        });
      }

      await batch.commit();
      if (context.mounted) {
        _toast(context, '${kSampleArticles.length} articles imported');
      }
    } on FirebaseException catch (e) {
      debugPrint('IMPORT ARTICLES ERROR: ${e.code} ${e.message}');
      if (context.mounted) {
        _toast(
          context,
          e.code == 'permission-denied'
              ? 'No permission. Make sure your account is admin and the '
                  'Firestore rules are published.'
              : 'Could not import the articles.',
          error: true,
        );
      }
    } catch (e) {
      debugPrint('IMPORT ARTICLES ERROR: $e');
      if (context.mounted) {
        _toast(context, 'Could not import the articles.', error: true);
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.transparent,
      floatingActionButton: FloatingActionButton.extended(
        backgroundColor: Citrus.forest,
        foregroundColor: Colors.white,
        onPressed: () => _openEditor(context),
        icon: const Icon(Icons.edit_note),
        label: const Text('New Article'),
      ),
      body: StreamBuilder<QuerySnapshot<Map<String, dynamic>>>(
        stream: _articlesCol
            .orderBy('publishedAt', descending: true)
            .snapshots(),
        builder: (context, snapshot) {
          if (snapshot.hasError) {
            return Center(
              child: Padding(
                padding: const EdgeInsets.all(24),
                child: Text(
                  'Error loading articles:\n${snapshot.error}',
                  textAlign: TextAlign.center,
                ),
              ),
            );
          }

          if (!snapshot.hasData) {
            return const Center(child: CircularProgressIndicator());
          }

          final articles = snapshot.data!.docs.map(Article.fromDoc).toList();

          if (articles.isEmpty) {
            return Center(
              child: Padding(
                padding: const EdgeInsets.all(24),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    const Icon(Icons.article_outlined,
                        size: 56, color: Citrus.secondaryText),
                    const SizedBox(height: 12),
                    const Text(
                      'No articles yet',
                      style: TextStyle(
                        fontSize: 18,
                        fontWeight: FontWeight.w800,
                      ),
                    ),
                    const SizedBox(height: 4),
                    const Text(
                      'Tap "New Article" to publish your first one, '
                      'or import a ready-made set.',
                      textAlign: TextAlign.center,
                      style: TextStyle(color: Citrus.secondaryText),
                    ),
                    const SizedBox(height: 16),
                    FilledButton.icon(
                      style: FilledButton.styleFrom(
                        backgroundColor: Citrus.forest,
                      ),
                      onPressed: () => _importSamples(context),
                      icon: const Icon(Icons.auto_awesome),
                      label: const Text('Import sample articles'),
                    ),
                  ],
                ),
              ),
            );
          }

          return ListView.builder(
            padding: const EdgeInsets.fromLTRB(16, 8, 16, 96),
            itemCount: articles.length + 1,
            itemBuilder: (context, index) {
              if (index == 0) {
                return Align(
                  alignment: Alignment.centerRight,
                  child: TextButton.icon(
                    onPressed: () => _importSamples(context),
                    icon: const Icon(Icons.auto_awesome, size: 18),
                    label: const Text('Import sample articles'),
                  ),
                );
              }
              final i = index - 1;
              final a = articles[i];
              return _AdminArticleCard(
                article: a,
                onEdit: () => _openEditor(context, a),
                onDelete: () => _delete(context, a),
              );
            },
          );
        },
      ),
    );
  }
}

class _AdminArticleCard extends StatelessWidget {
  const _AdminArticleCard({
    required this.article,
    required this.onEdit,
    required this.onDelete,
  });

  final Article article;
  final VoidCallback onEdit;
  final VoidCallback onDelete;

  @override
  Widget build(BuildContext context) {
    return Card(
      margin: const EdgeInsets.only(bottom: 12),
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: onEdit,
        child: Padding(
          padding: const EdgeInsets.all(10),
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              ClipRRect(
                borderRadius: BorderRadius.circular(12),
                child: SizedBox(
                  width: 84,
                  height: 84,
                  child: article.coverUrl.isEmpty
                      ? const ColoredBox(
                          color: Colors.black12,
                          child: Icon(Icons.image_not_supported_outlined),
                        )
                      : Image.network(
                          article.coverUrl,
                          fit: BoxFit.cover,
                          errorBuilder: (_, __, ___) => const ColoredBox(
                            color: Colors.black12,
                            child: Icon(Icons.broken_image_outlined),
                          ),
                        ),
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      article.category.toUpperCase(),
                      style: const TextStyle(
                        fontSize: 10,
                        fontWeight: FontWeight.w800,
                        letterSpacing: 0.6,
                        color: Citrus.tangerine,
                      ),
                    ),
                    const SizedBox(height: 2),
                    Text(
                      article.title,
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                      style: const TextStyle(
                        fontWeight: FontWeight.w800,
                        height: 1.2,
                      ),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      '${article.readMinutes} min read  •  '
                      '${timeAgo(article.publishedAt)}',
                      style: const TextStyle(
                        fontSize: 11,
                        color: Citrus.secondaryText,
                      ),
                    ),
                  ],
                ),
              ),
              Column(
                children: [
                  IconButton(
                    tooltip: 'Edit',
                    icon: const Icon(Icons.edit_outlined),
                    onPressed: onEdit,
                  ),
                  IconButton(
                    tooltip: 'Delete',
                    icon: const Icon(Icons.delete_outline, color: Colors.red),
                    onPressed: onDelete,
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}

// ====================================================================
// Create / edit an article
// ====================================================================

class ArticleEditorPage extends StatefulWidget {
  const ArticleEditorPage({super.key, this.article});

  /// null = create a new article, otherwise edit this one.
  final Article? article;

  @override
  State<ArticleEditorPage> createState() => _ArticleEditorPageState();
}

class _ArticleEditorPageState extends State<ArticleEditorPage> {
  final _formKey = GlobalKey<FormState>();

  late final TextEditingController _title;
  late final TextEditingController _summary;
  late final TextEditingController _author;
  late final TextEditingController _cover;
  late final TextEditingController _body;
  late String _category;

  bool _saving = false;

  bool get _isEditing => widget.article != null;

  @override
  void initState() {
    super.initState();
    final a = widget.article;
    _title = TextEditingController(text: a?.title ?? '');
    _summary = TextEditingController(text: a?.summary ?? '');
    _author = TextEditingController(text: a?.author ?? 'NUTRIVERSE Team');
    _cover = TextEditingController(text: a?.coverUrl ?? '');
    _body = TextEditingController(text: a?.body ?? '');
    _category = (a != null && kArticleCategories.contains(a.category))
        ? a.category
        : kArticleCategories.first;
  }

  @override
  void dispose() {
    _title.dispose();
    _summary.dispose();
    _author.dispose();
    _cover.dispose();
    _body.dispose();
    super.dispose();
  }

  int get _readMinutes {
    final words = _body.text
        .trim()
        .split(RegExp(r'\s+'))
        .where((w) => w.isNotEmpty)
        .length;
    final minutes = (words / 200).ceil();
    return minutes < 1 ? 1 : minutes;
  }

  Article _draft() => Article(
        id: widget.article?.id ?? 'preview',
        title: _title.text.trim(),
        summary: _summary.text.trim(),
        coverUrl: _cover.text.trim(),
        body: _body.text.trim(),
        readMinutes: _readMinutes,
        publishedAt: widget.article?.publishedAt ?? DateTime.now(),
        category: _category,
        author: _author.text.trim().isEmpty
            ? 'NUTRIVERSE Team'
            : _author.text.trim(),
      );

  void _preview() {
    if (!_formKey.currentState!.validate()) return;
    Navigator.push(
      context,
      MaterialPageRoute(builder: (_) => ArticlePage(article: _draft())),
    );
  }

  Future<void> _save() async {
    if (!_formKey.currentState!.validate()) return;

    setState(() => _saving = true);

    final draft = _draft();
    final data = <String, dynamic>{
      'title': draft.title,
      'summary': draft.summary,
      'coverUrl': draft.coverUrl,
      'body': draft.body,
      'readMinutes': draft.readMinutes,
      'category': draft.category,
      'author': draft.author,
      'updatedAt': FieldValue.serverTimestamp(),
    };

    try {
      if (_isEditing) {
        await _articlesCol.doc(widget.article!.id).update(data);
      } else {
        await _articlesCol.add({
          ...data,
          'authorId': FirebaseAuth.instance.currentUser?.uid ?? '',
          'publishedAt': FieldValue.serverTimestamp(),
        });
      }

      if (!mounted) return;
      _toast(
        context,
        _isEditing ? 'Article updated' : 'Article published',
      );
      Navigator.pop(context);
    } on FirebaseException catch (e) {
      debugPrint('SAVE ARTICLE ERROR: ${e.code} ${e.message}');
      if (!mounted) return;
      setState(() => _saving = false);
      _toast(
        context,
        e.code == 'permission-denied'
            ? 'You do not have permission. Make sure your account is admin '
                'and the Firestore rules are published.'
            : 'Could not save the article. Please try again.',
        error: true,
      );
    } catch (e) {
      debugPrint('SAVE ARTICLE ERROR: $e');
      if (!mounted) return;
      setState(() => _saving = false);
      _toast(context, 'Could not save the article.', error: true);
    }
  }

  InputDecoration _dec(String label, {String? hint, String? helper}) =>
      InputDecoration(
        labelText: label,
        hintText: hint,
        helperText: helper,
        helperMaxLines: 3,
        border: const OutlineInputBorder(),
      );

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Citrus.cream,
      appBar: AppBar(
        backgroundColor: Citrus.forest,
        foregroundColor: Colors.white,
        title: Text(
          _isEditing ? 'Edit Article' : 'New Article',
          style: const TextStyle(fontWeight: FontWeight.bold),
        ),
      ),
      body: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 720),
          child: Form(
            key: _formKey,
            child: ListView(
              padding: const EdgeInsets.all(16),
              children: [
                TextFormField(
                  controller: _title,
                  textInputAction: TextInputAction.next,
                  maxLength: 100,
                  decoration: _dec('Title *'),
                  validator: (v) {
                    final t = v?.trim() ?? '';
                    if (t.length < 5) return 'Enter a title (at least 5 characters)';
                    return null;
                  },
                ),
                const SizedBox(height: 8),
                TextFormField(
                  controller: _summary,
                  maxLength: 160,
                  maxLines: 2,
                  decoration: _dec(
                    'Short summary *',
                    helper: 'Shown on the article card in the Community tab.',
                  ),
                  validator: (v) {
                    final t = v?.trim() ?? '';
                    if (t.length < 10) return 'Write a short summary (at least 10 characters)';
                    return null;
                  },
                ),
                const SizedBox(height: 8),
                DropdownButtonFormField<String>(
                  initialValue: _category,
                  decoration: _dec('Category *'),
                  items: [
                    for (final c in kArticleCategories)
                      DropdownMenuItem(value: c, child: Text(c)),
                  ],
                  onChanged: (v) {
                    if (v != null) setState(() => _category = v);
                  },
                ),
                const SizedBox(height: 16),
                TextFormField(
                  controller: _author,
                  decoration: _dec('Author name'),
                ),
                const SizedBox(height: 16),
                TextFormField(
                  controller: _cover,
                  keyboardType: TextInputType.url,
                  decoration: _dec(
                    'Cover image URL *',
                    hint: 'https://...',
                  ),
                  onChanged: (_) => setState(() {}),
                  validator: (v) {
                    final t = v?.trim() ?? '';
                    final uri = Uri.tryParse(t);
                    final ok = uri != null &&
                        (uri.scheme == 'http' || uri.scheme == 'https') &&
                        uri.host.isNotEmpty;
                    return ok ? null : 'Enter a valid image link (https://...)';
                  },
                ),
                const SizedBox(height: 10),
                ClipRRect(
                  borderRadius: BorderRadius.circular(16),
                  child: Container(
                    height: 180,
                    color: Colors.black12,
                    alignment: Alignment.center,
                    child: _cover.text.trim().isEmpty
                        ? const Text(
                            'Cover preview',
                            style: TextStyle(color: Citrus.secondaryText),
                          )
                        : Image.network(
                            _cover.text.trim(),
                            width: double.infinity,
                            height: 180,
                            fit: BoxFit.cover,
                            errorBuilder: (_, __, ___) => const Text(
                              'Could not load this image',
                              style: TextStyle(color: Colors.red),
                            ),
                          ),
                  ),
                ),
                const SizedBox(height: 16),
                TextFormField(
                  controller: _body,
                  minLines: 10,
                  maxLines: 30,
                  keyboardType: TextInputType.multiline,
                  decoration: _dec(
                    'Article body *',
                    helper: 'Formatting: start a line with "## " for a heading, '
                        'with "- " for a bullet point, and leave a blank line '
                        'between paragraphs.',
                  ),
                  onChanged: (_) => setState(() {}),
                  validator: (v) {
                    final t = v?.trim() ?? '';
                    if (t.length < 50) return 'The article body is too short (at least 50 characters)';
                    return null;
                  },
                ),
                const SizedBox(height: 6),
                Text(
                  'Estimated reading time: $_readMinutes min',
                  style: const TextStyle(
                    fontSize: 12,
                    color: Citrus.secondaryText,
                  ),
                ),
                const SizedBox(height: 24),
                Row(
                  children: [
                    Expanded(
                      child: OutlinedButton.icon(
                        onPressed: _saving ? null : _preview,
                        icon: const Icon(Icons.visibility_outlined),
                        label: const Text('Preview'),
                        style: OutlinedButton.styleFrom(
                          padding: const EdgeInsets.symmetric(vertical: 16),
                        ),
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      flex: 2,
                      child: FilledButton.icon(
                        onPressed: _saving ? null : _save,
                        icon: _saving
                            ? const SizedBox(
                                width: 18,
                                height: 18,
                                child: CircularProgressIndicator(
                                  strokeWidth: 2,
                                  color: Colors.white,
                                ),
                              )
                            : const Icon(Icons.publish),
                        label: Text(_isEditing ? 'Save changes' : 'Publish'),
                        style: FilledButton.styleFrom(
                          backgroundColor: Citrus.forest,
                          padding: const EdgeInsets.symmetric(vertical: 16),
                        ),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 24),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
