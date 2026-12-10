import 'package:flutter/material.dart';
import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter_animate/flutter_animate.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/constants/images.dart';
import '../data/tourism_models.dart';
import '../data/tourism_repository.dart';

class DestinationDetailsScreen extends StatefulWidget {
  final String destinationId;
  const DestinationDetailsScreen({super.key, required this.destinationId});
  @override
  State<DestinationDetailsScreen> createState() => _S();
}

class _S extends State<DestinationDetailsScreen> {
  late Future<Destination> _future;
  bool _isFavorite = false;

  @override
  void initState() {
    super.initState();
    _future = TourismRepository().getDestination(widget.destinationId);
    _loadFavorite();
  }

  Future<void> _loadFavorite() async {
    try {
      final favs = await TourismRepository().getFavorites();
      if (mounted) {
        setState(() => _isFavorite = favs.any((d) => d.id == widget.destinationId));
      }
    } catch (_) {}
  }

  Future<void> _toggleFavorite() async {
    final repo = TourismRepository();
    if (_isFavorite) {
      await repo.removeFavorite(widget.destinationId);
    } else {
      await repo.addFavorite(widget.destinationId);
    }
    if (mounted) setState(() => _isFavorite = !_isFavorite);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.bgDark,
      body: FutureBuilder<Destination>(
        future: _future,
        builder: (context, snap) {
          if (snap.connectionState == ConnectionState.waiting) {
            return const Center(child: CircularProgressIndicator(color: AppColors.primary));
          }
          if (snap.hasError) {
            return Scaffold(
              appBar: AppBar(title: const Text('Destination')),
              body: Center(child: Padding(
                padding: const EdgeInsets.all(24),
                child: Text('Hitilafu: ${snap.error}',
                  style: const TextStyle(color: AppColors.textSecondary), textAlign: TextAlign.center),
              )),
            );
          }
          final d = snap.data!;
          final imageUrl = d.coverUrl ?? _fallbackImage(d.name);

          return CustomScrollView(
            slivers: [
              // HERO SLIVER
              SliverAppBar(
                expandedHeight: 420,
                pinned: true,
                backgroundColor: AppColors.bgDark,
                leading: Padding(
                  padding: const EdgeInsets.all(8),
                  child: Container(
                    decoration: BoxDecoration(
                      color: Colors.black.withValues(alpha: 0.4),
                      shape: BoxShape.circle,
                    ),
                    child: IconButton(
                      icon: const Icon(Icons.arrow_back, color: Colors.white),
                      onPressed: () => Navigator.of(context).pop(),
                    ),
                  ),
                ),
                actions: [
                  Padding(
                    padding: const EdgeInsets.all(8),
                    child: Container(
                      decoration: BoxDecoration(
                        color: Colors.black.withValues(alpha: 0.4),
                        shape: BoxShape.circle,
                      ),
                      child: IconButton(
                        icon: Icon(
                          _isFavorite ? Icons.favorite : Icons.favorite_border,
                          color: _isFavorite ? AppColors.error : Colors.white,
                        ),
                        onPressed: _toggleFavorite,
                      ),
                    ),
                  ),
                  Padding(
                    padding: const EdgeInsets.only(right: 8, top: 8, bottom: 8),
                    child: Container(
                      decoration: BoxDecoration(
                        color: Colors.black.withValues(alpha: 0.4),
                        shape: BoxShape.circle,
                      ),
                      child: IconButton(
                        icon: const Icon(Icons.share, color: Colors.white),
                        onPressed: () {},
                      ),
                    ),
                  ),
                ],
                flexibleSpace: FlexibleSpaceBar(
                  background: Stack(
                    fit: StackFit.expand,
                    children: [
                      CachedNetworkImage(
                        imageUrl: imageUrl,
                        fit: BoxFit.cover,
                        placeholder: (_, __) => Container(color: AppColors.surface),
                        errorWidget: (_, __, ___) => Container(color: AppColors.surface),
                      ),
                      Container(
                        decoration: BoxDecoration(
                          gradient: LinearGradient(
                            begin: Alignment.topCenter,
                            end: Alignment.bottomCenter,
                            colors: [
                              Colors.transparent,
                              AppColors.bgDark.withValues(alpha: 0.5),
                              AppColors.bgDark,
                            ],
                            stops: const [0.0, 0.6, 1.0],
                          ),
                        ),
                      ),
                      Positioned(
                        left: 20, right: 20, bottom: 24,
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            if (d.isFeatured)
                              Container(
                                padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
                                decoration: BoxDecoration(
                                  gradient: AppColors.accentGradient,
                                  borderRadius: BorderRadius.circular(6),
                                ),
                                child: const Text('⭐ FEATURED',
                                  style: TextStyle(
                                    color: AppColors.bgDark,
                                    fontSize: 9,
                                    fontWeight: FontWeight.w900,
                                    letterSpacing: 1,
                                  ),
                                ),
                              ),
                            if (d.isFeatured) const SizedBox(height: 8),
                            Text(
                              d.name,
                              style: const TextStyle(
                                color: Colors.white,
                                fontSize: 32,
                                fontWeight: FontWeight.w900,
                                height: 1.1,
                                letterSpacing: -0.5,
                              ),
                            ),
                            const SizedBox(height: 8),
                            Row(
                              children: [
                                const Icon(Icons.place, size: 14, color: Colors.white70),
                                const SizedBox(width: 4),
                                Text(
                                  d.countryName,
                                  style: const TextStyle(
                                    color: Colors.white70,
                                    fontSize: 13,
                                    fontWeight: FontWeight.w600,
                                  ),
                                ),
                                if (d.categoryName != null) ...[
                                  const SizedBox(width: 12),
                                  Container(
                                    padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                                    decoration: BoxDecoration(
                                      color: AppColors.primary.withValues(alpha: 0.3),
                                      borderRadius: BorderRadius.circular(6),
                                    ),
                                    child: Text(
                                      d.categoryName!,
                                      style: const TextStyle(
                                        color: AppColors.primary,
                                        fontSize: 10,
                                        fontWeight: FontWeight.w700,
                                      ),
                                    ),
                                  ),
                                ],
                              ],
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),
              ),

              // ACTION BUTTONS
              SliverToBoxAdapter(
                child: Padding(
                  padding: const EdgeInsets.all(20),
                  child: Row(
                    children: [
                      Expanded(
                        child: _actionButton(
                          icon: Icons.directions,
                          label: 'Njia',
                          onTap: () {
                            if (d.latitude != null && d.longitude != null) {
                              ScaffoldMessenger.of(context).showSnackBar(
                                SnackBar(
                                  content: Text('Ramani: ${d.latitude}, ${d.longitude}'),
                                ),
                              );
                            }
                          },
                        ),
                      ),
                      const SizedBox(width: 10),
                      Expanded(
                        child: _actionButton(
                          icon: Icons.phone,
                          label: 'Wasiliana',
                          onTap: () {},
                        ),
                      ),
                      const SizedBox(width: 10),
                      Expanded(
                        child: _actionButton(
                          icon: Icons.share_outlined,
                          label: 'Shiriki',
                          onTap: () {},
                        ),
                      ),
                    ],
                  ),
                ),
              ),

              // CONTENT
              SliverToBoxAdapter(
                child: Padding(
                  padding: const EdgeInsets.fromLTRB(20, 0, 20, 100),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      // About
                      if (d.description != null && d.description!.isNotEmpty) ...[
                        Row(
                          children: [
                            Container(
                              width: 4, height: 18,
                              decoration: BoxDecoration(
                                gradient: AppColors.primaryGradient,
                                borderRadius: BorderRadius.circular(2),
                              ),
                            ),
                            const SizedBox(width: 10),
                            const Text('KUHUSU',
                              style: TextStyle(
                                color: Colors.white,
                                fontSize: 12,
                                fontWeight: FontWeight.w900,
                                letterSpacing: 1.5,
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 12),
                        Text(
                          d.description!,
                          style: TextStyle(
                            color: Colors.white.withValues(alpha: 0.85),
                            fontSize: 15,
                            height: 1.6,
                          ),
                        ),
                        const SizedBox(height: 28),
                      ],

                      // Info Cards
                      Row(
                        children: [
                          Expanded(child: _infoCard(
                            icon: Icons.category,
                            label: 'Aina',
                            value: d.categoryName ?? 'Haipo',
                          )),
                          const SizedBox(width: 12),
                          Expanded(child: _infoCard(
                            icon: Icons.public,
                            label: 'Nchi',
                            value: d.countryName,
                          )),
                        ],
                      ),
                      const SizedBox(height: 12),
                      if (d.latitude != null && d.longitude != null)
                        _infoCard(
                          icon: Icons.location_on,
                          label: 'Mahali',
                          value: '${d.latitude!.toStringAsFixed(3)}, ${d.longitude!.toStringAsFixed(3)}',
                        ),
                      const SizedBox(height: 28),

                      // Gallery placeholder
                      Row(
                        children: [
                          Container(
                            width: 4, height: 18,
                            decoration: BoxDecoration(
                              gradient: AppColors.accentGradient,
                              borderRadius: BorderRadius.circular(2),
                            ),
                          ),
                          const SizedBox(width: 10),
                          const Text('GALLERY',
                            style: TextStyle(
                              color: Colors.white,
                              fontSize: 12,
                              fontWeight: FontWeight.w900,
                              letterSpacing: 1.5,
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 12),
                      SizedBox(
                        height: 140,
                        child: ListView.separated(
                          scrollDirection: Axis.horizontal,
                          itemCount: 5,
                          separatorBuilder: (_, __) => const SizedBox(width: 10),
                          itemBuilder: (_, i) => ClipRRect(
                            borderRadius: BorderRadius.circular(16),
                            child: CachedNetworkImage(
                              imageUrl: 'https://picsum.photos/seed/${d.name.hashCode}_$i/300/300',
                              width: 140,
                              height: 140,
                              fit: BoxFit.cover,
                              placeholder: (_, __) => Container(color: AppColors.surface, width: 140),
                              errorWidget: (_, __, ___) => Container(color: AppColors.surface, width: 140),
                            ),
                          ),
                        ),
                      ).animate().fadeIn(duration: 500.ms),
                    ],
                  ),
                ),
              ),
            ],
          );
        },
      ),
    );
  }

  String _fallbackImage(String name) {
    final n = name.toLowerCase();
    if (n.contains('serengeti')) return AppImages.serengeti;
    if (n.contains('zanzibar')) return AppImages.zanzibar;
    if (n.contains('kilimanjaro')) return AppImages.kilimanjaro;
    if (n.contains('nairobi')) return AppImages.nairobi;
    return AppImages.serengeti;
  }

  Widget _actionButton({required IconData icon, required String label, required VoidCallback onTap}) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.symmetric(vertical: 14),
        decoration: BoxDecoration(
          color: AppColors.surface,
          borderRadius: BorderRadius.circular(16),
          border: Border.all(color: AppColors.surfaceLight),
        ),
        child: Column(
          children: [
            Icon(icon, color: AppColors.primary, size: 22),
            const SizedBox(height: 4),
            Text(
              label,
              style: const TextStyle(
                color: Colors.white,
                fontSize: 11,
                fontWeight: FontWeight.w600,
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _infoCard({required IconData icon, required String label, required String value}) {
    return Container(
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
            decoration: BoxDecoration(
              color: AppColors.primary.withValues(alpha: 0.15),
              borderRadius: BorderRadius.circular(10),
            ),
            child: Icon(icon, color: AppColors.primary, size: 18),
          ),
          const SizedBox(width: 10),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(label,
                  style: const TextStyle(color: AppColors.textTertiary, fontSize: 10, fontWeight: FontWeight.w600)),
                Text(value,
                  style: const TextStyle(color: Colors.white, fontSize: 12, fontWeight: FontWeight.w700),
                  overflow: TextOverflow.ellipsis),
              ],
            ),
          ),
        ],
      ),
    );
  }
}