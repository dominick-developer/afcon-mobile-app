import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:shimmer/shimmer.dart';
import '../../../core/theme/app_colors.dart';
import '../data/tourism_models.dart';
import '../data/tourism_repository.dart';

class ExploreScreen extends StatefulWidget {
  const ExploreScreen({super.key});
  @override
  State<ExploreScreen> createState() => _S();
}

class _S extends State<ExploreScreen> {
  late Future<List<Destination>> _destFuture;
  late Future<List<DestinationCategory>> _catFuture;
  String? _selectedCategoryId;

  @override
  void initState() {
    super.initState();
    _destFuture = TourismRepository().list();
    _catFuture = TourismRepository().getCategories();
  }

  void _reload() {
    setState(() => _destFuture = TourismRepository().list(categoryId: _selectedCategoryId));
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Explore'),
        actions: [
          IconButton(
            icon: const Icon(Icons.favorite_border_rounded),
            onPressed: () => context.push('/explore/saved'),
          ),
        ],
      ),
      body: RefreshIndicator(
        onRefresh: () async => _reload(),
        color: AppColors.primary,
        backgroundColor: AppColors.surface,
        child: CustomScrollView(
          slivers: [
            // Search bar
            SliverToBoxAdapter(
              child: Padding(
                padding: const EdgeInsets.fromLTRB(16, 4, 16, 12),
                child: TextField(
                  decoration: InputDecoration(
                    hintText: 'Tafuta vivutio, miji, nchi...',
                    prefixIcon: const Icon(Icons.search_rounded, color: AppColors.textTertiary),
                    suffixIcon: Container(
                      margin: const EdgeInsets.all(8),
                      decoration: BoxDecoration(gradient: AppColors.primaryGradient, borderRadius: BorderRadius.circular(10)),
                      child: const Icon(Icons.tune_rounded, color: AppColors.bgDark, size: 20),
                    ),
                  ),
                ),
              ),
            ),
            // Country chips
            SliverToBoxAdapter(
              child: Padding(
                padding: const EdgeInsets.only(bottom: 12),
                child: SizedBox(
                  height: 40,
                  child: ListView(
                    scrollDirection: Axis.horizontal,
                    padding: const EdgeInsets.symmetric(horizontal: 16),
                    children: [
                      _chip(context, label: '🇹🇿 Tanzania', route: '/countries/TZ'),
                      _chip(context, label: '🇰🇪 Kenya', route: '/countries/KE'),
                      _chip(context, label: '🇺🇬 Uganda', route: '/countries/UG'),
                    ],
                  ),
                ),
              ),
            ),
            // Category chips
            SliverToBoxAdapter(
              child: FutureBuilder<List<DestinationCategory>>(
                future: _catFuture,
                builder: (context, snap) {
                  if (!snap.hasData) return const SizedBox.shrink();
                  return SizedBox(
                    height: 40,
                    child: ListView(
                      scrollDirection: Axis.horizontal,
                      padding: const EdgeInsets.symmetric(horizontal: 16),
                      children: [
                        Padding(
                          padding: const EdgeInsets.only(right: 8),
                          child: _filterChip(
                            label: 'Zote',
                            selected: _selectedCategoryId == null,
                            onTap: () { setState(() { _selectedCategoryId = null; _reload(); }); },
                          ),
                        ),
                        ...snap.data!.map((cat) => Padding(
                          padding: const EdgeInsets.only(right: 8),
                          child: _filterChip(
                            label: cat.name,
                            selected: _selectedCategoryId == cat.id,
                            onTap: () {
                              setState(() {
                                _selectedCategoryId = _selectedCategoryId == cat.id ? null : cat.id;
                                _reload();
                              });
                            },
                          ),
                        )),
                      ],
                    ),
                  );
                },
              ),
            ),
            const SliverToBoxAdapter(child: SizedBox(height: 16)),
            // Masonry grid
            FutureBuilder<List<Destination>>(
              future: _destFuture,
              builder: (context, snap) {
                if (snap.connectionState == ConnectionState.waiting) {
                  return SliverPadding(
                    padding: const EdgeInsets.all(16),
                    sliver: SliverGrid(
                      gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                        crossAxisCount: 2, crossAxisSpacing: 10, mainAxisSpacing: 10, childAspectRatio: 0.7,
                      ),
                      delegate: SliverChildBuilderDelegate(
                        (_, __) => Shimmer.fromColors(
                          baseColor: AppColors.surface,
                          highlightColor: AppColors.surfaceLight,
                          child: Container(decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(20))),
                        ),
                        childCount: 6,
                      ),
                    ),
                  );
                }
                if (snap.hasError) {
                  return SliverToBoxAdapter(child: Padding(
                    padding: const EdgeInsets.all(24),
                    child: Text('Hitilafu: ${snap.error}', style: const TextStyle(color: AppColors.textSecondary)),
                  ));
                }
                final items = snap.data ?? [];
                if (items.isEmpty) {
                  return const SliverToBoxAdapter(child: Padding(
                    padding: EdgeInsets.all(80),
                    child: Center(child: Text('Hakuna vivutio.', style: TextStyle(color: AppColors.textTertiary))),
                  ));
                }

                // Masonry: split into 2 columns
                final left = <Destination>[];
                final right = <Destination>[];
                for (var i = 0; i < items.length; i++) {
                  if (i.isEven) { left.add(items[i]); } else { right.add(items[i]); }
                }

                return SliverPadding(
                  padding: const EdgeInsets.fromLTRB(16, 0, 16, 100),
                  sliver: SliverToBoxAdapter(
                    child: Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Expanded(child: Column(children: left.asMap().entries.map((e) => _card(e.value, e.key)).toList())),
                        const SizedBox(width: 10),
                        Expanded(child: Column(children: right.asMap().entries.map((e) => _card(e.value, e.key + 100)).toList())),
                      ],
                    ),
                  ),
                );
              },
            ),
          ],
        ),
      ),
    );
  }

  Widget _chip(BuildContext context, {required String label, required String route}) => Padding(
    padding: const EdgeInsets.only(right: 8),
    child: GestureDetector(
      onTap: () => context.push(route),
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
        decoration: BoxDecoration(
          color: AppColors.surface,
          borderRadius: BorderRadius.circular(20),
          border: Border.all(color: AppColors.surfaceLight),
        ),
        child: Text(label, style: const TextStyle(color: AppColors.textPrimary, fontSize: 12, fontWeight: FontWeight.w600)),
      ),
    ),
  );

  Widget _filterChip({required String label, required bool selected, required VoidCallback onTap}) => GestureDetector(
    onTap: onTap,
    child: AnimatedContainer(
      duration: const Duration(milliseconds: 200),
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
      decoration: BoxDecoration(
        gradient: selected ? AppColors.primaryGradient : null,
        color: selected ? null : AppColors.surface,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: selected ? Colors.transparent : AppColors.surfaceLight),
      ),
      child: Text(label, style: TextStyle(
        color: selected ? AppColors.bgDark : AppColors.textPrimary,
        fontSize: 12, fontWeight: FontWeight.w700,
      )),
    ),
  );

  Widget _card(Destination d, int index) {
    // Random height for masonry effect
    final heights = [200.0, 240.0, 180.0, 220.0, 250.0, 190.0];
    final height = heights[index % heights.length];
    final seeds = ['serengeti', 'zanzibar', 'maasai', 'kilimanjaro', 'bwindi', 'murchison', 'diani', 'kruger'];

    return Padding(
      padding: const EdgeInsets.only(bottom: 10),
      child: GestureDetector(
        onTap: () => context.push('/explore/destinations/${d.id}'),
        child: ClipRRect(
          borderRadius: BorderRadius.circular(20),
          child: SizedBox(
            height: height,
            child: Stack(
              fit: StackFit.expand,
              children: [
                CachedNetworkImage(
                  imageUrl: 'https://picsum.photos/seed/${seeds[index % seeds.length]}/400/500',
                  fit: BoxFit.cover,
                  placeholder: (_, __) => Container(color: AppColors.surface),
                  errorWidget: (_, __, ___) => Container(
                    color: AppColors.surface,
                    child: const Icon(Icons.landscape, color: AppColors.textTertiary, size: 40),
                  ),
                ),
                Container(
                  decoration: BoxDecoration(
                    gradient: LinearGradient(
                      begin: Alignment.topCenter, end: Alignment.bottomCenter,
                      colors: [Colors.transparent, AppColors.bgDark.withValues(alpha: 0.9)],
                      stops: const [0.4, 1.0],
                    ),
                  ),
                ),
                if (d.isFeatured)
                  Positioned(
                    top: 10, left: 10,
                    child: Container(
                      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                      decoration: BoxDecoration(
                        gradient: AppColors.accentGradient,
                        borderRadius: BorderRadius.circular(6),
                      ),
                      child: const Text('⭐ FEATURED',
                        style: TextStyle(color: AppColors.bgDark, fontSize: 9, fontWeight: FontWeight.w800)),
                    ),
                  ),
                Positioned(
                  left: 12, right: 12, bottom: 12,
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      if (d.categoryName != null)
                        Container(
                          padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
                          decoration: BoxDecoration(
                            color: AppColors.primary.withValues(alpha: 0.2),
                            borderRadius: BorderRadius.circular(4),
                          ),
                          child: Text(d.categoryName!, style: const TextStyle(
                            color: AppColors.primary, fontSize: 9, fontWeight: FontWeight.w700)),
                        ),
                      const SizedBox(height: 4),
                      Text(d.name, style: const TextStyle(
                        color: Colors.white, fontSize: 14, fontWeight: FontWeight.w800,
                        height: 1.2), maxLines: 2, overflow: TextOverflow.ellipsis),
                      const SizedBox(height: 2),
                      Row(
                        children: [
                          const Icon(Icons.place, size: 10, color: Colors.white70),
                          const SizedBox(width: 2),
                          Expanded(child: Text(d.countryName,
                            style: const TextStyle(color: Colors.white70, fontSize: 10),
                            overflow: TextOverflow.ellipsis)),
                        ],
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ),
      ).animate().fadeIn(delay: (index * 60).ms, duration: 400.ms).slideY(begin: 0.15, end: 0),
    );
  }
}
