import 'package:flutter/material.dart';
import '../../../core/theme/app_colors.dart';
import '../data/community_models.dart';
import '../data/community_repository.dart';

class FanGroupsScreen extends StatefulWidget {
  const FanGroupsScreen({super.key});
  @override
  State<FanGroupsScreen> createState() => _S();
}

class _S extends State<FanGroupsScreen> {
  late Future<List<FanGroup>> _future;
  @override
  void initState() { super.initState(); _reload(); }

  void _reload() => setState(() => _future = CommunityRepository().listFanGroups());

  Future<void> _join(String id) async {
    try {
      await CommunityRepository().joinFanGroup(id);
      if (mounted) ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Umejiunga na group!')),
      );
    } catch (e) {
      if (mounted) ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text('Hitilafu: $e')));
    }
  }

  Future<void> _create() async {
    final nameCtrl = TextEditingController();
    final descCtrl = TextEditingController();
    final ok = await showDialog<bool>(
      context: context,
      builder: (c) => AlertDialog(
        title: const Text('Create Fan Group'),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            TextField(controller: nameCtrl, decoration: const InputDecoration(labelText: 'Name')),
            TextField(controller: descCtrl, decoration: const InputDecoration(labelText: 'Description (optional)')),
          ],
        ),
        actions: [
          TextButton(onPressed: () => Navigator.pop(c, false), child: const Text('Cancel')),
          ElevatedButton(onPressed: () => Navigator.pop(c, true), child: const Text('Create')),
        ],
      ),
    );
    if (ok != true) return;
    try {
      await CommunityRepository().createFanGroup(nameCtrl.text.trim(),
        description: descCtrl.text.trim().isEmpty ? null : descCtrl.text.trim());
      _reload();
    } catch (e) {
      if (mounted) ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text('Hitilafu: $e')));
    }
  }

  @override
  Widget build(BuildContext c) => Scaffold(
    appBar: AppBar(title: const Text('Fan Groups')),
    floatingActionButton: FloatingActionButton(
      backgroundColor: AppColors.primary,
      onPressed: _create,
      child: const Icon(Icons.add),
    ),
    body: FutureBuilder<List<FanGroup>>(
      future: _future,
      builder: (c, snap) {
        if (snap.connectionState == ConnectionState.waiting) return const Center(child: CircularProgressIndicator());
        if (snap.hasError) return Center(child: Text('Hitilafu: ${snap.error}'));
        final items = snap.data ?? [];
        if (items.isEmpty) return const Center(child: Text('Hakuna fan groups bado.'));
        return ListView.builder(
          padding: const EdgeInsets.all(16),
          itemCount: items.length,
          itemBuilder: (_, i) {
            final g = items[i];
            return Card(
              margin: const EdgeInsets.only(bottom: 12),
              child: ListTile(
                leading: CircleAvatar(
                  backgroundColor: AppColors.primary.withValues(alpha: 0.1),
                  child: const Icon(Icons.people, color: AppColors.primary),
                ),
                title: Text(g.name, style: const TextStyle(fontWeight: FontWeight.w600)),
                subtitle: Text('${g.description ?? ""}\n${g.memberCount} members', style: const TextStyle(height: 1.3)),
                isThreeLine: true,
                trailing: ElevatedButton(
                  onPressed: () => _join(g.id),
                  child: const Text('Join'),
                ),
              ),
            );
          },
        );
      },
    ),
  );
}
