import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:intl/intl.dart';
import 'package:flutter_animate/flutter_animate.dart';
import '../../../core/theme/app_colors.dart';
import '../data/football_models.dart';
import '../data/football_repository.dart';

class FixturesScreen extends StatefulWidget {
  final bool embedded;
  const FixturesScreen({super.key, this.embedded = false});
  @override
  State<FixturesScreen> createState() => _S();
}

class _S extends State<FixturesScreen> {
  late Future<List<FootballMatch>> _future;
  @override
  void initState() { super.initState(); _future = FootballRepository().listMatches(); }

  @override
  Widget build(BuildContext context) {
    final body = RefreshIndicator(
      onRefresh: () async => setState(() => _future = FootballRepository().listMatches()),
      color: AppColors.primary,
      backgroundColor: AppColors.surface,
      child: FutureBuilder<List<FootballMatch>>(
        future: _future,
        builder: (context, snap) {
          if (snap.connectionState == ConnectionState.waiting) {
            return const Center(child: CircularProgressIndicator(color: AppColors.primary));
          }
          if (snap.hasError) return Center(child: Text('Hitilafu: ${snap.error}', style: const TextStyle(color: AppColors.textSecondary)));
          final matches = snap.data ?? [];
          if (matches.isEmpty) return const Center(child: Text('Hakuna mechi.', style: TextStyle(color: AppColors.textTertiary)));

          final grouped = <String, List<FootballMatch>>{};
          for (final m in matches) {
            final key = DateFormat('EEEE, dd MMM').format(m.kickoffAt.toLocal());
            grouped.putIfAbsent(key, () => []).add(m);
          }

          return ListView(
            padding: const EdgeInsets.fromLTRB(16, 16, 16, 100),
            children: grouped.entries.toList().asMap().entries.map((groupEntry) {
              final date = groupEntry.value.key;
              final dayMatches = groupEntry.value.value;
              return Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Padding(
                    padding: const EdgeInsets.only(bottom: 10, top: 8),
                    child: Text(date.toUpperCase(),
                      style: const TextStyle(color: AppColors.primary, fontSize: 11, fontWeight: FontWeight.w800, letterSpacing: 1)),
                  ),
                  ...dayMatches.asMap().entries.map((me) {
                    final m = me.value;
                    return Container(
                      margin: const EdgeInsets.only(bottom: 8),
                      decoration: BoxDecoration(
                        color: AppColors.surface,
                        borderRadius: BorderRadius.circular(16),
                        border: Border.all(color: AppColors.surfaceLight),
                      ),
                      child: Material(
                        color: Colors.transparent,
                        child: InkWell(
                          borderRadius: BorderRadius.circular(16),
                          onTap: () => context.push('/football/matches/${m.id}'),
                          child: Padding(
                            padding: const EdgeInsets.all(14),
                            child: Row(
                              children: [
                                SizedBox(
                                  width: 45,
                                  child: Text(DateFormat('HH:mm').format(m.kickoffAt.toLocal()),
                                    style: const TextStyle(color: AppColors.textTertiary, fontSize: 12, fontWeight: FontWeight.w600)),
                                ),
                                Expanded(child: Text(m.homeTeam.name,
                                  style: const TextStyle(color: AppColors.textPrimary, fontSize: 13, fontWeight: FontWeight.w600))),
                                Padding(
                                  padding: const EdgeInsets.symmetric(horizontal: 8),
                                  child: Text(m.score != null ? '${m.score!.homeScore}-${m.score!.awayScore}' : 'vs',
                                    style: TextStyle(
                                      color: m.status == 'LIVE' ? AppColors.live : AppColors.textTertiary,
                                      fontSize: 12, fontWeight: FontWeight.w800)),
                                ),
                                Expanded(child: Text(m.awayTeam.name, textAlign: TextAlign.right,
                                  style: const TextStyle(color: AppColors.textPrimary, fontSize: 13, fontWeight: FontWeight.w600))),
                              ],
                            ),
                          ),
                        ),
                      ),
                    ).animate().fadeIn(delay: (me.key * 30 + groupEntry.key * 60).ms);
                  }).toList(),
                ],
              );
            }).toList(),
          );
        },
      ),
    );

    if (widget.embedded) return body;
    return Scaffold(appBar: AppBar(title: const Text('Fixtures')), body: body);
  }
}
