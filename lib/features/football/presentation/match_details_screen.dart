import 'package:flutter/material.dart';
import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:intl/intl.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/constants/images.dart';
import '../data/football_models.dart';
import '../data/football_repository.dart';

class MatchDetailsScreen extends StatefulWidget {
  final String matchId;
  const MatchDetailsScreen({super.key, required this.matchId});
  @override
  State<MatchDetailsScreen> createState() => _S();
}

class _S extends State<MatchDetailsScreen> {
  Map<String, dynamic>? _data;
  bool _loading = true;
  String? _error;

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    try {
      final repo = FootballRepository();
      final data = await repo.getMatchRaw(widget.matchId);
      setState(() {
        _data = data;
        _loading = false;
      });
    } catch (e) {
      setState(() {
        _error = e.toString();
        _loading = false;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    if (_loading) {
      return Scaffold(
        backgroundColor: AppColors.bgDark,
        body: const Center(child: CircularProgressIndicator(color: AppColors.primary)),
      );
    }
    if (_error != null) {
      return Scaffold(
        backgroundColor: AppColors.bgDark,
        appBar: AppBar(title: const Text('Match')),
        body: Center(
          child: Padding(
            padding: const EdgeInsets.all(24),
            child: Text('Hitilafu: $_error', style: const TextStyle(color: AppColors.textSecondary), textAlign: TextAlign.center),
          ),
        ),
      );
    }

    final d = _data!;
    final home = d['homeTeam'] as Map? ?? {};
    final away = d['awayTeam'] as Map? ?? {};
    final score = d['score'] as Map?;
    final status = d['status'] as String? ?? 'SCHEDULED';
    final homeScore = score?['homeScore'] ?? 0;
    final awayScore = score?['awayScore'] ?? 0;
    final homeName = (home['name'] as String?) ?? 'Home';
    final awayName = (away['name'] as String?) ?? 'Away';
    final homeCode = (home['code'] as String?) ?? '?';
    final awayCode = (away['code'] as String?) ?? '?';
    final venueName = (d['venue'] as Map?)?['name'] as String?;
    final venueCity = (d['venue'] as Map?)?['city'] as String?;
    final kickoff = d['kickoffAt'] != null ? DateTime.parse(d['kickoffAt'] as String) : DateTime.now();
    final stageName = (d['stage'] as Map?)?['name'] as String?;
    final events = (d['events'] as List?) ?? [];
    final stats = (d['statistics'] as List?) ?? [];

    final isLive = status == 'LIVE' || status == 'HALFTIME';
    final statusColor = isLive ? AppColors.live : (status == 'FINISHED' ? AppColors.success : AppColors.primary);

    return Scaffold(
      backgroundColor: AppColors.bgDark,
      body: CustomScrollView(
        slivers: [
          // HERO SLIVER
          SliverAppBar(
            expandedHeight: 340,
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
            flexibleSpace: FlexibleSpaceBar(
              background: Stack(
                fit: StackFit.expand,
                children: [
                  CachedNetworkImage(
                    imageUrl: AppImages.stadium,
                    fit: BoxFit.cover,
                    placeholder: (_, __) => Container(color: AppColors.bgDark),
                    errorWidget: (_, __, ___) => Container(color: AppColors.bgDark),
                  ),
                  Container(
                    decoration: BoxDecoration(
                      gradient: LinearGradient(
                        begin: Alignment.topCenter,
                        end: Alignment.bottomCenter,
                        colors: [
                          AppColors.bgDark.withValues(alpha: 0.4),
                          AppColors.bgDark.withValues(alpha: 0.9),
                          AppColors.bgDark,
                        ],
                        stops: const [0.0, 0.6, 1.0],
                      ),
                    ),
                  ),
                  // Score content
                  Positioned(
                    left: 20, right: 20, bottom: 20,
                    child: Column(
                      children: [
                        Row(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            Container(
                              padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                              decoration: BoxDecoration(
                                color: statusColor.withValues(alpha: 0.2),
                                borderRadius: BorderRadius.circular(8),
                                border: Border.all(color: statusColor.withValues(alpha: 0.5)),
                              ),
                              child: Row(
                                mainAxisSize: MainAxisSize.min,
                                children: [
                                  if (isLive)
                                    Container(
                                      width: 6, height: 6,
                                      margin: const EdgeInsets.only(right: 6),
                                      decoration: BoxDecoration(
                                        color: statusColor,
                                        shape: BoxShape.circle,
                                      ),
                                    ).animate(onPlay: (c) => c.repeat(reverse: true))
                                     .fadeIn(duration: 600.ms)
                                     .then()
                                     .fadeOut(duration: 600.ms),
                                  Text(
                                    status == 'LIVE' ? 'LIVE'
                                    : status == 'HALFTIME' ? 'HT'
                                    : status == 'FINISHED' ? 'FT'
                                    : status,
                                    style: TextStyle(
                                      color: statusColor,
                                      fontSize: 11,
                                      fontWeight: FontWeight.w900,
                                      letterSpacing: 1,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                            if (stageName != null) ...[
                              const SizedBox(width: 8),
                              Container(
                                padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                                decoration: BoxDecoration(
                                  color: Colors.white.withValues(alpha: 0.1),
                                  borderRadius: BorderRadius.circular(6),
                                ),
                                child: Text(stageName,
                                  style: const TextStyle(
                                    color: Colors.white,
                                    fontSize: 10,
                                    fontWeight: FontWeight.w600,
                                  ),
                                ),
                              ),
                            ],
                          ],
                        ),
                        const SizedBox(height: 16),
                        Row(
                          children: [
                            Expanded(child: _TeamCrest(name: homeName, code: homeCode)),
                            Padding(
                              padding: const EdgeInsets.symmetric(horizontal: 12),
                              child: Column(
                                children: [
                                  Text(
                                    '$homeScore  -  $awayScore',
                                    style: TextStyle(
                                      color: isLive ? AppColors.live : Colors.white,
                                      fontSize: 38,
                                      fontWeight: FontWeight.w900,
                                      letterSpacing: -1,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                            Expanded(child: _TeamCrest(name: awayName, code: awayCode)),
                          ],
                        ),
                        const SizedBox(height: 12),
                        Text(
                          DateFormat('EEE, dd MMM yyyy · HH:mm').format(kickoff.toLocal()),
                          style: TextStyle(
                            color: Colors.white.withValues(alpha: 0.7),
                            fontSize: 12,
                          ),
                        ),
                        if (venueName != null) ...[
                          const SizedBox(height: 4),
                          Row(
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: [
                              Icon(Icons.place, size: 12, color: Colors.white.withValues(alpha: 0.6)),
                              const SizedBox(width: 4),
                              Flexible(
                                child: Text(
                                  '${venueName}${venueCity != null ? " · $venueCity" : ""}',
                                  style: TextStyle(
                                    color: Colors.white.withValues(alpha: 0.6),
                                    fontSize: 11,
                                  ),
                                  overflow: TextOverflow.ellipsis,
                                ),
                              ),
                            ],
                          ),
                        ],
                      ],
                    ),
                  ),
                ],
              ),
            ),
          ),

          // TIMELINE SECTION
          SliverToBoxAdapter(
            child: Padding(
              padding: const EdgeInsets.all(20),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  if (events.isNotEmpty) ...[
                    Row(
                      children: [
                        Container(width: 4, height: 18,
                          decoration: BoxDecoration(
                            gradient: AppColors.primaryGradient,
                            borderRadius: BorderRadius.circular(2),
                          ),
                        ),
                        const SizedBox(width: 10),
                        const Text('MATUKIO',
                          style: TextStyle(
                            color: Colors.white,
                            fontSize: 12,
                            fontWeight: FontWeight.w900,
                            letterSpacing: 1.5,
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 16),
                    ...events.asMap().entries.map((e) {
                      final ev = e.value as Map;
                      return _EventTile(event: ev, index: e.key);
                    }),
                    const SizedBox(height: 24),
                  ] else ...[
                    Container(
                      padding: const EdgeInsets.all(20),
                      decoration: BoxDecoration(
                        color: AppColors.surface,
                        borderRadius: BorderRadius.circular(16),
                        border: Border.all(color: AppColors.surfaceLight),
                      ),
                      child: Column(
                        children: [
                          Icon(Icons.timeline, size: 40, color: AppColors.textTertiary.withValues(alpha: 0.5)),
                          const SizedBox(height: 8),
                          Text(
                            isLive
                              ? 'Timeline itaonekana hapa mechi ikiendelea'
                              : 'Hakuna matukio bado',
                            style: const TextStyle(color: AppColors.textTertiary, fontSize: 13),
                            textAlign: TextAlign.center,
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(height: 24),
                  ],

                  // STATS SECTION
                  if (stats.isNotEmpty) ...[
                    Row(
                      children: [
                        Container(width: 4, height: 18,
                          decoration: BoxDecoration(
                            gradient: AppColors.accentGradient,
                            borderRadius: BorderRadius.circular(2),
                          ),
                        ),
                        const SizedBox(width: 10),
                        const Text('TAKWIMU',
                          style: TextStyle(
                            color: Colors.white,
                            fontSize: 12,
                            fontWeight: FontWeight.w900,
                            letterSpacing: 1.5,
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 16),
                    Container(
                      padding: const EdgeInsets.all(16),
                      decoration: BoxDecoration(
                        color: AppColors.surface,
                        borderRadius: BorderRadius.circular(20),
                        border: Border.all(color: AppColors.surfaceLight),
                      ),
                      child: Column(
                        children: stats.asMap().entries.map((e) {
                          final st = e.value as Map;
                          return _StatBar(
                            label: (st['statisticType'] as String?)?.replaceAll('_', ' ').toUpperCase() ?? '',
                            home: (st['homeValue'] as num?)?.toDouble() ?? 0,
                            away: (st['awayValue'] as num?)?.toDouble() ?? 0,
                            isLast: e.key == stats.length - 1,
                          );
                        }).toList(),
                      ),
                    ),
                    const SizedBox(height: 24),
                  ],

                  // INFO SECTION
                  Container(
                    padding: const EdgeInsets.all(16),
                    decoration: BoxDecoration(
                      color: AppColors.surface,
                      borderRadius: BorderRadius.circular(20),
                      border: Border.all(color: AppColors.surfaceLight),
                    ),
                    child: Column(
                      children: [
                        _InfoRow(icon: Icons.schedule, label: 'Kickoff', value: DateFormat('EEE, dd MMM yyyy · HH:mm').format(kickoff.toLocal())),
                        if (venueName != null) ...[
                          const Divider(color: AppColors.surfaceLight, height: 24),
                          _InfoRow(icon: Icons.stadium, label: 'Uwanja', value: venueName),
                        ],
                        if (venueCity != null) ...[
                          const Divider(color: AppColors.surfaceLight, height: 24),
                          _InfoRow(icon: Icons.location_city, label: 'Jiji', value: venueCity),
                        ],
                        if (stageName != null) ...[
                          const Divider(color: AppColors.surfaceLight, height: 24),
                          _InfoRow(icon: Icons.emoji_events, label: 'Hatua', value: stageName),
                        ],
                      ],
                    ),
                  ),
                  const SizedBox(height: 100),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _TeamCrest extends StatelessWidget {
  final String name, code;
  const _TeamCrest({required this.name, required this.code});
  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        Container(
          width: 64, height: 64,
          decoration: BoxDecoration(
            gradient: AppColors.primaryGradient,
            borderRadius: BorderRadius.circular(18),
            boxShadow: [
              BoxShadow(
                color: AppColors.primary.withValues(alpha: 0.3),
                blurRadius: 20,
                spreadRadius: 2,
              ),
            ],
          ),
          child: Center(
            child: Text(
              code,
              style: const TextStyle(
                color: AppColors.bgDark,
                fontSize: 20,
                fontWeight: FontWeight.w900,
                letterSpacing: -1,
              ),
            ),
          ),
        ),
        const SizedBox(height: 10),
        Text(
          name,
          textAlign: TextAlign.center,
          style: const TextStyle(
            color: Colors.white,
            fontSize: 14,
            fontWeight: FontWeight.w800,
          ),
          maxLines: 2,
          overflow: TextOverflow.ellipsis,
        ),
      ],
    );
  }
}

class _EventTile extends StatelessWidget {
  final Map event;
  final int index;
  const _EventTile({required this.event, required this.index});

  @override
  Widget build(BuildContext context) {
    final type = (event['eventType'] as String?) ?? 'event';
    final minute = (event['minute'] as num?)?.toInt() ?? 0;
    final playerName = (event['player'] as Map?)?['name'] as String?;
    final teamName = (event['team'] as Map?)?['name'] as String?;

    IconData icon;
    Color color;
    switch (type.toLowerCase()) {
      case 'goal':
        icon = Icons.sports_soccer;
        color = AppColors.primary;
        break;
      case 'yellow_card':
        icon = Icons.style;
        color = AppColors.warning;
        break;
      case 'red_card':
        icon = Icons.style;
        color = AppColors.error;
        break;
      case 'substitution':
        icon = Icons.swap_horiz;
        color = AppColors.info;
        break;
      default:
        icon = Icons.info_outline;
        color = AppColors.textTertiary;
    }

    return Container(
      margin: const EdgeInsets.only(bottom: 8),
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: AppColors.surfaceLight),
      ),
      child: Row(
        children: [
          Container(
            width: 36, height: 36,
            decoration: BoxDecoration(
              color: color.withValues(alpha: 0.15),
              borderRadius: BorderRadius.circular(10),
            ),
            child: Center(child: Icon(icon, color: color, size: 18)),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  type.replaceAll('_', ' ').toUpperCase(),
                  style: TextStyle(
                    color: color,
                    fontSize: 10,
                    fontWeight: FontWeight.w800,
                    letterSpacing: 0.5,
                  ),
                ),
                if (playerName != null)
                  Text(
                    playerName,
                    style: const TextStyle(
                      color: Colors.white,
                      fontSize: 13,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                if (teamName != null)
                  Text(
                    teamName,
                    style: const TextStyle(
                      color: AppColors.textTertiary,
                      fontSize: 11,
                    ),
                  ),
              ],
            ),
          ),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
            decoration: BoxDecoration(
              color: AppColors.bgDark,
              borderRadius: BorderRadius.circular(8),
            ),
            child: Text(
              "$minute'",
              style: const TextStyle(
                color: AppColors.primary,
                fontSize: 12,
                fontWeight: FontWeight.w800,
              ),
            ),
          ),
        ],
      ),
    ).animate().fadeIn(delay: (index * 40).ms).slideX(begin: 0.1);
  }
}

class _StatBar extends StatelessWidget {
  final String label;
  final double home, away;
  final bool isLast;
  const _StatBar({required this.label, required this.home, required this.away, required this.isLast});

  @override
  Widget build(BuildContext context) {
    final total = home + away;
    final homePercent = total > 0 ? home / total : 0.5;

    return Padding(
      padding: EdgeInsets.only(bottom: isLast ? 0 : 16),
      child: Column(
        children: [
          Row(
            children: [
              Text(
                home.toStringAsFixed(0),
                style: const TextStyle(
                  color: AppColors.primary,
                  fontSize: 13,
                  fontWeight: FontWeight.w800,
                ),
              ),
              Expanded(
                child: Text(
                  label,
                  textAlign: TextAlign.center,
                  style: const TextStyle(
                    color: AppColors.textSecondary,
                    fontSize: 10,
                    fontWeight: FontWeight.w600,
                    letterSpacing: 0.5,
                  ),
                ),
              ),
              Text(
                away.toStringAsFixed(0),
                style: const TextStyle(
                  color: AppColors.accent,
                  fontSize: 13,
                  fontWeight: FontWeight.w800,
                ),
              ),
            ],
          ),
          const SizedBox(height: 6),
          ClipRRect(
            borderRadius: BorderRadius.circular(3),
            child: Row(
              children: [
                Expanded(
                  flex: (homePercent * 100).toInt().clamp(1, 99),
                  child: Container(
                    height: 5,
                    decoration: const BoxDecoration(gradient: AppColors.primaryGradient),
                  ),
                ),
                Expanded(
                  flex: ((1 - homePercent) * 100).toInt().clamp(1, 99),
                  child: Container(
                    height: 5,
                    decoration: const BoxDecoration(
                      gradient: LinearGradient(colors: [AppColors.accent, AppColors.accentOrange]),
                    ),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _InfoRow extends StatelessWidget {
  final IconData icon;
  final String label, value;
  const _InfoRow({required this.icon, required this.label, required this.value});
  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Icon(icon, size: 16, color: AppColors.primary),
        const SizedBox(width: 12),
        Text(label, style: const TextStyle(color: AppColors.textTertiary, fontSize: 12)),
        const Spacer(),
        Flexible(
          child: Text(
            value,
            textAlign: TextAlign.right,
            style: const TextStyle(
              color: Colors.white,
              fontSize: 13,
              fontWeight: FontWeight.w600,
            ),
            overflow: TextOverflow.ellipsis,
          ),
        ),
      ],
    );
  }
}