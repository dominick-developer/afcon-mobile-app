import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:intl/intl.dart';
import 'package:flutter_animate/flutter_animate.dart';
import '../../../core/theme/app_colors.dart';
import '../data/football_models.dart';
import '../data/football_repository.dart';
import 'standings_screen.dart';
import 'teams_screen.dart';
import 'fixtures_screen.dart';

class FootballHomeScreen extends StatefulWidget {
  const FootballHomeScreen({super.key});
  @override
  State<FootballHomeScreen> createState() => _S();
}

class _S extends State<FootballHomeScreen> with SingleTickerProviderStateMixin {
  late TabController _tab;
  late Future<List<FootballMatch>> _matchesFuture;
  String _statusFilter = 'ALL';

  @override
  void initState() {
    super.initState();
    _tab = TabController(length: 4, vsync: this);
    _matchesFuture = FootballRepository().listMatches();
  }

  @override
  void dispose() { _tab.dispose(); super.dispose(); }

  void _refresh() {
    setState(() => _matchesFuture = FootballRepository().listMatches());
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Football'),
        actions: [
          IconButton(
            icon: const Icon(Icons.refresh_rounded),
            onPressed: _refresh,
          ),
        ],
        bottom: TabBar(
          controller: _tab,
          isScrollable: true,
          indicatorColor: AppColors.primary,
          indicatorWeight: 3,
          labelColor: AppColors.primary,
          unselectedLabelColor: AppColors.textTertiary,
          labelStyle: const TextStyle(fontWeight: FontWeight.w700, fontSize: 13),
          unselectedLabelStyle: const TextStyle(fontWeight: FontWeight.w600, fontSize: 13),
          tabs: const [
            Tab(text: 'LIVE'),
            Tab(text: 'FIXTURES'),
            Tab(text: 'STANDINGS'),
            Tab(text: 'TEAMS'),
          ],
        ),
      ),
      body: TabBarView(
        controller: _tab,
        children: [
          _LiveTab(matchesFuture: _matchesFuture, onRefresh: _refresh),
          const FixturesScreen(embedded: true),
          const StandingsScreen(embedded: true),
          const TeamsScreen(embedded: true),
        ],
      ),
    );
  }
}

class _LiveTab extends StatelessWidget {
  final Future<List<FootballMatch>> matchesFuture;
  final VoidCallback onRefresh;
  const _LiveTab({required this.matchesFuture, required this.onRefresh});

  @override
  Widget build(BuildContext context) {
    return RefreshIndicator(
      onRefresh: () async => onRefresh(),
      color: AppColors.primary,
      backgroundColor: AppColors.surface,
      child: FutureBuilder<List<FootballMatch>>(
        future: matchesFuture,
        builder: (context, snap) {
          if (snap.connectionState == ConnectionState.waiting) {
            return _skeleton();
          }
          if (snap.hasError) {
            return Center(child: Padding(
              padding: const EdgeInsets.all(24),
              child: Text('Hitilafu: ${snap.error}', style: const TextStyle(color: AppColors.textSecondary), textAlign: TextAlign.center),
            ));
          }
          final matches = snap.data ?? [];
          final live = matches.where((m) => m.status == 'LIVE' || m.status == 'HALFTIME').toList();
          final upcoming = matches.where((m) => m.status == 'SCHEDULED').toList();
          final finished = matches.where((m) => m.status == 'FINISHED').toList();

          if (matches.isEmpty) {
            return ListView(children: const [
              Padding(padding: EdgeInsets.all(80), child: Center(
                child: Text('Hakuna mechi bado.', style: TextStyle(color: AppColors.textTertiary)),
              )),
            ]);
          }

          return ListView(
            padding: const EdgeInsets.fromLTRB(16, 16, 16, 100),
            children: [
              if (live.isNotEmpty) ...[
                _SectionTitle(title: 'LIVE NOW', color: AppColors.live, pulse: true),
                const SizedBox(height: 8),
                ...live.asMap().entries.map((e) => _MatchCard(match: e.value)
                  .animate().fadeIn(delay: (e.key * 50).ms).slideX(begin: 0.1)),
                const SizedBox(height: 20),
              ],
              if (upcoming.isNotEmpty) ...[
                const _SectionTitle(title: 'UPCOMING'),
                const SizedBox(height: 8),
                ...upcoming.take(10).toList().asMap().entries.map((e) => _MatchCard(match: e.value)
                  .animate().fadeIn(delay: (e.key * 40).ms)),
                const SizedBox(height: 20),
              ],
              if (finished.isNotEmpty) ...[
                const _SectionTitle(title: 'RECENT RESULTS'),
                const SizedBox(height: 8),
                ...finished.take(10).toList().asMap().entries.map((e) => _MatchCard(match: e.value)
                  .animate().fadeIn(delay: (e.key * 40).ms)),
              ],
            ],
          );
        },
      ),
    );
  }

  Widget _skeleton() => ListView(
    padding: const EdgeInsets.all(16),
    children: List.generate(4, (i) => Container(
      margin: const EdgeInsets.only(bottom: 12),
      height: 120,
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(20),
      ),
    )),
  );
}

class _SectionTitle extends StatelessWidget {
  final String title;
  final Color? color;
  final bool pulse;
  const _SectionTitle({required this.title, this.color, this.pulse = false});

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        if (pulse)
          Container(
            width: 8, height: 8,
            decoration: BoxDecoration(color: color ?? AppColors.primary, shape: BoxShape.circle),
          ).animate(onPlay: (c) => c.repeat()).fadeIn(duration: 600.ms).then().fadeOut(duration: 600.ms),
        if (pulse) const SizedBox(width: 8),
        Text(title, style: TextStyle(
          color: color ?? AppColors.textPrimary,
          fontSize: 12, fontWeight: FontWeight.w800, letterSpacing: 1.2,
        )),
      ],
    );
  }
}

class _MatchCard extends StatelessWidget {
  final FootballMatch match;
  const _MatchCard({required this.match});

  Color get _statusColor => switch (match.status) {
    'LIVE' => AppColors.live,
    'HALFTIME' => AppColors.warning,
    'FINISHED' => AppColors.success,
    'POSTPONED' => AppColors.warning,
    'CANCELLED' => AppColors.textTertiary,
    _ => AppColors.primary,
  };

  String get _statusLabel => switch (match.status) {
    'LIVE' => '● LIVE',
    'HALFTIME' => 'HT',
    'FINISHED' => 'FT',
    'SCHEDULED' => 'Scheduled',
    'POSTPONED' => 'Postponed',
    'CANCELLED' => 'Cancelled',
    _ => match.status,
  };

  @override
  Widget build(BuildContext context) {
    final isLive = match.status == 'LIVE';
    return Padding(
      padding: const EdgeInsets.only(bottom: 10),
      child: Container(
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          gradient: AppColors.cardGradient,
          borderRadius: BorderRadius.circular(20),
          border: Border.all(
            color: isLive ? AppColors.live.withValues(alpha: 0.4) : AppColors.surfaceLight,
            width: isLive ? 1.5 : 1,
          ),
        ),
        child: Column(
          children: [
            Row(
              children: [
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                  decoration: BoxDecoration(
                    color: _statusColor.withValues(alpha: 0.15),
                    borderRadius: BorderRadius.circular(6),
                  ),
                  child: Text(_statusLabel, style: TextStyle(
                    color: _statusColor, fontSize: 10, fontWeight: FontWeight.w800, letterSpacing: 0.5)),
                ),
                const SizedBox(width: 8),
                if (match.round != null) Expanded(
                  child: Text(match.round!, style: const TextStyle(
                    color: AppColors.textTertiary, fontSize: 11), overflow: TextOverflow.ellipsis),
                ) else const Spacer(),
                if (match.venueName != null)
                  Flexible(
                    child: Text(match.venueName!, style: const TextStyle(
                      color: AppColors.textTertiary, fontSize: 10), overflow: TextOverflow.ellipsis),
                  ),
              ],
            ),
            const SizedBox(height: 14),
            Row(
              children: [
                _TeamSide(name: match.homeTeam.name, code: match.homeTeam.code, alignment: CrossAxisAlignment.start),
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
                  decoration: BoxDecoration(
                    color: AppColors.bgDark,
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: Text(
                    match.score != null
                      ? '${match.score!.homeScore}  -  ${match.score!.awayScore}'
                      : 'vs',
                    style: TextStyle(
                      color: isLive ? AppColors.live : AppColors.primary,
                      fontSize: 22, fontWeight: FontWeight.w900, letterSpacing: -1,
                    ),
                  ),
                ),
                _TeamSide(name: match.awayTeam.name, code: match.awayTeam.code, alignment: CrossAxisAlignment.end),
              ],
            ),
            const SizedBox(height: 12),
            Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                const Icon(Icons.schedule, size: 12, color: AppColors.textTertiary),
                const SizedBox(width: 4),
                Text(DateFormat('EEE dd MMM · HH:mm').format(match.kickoffAt.toLocal()),
                  style: const TextStyle(color: AppColors.textTertiary, fontSize: 11)),
              ],
            ),
          ],
        ),
      ),
    );
  }
}

class _TeamSide extends StatelessWidget {
  final String name;
  final String? code;
  final CrossAxisAlignment alignment;
  const _TeamSide({required this.name, this.code, required this.alignment});

  @override
  Widget build(BuildContext context) {
    return Expanded(
      child: Column(
        crossAxisAlignment: alignment,
        children: [
          Container(
            width: 36, height: 36,
            decoration: BoxDecoration(
              color: AppColors.surfaceLight,
              borderRadius: BorderRadius.circular(10),
            ),
            child: Center(child: Text(
              code ?? '?',
              style: const TextStyle(color: AppColors.primary, fontSize: 11, fontWeight: FontWeight.w800),
            )),
          ),
          const SizedBox(height: 6),
          Text(
            name,
            textAlign: alignment == CrossAxisAlignment.start ? TextAlign.left : TextAlign.right,
            style: const TextStyle(
              color: AppColors.textPrimary, fontSize: 12, fontWeight: FontWeight.w600),
            maxLines: 2, overflow: TextOverflow.ellipsis,
          ),
        ],
      ),
    );
  }
}
