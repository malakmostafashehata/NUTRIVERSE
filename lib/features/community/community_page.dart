import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/material.dart';

import 'package:nutriverse/core/theme/app_colors.dart';
import 'package:nutriverse/features/community/community_models.dart';
import 'package:nutriverse/features/community/community_repository.dart';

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
  } catch (e) {
    debugPrint('Community action error: $e');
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
        style: TextStyle(
          color: Citrus.ink,
          fontWeight: FontWeight.w800,
          fontSize: radius * 0.8,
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

/// Pulsing placeholder cards shown while data loads.
class _Skeletons extends StatefulWidget {
  const _Skeletons();

  @override
  State<_Skeletons> createState() => _SkeletonsState();
}

class _SkeletonsState extends State<_Skeletons>
    with SingleTickerProviderStateMixin {
  late final AnimationController _c = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 900),
  )..repeat(reverse: true);

  @override
  void dispose() {
    _c.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final base = Theme.of(context).colorScheme.surfaceContainerHighest;
    return FadeTransition(
      opacity: Tween<double>(begin: 0.4, end: 1).animate(_c),
      child: Column(
        children: List.generate(
          3,
          (_) => Container(
            height: 130,
            margin: const EdgeInsets.only(bottom: 12),
            decoration: BoxDecoration(
              color: base,
              borderRadius: BorderRadius.circular(20),
            ),
          ),
        ),
      ),
    );
  }
}

/// Small rounded button used for like / comment actions.
class _ActionPill extends StatelessWidget {
  const _ActionPill({
    required this.icon,
    required this.label,
    required this.onTap,
    this.active = false,
    this.activeColor,
  });

  final IconData icon;
  final String label;
  final VoidCallback onTap;
  final bool active;
  final Color? activeColor;

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    final fg = active
        ? (activeColor ?? cs.primary)
        : cs.onSurface.withAlpha(170);

    return Material(
      color: active ? fg.withAlpha(28) : Colors.transparent,
      borderRadius: BorderRadius.circular(20),
      child: InkWell(
        borderRadius: BorderRadius.circular(20),
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              Icon(icon, size: 20, color: fg),
              const SizedBox(width: 6),
              Text(
                label,
                style: TextStyle(color: fg, fontWeight: FontWeight.w700),
              ),
            ],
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
    this.transform,
  });

  final Stream<List<T>> stream;
  final Widget Function(T item) itemBuilder;
  final IconData emptyIcon;
  final String emptyTitle, emptySubtitle;
  final Widget? header;
  final List<T> Function(List<T> items)? transform;

  static const _pad = EdgeInsets.fromLTRB(16, 4, 16, 24);

  Widget _wrap(Widget body) => ListView(
        padding: _pad,
        children: [if (header != null) header!, body],
      );

  @override
  Widget build(BuildContext context) {
    return StreamBuilder<List<T>>(
      stream: stream,
      builder: (context, snap) {
        if (snap.hasError) {
          debugPrint('Community error: ${snap.error}');
          return _wrap(
            const _StateView(
              icon: Icons.cloud_off,
              title: 'Something went wrong',
              subtitle: 'Check your connection and try again.',
            ),
          );
        }
        if (!snap.hasData) return _wrap(const _Skeletons());

        final data = transform?.call(snap.data!) ?? snap.data!;
        if (data.isEmpty) {
          return _wrap(
            _StateView(
              icon: emptyIcon,
              title: emptyTitle,
              subtitle: emptySubtitle,
            ),
          );
        }

        return ListView(
          padding: _pad,
          children: [
            if (header != null) header!,
            ...data.map(itemBuilder),
          ],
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
    final cs = Theme.of(context).colorScheme;

    return DefaultTabController(
      length: 4,
      child: Scaffold(
        appBar: AppBar(
          title: const Text(
            'Community',
            style: TextStyle(
              fontWeight: FontWeight.w900,
              fontSize: 22,
              letterSpacing: -0.3,
            ),
          ),
          bottom: PreferredSize(
            preferredSize: const Size.fromHeight(58),
            child: Center(
              child: ConstrainedBox(
                constraints: const BoxConstraints(maxWidth: 540),
                child: Padding(
                  padding: const EdgeInsets.fromLTRB(16, 0, 16, 12),
                  child: Container(
                    height: 44,
                    decoration: BoxDecoration(
                      color: cs.surfaceContainerHighest,
                      borderRadius: BorderRadius.circular(14),
                    ),
                    child: TabBar(
                      dividerColor: Colors.transparent,
                      indicatorSize: TabBarIndicatorSize.tab,
                      indicatorPadding: const EdgeInsets.all(4),
                      indicator: BoxDecoration(
                        color: Citrus.tangerine,
                        borderRadius: BorderRadius.circular(10),
                      ),
                      labelColor: Citrus.ink,
                      unselectedLabelColor: cs.onSurface.withAlpha(170),
                      labelStyle: const TextStyle(
                        fontWeight: FontWeight.w800,
                        fontSize: 13,
                      ),
                      unselectedLabelStyle: const TextStyle(
                        fontWeight: FontWeight.w700,
                        fontSize: 13,
                      ),
                      tabs: const [
                        Tab(height: 44, text: 'Feed'),
                        Tab(height: 44, text: 'Recipes'),
                        Tab(height: 44, text: 'Articles'),
                        Tab(height: 44, text: 'Saved'),
                      ],
                    ),
                  ),
                ),
              ),
            ),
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

enum _FeedSort { latest, top }

class _FeedTab extends StatefulWidget {
  const _FeedTab();

  @override
  State<_FeedTab> createState() => _FeedTabState();
}

class _FeedTabState extends State<_FeedTab>
    with AutomaticKeepAliveClientMixin {
  late final Stream<List<Post>> _stream = _repo.posts();
  _FeedSort _sort = _FeedSort.latest;

  @override
  bool get wantKeepAlive => true;

  List<Post> _top(List<Post> l) =>
      ([...l]..sort((a, b) => b.likeCount.compareTo(a.likeCount)));

  @override
  Widget build(BuildContext context) {
    super.build(context);
    return _StreamList<Post>(
      stream: _stream,
      transform: _sort == _FeedSort.top ? _top : null,
      header: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const _ComposerPrompt(),
          _SortRow(
            sort: _sort,
            onChanged: (s) => setState(() => _sort = s),
          ),
        ],
      ),
      itemBuilder: (p) => _PostCard(post: p),
      emptyIcon: Icons.forum_outlined,
      emptyTitle: 'No posts yet',
      emptySubtitle: 'Be the first to share something with the community.',
    );
  }
}

class _SortRow extends StatelessWidget {
  const _SortRow({required this.sort, required this.onChanged});
  final _FeedSort sort;
  final ValueChanged<_FeedSort> onChanged;

  @override
  Widget build(BuildContext context) {
    Widget chip(String label, IconData icon, _FeedSort value) {
      final selected = sort == value;
      return ChoiceChip(
        showCheckmark: false,
        selected: selected,
        selectedColor: Citrus.tangerine,
        avatar: Icon(icon, size: 16, color: selected ? Citrus.ink : null),
        label: Text(
          label,
          style: TextStyle(
            fontWeight: FontWeight.w700,
            color: selected ? Citrus.ink : null,
          ),
        ),
        onSelected: (_) => onChanged(value),
      );
    }

    return Padding(
      padding: const EdgeInsets.only(bottom: 12),
      child: Row(
        children: [
          chip('Latest', Icons.schedule, _FeedSort.latest),
          const SizedBox(width: 8),
          chip('Top', Icons.local_fire_department_outlined, _FeedSort.top),
        ],
      ),
    );
  }
}

class _ComposerPrompt extends StatefulWidget {
  const _ComposerPrompt();

  @override
  State<_ComposerPrompt> createState() => _ComposerPromptState();
}

class _ComposerPromptState extends State<_ComposerPrompt> {
  late final Future<String> _name = _repo.myName();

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
            padding: const EdgeInsets.all(12),
            child: Row(
              children: [
                FutureBuilder<String>(
                  future: _name,
                  builder: (_, s) => _Avatar(s.data ?? '', radius: 20),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 16,
                      vertical: 12,
                    ),
                    decoration: BoxDecoration(
                      color: cs.surfaceContainerHighest,
                      borderRadius: BorderRadius.circular(24),
                    ),
                    child: Text(
                      "What's on your plate today?",
                      style: TextStyle(color: cs.onSurface.withAlpha(150)),
                    ),
                  ),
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
              hintText: 'Share a meal, tip or progress…',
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

Future<void> _confirmDelete(BuildContext context, String postId) async {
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
    await _run(context, () => _repo.deletePost(postId));
  }
}

class _PostCard extends StatelessWidget {
  const _PostCard({required this.post});
  final Post post;

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    final muted = cs.onSurface.withAlpha(150);
    final mine = post.authorId == _repo.uid;

    return Card(
      margin: const EdgeInsets.only(bottom: 12),
      child: Padding(
        padding: const EdgeInsets.fromLTRB(16, 14, 12, 8),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                _Avatar(post.authorName, radius: 22),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        children: [
                          Flexible(
                            child: Text(
                              post.authorName,
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: const TextStyle(
                                fontWeight: FontWeight.w800,
                                fontSize: 15,
                              ),
                            ),
                          ),
                          if (mine) ...[
                            const SizedBox(width: 8),
                            Container(
                              padding: const EdgeInsets.symmetric(
                                horizontal: 7,
                                vertical: 2,
                              ),
                              decoration: BoxDecoration(
                                color: Citrus.lemon,
                                borderRadius: BorderRadius.circular(8),
                              ),
                              child: const Text(
                                'You',
                                style: TextStyle(
                                  color: Citrus.ink,
                                  fontSize: 10,
                                  fontWeight: FontWeight.w900,
                                ),
                              ),
                            ),
                          ],
                        ],
                      ),
                      const SizedBox(height: 2),
                      Text(
                        timeAgo(post.createdAt),
                        style: TextStyle(fontSize: 12, color: muted),
                      ),
                    ],
                  ),
                ),
                if (mine)
                  PopupMenuButton<String>(
                    icon: Icon(Icons.more_horiz, color: muted),
                    onSelected: (_) => _confirmDelete(context, post.id),
                    itemBuilder: (_) => const [
                      PopupMenuItem(value: 'delete', child: Text('Delete')),
                    ],
                  ),
              ],
            ),
            const SizedBox(height: 12),
            Padding(
              padding: const EdgeInsets.only(right: 4),
              child: Text(
                post.text,
                style: const TextStyle(fontSize: 15, height: 1.45),
              ),
            ),
            Divider(height: 24, color: cs.outlineVariant.withAlpha(120)),
            Row(
              children: [
                _LikeButton(post: post),
                const SizedBox(width: 4),
                _ActionPill(
                  icon: Icons.chat_bubble_outline,
                  label: '${post.commentCount}',
                  onTap: () => showModalBottomSheet(
                    context: context,
                    isScrollControlled: true,
                    showDragHandle: true,
                    builder: (_) => _CommentsSheet(postId: post.id),
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}

/// Heart button: updates instantly, then settles on the server value.
class _LikeButton extends StatefulWidget {
  const _LikeButton({required this.post});
  final Post post;

  @override
  State<_LikeButton> createState() => _LikeButtonState();
}

class _LikeButtonState extends State<_LikeButton> {
  bool? _pending;
  bool _busy = false;

  Future<void> _tap(bool serverLiked) async {
    if (_busy) return;
    setState(() {
      _pending = !(_pending ?? serverLiked);
      _busy = true;
    });
    await _run(context, () => _repo.toggleLike(widget.post.id));
    if (!mounted) return;
    setState(() {
      _busy = false;
      _pending = null;
    });
  }

  @override
  Widget build(BuildContext context) {
    return StreamBuilder<bool>(
      stream: _repo.isLiked(widget.post.id),
      builder: (context, snap) {
        final server = snap.data ?? false;
        final shown = _pending ?? server;
        final count =
            widget.post.likeCount + (shown == server ? 0 : (shown ? 1 : -1));

        return _ActionPill(
          icon: shown ? Icons.favorite : Icons.favorite_border,
          label: '$count',
          active: shown,
          activeColor: Citrus.bloodOrange,
          onTap: () => _tap(server),
        );
      },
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
    final cs = Theme.of(context).colorScheme;
    final muted = cs.onSurface.withAlpha(150);
    final height = MediaQuery.of(context).size.height * 0.7;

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
                    debugPrint('Community error: ${snap.error}');
                    return const Center(child: Text('Could not load comments.'));
                  }
                  if (!snap.hasData) {
                    return const Center(child: CircularProgressIndicator());
                  }
                  final items = snap.data!;
                  if (items.isEmpty) {
                    return Center(
                      child: Column(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Icon(Icons.chat_bubble_outline, size: 40, color: muted),
                          const SizedBox(height: 8),
                          const Text('No comments yet'),
                          Text(
                            'Start the conversation.',
                            style: TextStyle(color: muted, fontSize: 12),
                          ),
                        ],
                      ),
                    );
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
                            child: Container(
                              padding: const EdgeInsets.symmetric(
                                horizontal: 12,
                                vertical: 10,
                              ),
                              decoration: BoxDecoration(
                                color: cs.surfaceContainerHighest,
                                borderRadius: BorderRadius.circular(14),
                              ),
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Row(
                                    children: [
                                      Flexible(
                                        child: Text(
                                          c.authorName,
                                          overflow: TextOverflow.ellipsis,
                                          style: const TextStyle(
                                            fontWeight: FontWeight.w800,
                                          ),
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
                  const SizedBox(width: 4),
                  IconButton.filled(
                    tooltip: 'Send',
                    onPressed: _busy ? null : _send,
                    icon: const Icon(Icons.send_rounded),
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

class _RecipesTab extends StatefulWidget {
  const _RecipesTab();

  @override
  State<_RecipesTab> createState() => _RecipesTabState();
}

class _RecipesTabState extends State<_RecipesTab>
    with AutomaticKeepAliveClientMixin {
  late final Stream<List<Recipe>> _recipes = _repo.recipes();
  late final Stream<Set<String>> _saved = _repo.savedIds();

  @override
  bool get wantKeepAlive => true;

  @override
  Widget build(BuildContext context) {
    super.build(context);
    return StreamBuilder<Set<String>>(
      stream: _saved,
      builder: (context, saved) {
        final ids = saved.data ?? <String>{};
        return _StreamList<Recipe>(
          stream: _recipes,
          itemBuilder: (r) => _RecipeCard(recipe: r, saved: ids.contains(r.id)),
          emptyIcon: Icons.menu_book_outlined,
          emptyTitle: 'No recipes yet',
          emptySubtitle: 'New recipes will appear here.',
        );
      },
    );
  }
}

class _SavedTab extends StatefulWidget {
  const _SavedTab();

  @override
  State<_SavedTab> createState() => _SavedTabState();
}

class _SavedTabState extends State<_SavedTab>
    with AutomaticKeepAliveClientMixin {
  late final Stream<List<Recipe>> _recipes = _repo.recipes();
  late final Stream<Set<String>> _saved = _repo.savedIds();

  @override
  bool get wantKeepAlive => true;

  @override
  Widget build(BuildContext context) {
    super.build(context);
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
      stream: _saved,
      builder: (context, saved) {
        final ids = saved.data ?? <String>{};
        return _StreamList<Recipe>(
          stream: _recipes,
          transform: (all) => all.where((r) => ids.contains(r.id)).toList(),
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

  Widget _pill(BuildContext context, IconData icon, String t) => Container(
        padding: const EdgeInsets.symmetric(horizontal: 9, vertical: 5),
        decoration: BoxDecoration(
          color: Theme.of(context).colorScheme.surfaceContainerHighest,
          borderRadius: BorderRadius.circular(10),
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(icon, size: 13),
            const SizedBox(width: 4),
            Text(
              t,
              style: const TextStyle(fontSize: 11, fontWeight: FontWeight.w700),
            ),
          ],
        ),
      );

  @override
  Widget build(BuildContext context) {
    final muted = Theme.of(context).colorScheme.onSurface.withAlpha(150);

    return Card(
      clipBehavior: Clip.antiAlias,
      margin: const EdgeInsets.only(bottom: 14),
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
              height: 190,
              width: double.infinity,
              child: Stack(
                fit: StackFit.expand,
                children: [
                  _img(recipe.imageUrl, h: 190, w: double.infinity),
                  const DecoratedBox(
                    decoration: BoxDecoration(
                      gradient: LinearGradient(
                        begin: Alignment.topCenter,
                        end: Alignment.bottomCenter,
                        colors: [Colors.transparent, Colors.black87],
                        stops: [0.4, 1],
                      ),
                    ),
                  ),
                  Positioned(
                    left: 10,
                    top: 10,
                    child: Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 9,
                        vertical: 4,
                      ),
                      decoration: BoxDecoration(
                        color: Citrus.lemon,
                        borderRadius: BorderRadius.circular(10),
                      ),
                      child: Text(
                        '${recipe.protein} g protein',
                        style: const TextStyle(
                          color: Citrus.ink,
                          fontSize: 11,
                          fontWeight: FontWeight.w900,
                        ),
                      ),
                    ),
                  ),
                  Positioned(
                    right: 6,
                    top: 6,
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
                  Positioned(
                    left: 14,
                    right: 14,
                    bottom: 12,
                    child: Text(
                      recipe.title,
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                      style: const TextStyle(
                        color: Colors.white,
                        fontSize: 19,
                        fontWeight: FontWeight.w900,
                        height: 1.15,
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
                    recipe.description,
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                    style: TextStyle(color: muted, height: 1.35),
                  ),
                  const SizedBox(height: 10),
                  Wrap(
                    spacing: 6,
                    runSpacing: 4,
                    children: [
                      _pill(
                        context,
                        Icons.local_fire_department_outlined,
                        '${recipe.calories} kcal',
                      ),
                      if (recipe.minutes > 0)
                        _pill(
                          context,
                          Icons.schedule,
                          '${recipe.minutes} min',
                        ),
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

class _Stat extends StatelessWidget {
  const _Stat(this.value, this.label);
  final String value, label;

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    return Container(
      padding: const EdgeInsets.symmetric(vertical: 12),
      decoration: BoxDecoration(
        color: cs.surfaceContainerHighest,
        borderRadius: BorderRadius.circular(14),
      ),
      child: Column(
        children: [
          Text(
            value,
            style: const TextStyle(fontSize: 16, fontWeight: FontWeight.w900),
          ),
          const SizedBox(height: 2),
          Text(
            label,
            style: TextStyle(fontSize: 11, color: cs.onSurface.withAlpha(150)),
          ),
        ],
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
          const SizedBox(height: 14),
          Row(
            children: [
              Expanded(child: _Stat('${recipe.calories}', 'kcal')),
              const SizedBox(width: 10),
              Expanded(child: _Stat('${recipe.protein} g', 'protein')),
              if (recipe.minutes > 0) ...[
                const SizedBox(width: 10),
                Expanded(child: _Stat('${recipe.minutes}', 'min')),
              ],
            ],
          ),
          const SizedBox(height: 20),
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

class _ArticlesTab extends StatefulWidget {
  const _ArticlesTab();

  @override
  State<_ArticlesTab> createState() => _ArticlesTabState();
}

class _ArticlesTabState extends State<_ArticlesTab>
    with AutomaticKeepAliveClientMixin {
  late final Stream<List<Article>> _stream = _repo.articles();

  @override
  bool get wantKeepAlive => true;

  @override
  Widget build(BuildContext context) {
    super.build(context);
    return _StreamList<Article>(
      stream: _stream,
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
                      style: const TextStyle(
                        fontWeight: FontWeight.w800,
                        height: 1.2,
                      ),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      article.summary,
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                      style: TextStyle(fontSize: 12, color: muted),
                    ),
                    const SizedBox(height: 8),
                    Row(
                      children: [
                        Icon(Icons.schedule, size: 13, color: muted),
                        const SizedBox(width: 4),
                        Text(
                          '${article.readMinutes} min read  •  '
                          '${timeAgo(article.publishedAt)}',
                          style: TextStyle(fontSize: 11, color: muted),
                        ),
                      ],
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
      appBar: AppBar(),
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
              Text(
                article.body,
                style: const TextStyle(fontSize: 16, height: 1.6),
              ),
            ],
          ),
        ),
      ),
    );
  }
}