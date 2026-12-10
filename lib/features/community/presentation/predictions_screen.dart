import 'package:flutter/material.dart';
import '../../../core/theme/app_colors.dart';
import '../../football/data/football_models.dart';
import '../../football/data/football_repository.dart';
import '../data/community_models.dart';
import '../data/community_repository.dart';

class PredictionsScreen extends StatefulWidget {
  const PredictionsScreen({super.key});
  @override
  State<PredictionsScreen> createState() => _S();
}

class _S extends State<PredictionsScreen> {
  late Future<List<FootballMatch>> _matchesFuture;
  late Future<List<MatchPrediction>> _predsFuture;
  Map<String, MatchPrediction> _predsByMatch = {};

  @override
  void initState() {
    super.initState();
    _matchesFuture = FootballRepository().listMatches(status: 'SCHEDULED');
    _predsFuture = CommunityRepository().myPredictions();
    _predsFuture.then((preds) {
      if (mounted) {
        setState(() => _predsByMatch = { for (var p in preds) p.matchId: p });
      }
    });
  }

  Future<void> _predict(FootballMatch m) async {
    final homeCtrl = TextEditingController(text: _predsByMatch[m.id]?.predictedHomeScore.toString() ?? '0');
    final awayCtrl = TextEditingController(text: _predsByMatch[m.id]?.predictedAwayScore.toString() ?? '0');
    final ok = await showDialog<bool>(
      context: context,
      builder: (c) => AlertDialog(
        title: const Text('Predict Score'),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text('${m.homeTeam.name} vs ${m.awayTeam.name}'),
            const SizedBox(height: 16),
            Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                SizedBox(width: 60, child: TextField(
                  controller: homeCtrl, keyboardType: TextInputType.number, textAlign: TextAlign.center,
                  decoration: const InputDecoration(labelText: 'Home'),
                )),
                const Text('  -  ', style: TextStyle(fontSize: 20)),
                SizedBox(width: 60, child: TextField(
                  controller: awayCtrl, keyboardType: TextInputType.number, textAlign: TextAlign.center,
                  decoration: const InputDecoration(labelText: 'Away'),
                )),
              ],
            ),
          ],
        ),
        actions: [
          TextButton(onPressed: () => Navigator.pop(c, false), child: const Text('Cancel')),
          ElevatedButton(onPressed: () => Navigator.pop(c, true), child: const Text('Submit')),
        ],
      ),
    );
    if (ok != true) return;
    final home = int.tryParse(homeCtrl.text) ?? 0;
    final away = int.tryParse(awayCtrl.text) ?? 0;
    try {
      await CommunityRepository().submitPrediction(m.id, home, away);
      setState(() {
        _predsByMatch[m.id] = MatchPrediction(id: '', matchId: m.id,
          predictedHomeScore: home, predictedAwayScore: away);
      });
      if (mounted) ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Prediction imehifadhiwa!')),
      );
    } catch (e) {
      if (mounted) ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text('Hitilafu: $e')));
    }
  }

  @override
  Widget build(BuildContext c) => Scaffold(
    appBar: AppBar(title: const Text('Predictions')),
    body: FutureBuilder<List<FootballMatch>>(
      future: _matchesFuture,
      builder: (c, snap) {
        if (snap.connectionState == ConnectionState.waiting) return const Center(child: CircularProgressIndicator());
        if (snap.hasError) return Center(child: Text('Hitilafu: ${snap.error}'));
        final matches = snap.data ?? [];
        if (matches.isEmpty) return const Center(child: Text('Hakuna mechi zinazokuja.'));
        return ListView.builder(
          padding: const EdgeInsets.all(16),
          itemCount: matches.length,
          itemBuilder: (_, i) {
            final m = matches[i];
            final pred = _predsByMatch[m.id];
            return Card(
              margin: const EdgeInsets.only(bottom: 12),
              child: ListTile(
                title: Text('${m.homeTeam.name} vs ${m.awayTeam.name}'),
                subtitle: Text(pred != null
                  ? 'Your prediction: ${pred.predictedHomeScore} - ${pred.predictedAwayScore}'
                  : 'Bado hujapredict'),
                trailing: ElevatedButton(
                  onPressed: () => _predict(m),
                  child: Text(pred != null ? 'Edit' : 'Predict'),
                ),
              ),
            );
          },
        );
      },
    ),
  );
}
