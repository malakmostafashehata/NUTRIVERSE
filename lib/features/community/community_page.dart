import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/material.dart' hide Text;
import 'package:nutriverse/core/l10n.dart';
import 'package:nutriverse/core/theme_toggle.dart';

import 'package:nutriverse/core/theme/app_colors.dart';
import 'community_models.dart';
import 'community_repository.dart';

final _repo = CommunityRepository.instance;

// ======================= Helpers =======================

String timeAgo(DateTime t) {
  final d = DateTime.now().difference(t);
  if (d.inMinutes < 1) return 'Just now';
  if (d.inMinutes < 60) return '${d.inMinutes}m ago';
  if (d.inHours < 24) return '${d.inHours}h ago';
  if (d.inDays < 7) return '${d.inDays}d ago';
  return '${t.day}/${t.month}/${t.year}';
}

/// Runs an action and shows a friendly SnackBar on failure.
Future<bool> _run(BuildContext context, Future<void> Function() action) async {
  try {
    await action();
    return true;
  } on StateError catch (e) {
    if (context.mounted) _snack(context, e.message);
  } catch (_) {
    if (context.mounted) {
      _snack(context, 'Something went wrong. Please try again.');
    }
  }
  return false;
}

void _snack(BuildContext context, String msg) {
  ScaffoldMessenger.of(context)
    ..hideCurrentSnackBar()
    ..showSnackBar(SnackBar(content: Text(msg)));
}

Widget _img(String url, {double? h, double? w, double radius = 0}) {
  final fallback = Container(
    width: w,
    height: h,
    color: Citrus.lime,
    child: const Icon(Icons.restaurant, color: Citrus.ink),
  );
  if (url.isEmpty) return fallback;
  return ClipRRect(
    borderRadius: BorderRadius.circular(radius),
    child: CachedNetworkImage(
      imageUrl: url,
      width: w,
      height: h,
      fit: BoxFit.cover,
      placeholder: (_, _) => Container(
        width: w,
        height: h,
        color: Citrus.lime.withAlpha(90),
      ),
      errorWidget: (_, _, _) => fallback,
    ),
  );
}

class _Avatar extends StatelessWidget {
  const _Avatar(this.name, {this.radius = 20});
  final String name;
  final double radius;

  @override
  Widget build(BuildContext context) {
    final initial = name.trim().isEmpty ? '?' : name.trim()[0].toUpperCase();
    return CircleAvatar(
      radius: radius,
      backgroundColor: Citrus.lemon,
      child: Text(
        initial,
        style: const TextStyle(
          color: Citrus.ink,
          fontWeight: FontWeight.w800,
        ),
      ),
    );
  }
}

class _StateView extends StatelessWidget {
  const _StateView({
    required this.icon,
    required this.title,
    required this.subtitle,
  });
  final IconData icon;
  final String title, subtitle;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 40),
      child: Column(
        children: [
          CircleAvatar(
            radius: 40,
            backgroundColor: Citrus.lemon,
            child: Icon(icon, size: 36, color: Citrus.ink),
          ),
          const SizedBox(height: 14),
          Text(
            title,
            style: const TextStyle(fontSize: 20, fontWeight: FontWeight.w900),
          ),
          const SizedBox(height: 6),
          Text(subtitle, textAlign: TextAlign.center),
        ],
      ),
    );
  }
}

class _Skeletons extends StatelessWidget {
  const _Skeletons();

  @override
  Widget build(BuildContext context) {
    final c = Theme.of(context).colorScheme.surfaceContainerHighest;
    return Column(
      children: List.generate(
        3,
        (_) => Container(
          height: 120,
          margin: const EdgeInsets.only(bottom: 12),
          decoration: BoxDecoration(
            color: c,
            borderRadius: BorderRadius.circular(20),
          ),
        ),
      ),
    );
  }
}

/// Generic live list with loading / error / empty states.
class _StreamList<T> extends StatelessWidget {
  const _StreamList({
    required this.stream,
    required this.itemBuilder,
    required this.emptyIcon,
    required this.emptyTitle,
    required this.emptySubtitle,
    this.header,
  });

  final Stream<List<T>> stream;
  final Widget Function(T item) itemBuilder;
  final IconData emptyIcon;
  final String emptyTitle, emptySubtitle;
  final Widget? header;

  static const _pad = EdgeInsets.fromLTRB(16, 12, 16, 24);

  @override
  Widget build(BuildContext context) {
    return StreamBuilder<List<T>>(
      stream: stream,
      builder: (context, snap) {
        Widget body;
        if (snap.hasError) {
          body = const _StateView(
            icon: Icons.cloud_off,
            title: 'Something went wrong',
            subtitle: 'Check your connection and try again.',
          );
        } else if (!snap.hasData) {
          body = const _Skeletons();
        } else if (snap.data!.isEmpty) {
          body = _StateView(
            icon: emptyIcon,
            title: emptyTitle,
            subtitle: emptySubtitle,
          );
        } else {
          return ListView(
            padding: _pad,
            children: [
              if (header != null) header!,
              ...snap.data!.map(itemBuilder),
            ],
          );
        }
        return ListView(
          padding: _pad,
          children: [if (header != null) header!, body],
        );
      },
    );
  }
}

// ======================= Page =======================

class CommunityPage extends StatelessWidget {
  const CommunityPage({super.key});

  @override
  Widget build(BuildContext context) {
    return DefaultTabController(
      length: 4,
      child: Scaffold(
        appBar: AppBar(actions: const [ThemeToggleButton()], 
          title: const Text(
            'Community',
            style: TextStyle(fontWeight: FontWeight.w800, fontSize: 19),
          ),
          bottom: const TabBar(
            isScrollable: true,
            tabAlignment: TabAlignment.start,
            tabs: [
              Tab(text: 'Feed'),
              Tab(text: 'Recipes'),
              Tab(text: 'Articles'),
              Tab(text: 'Saved'),
            ],
          ),
        ),
        body: Center(
  child: ConstrainedBox(
    constraints: const BoxConstraints(maxWidth: 540),
    child: TabBarView(
      children: const [
        _FeedTab(),
        _RecipesTab(),
        _ArticlesTab(),
        _SavedTab(),
      ],
    ),
  ),
),
        ),
      );
    
  }
}

// ======================= Feed =======================

class _FeedTab extends StatelessWidget {
  const _FeedTab();

  @override
  Widget build(BuildContext context) {
    return _StreamList<Post>(
      stream: _repo.posts(),
      header: const _ComposerPrompt(),
      itemBuilder: (p) => _PostCard(post: p),
      emptyIcon: Icons.forum_outlined,
      emptyTitle: 'No posts yet',
      emptySubtitle: 'Be the first to share something with the community.',
    );
  }
}

class _ComposerPrompt extends StatelessWidget {
  const _ComposerPrompt();

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    return Padding(
      padding: const EdgeInsets.only(bottom: 12),
      child: Card(
        child: InkWell(
          borderRadius: BorderRadius.circular(20),
          onTap: () => showModalBottomSheet(
            context: context,
            isScrollControlled: true,
            showDragHandle: true,
            builder: (_) => const _PostComposer(),
          ),
          child: Padding(
            padding: const EdgeInsets.all(14),
            child: Row(
              children: [
                const Icon(Icons.edit_outlined),
                const SizedBox(width: 12),
                Text(
                  'Share a meal, tip or progress…',
                  style: TextStyle(color: cs.onSurface.withAlpha(150)),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _PostComposer extends StatefulWidget {
  const _PostComposer();

  @override
  State<_PostComposer> createState() => _PostComposerState();
}

class _PostComposerState extends State<_PostComposer> {
  final _c = TextEditingController();
  bool _busy = false;

  @override
  void dispose() {
    _c.dispose();
    super.dispose();
  }

  Future<void> _submit() async {
    setState(() => _busy = true);
    final ok = await _run(context, () => _repo.createPost(_c.text));
    if (!mounted) return;
    if (ok) {
      Navigator.pop(context);
    } else {
      setState(() => _busy = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final canPost = _c.text.trim().isNotEmpty && !_busy;
    return Padding(
      padding: EdgeInsets.fromLTRB(
        16,
        0,
        16,
        MediaQuery.of(context).viewInsets.bottom + 16,
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text(
            'New post',
            style: TextStyle(fontSize: 18, fontWeight: FontWeight.w900),
          ),
          const SizedBox(height: 12),
          TextField(
            controller: _c,
            autofocus: true,
            minLines: 3,
            maxLines: 6,
            maxLength: 500,
            onChanged: (_) => setState(() {}),
            decoration: const InputDecoration(
              hintText: 'What are you eating today?',
            ),
          ),
          const SizedBox(height: 8),
          SizedBox(
            width: double.infinity,
            child: FilledButton(
              style: FilledButton.styleFrom(
                minimumSize: const Size.fromHeight(52),
              ),
              onPressed: canPost ? _submit : null,
              child: _busy
                  ? const SizedBox(
                      width: 20,
                      height: 20,
                      child: CircularProgressIndicator(strokeWidth: 2),
                    )
                  : const Text('Post'),
            ),
          ),
        ],
      ),
    );
  }
}

class _PostCard extends StatelessWidget {
  const _PostCard({required this.post});
  final Post post;

  @override
  Widget build(BuildContext context) {
    final muted = Theme.of(context).colorScheme.onSurface.withAlpha(150);

    return Card(
      margin: const EdgeInsets.only(bottom: 12),
      child: Padding(
        padding: const EdgeInsets.fromLTRB(14, 14, 14, 6),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                _Avatar(post.authorName),
                const SizedBox(width: 10),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        post.authorName,
                        style: const TextStyle(fontWeight: FontWeight.w800),
                      ),
                      Text(
                        timeAgo(post.createdAt),
                        style: TextStyle(fontSize: 12, color: muted),
                      ),
                    ],
                  ),
                ),
                if (post.authorId == _repo.uid)
                  PopupMenuButton<String>(
                    onSelected: (_) async {
                      final ok = await showDialog<bool>(
                        context: context,
                        builder: (ctx) => AlertDialog(
                          title: const Text('Delete post?'),
                          content: const Text('This cannot be undone.'),
                          actions: [
                            TextButton(
                              onPressed: () => Navigator.pop(ctx, false),
                              child: const Text('Cancel'),
                            ),
                            FilledButton(
                              onPressed: () => Navigator.pop(ctx, true),
                              child: const Text('Delete'),
                            ),
                          ],
                        ),
                      );
                      if (ok == true && context.mounted) {
                        await _run(context, () => _repo.deletePost(post.id));
                      }
                    },
                    itemBuilder: (_) => const [
                      PopupMenuItem(value: 'delete', child: Text('Delete')),
                    ],
                  ),
              ],
            ),
            const SizedBox(height: 12),
            Text(post.text, style: const TextStyle(fontSize: 15, height: 1.4)),
            const SizedBox(height: 6),
            Row(
              children: [
                StreamBuilder<bool>(
                  stream: _repo.isLiked(post.id),
                  builder: (context, snap) {
                    final liked = snap.data ?? false;
                    return TextButton.icon(
                      onPressed: () =>
                          _run(context, () => _repo.toggleLike(post.id)),
                      icon: Icon(
                        liked ? Icons.favorite : Icons.favorite_border,
                        color: liked ? Citrus.bloodOrange : null,
                        size: 20,
                      ),
                      label: Text('${post.likeCount}'),
                    );
                  },
                ),
                TextButton.icon(
                  onPressed: () => showModalBottomSheet(
                    context: context,
                    isScrollControlled: true,
                    showDragHandle: true,
                    builder: (_) => _CommentsSheet(postId: post.id),
                  ),
                  icon: const Icon(Icons.chat_bubble_outline, size: 20),
                  label: Text('${post.commentCount}'),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}

class _CommentsSheet extends StatefulWidget {
  const _CommentsSheet({required this.postId});
  final String postId;

  @override
  State<_CommentsSheet> createState() => _CommentsSheetState();
}

class _CommentsSheetState extends State<_CommentsSheet> {
  final _c = TextEditingController();
  bool _busy = false;

  @override
  void dispose() {
    _c.dispose();
    super.dispose();
  }

  Future<void> _send() async {
    final text = _c.text.trim();
    if (text.isEmpty) return;
    setState(() => _busy = true);
    final ok = await _run(context, () => _repo.addComment(widget.postId, text));
    if (!mounted) return;
    setState(() => _busy = false);
    if (ok) _c.clear();
  }

  @override
  Widget build(BuildContext context) {
    final height = MediaQuery.of(context).size.height * 0.7;
    final muted = Theme.of(context).colorScheme.onSurface.withAlpha(150);

    return Padding(
      padding: EdgeInsets.only(bottom: MediaQuery.of(context).viewInsets.bottom),
      child: SizedBox(
        height: height,
        child: Column(
          children: [
            const Text(
              'Comments',
              style: TextStyle(fontSize: 18, fontWeight: FontWeight.w900),
            ),
            const SizedBox(height: 8),
            Expanded(
              child: StreamBuilder<List<Comment>>(
                stream: _repo.comments(widget.postId),
                builder: (context, snap) {
                  if (snap.hasError) {
                    return const Center(child: Text('Could not load comments.'));
                  }
                  if (!snap.hasData) {
                    return const Center(child: CircularProgressIndicator());
                  }
                  final items = snap.data!;
                  if (items.isEmpty) {
                    return const Center(child: Text('No comments yet.'));
                  }
                  return ListView.separated(
                    padding: const EdgeInsets.symmetric(horizontal: 16),
                    itemCount: items.length,
                    separatorBuilder: (_, _) => const SizedBox(height: 12),
                    itemBuilder: (_, i) {
                      final c = items[i];
                      return Row(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          _Avatar(c.authorName, radius: 16),
                          const SizedBox(width: 10),
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Row(
                                  children: [
                                    Text(
                                      c.authorName,
                                      style: const TextStyle(
                                        fontWeight: FontWeight.w800,
                                      ),
                                    ),
                                    const SizedBox(width: 8),
                                    Text(
                                      timeAgo(c.createdAt),
                                      style: TextStyle(
                                        fontSize: 11,
                                        color: muted,
                                      ),
                                    ),
                                  ],
                                ),
                                const SizedBox(height: 2),
                                Text(c.text),
                              ],
                            ),
                          ),
                        ],
                      );
                    },
                  );
                },
              ),
            ),
            Padding(
              padding: const EdgeInsets.fromLTRB(16, 8, 8, 12),
              child: Row(
                children: [
                  Expanded(
                    child: TextField(
                      controller: _c,
                      maxLength: 300,
                      textInputAction: TextInputAction.send,
                      onSubmitted: (_) => _send(),
                      decoration: const InputDecoration(
                        hintText: 'Add a comment…',
                        counterText: '',
                      ),
                    ),
                  ),
                  IconButton.filled(
                    tooltip: 'Send',
                    onPressed: _busy ? null : _send,
                    icon: const Icon(Icons.send_rounded, color: Colors.white),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

// ======================= Recipes =======================

class _RecipesTab extends StatelessWidget {
  const _RecipesTab();

  @override
  Widget build(BuildContext context) {
    return StreamBuilder<Set<String>>(
      stream: _repo.savedIds(),
      builder: (context, saved) {
        final ids = saved.data ?? <String>{};
        return _StreamList<Recipe>(
          stream: _repo.recipes(),
          itemBuilder: (r) => _RecipeCard(recipe: r, saved: ids.contains(r.id)),
          emptyIcon: Icons.menu_book_outlined,
          emptyTitle: 'No recipes yet',
          emptySubtitle: 'New recipes will appear here.',
        );
      },
    );
  }
}

class _SavedTab extends StatelessWidget {
  const _SavedTab();

  @override
  Widget build(BuildContext context) {
    if (_repo.uid == null) {
      return const Center(
        child: _StateView(
          icon: Icons.lock_outline,
          title: 'Sign in to save recipes',
          subtitle: 'Your saved recipes will show up here.',
        ),
      );
    }
    return StreamBuilder<Set<String>>(
      stream: _repo.savedIds(),
      builder: (context, saved) {
        final ids = saved.data ?? <String>{};
        return _StreamList<Recipe>(
          stream: _repo.recipes().map(
                (all) => all.where((r) => ids.contains(r.id)).toList(),
              ),
          itemBuilder: (r) => _RecipeCard(recipe: r, saved: true),
          emptyIcon: Icons.bookmark_border,
          emptyTitle: 'Nothing saved yet',
          emptySubtitle: 'Tap the bookmark on a recipe to keep it here.',
        );
      },
    );
  }
}

class _RecipeCard extends StatelessWidget {
  const _RecipeCard({required this.recipe, required this.saved});
  final Recipe recipe;
  final bool saved;

  Widget _pill(BuildContext context, String t) => Container(
        padding: const EdgeInsets.symmetric(horizontal: 9, vertical: 4),
        decoration: BoxDecoration(
          color: Theme.of(context).colorScheme.surfaceContainerHighest,
          borderRadius: BorderRadius.circular(10),
        ),
        child: Text(
          t,
          style: const TextStyle(fontSize: 11, fontWeight: FontWeight.w700),
        ),
      );

  @override
  Widget build(BuildContext context) {
    return Card(
      clipBehavior: Clip.antiAlias,
      margin: const EdgeInsets.only(bottom: 12),
      child: InkWell(
        onTap: () => showModalBottomSheet(
          context: context,
          isScrollControlled: true,
          showDragHandle: true,
          builder: (_) => _RecipeDetail(recipe: recipe),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            SizedBox(
              height: 160,
              width: double.infinity,
              child: Stack(
                fit: StackFit.expand,
                children: [
                  _img(recipe.imageUrl, h: 160, w: double.infinity),
                  Positioned(
                    right: 8,
                    top: 8,
                    child: IconButton.filledTonal(
                      tooltip: saved ? 'Remove from saved' : 'Save recipe',
                      onPressed: () => _run(
                        context,
                        () => _repo.toggleSave(recipe.id, saved: saved),
                      ),
                      icon: Icon(
                        saved ? Icons.bookmark : Icons.bookmark_border,
                      ),
                    ),
                  ),
                ],
              ),
            ),
            Padding(
              padding: const EdgeInsets.all(14),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    recipe.title,
                    style: const TextStyle(
                      fontSize: 17,
                      fontWeight: FontWeight.w900,
                    ),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    recipe.description,
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                  ),
                  const SizedBox(height: 10),
                  Wrap(
                    spacing: 6,
                    runSpacing: 4,
                    children: [
                      _pill(context, '${recipe.calories} kcal'),
                      _pill(context, '${recipe.protein} g protein'),
                      if (recipe.minutes > 0)
                        _pill(context, '${recipe.minutes} min'),
                    ],
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _RecipeDetail extends StatelessWidget {
  const _RecipeDetail({required this.recipe});
  final Recipe recipe;

  @override
  Widget build(BuildContext context) {
    return DraggableScrollableSheet(
      expand: false,
      initialChildSize: 0.85,
      maxChildSize: 0.95,
      builder: (_, controller) => ListView(
        controller: controller,
        padding: const EdgeInsets.fromLTRB(16, 0, 16, 32),
        children: [
          _img(recipe.imageUrl, h: 200, w: double.infinity, radius: 20),
          const SizedBox(height: 14),
          Text(
            recipe.title,
            style: const TextStyle(fontSize: 24, fontWeight: FontWeight.w900),
          ),
          const SizedBox(height: 6),
          Text(recipe.description),
          const SizedBox(height: 18),
          const Text(
            'Ingredients',
            style: TextStyle(fontSize: 18, fontWeight: FontWeight.w900),
          ),
          const SizedBox(height: 6),
          for (final i in recipe.ingredients)
            Padding(
              padding: const EdgeInsets.symmetric(vertical: 3),
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text('•  '),
                  Expanded(child: Text(i)),
                ],
              ),
            ),
          const SizedBox(height: 18),
          const Text(
            'Steps',
            style: TextStyle(fontSize: 18, fontWeight: FontWeight.w900),
          ),
          const SizedBox(height: 6),
          for (final (n, s) in recipe.steps.indexed)
            Padding(
              padding: const EdgeInsets.symmetric(vertical: 5),
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  CircleAvatar(
                    radius: 12,
                    backgroundColor: Citrus.tangerine,
                    child: Text(
                      '${n + 1}',
                      style: const TextStyle(
                        fontSize: 12,
                        color: Citrus.ink,
                        fontWeight: FontWeight.w800,
                      ),
                    ),
                  ),
                  const SizedBox(width: 10),
                  Expanded(child: Text(s)),
                ],
              ),
            ),
        ],
      ),
    );
  }
}

// ======================= Articles =======================

class _ArticlesTab extends StatelessWidget {
  const _ArticlesTab();

  @override
  Widget build(BuildContext context) {
    return _StreamList<Article>(
      stream: _repo.articles(),
      itemBuilder: (a) => _ArticleTile(article: a),
      emptyIcon: Icons.article_outlined,
      emptyTitle: 'No articles yet',
      emptySubtitle: 'Nutrition articles will appear here.',
    );
  }
}

class _ArticleTile extends StatelessWidget {
  const _ArticleTile({required this.article});
  final Article article;

  @override
  Widget build(BuildContext context) {
    final muted = Theme.of(context).colorScheme.onSurface.withAlpha(150);
    return Card(
      margin: const EdgeInsets.only(bottom: 12),
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: () => Navigator.push(
          context,
          MaterialPageRoute(builder: (_) => ArticlePage(article: article)),
        ),
        child: Padding(
          padding: const EdgeInsets.all(10),
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              _img(article.coverUrl, w: 96, h: 96, radius: 16),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      article.title,
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                      style: const TextStyle(fontWeight: FontWeight.w800),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      article.summary,
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                      style: TextStyle(fontSize: 12, color: muted),
                    ),
                    const SizedBox(height: 6),
                    Text(
                      '${article.readMinutes} min read  •  '
                      '${timeAgo(article.publishedAt)}',
                      style: TextStyle(fontSize: 11, color: muted),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class ArticlePage extends StatelessWidget {
  const ArticlePage({super.key, required this.article});
  final Article article;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(actions: const [ThemeToggleButton()], ),
      body: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 540),
          child: ListView(
            padding: const EdgeInsets.fromLTRB(16, 0, 16, 32),
            children: [
              _img(article.coverUrl, h: 200, w: double.infinity, radius: 20),
              const SizedBox(height: 16),
              Text(
                article.title,
                style: const TextStyle(
                  fontSize: 26,
                  fontWeight: FontWeight.w900,
                  height: 1.15,
                ),
              ),
              const SizedBox(height: 6),
              Text(
                '${article.readMinutes} min read  •  '
                '${timeAgo(article.publishedAt)}',
              ),
              const SizedBox(height: 16),
              Text(article.body, style: const TextStyle(fontSize: 16, height: 1.6)),
            ],
          ),
        ),
      ),
    );
  }
}