import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import '../../../core/theme/app_colors.dart';
import '../data/community_models.dart';
import '../data/community_repository.dart';

class PostDetailsScreen extends StatefulWidget {
  final String postId;
  const PostDetailsScreen({super.key, required this.postId});
  @override
  State<PostDetailsScreen> createState() => _S();
}

class _S extends State<PostDetailsScreen> {
  final _commentCtrl = TextEditingController();
  Map<String, dynamic>? _data;
  bool _loading = true;
  String? _error;

  @override
  void initState() { super.initState(); _load(); }

  Future<void> _load() async {
    setState(() => _loading = true);
    try {
      final d = await CommunityRepository().getPost(widget.postId);
      setState(() { _data = d; _error = null; });
    } catch (e) {
      setState(() => _error = e.toString());
    } finally {
      if (mounted) setState(() => _loading = false);
    }
  }

  Future<void> _comment() async {
    if (_commentCtrl.text.trim().isEmpty) return;
    try {
      await CommunityRepository().comment(widget.postId, _commentCtrl.text.trim());
      _commentCtrl.clear();
      await _load();
    } catch (e) {
      if (mounted) ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text('Hitilafu: $e')));
    }
  }

  Future<void> _react(String type) async {
    try {
      await CommunityRepository().react(widget.postId, type);
      await _load();
    } catch (_) {}
  }

  Future<void> _report() async {
    final reason = await showDialog<String>(
      context: context,
      builder: (c) => AlertDialog(
        title: const Text('Report Post'),
        content: const Text('Chagua sababu:'),
        actions: [
          TextButton(onPressed: () => Navigator.pop(c, 'Spam'), child: const Text('Spam')),
          TextButton(onPressed: () => Navigator.pop(c, 'Harassment'), child: const Text('Harassment')),
          TextButton(onPressed: () => Navigator.pop(c, 'Inappropriate'), child: const Text('Inappropriate')),
        ],
      ),
    );
    if (reason == null) return;
    try {
      await CommunityRepository().report('POST', widget.postId, reason);
      if (mounted) ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Report imetumwa. Asante.')),
      );
    } catch (e) {
      if (mounted) ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text('Hitilafu: $e')));
    }
  }

  @override
  Widget build(BuildContext c) => Scaffold(
    appBar: AppBar(
      title: const Text('Post'),
      actions: [IconButton(icon: const Icon(Icons.flag_outlined), onPressed: _report)],
    ),
    body: _loading
      ? const Center(child: CircularProgressIndicator())
      : _error != null
        ? Center(child: Text('Hitilafu: $_error'))
        : ListView(
          padding: const EdgeInsets.all(16),
          children: [
            Card(
              child: Padding(
                padding: const EdgeInsets.all(16),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(_data!['author']?['fullName'] ?? 'Anonymous',
                      style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 16)),
                    Text(DateFormat('dd MMM yyyy HH:mm').format(DateTime.parse(_data!['createdAt']).toLocal()),
                      style: const TextStyle(fontSize: 11, color: AppColors.grey700)),
                    const SizedBox(height: 12),
                    Text(_data!['content'] ?? '', style: const TextStyle(fontSize: 14, height: 1.4)),
                    const SizedBox(height: 12),
                    Wrap(
                      spacing: 8,
                      children: [
                        _reactBtn('LIKE', '👍'),
                        _reactBtn('LOVE', '❤️'),
                        _reactBtn('WOW', '😮'),
                        _reactBtn('SAD', '😢'),
                        _reactBtn('ANGRY', '😠'),
                      ],
                    ),
                    if (_data!['reactions'] != null && (_data!['reactions'] as Map).isNotEmpty)
                      Padding(
                        padding: const EdgeInsets.only(top: 8),
                        child: Text(
                          (_data!['reactions'] as Map).entries.map((e) => '${e.key}: ${e.value}').join(' • '),
                          style: const TextStyle(fontSize: 11, color: AppColors.grey700),
                        ),
                      ),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 16),
            const Text('Comments', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 16)),
            const SizedBox(height: 8),
            if ((_data!['comments'] as List?)?.isEmpty ?? true)
              const Text('Hakuna comments bado.', style: TextStyle(color: AppColors.grey700))
            else
              ...(_data!['comments'] as List).map((cm) => Card(
                margin: const EdgeInsets.only(bottom: 6),
                child: Padding(
                  padding: const EdgeInsets.all(12),
                  child: Text(cm['content'] ?? ''),
                ),
              )),
            const SizedBox(height: 16),
            TextField(
              controller: _commentCtrl,
              decoration: InputDecoration(
                hintText: 'Andika comment...',
                suffixIcon: IconButton(icon: const Icon(Icons.send), onPressed: _comment),
              ),
              onSubmitted: (_) => _comment(),
            ),
          ],
        ),
  );

  Widget _reactBtn(String type, String emoji) => ActionChip(
    label: Text(emoji, style: const TextStyle(fontSize: 18)),
    onPressed: () => _react(type),
  );
}
