import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:intl/intl.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:shimmer/shimmer.dart';
import '../../../core/theme/app_colors.dart';
import '../data/community_models.dart';
import '../data/community_repository.dart';

class CommunityHomeScreen extends StatefulWidget {
  const CommunityHomeScreen({super.key});
  @override
  State<CommunityHomeScreen> createState() => _S();
}

class _S extends State<CommunityHomeScreen> {
  late Future<List<Post>> _future;
  @override
  void initState() { super.initState(); _reload(); }

  void _reload() => setState(() => _future = CommunityRepository().listPosts());

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Community'),
        actions: [
          IconButton(
            icon: const Icon(Icons.people_outline_rounded),
            onPressed: () => context.push('/community/groups'),
          ),
          IconButton(
            icon: const Icon(Icons.emoji_events_outlined),
            onPressed: () => context.push('/community/predictions'),
          ),
        ],
      ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () async {
          await context.push('/community/create');
          _reload();
        },
        backgroundColor: AppColors.primary,
        foregroundColor: AppColors.bgDark,
        icon: const Icon(Icons.edit_rounded),
        label: const Text('Post', style: TextStyle(fontWeight: FontWeight.w800)),
      ),
      body: RefreshIndicator(
        onRefresh: () async => _reload(),
        color: AppColors.primary,
        backgroundColor: AppColors.surface,
        child: FutureBuilder<List<Post>>(
          future: _future,
          builder: (context, snap) {
            if (snap.connectionState == ConnectionState.waiting) {
              return _skeleton();
            }
            if (snap.hasError) {
              return Center(child: Padding(
                padding: const EdgeInsets.all(24),
                child: Text('Hitilafu: ${snap.error}', style: const TextStyle(color: AppColors.textSecondary)),
              ));
            }
            final posts = snap.data ?? [];
            return CustomScrollView(
              slivers: [
                // Compose prompt
                SliverToBoxAdapter(
                  child: GestureDetector(
                    onTap: () async {
                      await context.push('/community/create');
                      _reload();
                    },
                    child: Container(
                      margin: const EdgeInsets.fromLTRB(16, 16, 16, 8),
                      padding: const EdgeInsets.all(14),
                      decoration: BoxDecoration(
                        color: AppColors.surface,
                        borderRadius: BorderRadius.circular(16),
                        border: Border.all(color: AppColors.surfaceLight),
                      ),
                      child: Row(
                        children: [
                          Container(
                            width: 36, height: 36,
                            decoration: const BoxDecoration(gradient: AppColors.primaryGradient, shape: BoxShape.circle),
                            child: const Center(child: Text('A', style: TextStyle(
                              color: AppColors.bgDark, fontWeight: FontWeight.w800))),
                          ),
                          const SizedBox(width: 12),
                          const Expanded(
                            child: Text('Shiriki mawazo yako...', style: TextStyle(
                              color: AppColors.textTertiary, fontSize: 14)),
                          ),
                          const Icon(Icons.image_outlined, color: AppColors.primary, size: 20),
                        ],
                      ),
                    ),
                  ),
                ),
                // Posts feed
                if (posts.isEmpty)
                  const SliverToBoxAdapter(
                    child: Padding(
                      padding: EdgeInsets.all(80),
                      child: Center(child: Text('Hakuna posts bado. Kuwa wa kwanza!',
                        style: TextStyle(color: AppColors.textTertiary))),
                    ),
                  )
                else
                  SliverList.separated(
                    itemCount: posts.length,
                    separatorBuilder: (_, __) => const Divider(color: AppColors.surfaceLight, height: 1),
                    itemBuilder: (context, i) => _PostTile(post: posts[i])
                      .animate().fadeIn(delay: (i * 50).ms),
                  ),
                const SliverToBoxAdapter(child: SizedBox(height: 100)),
              ],
            );
          },
        ),
      ),
    );
  }

  Widget _skeleton() => ListView(
    padding: const EdgeInsets.all(16),
    children: List.generate(4, (i) => Shimmer.fromColors(
      baseColor: AppColors.surface,
      highlightColor: AppColors.surfaceLight,
      child: Container(
        margin: const EdgeInsets.only(bottom: 16),
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(16)),
        child: Column(
          children: [
            Container(height: 14, width: 120, color: Colors.white),
            const SizedBox(height: 8),
            Container(height: 40, width: double.infinity, color: Colors.white),
          ],
        ),
      ),
    )),
  );
}

class _PostTile extends StatelessWidget {
  final Post post;
  const _PostTile({required this.post});

  @override
  Widget build(BuildContext context) {
    final initial = post.author.fullName.isNotEmpty ? post.author.fullName[0].toUpperCase() : '?';
    return InkWell(
      onTap: () => context.push('/community/posts/${post.id}'),
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Container(
              width: 42, height: 42,
              decoration: const BoxDecoration(
                gradient: AppColors.primaryGradient, shape: BoxShape.circle),
              child: Center(child: Text(initial, style: const TextStyle(
                color: AppColors.bgDark, fontWeight: FontWeight.w800, fontSize: 16))),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Flexible(child: Text(post.author.fullName,
                        style: const TextStyle(color: AppColors.textPrimary, fontWeight: FontWeight.w700, fontSize: 14),
                        overflow: TextOverflow.ellipsis)),
                      const SizedBox(width: 6),
                      const Icon(Icons.verified, size: 14, color: AppColors.primary),
                      const Spacer(),
                      Text(_relativeTime(post.createdAt),
                        style: const TextStyle(color: AppColors.textTertiary, fontSize: 11)),
                    ],
                  ),
                  const SizedBox(height: 4),
                  Text(post.content,
                    style: const TextStyle(color: AppColors.textPrimary, fontSize: 14, height: 1.4)),
                  const SizedBox(height: 12),
                  Row(
                    children: [
                      _action(Icons.chat_bubble_outline_rounded, '${post.commentCount}'),
                      const SizedBox(width: 24),
                      _action(Icons.repeat_rounded, '0'),
                      const SizedBox(width: 24),
                      _action(Icons.favorite_border_rounded, '${post.reactionCount}', onTap: () async {
                        try { await CommunityRepository().react(post.id, 'LIKE'); } catch (_) {}
                      }),
                      const SizedBox(width: 24),
                      _action(Icons.share_outlined, ''),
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

  Widget _action(IconData icon, String label, {VoidCallback? onTap}) => GestureDetector(
    onTap: onTap,
    child: Row(
      children: [
        Icon(icon, size: 16, color: AppColors.textTertiary),
        if (label.isNotEmpty) ...[
          const SizedBox(width: 4),
          Text(label, style: const TextStyle(color: AppColors.textTertiary, fontSize: 11)),
        ],
      ],
    ),
  );

  String _relativeTime(DateTime dt) {
    final diff = DateTime.now().difference(dt);
    if (diff.inMinutes < 1) return 'sasa';
    if (diff.inHours < 1) return '${diff.inMinutes}m';
    if (diff.inDays < 1) return '${diff.inHours}h';
    if (diff.inDays < 7) return '${diff.inDays}d';
    return DateFormat('dd MMM').format(dt.toLocal());
  }
}
