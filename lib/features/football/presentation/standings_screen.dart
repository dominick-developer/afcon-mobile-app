import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';
import '../../../core/theme/app_colors.dart';
import '../data/football_models.dart';
import '../data/football_repository.dart';

class StandingsScreen extends StatefulWidget {
  final bool embedded;
  const StandingsScreen({super.key, this.embedded = false});
  @override
  State<StandingsScreen> createState() => _S();
}

class _S extends State<StandingsScreen> {
  late Future<List<Standing>> _future;
  @override
  void initState() { super.initState(); _future = FootballRepository().listStandings(); }

  @override
  Widget build(BuildContext context) {
    final body = FutureBuilder<List<Standing>>(
      future: _future,
      builder: (context, snap) {
        if (snap.connectionState == ConnectionState.waiting) {
          return const Center(child: CircularProgressIndicator(color: AppColors.primary));
        }
        if (snap.hasError) return Center(child: Text('Hitilafu: ${snap.error}', style: const TextStyle(color: AppColors.textSecondary)));
        final standings = snap.data ?? [];

        final groups = <String, List<Standing>>{};
        for (final s in standings) {
          groups.putIfAbsent(s.groupName, () => []).add(s);
        }

        if (groups.isEmpty) return const Center(child: Text('Hakuna standings.', style: TextStyle(color: AppColors.textTertiary)));

        return ListView(
          padding: const EdgeInsets.fromLTRB(16, 16, 16, 100),
          children: groups.entries.toList().asMap().entries.map((groupEntry) {
            final groupName = groupEntry.value.key;
            final groupStandings = groupEntry.value.value..sort((a, b) {
              if (b.points != a.points) return b.points - a.points;
              return b.goalsFor.compareTo(a.goalsFor);
            });

            return Container(
              margin: const EdgeInsets.only(bottom: 16),
              decoration: BoxDecoration(
                color: AppColors.surface,
                borderRadius: BorderRadius.circular(20),
                border: Border.all(color: AppColors.surfaceLight),
              ),
              child: Column(
                children: [
                  Container(
                    padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
                    decoration: const BoxDecoration(
                      border: Border(bottom: BorderSide(color: AppColors.surfaceLight)),
                    ),
                    child: Row(
                      children: [
                        Container(
                          width: 4, height: 20,
                          decoration: BoxDecoration(gradient: AppColors.primaryGradient, borderRadius: BorderRadius.circular(2)),
                        ),
                        const SizedBox(width: 10),
                        Text('GROUP $groupName',
                          style: const TextStyle(color: AppColors.textPrimary, fontSize: 13, fontWeight: FontWeight.w800, letterSpacing: 0.5)),
                      ],
                    ),
                  ),
                  Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
                    child: Row(
                      children: const [
                        SizedBox(width: 24, child: Text('#', style: TextStyle(color: AppColors.textTertiary, fontSize: 10, fontWeight: FontWeight.w700))),
                        Expanded(child: Text('TEAM', style: TextStyle(color: AppColors.textTertiary, fontSize: 10, fontWeight: FontWeight.w700))),
                        SizedBox(width: 28, child: Text('P', textAlign: TextAlign.center, style: TextStyle(color: AppColors.textTertiary, fontSize: 10, fontWeight: FontWeight.w700))),
                        SizedBox(width: 28, child: Text('W', textAlign: TextAlign.center, style: TextStyle(color: AppColors.textTertiary, fontSize: 10, fontWeight: FontWeight.w700))),
                        SizedBox(width: 28, child: Text('D', textAlign: TextAlign.center, style: TextStyle(color: AppColors.textTertiary, fontSize: 10, fontWeight: FontWeight.w700))),
                        SizedBox(width: 28, child: Text('L', textAlign: TextAlign.center, style: TextStyle(color: AppColors.textTertiary, fontSize: 10, fontWeight: FontWeight.w700))),
                        SizedBox(width: 36, child: Text('PTS', textAlign: TextAlign.center, style: TextStyle(color: AppColors.textTertiary, fontSize: 10, fontWeight: FontWeight.w700))),
                      ],
                    ),
                  ),
                  ...groupStandings.asMap().entries.map((e) {
                    final i = e.key;
                    final s = e.value;
                    final isTop = i < 2;
                    return Container(
                      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
                      decoration: BoxDecoration(
                        border: const Border(top: BorderSide(color: AppColors.surfaceLight, width: 0.5)),
                        color: isTop ? AppColors.primary.withValues(alpha: 0.05) : null,
                      ),
                      child: Row(
                        children: [
                          SizedBox(width: 24, child: Text('${i + 1}',
                            style: TextStyle(color: isTop ? AppColors.primary : AppColors.textTertiary,
                              fontSize: 12, fontWeight: FontWeight.w700))),
                          Expanded(child: Row(
                            children: [
                              Container(
                                width: 22, height: 22,
                                decoration: BoxDecoration(color: AppColors.surfaceLight, borderRadius: BorderRadius.circular(6)),
                                child: Center(child: Text(s.team.code ?? '?',
                                  style: const TextStyle(color: AppColors.textPrimary, fontSize: 8, fontWeight: FontWeight.w800))),
                              ),
                              const SizedBox(width: 8),
                              Expanded(child: Text(s.team.name,
                                style: const TextStyle(color: AppColors.textPrimary, fontSize: 12, fontWeight: FontWeight.w600),
                                overflow: TextOverflow.ellipsis)),
                            ],
                          )),
                          SizedBox(width: 28, child: Text('${s.played}', textAlign: TextAlign.center, style: const TextStyle(color: AppColors.textSecondary, fontSize: 11))),
                          SizedBox(width: 28, child: Text('${s.won}', textAlign: TextAlign.center, style: const TextStyle(color: AppColors.success, fontSize: 11))),
                          SizedBox(width: 28, child: Text('${s.drawn}', textAlign: TextAlign.center, style: const TextStyle(color: AppColors.warning, fontSize: 11))),
                          SizedBox(width: 28, child: Text('${s.lost}', textAlign: TextAlign.center, style: const TextStyle(color: AppColors.error, fontSize: 11))),
                          SizedBox(width: 36, child: Text('${s.points}', textAlign: TextAlign.center,
                            style: const TextStyle(color: AppColors.primary, fontSize: 13, fontWeight: FontWeight.w800))),
                        ],
                      ),
                    );
                  }).toList(),
                ],
              ),
            ).animate().fadeIn(delay: (groupEntry.key * 100).ms);
          }).toList(),
        );
      },
    );

    if (widget.embedded) return body;
    return Scaffold(appBar: AppBar(title: const Text('Standings')), body: body);
  }
}
