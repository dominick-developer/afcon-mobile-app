import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';
import '../../../core/theme/app_colors.dart';
import '../data/football_models.dart';
import '../data/football_repository.dart';

class TeamsScreen extends StatefulWidget {
  final bool embedded;
  const TeamsScreen({super.key, this.embedded = false});
  @override
  State<TeamsScreen> createState() => _S();
}

class _S extends State<TeamsScreen> {
  late Future<List<Team>> _future;
  @override
  void initState() { super.initState(); _future = FootballRepository().listTeams(); }

  @override
  Widget build(BuildContext context) {
    final body = FutureBuilder<List<Team>>(
      future: _future,
      builder: (context, snap) {
        if (snap.connectionState == ConnectionState.waiting) {
          return const Center(child: CircularProgressIndicator(color: AppColors.primary));
        }
        if (snap.hasError) return Center(child: Text('Hitilafu: ${snap.error}', style: const TextStyle(color: AppColors.textSecondary)));
        final teams = snap.data ?? [];
        if (teams.isEmpty) return const Center(child: Text('Hakuna timu.', style: TextStyle(color: AppColors.textTertiary)));

        return GridView.builder(
          padding: const EdgeInsets.fromLTRB(16, 16, 16, 100),
          gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
            crossAxisCount: 2,
            childAspectRatio: 1.15,
            crossAxisSpacing: 12,
            mainAxisSpacing: 12,
          ),
          itemCount: teams.length,
          itemBuilder: (context, i) {
            final t = teams[i];
            return Container(
              decoration: BoxDecoration(
                gradient: AppColors.cardGradient,
                borderRadius: BorderRadius.circular(20),
                border: Border.all(color: AppColors.surfaceLight),
              ),
              padding: const EdgeInsets.all(16),
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Container(
                    width: 56, height: 56,
                    decoration: BoxDecoration(
                      color: AppColors.bgDark,
                      borderRadius: BorderRadius.circular(16),
                      border: Border.all(color: AppColors.primary.withValues(alpha: 0.3)),
                    ),
                    child: Center(child: Text(t.code ?? '?',
                      style: const TextStyle(color: AppColors.primary, fontSize: 16, fontWeight: FontWeight.w900))),
                  ),
                  const SizedBox(height: 12),
                  Text(t.name,
                    textAlign: TextAlign.center,
                    style: const TextStyle(color: AppColors.textPrimary, fontSize: 13, fontWeight: FontWeight.w700),
                    maxLines: 2, overflow: TextOverflow.ellipsis),
                ],
              ),
            ).animate().fadeIn(delay: (i * 40).ms).scaleXY(begin: 0.9, end: 1.0, curve: Curves.easeOut);
          },
        );
      },
    );

    if (widget.embedded) return body;
    return Scaffold(appBar: AppBar(title: const Text('Teams')), body: body);
  }
}
