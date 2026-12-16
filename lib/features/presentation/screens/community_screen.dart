import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';

import '../../../../core/theme/app_colors.dart';
import '../../community/data/models/post_model.dart';
import '../../community/data/services/community_service.dart';
import '../widgets/post_card.dart';

class CommunityScreen extends StatefulWidget {
  const CommunityScreen({super.key});

  @override
  State<CommunityScreen> createState() => _CommunityScreenState();
}

class _CommunityScreenState extends State<CommunityScreen> {
  final CommunityService _communityService = CommunityService();
  final TextEditingController _postController = TextEditingController();

  bool _isPosting = false;

  final List<Map<String, dynamic>> _categories = [
    {'title': 'All', 'icon': Icons.grid_view_rounded},
    {'title': 'Nutrition', 'icon': Icons.eco_outlined},
    {'title': 'Fitness', 'icon': Icons.fitness_center_rounded},
    {'title': 'Recipes', 'icon': Icons.restaurant_menu_rounded},
    {'title': 'Lifestyle', 'icon': Icons.favorite_border_rounded},
  ];

  String _selectedCategory = 'All';

  @override
  void dispose() {
    _postController.dispose();
    super.dispose();
  }

  Future<void> _createPost() async {
    final text = _postController.text.trim();

    if (text.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Please write something first.')),
      );
      return;
    }

    setState(() => _isPosting = true);

    try {
      await _communityService.createPost(text);

      if (!mounted) return;

      _postController.clear();

      FocusScope.of(context).unfocus();

      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Your post has been published! 🌿'),
          behavior: SnackBarBehavior.floating,
        ),
      );
    } catch (e) {
      if (!mounted) return;

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Could not publish post: $e'),
          behavior: SnackBarBehavior.floating,
        ),
      );
    } finally {
      if (mounted) {
        setState(() => _isPosting = false);
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final user = FirebaseAuth.instance.currentUser;

    if (user == null) {
      return const Scaffold(
        body: Center(child: Text('Please login to access Community.')),
      );
    }

    return Scaffold(
      backgroundColor: AppColors.cream,
      body: SafeArea(
        child: CustomScrollView(
          slivers: [
            // Header
            SliverToBoxAdapter(child: _buildHeader(user)),

            // Welcome section
            SliverToBoxAdapter(child: _buildWelcomeSection()),

            // Categories
            SliverToBoxAdapter(child: _buildCategories()),

            // Weekly challenge
            SliverToBoxAdapter(child: _buildChallenge()),

            // Create post
            SliverToBoxAdapter(child: _buildCreatePost()),

            // Feed title
            SliverToBoxAdapter(
              child: Padding(
                padding: const EdgeInsets.fromLTRB(20, 26, 20, 12),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text(
                      'Community Feed',
                      style: Theme.of(context).textTheme.titleLarge?.copyWith(
                        color: AppColors.darkText,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    Icon(Icons.tune_rounded, color: AppColors.forest),
                  ],
                ),
              ),
            ),

            // Posts
            _buildPosts(user.uid),
          ],
        ),
      ),
    );
  }

  // Header
  Widget _buildHeader(User user) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(20, 18, 20, 12),
      child: Row(
        children: [
          Container(
            padding: const EdgeInsets.all(10),
            decoration: BoxDecoration(
              color: AppColors.forest,
              borderRadius: BorderRadius.circular(14),
            ),
            child: const Icon(Icons.eco_rounded, color: Colors.white, size: 24),
          ),

          const SizedBox(width: 10),

          Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                'NUTRIVERSE',
                style: Theme.of(context).textTheme.titleMedium?.copyWith(
                  color: AppColors.forest,
                  fontWeight: FontWeight.w900,
                  letterSpacing: 1.2,
                ),
              ),
              Text(
                'COMMUNITY',
                style: Theme.of(context).textTheme.labelSmall?.copyWith(
                  color: AppColors.darkText.withValues(alpha: 0.6),
                  letterSpacing: 2,
                ),
              ),
            ],
          ),

          const Spacer(),

          IconButton(
            onPressed: () {},
            icon: Icon(
              Icons.notifications_none_rounded,
              color: AppColors.forest,
              size: 27,
            ),
          ),

          CircleAvatar(
            radius: 21,
            backgroundColor: AppColors.sage,
            backgroundImage: user.photoURL != null
                ? NetworkImage(user.photoURL!)
                : null,
            child: user.photoURL == null
                ? Icon(Icons.person_rounded, color: AppColors.forest)
                : null,
          ),
        ],
      ),
    );
  }

  // Welcome section
  Widget _buildWelcomeSection() {
    return Container(
      margin: const EdgeInsets.fromLTRB(20, 12, 20, 20),
      padding: const EdgeInsets.all(22),
      decoration: BoxDecoration(
        gradient: LinearGradient(
          colors: [AppColors.forest, AppColors.forest.withValues(alpha: 0.85)],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
        borderRadius: BorderRadius.circular(25),
      ),
      child: Stack(
        children: [
          Positioned(
            right: -5,
            bottom: -15,
            child: Icon(
              Icons.spa_rounded,
              size: 115,
              color: Colors.white.withValues(alpha: 0.10),
            ),
          ),

          Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: 12,
                  vertical: 6,
                ),
                decoration: BoxDecoration(
                  color: Colors.white.withValues(alpha: 0.16),
                  borderRadius: BorderRadius.circular(20),
                ),
                child: const Text(
                  'YOUR HEALTHY SPACE 🌿',
                  style: TextStyle(
                    color: Colors.white,
                    fontSize: 10,
                    fontWeight: FontWeight.bold,
                    letterSpacing: 1.1,
                  ),
                ),
              ),

              const SizedBox(height: 16),

              const Text(
                'Grow Together,\nLive Healthier!',
                style: TextStyle(
                  color: Colors.white,
                  fontSize: 25,
                  fontWeight: FontWeight.bold,
                  height: 1.25,
                ),
              ),

              const SizedBox(height: 10),

              Text(
                'Share your journey, exchange ideas\nand inspire a healthier lifestyle.',
                style: TextStyle(
                  color: Colors.white.withValues(alpha: 0.85),
                  fontSize: 13,
                  height: 1.5,
                ),
              ),

              const SizedBox(height: 16),

              Row(
                children: const [
                  Icon(Icons.people_alt_rounded, color: Colors.white, size: 17),
                  SizedBox(width: 7),
                  Text(
                    'A community that inspires you',
                    style: TextStyle(
                      color: Colors.white,
                      fontSize: 12,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ],
              ),
            ],
          ),
        ],
      ),
    );
  }

  // Categories
 
Widget _buildCategories() {
  return Column(
    crossAxisAlignment: CrossAxisAlignment.start,
    children: [
      Padding(
        padding: const EdgeInsets.symmetric(horizontal: 20),
        child: Text(
          'Explore Topics',
          style: Theme.of(context).textTheme.titleMedium?.copyWith(
                color: AppColors.darkText,
                fontWeight: FontWeight.bold,
              ),
        ),
      ),

      const SizedBox(height: 13),

      SizedBox(
        height: 45,
        child: ListView.separated(
          padding: const EdgeInsets.symmetric(horizontal: 20),
          scrollDirection: Axis.horizontal,
          itemCount: _categories.length,
          separatorBuilder: (context, index) =>
              const SizedBox(width: 9),

          itemBuilder: (context, index) {
            final category = _categories[index];

            final String title =
                category['title'] is String
                    ? category['title'] as String
                    : 'All';

            final IconData icon =
                category['icon'] is IconData
                    ? category['icon'] as IconData
                    : Icons.category_outlined;

            final bool selected = _selectedCategory == title;

            return GestureDetector(
              onTap: () {
                setState(() {
                  _selectedCategory = title;
                });
              },
              child: Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: 15,
                ),
                decoration: BoxDecoration(
                  color: selected
                      ? AppColors.forest
                      : AppColors.white,
                  borderRadius: BorderRadius.circular(25),
                  border: Border.all(
                    color: selected
                        ? AppColors.forest
                        : AppColors.sage.withValues(alpha: 0.5),
                  ),
                ),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Icon(
                      icon,
                      size: 17,
                      color: selected
                          ? Colors.white
                          : AppColors.forest,
                    ),
                    const SizedBox(width: 7),
                    Text(
                      title,
                      style: TextStyle(
                        color: selected
                            ? Colors.white
                            : AppColors.forest,
                        fontWeight: FontWeight.w600,
                        fontSize: 12,
                      ),
                    ),
                  ],
                ),
              ),
            );
          },
        ),
      ),
    ],
  );
}

  // Weekly challenge
  Widget _buildChallenge() {
    return Container(
      margin: const EdgeInsets.fromLTRB(20, 22, 20, 8),
      padding: const EdgeInsets.all(17),
      decoration: BoxDecoration(
        color: AppColors.white,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: AppColors.sage.withValues(alpha: 0.35)),
      ),
      child: Row(
        children: [
          Container(
            height: 53,
            width: 53,
            decoration: BoxDecoration(
              color: AppColors.peach.withValues(alpha: 0.22),
              borderRadius: BorderRadius.circular(16),
            ),
            child: Icon(
              Icons.local_fire_department_rounded,
              color: AppColors.peach,
              size: 30,
            ),
          ),

          const SizedBox(width: 13),

          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'WEEKLY CHALLENGE',
                  style: TextStyle(
                    color: AppColors.peach,
                    fontSize: 10,
                    fontWeight: FontWeight.bold,
                    letterSpacing: 1,
                  ),
                ),
                const SizedBox(height: 5),
                Text(
                  'Drink More Water 💧',
                  style: TextStyle(
                    color: AppColors.darkText,
                    fontWeight: FontWeight.bold,
                    fontSize: 15,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  'Stay hydrated and share your progress!',
                  style: TextStyle(
                    color: AppColors.darkText.withValues(alpha: 0.65),
                    fontSize: 11,
                  ),
                ),
              ],
            ),
          ),

          Icon(
            Icons.arrow_forward_ios_rounded,
            color: AppColors.forest,
            size: 16,
          ),
        ],
      ),
    );
  }

  // Create post
  Widget _buildCreatePost() {
    return Container(
      margin: const EdgeInsets.fromLTRB(20, 18, 20, 4),
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(
        color: AppColors.white,
        borderRadius: BorderRadius.circular(22),
        boxShadow: [
          BoxShadow(
            color: AppColors.darkText.withValues(alpha: 0.04),
            blurRadius: 15,
            offset: const Offset(0, 5),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Icon(Icons.edit_note_rounded, color: AppColors.forest, size: 25),
              const SizedBox(width: 8),
              Text(
                'Share Something Healthy',
                style: TextStyle(
                  color: AppColors.darkText,
                  fontWeight: FontWeight.bold,
                  fontSize: 15,
                ),
              ),
            ],
          ),

          const SizedBox(height: 14),

          TextField(
            controller: _postController,
            minLines: 2,
            maxLines: 4,
            maxLength: 500,
            decoration: InputDecoration(
              hintText: "What's on your mind today?",
              hintStyle: TextStyle(
                color: AppColors.darkText.withValues(alpha: 0.45),
                fontSize: 13,
              ),
              filled: true,
              fillColor: AppColors.cream,
              contentPadding: const EdgeInsets.all(15),
              border: OutlineInputBorder(
                borderRadius: BorderRadius.circular(15),
                borderSide: BorderSide.none,
              ),
              counterStyle: TextStyle(color: AppColors.forest, fontSize: 10),
            ),
          ),

          Row(
            children: [
              Icon(Icons.eco_outlined, color: AppColors.sage, size: 19),
              const SizedBox(width: 6),
              Expanded(
                child: Text(
                  'Spread positive energy!',
                  style: TextStyle(
                    color: AppColors.darkText.withValues(alpha: 0.6),
                    fontSize: 11,
                  ),
                ),
              ),

              SizedBox(
                height: 42,
                child: ElevatedButton.icon(
                  onPressed: _isPosting ? null : _createPost,
                  icon: _isPosting
                      ? const SizedBox(
                          height: 16,
                          width: 16,
                          child: CircularProgressIndicator(
                            strokeWidth: 2,
                            color: Colors.white,
                          ),
                        )
                      : const Icon(Icons.send_rounded, size: 16),
                  label: Text(_isPosting ? 'Posting' : 'Publish'),
                  style: ElevatedButton.styleFrom(
                    backgroundColor: AppColors.forest,
                    foregroundColor: AppColors.white,
                    padding: const EdgeInsets.symmetric(horizontal: 17),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(14),
                    ),
                  ),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  // Posts feed
  Widget _buildPosts(String userId) {
    return StreamBuilder<List<PostModel>>(
      stream: _communityService.getPosts(),
      builder: (context, snapshot) {
        if (snapshot.hasError) {
          return SliverToBoxAdapter(
            child: _buildMessageState(
              icon: Icons.cloud_off_rounded,
              title: 'Something went wrong',
              subtitle: 'Please check your connection and try again.',
            ),
          );
        }

        if (snapshot.connectionState == ConnectionState.waiting) {
          return SliverToBoxAdapter(
            child: Padding(
              padding: const EdgeInsets.all(35),
              child: Center(
                child: CircularProgressIndicator(color: AppColors.forest),
              ),
            ),
          );
        }

        final posts = snapshot.data ?? [];

        if (posts.isEmpty) {
          return SliverToBoxAdapter(
            child: _buildMessageState(
              icon: Icons.people_alt_outlined,
              title: 'Your community starts here!',
              subtitle: 'Be the first to share a healthy moment.',
            ),
          );
        }

        return SliverList(
          delegate: SliverChildBuilderDelegate((context, index) {
            final post = posts[index];

            return Padding(
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 7),
              child: PostCard(
                post: post,
                currentUserId: userId,
                service: _communityService,
              ),
            );
          }, childCount: posts.length),
        );
      },
    );
  }

  // Empty and error states
  Widget _buildMessageState({
    required IconData icon,
    required String title,
    required String subtitle,
  }) {
    return Container(
      margin: const EdgeInsets.fromLTRB(20, 10, 20, 25),
      padding: const EdgeInsets.all(25),
      decoration: BoxDecoration(
        color: AppColors.white,
        borderRadius: BorderRadius.circular(20),
      ),
      child: Column(
        children: [
          Icon(icon, size: 48, color: AppColors.sage),
          const SizedBox(height: 12),
          Text(
            title,
            textAlign: TextAlign.center,
            style: TextStyle(
              color: AppColors.forest,
              fontSize: 16,
              fontWeight: FontWeight.bold,
            ),
          ),
          const SizedBox(height: 7),
          Text(
            subtitle,
            textAlign: TextAlign.center,
            style: TextStyle(
              color: AppColors.darkText.withValues(alpha: 0.65),
              fontSize: 12,
            ),
          ),
        ],
      ),
    );
  }
}
