import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:shimmer/shimmer.dart';
import 'package:phosphoricons_flutter/phosphoricons_flutter.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/constants/images.dart';
import '../../../core/api/api_client.dart';
import '../../authentication/data/auth_repository.dart';

class HomeFeedScreen extends StatefulWidget {
  const HomeFeedScreen({super.key});
  @override
  State<HomeFeedScreen> createState() => _S();
}

class _S extends State<HomeFeedScreen> {
  List<dynamic> _liveMatches = [];
  List<dynamic> _destinations = [];
  bool _loading = true;

  @override
  void initState() { super.initState(); _load(); }

  Future<void> _load() async {
    try {
      final dio = ApiClient.instance.dio;
      final results = await Future.wait([
        dio.get('/football/matches', queryParameters: {'status': 'LIVE'}).catchError((_) => dio.get('/football/matches')),
        dio.get('/destinations'),
      ]);
      setState(() {
        _liveMatches = (results[0].data['data'] as List?) ?? [];
        _destinations = (results[1].data['data'] as List?) ?? [];
        _loading = false;
      });
    } catch (_) {
      setState(() => _loading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    if (_loading) return _buildSkeleton();

    return RefreshIndicator(
      onRefresh: _load,
      color: AppColors.primary,
      backgroundColor: Colors.white,
      child: SingleChildScrollView(
        physics: const AlwaysScrollableScrollPhysics(),
        child: Column(
          children: [
            // 1. HEADER (above hero)
            _buildTopBar(),
            // 2. HERO CARD
            _buildHero(),
            // 3. PAGE BACKGROUND with soft gradient
            Container(
              decoration: const BoxDecoration(
                gradient: AppColors.softBgGradient,
              ),
              child: Column(
                children: [
                  const SizedBox(height: 24),
                  if (_liveMatches.isNotEmpty) _buildLiveSection(),
                  _buildQuickActions(),
                  _buildForYou(),
                  _buildUpcoming(),
                  _buildCommunity(),
                  const SizedBox(height: 120),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildSkeleton() => ListView(
    padding: const EdgeInsets.all(20),
    children: [
      Shimmer.fromColors(
        baseColor: Colors.white,
        highlightColor: AppColors.bgLight2,
        child: Column(
          children: [
            Container(height: 70, decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(24))),
            const SizedBox(height: 20),
            Container(height: 320, decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(32))),
            const SizedBox(height: 20),
            Container(height: 160, decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(28))),
          ],
        ),
      ),
    ],
  );

  Widget _buildTopBar() {
    return Container(
      color: AppColors.bgLight,
      padding: const EdgeInsets.fromLTRB(20, 12, 20, 12),
      child: Row(
        children: [
          Container(
            width: 52, height: 52,
            decoration: BoxDecoration(
              gradient: AppColors.heroGradient,
              borderRadius: BorderRadius.circular(18),
              boxShadow: AppColors.softShadow(color: AppColors.primary),
            ),
            child: const Icon(Icons.sports_soccer, color: Colors.white, size: 28),
          ),
          const SizedBox(width: 14),
          const Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text('Karibu,',
                  style: TextStyle(
                    color: AppColors.textSecondary,
                    fontSize: 13,
                    fontWeight: FontWeight.w600,
                  )),
                Text('AFCON PAMOJA',
                  style: TextStyle(
                    color: AppColors.textPrimary,
                    fontSize: 22,
                    fontWeight: FontWeight.w900,
                    letterSpacing: -1,
                  )),
              ],
            ),
          ),
          _circleBtn(PhosphorIconsFill.bell, AppColors.primary, () {}),
          const SizedBox(width: 10),
          _circleBtn(PhosphorIconsFill.signOut, AppColors.secondary, () async {
            await AuthRepository().logout();
            if (mounted) context.go('/login');
          }),
        ],
      ),
    );
  }

  Widget _circleBtn(IconData icon, Color color, VoidCallback onTap) => Material(
    color: Colors.transparent,
    child: InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(16),
      child: Container(
        width: 52, height: 52,
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(16),
          boxShadow: AppColors.cardShadow,
        ),
        alignment: Alignment.center,
        child: Icon(icon, color: color, size: 26),
      ),
    ),
  );

  Widget _buildHero() {
    return Container(
      color: AppColors.bgLight,
      padding: const EdgeInsets.fromLTRB(20, 0, 20, 20),
      child: ClipRRect(
        borderRadius: BorderRadius.circular(32),
        child: Container(
          height: 320,
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(32),
            boxShadow: AppColors.heroShadow,
          ),
          child: Stack(
            fit: StackFit.expand,
            children: [
              // Image
              CachedNetworkImage(
                imageUrl: AppImages.stadium,
                fit: BoxFit.cover,
                placeholder: (_, __) => Container(color: AppColors.bgLight2),
                errorWidget: (_, __, ___) => Container(
                  decoration: const BoxDecoration(gradient: AppColors.heroGradient),
                ),
              ),
              // Gradient overlay
              Container(
                decoration: BoxDecoration(
                  gradient: LinearGradient(
                    begin: Alignment.topCenter,
                    end: Alignment.bottomCenter,
                    colors: [
                      AppColors.primaryDark.withValues(alpha: 0.3),
                      AppColors.primaryDark.withValues(alpha: 0.75),
                      AppColors.primaryDark,
                    ],
                    stops: const [0.0, 0.65, 1.0],
                  ),
                ),
              ),
              // Vibrant badge juu
              Positioned(
                top: 20, left: 20,
                child: Container(
                  padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                  decoration: BoxDecoration(
                    gradient: AppColors.sunsetGradient,
                    borderRadius: BorderRadius.circular(24),
                    boxShadow: AppColors.boldGlow(AppColors.accent),
                  ),
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      const Icon(PhosphorIconsFill.crown, color: Colors.white, size: 16),
                      const SizedBox(width: 6),
                      const Text('AFCON 2027',
                        style: TextStyle(
                          color: Colors.white,
                          fontSize: 13,
                          fontWeight: FontWeight.w900,
                          letterSpacing: 1.2,
                        )),
                    ],
                  ),
                ),
              ),
              // Content chini
              Positioned(
                left: 24, right: 24, bottom: 24,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Text('One Africa.',
                      style: TextStyle(
                        color: Colors.white,
                        fontSize: 48,
                        fontWeight: FontWeight.w900,
                        height: 0.95,
                        letterSpacing: -2.5,
                      ),
                    ),
                    const Text('Three Nations.',
                      style: TextStyle(
                        color: Colors.white,
                        fontSize: 48,
                        fontWeight: FontWeight.w900,
                        height: 0.95,
                        letterSpacing: -2.5,
                      ),
                    ),
                    const SizedBox(height: 14),
                    Container(
                      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
                      decoration: BoxDecoration(
                        color: Colors.white.withValues(alpha: 0.2),
                        borderRadius: BorderRadius.circular(20),
                      ),
                      child: const Text('Tanzania Â· Kenya Â· Uganda',
                        style: TextStyle(
                          color: Colors.white,
                          fontSize: 15,
                          fontWeight: FontWeight.w800,
                        )),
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

  Widget _buildLiveSection() {
    return Padding(
      padding: const EdgeInsets.fromLTRB(20, 0, 20, 28),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                width: 12, height: 12,
                decoration: BoxDecoration(
                  color: AppColors.live,
                  shape: BoxShape.circle,
                  boxShadow: AppColors.boldGlow(AppColors.live),
                ),
              ).animate(onPlay: (c) => c.repeat(reverse: true))
               .scaleXY(begin: 1, end: 1.3, duration: 800.ms),
              const SizedBox(width: 10),
              const Text('LIVE NOW',
                style: TextStyle(
                  color: AppColors.live,
                  fontSize: 16,
                  fontWeight: FontWeight.w900,
                  letterSpacing: 2.5,
                )),
            ],
          ),
          const SizedBox(height: 16),
          SizedBox(
            height: 190,
            child: ListView.separated(
              scrollDirection: Axis.horizontal,
              itemCount: _liveMatches.length,
              separatorBuilder: (_, __) => const SizedBox(width: 16),
              itemBuilder: (_, i) {
                final m = _liveMatches[i];
                return Container(
                  width: 340,
                  padding: const EdgeInsets.all(22),
                  decoration: BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.circular(28),
                    border: Border.all(color: AppColors.live.withValues(alpha: 0.3), width: 2),
                    boxShadow: AppColors.softShadow(color: AppColors.live),
                  ),
                  child: Column(
                    children: [
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Container(
                            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                            decoration: BoxDecoration(
                              color: AppColors.live.withValues(alpha: 0.15),
                              borderRadius: BorderRadius.circular(10),
                            ),
                            child: Row(
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                const Icon(PhosphorIconsFill.broadcast, color: AppColors.live, size: 14),
                                const SizedBox(width: 4),
                                Text(m['status'] ?? 'LIVE',
                                  style: const TextStyle(
                                    color: AppColors.live,
                                    fontSize: 12,
                                    fontWeight: FontWeight.w900,
                                    letterSpacing: 1,
                                  )),
                              ],
                            ),
                          ),
                          Text(m['round'] ?? '',
                            style: const TextStyle(
                              color: AppColors.textTertiary,
                              fontSize: 12,
                              fontWeight: FontWeight.w600,
                            )),
                        ],
                      ),
                      const Spacer(),
                      Row(
                        children: [
                          Expanded(
                            child: Column(
                              children: [
                                Container(
                                  width: 56, height: 56,
                                  decoration: BoxDecoration(
                                    gradient: AppColors.primaryGradient,
                                    borderRadius: BorderRadius.circular(18),
                                    boxShadow: AppColors.softShadow(color: AppColors.primary),
                                  ),
                                  child: Center(
                                    child: Text(
                                      (m['homeTeam']?['code'] ?? '?').toString(),
                                      style: const TextStyle(
                                        color: Colors.white,
                                        fontSize: 16,
                                        fontWeight: FontWeight.w900,
                                      ),
                                    ),
                                  ),
                                ),
                                const SizedBox(height: 10),
                                Text(m['homeTeam']?['name'] ?? 'Home',
                                  textAlign: TextAlign.center,
                                  style: const TextStyle(
                                    color: AppColors.textPrimary,
                                    fontSize: 14,
                                    fontWeight: FontWeight.w800,
                                  ),
                                  maxLines: 1,
                                  overflow: TextOverflow.ellipsis),
                              ],
                            ),
                          ),
                          Container(
                            padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 14),
                            decoration: BoxDecoration(
                              gradient: AppColors.primaryGradient,
                              borderRadius: BorderRadius.circular(18),
                              boxShadow: AppColors.boldGlow(AppColors.primary),
                            ),
                            child: Text(
                              '${m['score']?['homeScore'] ?? 0} - ${m['score']?['awayScore'] ?? 0}',
                              style: const TextStyle(
                                color: Colors.white,
                                fontSize: 30,
                                fontWeight: FontWeight.w900,
                                letterSpacing: -1.5,
                              ),
                            ),
                          ),
                          Expanded(
                            child: Column(
                              children: [
                                Container(
                                  width: 56, height: 56,
                                  decoration: BoxDecoration(
                                    gradient: AppColors.coralGradient,
                                    borderRadius: BorderRadius.circular(18),
                                    boxShadow: AppColors.softShadow(color: AppColors.secondary),
                                  ),
                                  child: Center(
                                    child: Text(
                                      (m['awayTeam']?['code'] ?? '?').toString(),
                                      style: const TextStyle(
                                        color: Colors.white,
                                        fontSize: 16,
                                        fontWeight: FontWeight.w900,
                                      ),
                                    ),
                                  ),
                                ),
                                const SizedBox(height: 10),
                                Text(m['awayTeam']?['name'] ?? 'Away',
                                  textAlign: TextAlign.center,
                                  style: const TextStyle(
                                    color: AppColors.textPrimary,
                                    fontSize: 14,
                                    fontWeight: FontWeight.w800,
                                  ),
                                  maxLines: 1,
                                  overflow: TextOverflow.ellipsis),
                              ],
                            ),
                          ),
                        ],
                      ),
                      const Spacer(),
                    ],
                  ),
                );
              },
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildQuickActions() {
    final actions = [
      {'icon': PhosphorIconsFill.soccerBall, 'label': 'Football', 'route': '/football', 'gradient': AppColors.blueGradient},
      {'icon': PhosphorIconsFill.bed, 'label': 'Stay', 'route': '/accommodations', 'gradient': AppColors.sunsetGradient},
      {'icon': PhosphorIconsFill.shoppingBag, 'label': 'Shop', 'route': '/marketplace', 'gradient': AppColors.coralGradient},
      {'icon': PhosphorIconsFill.car, 'label': 'Rides', 'route': '/transport', 'gradient': AppColors.tealGradient},
      {'icon': PhosphorIconsFill.confetti, 'label': 'Events', 'route': '/events', 'gradient': AppColors.violetGradient},
    ];
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 20),
      child: SizedBox(
        height: 130,
        child: ListView.separated(
          scrollDirection: Axis.horizontal,
          itemCount: actions.length,
          separatorBuilder: (_, __) => const SizedBox(width: 16),
          itemBuilder: (_, i) {
            final a = actions[i];
            final g = a['gradient'] as LinearGradient;
            return GestureDetector(
              onTap: () => context.push(a['route'] as String),
              child: Column(
                children: [
                  Container(
                    width: 88, height: 88,
                    decoration: BoxDecoration(
                      gradient: g,
                      borderRadius: BorderRadius.circular(26),
                      boxShadow: AppColors.softShadow(color: g.colors.first),
                    ),
                    child: Icon(a['icon'] as IconData, color: Colors.white, size: 40),
                  ),
                  const SizedBox(height: 12),
                  Text(a['label'] as String,
                    style: const TextStyle(
                      color: AppColors.textPrimary,
                      fontSize: 15,
                      fontWeight: FontWeight.w900,
                      letterSpacing: -0.3,
                    )),
                ],
              ),
            );
          },
        ),
      ),
    );
  }

  Widget _sectionHeader(String title, {String? action, VoidCallback? onAction}) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(20, 32, 20, 16),
      child: Row(
        children: [
          Container(
            width: 6, height: 24,
            decoration: BoxDecoration(
              gradient: AppColors.heroGradient,
              borderRadius: BorderRadius.circular(3),
            ),
          ),
          const SizedBox(width: 12),
          Text(title,
            style: const TextStyle(
              color: AppColors.textPrimary,
              fontSize: 22,
              fontWeight: FontWeight.w900,
              letterSpacing: -0.8,
            )),
          const Spacer(),
          if (action != null)
            GestureDetector(
              onTap: onAction,
              child: Row(
                children: [
                  Text(action,
                    style: const TextStyle(
                      color: AppColors.primary,
                      fontSize: 14,
                      fontWeight: FontWeight.w800,
                    )),
                  const SizedBox(width: 4),
                  const Icon(PhosphorIconsFill.caretRight, color: AppColors.primary, size: 14),
                ],
              ),
            ),
        ],
      ),
    );
  }

  Widget _buildForYou() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        _sectionHeader('For You', action: 'Zote', onAction: () => context.push('/explore')),
        SizedBox(
          height: 300,
          child: ListView.separated(
            scrollDirection: Axis.horizontal,
            padding: const EdgeInsets.symmetric(horizontal: 20),
            itemCount: _destinations.length,
            separatorBuilder: (_, __) => const SizedBox(width: 18),
            itemBuilder: (_, i) {
              final d = _destinations[i];
              final seeds = ['serengeti', 'zanzibar', 'maasai', 'kilimanjaro', 'bwindi'];
              return GestureDetector(
                onTap: () => context.push('/explore/destinations/${d['id']}'),
                child: Container(
                  width: 220,
                  decoration: BoxDecoration(
                    borderRadius: BorderRadius.circular(30),
                    boxShadow: AppColors.cardShadow,
                  ),
                  child: ClipRRect(
                    borderRadius: BorderRadius.circular(30),
                    child: Stack(
                      fit: StackFit.expand,
                      children: [
                        CachedNetworkImage(
                          imageUrl: 'https://picsum.photos/seed/${seeds[i % seeds.length]}/500/700',
                          fit: BoxFit.cover,
                          placeholder: (_, __) => Container(color: AppColors.bgLight2),
                          errorWidget: (_, __, ___) => Container(
                            color: AppColors.bgLight2,
                            child: const Icon(Icons.landscape, color: AppColors.textTertiary, size: 52),
                          ),
                        ),
                        Container(
                          decoration: BoxDecoration(
                            gradient: LinearGradient(
                              begin: Alignment.topCenter, end: Alignment.bottomCenter,
                              colors: [
                                Colors.transparent,
                                AppColors.textPrimary.withValues(alpha: 0.5),
                                AppColors.textPrimary.withValues(alpha: 0.95),
                              ],
                              stops: const [0.3, 0.6, 1.0],
                            ),
                          ),
                        ),
                        // Heart button
                        Positioned(
                          top: 14, right: 14,
                          child: Container(
                            width: 40, height: 40,
                            decoration: BoxDecoration(
                              color: Colors.white.withValues(alpha: 0.95),
                              shape: BoxShape.circle,
                              boxShadow: AppColors.cardShadow,
                            ),
                            child: const Icon(PhosphorIconsFill.heart, color: AppColors.secondary, size: 20),
                          ),
                        ),
                        Positioned(
                          left: 18, right: 18, bottom: 18,
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Container(
                                padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
                                decoration: BoxDecoration(
                                  gradient: AppColors.sunsetGradient,
                                  borderRadius: BorderRadius.circular(10),
                                ),
                                child: Text(d['categoryName'] ?? 'Safari',
                                  style: const TextStyle(
                                    color: Colors.white,
                                    fontSize: 11,
                                    fontWeight: FontWeight.w900,
                                    letterSpacing: 0.8,
                                  )),
                              ),
                              const SizedBox(height: 10),
                              Text(d['name'] ?? '',
                                style: const TextStyle(
                                  color: Colors.white,
                                  fontSize: 22,
                                  fontWeight: FontWeight.w900,
                                  height: 1.1,
                                  letterSpacing: -0.8,
                                ),
                                maxLines: 2,
                                overflow: TextOverflow.ellipsis),
                              const SizedBox(height: 6),
                              Row(
                                children: [
                                  const Icon(PhosphorIconsFill.mapPin, size: 14, color: Colors.white70),
                                  const SizedBox(width: 4),
                                  Text(d['countryName'] ?? '',
                                    style: const TextStyle(
                                      color: Colors.white70,
                                      fontSize: 13,
                                      fontWeight: FontWeight.w600,
                                    )),
                                ],
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ).animate().fadeIn(delay: (i * 60).ms).slideX(begin: 0.1);
            },
          ),
        ),
      ],
    );
  }

  Widget _buildUpcoming() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        _sectionHeader('Upcoming', action: 'Ratiba', onAction: () => context.push('/football/fixtures')),
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 20),
          child: GestureDetector(
            onTap: () => context.push('/football/fixtures'),
            child: Container(
              padding: const EdgeInsets.all(24),
              decoration: BoxDecoration(
                gradient: AppColors.violetGradient,
                borderRadius: BorderRadius.circular(28),
                boxShadow: AppColors.softShadow(color: AppColors.violet),
              ),
              child: Row(
                children: [
                  Container(
                    width: 64, height: 64,
                    decoration: BoxDecoration(
                      color: Colors.white.withValues(alpha: 0.25),
                      borderRadius: BorderRadius.circular(20),
                    ),
                    child: const Icon(PhosphorIconsFill.calendarDots, color: Colors.white, size: 32),
                  ),
                  const SizedBox(width: 18),
                  const Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text('Ratiba ya mechi zote',
                          style: TextStyle(
                            color: Colors.white,
                            fontSize: 19,
                            fontWeight: FontWeight.w900,
                            letterSpacing: -0.5,
                          )),
                        SizedBox(height: 4),
                        Text('Bonyeza kuona',
                          style: TextStyle(
                            color: Colors.white70,
                            fontSize: 14,
                            fontWeight: FontWeight.w600,
                          )),
                      ],
                    ),
                  ),
                  const Icon(PhosphorIconsFill.arrowRight, color: Colors.white, size: 28),
                ],
              ),
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildCommunity() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        _sectionHeader('Fans Are Saying', action: 'Ungana', onAction: () => context.push('/community')),
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 20),
          child: GestureDetector(
            onTap: () => context.push('/community'),
            child: Container(
              padding: const EdgeInsets.all(24),
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(28),
                boxShadow: AppColors.cardShadow,
              ),
              child: Row(
                children: [
                  Container(
                    width: 68, height: 68,
                    decoration: BoxDecoration(
                      gradient: AppColors.coralGradient,
                      shape: BoxShape.circle,
                      boxShadow: AppColors.softShadow(color: AppColors.secondary),
                    ),
                    child: const Center(
                      child: Text('A',
                        style: TextStyle(
                          color: Colors.white,
                          fontSize: 28,
                          fontWeight: FontWeight.w900,
                        )),
                    ),
                  ),
                  const SizedBox(width: 18),
                  const Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text('Amina Â· Dar es Salaam',
                          style: TextStyle(
                            color: AppColors.textPrimary,
                            fontSize: 16,
                            fontWeight: FontWeight.w900,
                          )),
                        SizedBox(height: 6),
                        Text('"Karibu AFCON 2027! Niko tayari ðŸ‡¹ðŸ‡¿âš½"',
                          style: TextStyle(
                            color: AppColors.textSecondary,
                            fontSize: 15,
                            fontWeight: FontWeight.w500,
                            height: 1.4,
                          )),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ],
    );
  }
}
