import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import '../../../core/theme/app_colors.dart';
import '../data/tourism_models.dart';
import '../data/tourism_repository.dart';

class FeaturedDestinationsSection extends StatefulWidget {
  final String countryIsoCode;
  const FeaturedDestinationsSection({
    super.key,
    required this.countryIsoCode,
  });

  @override
  State<FeaturedDestinationsSection> createState() =>
      _FeaturedDestinationsSectionState();
}

class _FeaturedDestinationsSectionState
    extends State<FeaturedDestinationsSection> {
  final _repo = TourismRepository();
  late Future<List<Destination>> _future;

  @override
  void initState() {
    super.initState();
    _future = _load();
  }

  @override
  void didUpdateWidget(covariant FeaturedDestinationsSection oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.countryIsoCode != widget.countryIsoCode) {
      setState(() => _future = _load());
    }
  }

  Future<List<Destination>> _load() {
    return _repo.listDestinationsByCountry(
      countryIsoCode: widget.countryIsoCode,
      limit: 8,
    );
  }

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            const Icon(Icons.star, size: 20, color: AppColors.gold),
            const SizedBox(width: 8),
            const Text(
              'Featured Destinations',
              style: TextStyle(
                fontSize: 16,
                fontWeight: FontWeight.w900,
                color: AppColors.ink,
              ),
            ),
            const Spacer(),
            TextButton(
              onPressed: () => context.push('/explore'),
              child: const Text(
                'View All →',
                style: TextStyle(
                  fontSize: 12,
                  color: AppColors.green,
                  fontWeight: FontWeight.w900,
                ),
              ),
            ),
          ],
        ),
        const SizedBox(height: 12),
        SizedBox(
          height: 220,
          child: FutureBuilder<List<Destination>>(
            future: _future,
            builder: (context, snap) {
              if (snap.connectionState == ConnectionState.waiting) {
                return const Center(
                  child: SizedBox(
                    width: 24,
                    height: 24,
                    child: CircularProgressIndicator(strokeWidth: 2),
                  ),
                );
              }
              if (snap.hasError) {
                return _emptyCard(
                    'Could not load destinations', Icons.cloud_off);
              }
              final items = snap.data ?? const <Destination>[];
              if (items.isEmpty) {
                return _emptyCard(
                    'No destinations for this country yet.', Icons.landscape);
              }
              return ListView.separated(
                scrollDirection: Axis.horizontal,
                itemCount: items.length,
                separatorBuilder: (_, __) => const SizedBox(width: 12),
                itemBuilder: (_, i) {
                  final d = items[i];
                  return _destinationCard(d);
                },
              );
            },
          ),
        ),
      ],
    );
  }

  Widget _destinationCard(Destination d) {
    return GestureDetector(
      onTap: () => context.push('/explore/destinations/${d.id}'),
      child: Container(
        width: 200,
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(16),
          boxShadow: [
            BoxShadow(
              color: AppColors.navy.withValues(alpha: 0.1),
              blurRadius: 12,
              offset: const Offset(0, 4),
            ),
          ],
        ),
        child: ClipRRect(
          borderRadius: BorderRadius.circular(16),
          child: Stack(
            fit: StackFit.expand,
            children: [
              (d.coverUrl?.isNotEmpty == true)
                  ? Image.network(
                      d.coverUrl!,
                      fit: BoxFit.cover,
                      errorBuilder: (_, __, ___) => Container(
                        color: AppColors.pastelBlue,
                        child: const Icon(Icons.landscape,
                            color: AppColors.navy, size: 48),
                      ),
                    )
                  : Container(
                      color: AppColors.pastelBlue,
                      child: const Icon(Icons.landscape,
                          color: AppColors.navy, size: 48),
                    ),
              Container(
                decoration: BoxDecoration(
                  gradient: LinearGradient(
                    begin: Alignment.topCenter,
                    end: Alignment.bottomCenter,
                    colors: [
                      Colors.transparent,
                      AppColors.navy.withValues(alpha: 0.85),
                    ],
                  ),
                ),
              ),
              Positioned(
                left: 12,
                right: 12,
                bottom: 12,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    if (d.categoryName != null)
                      Container(
                        padding: const EdgeInsets.symmetric(
                            horizontal: 8, vertical: 3),
                        decoration: BoxDecoration(
                          color: AppColors.gold,
                          borderRadius: BorderRadius.circular(6),
                        ),
                        child: Text(
                          d.categoryName!,
                          style: const TextStyle(
                            fontSize: 9,
                            fontWeight: FontWeight.w900,
                            color: AppColors.navy,
                          ),
                        ),
                      ),
                    const SizedBox(height: 6),
                    Text(
                      d.name,
                      style: const TextStyle(
                        fontSize: 14,
                        fontWeight: FontWeight.w900,
                        color: Colors.white,
                      ),
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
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

  Widget _emptyCard(String message, IconData icon) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: AppColors.border),
      ),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(icon, size: 32, color: AppColors.textTertiary),
          const SizedBox(height: 8),
          Text(
            message,
            textAlign: TextAlign.center,
            style: const TextStyle(
              fontSize: 12,
              color: AppColors.textTertiary,
            ),
          ),
        ],
      ),
    );
  }
}