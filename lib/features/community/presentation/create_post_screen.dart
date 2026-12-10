import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import '../../../core/theme/app_colors.dart';
import '../data/community_repository.dart';

class CreatePostScreen extends StatefulWidget {
  const CreatePostScreen({super.key});
  @override
  State<CreatePostScreen> createState() => _S();
}

class _S extends State<CreatePostScreen> {
  final _ctrl = TextEditingController();
  bool _loading = false;
  String? _error;

  Future<void> _submit() async {
    if (_ctrl.text.trim().isEmpty) return;
    setState(() { _loading = true; _error = null; });
    try {
      await CommunityRepository().createPost(_ctrl.text.trim());
      if (mounted) context.pop();
    } catch (e) {
      setState(() => _error = e.toString());
    } finally {
      if (mounted) setState(() => _loading = false);
    }
  }

  @override
  Widget build(BuildContext c) => Scaffold(
    appBar: AppBar(
      title: const Text('Create Post'),
      actions: [
        TextButton(
          onPressed: _loading ? null : _submit,
          child: _loading
            ? const SizedBox(width: 16, height: 16, child: CircularProgressIndicator(strokeWidth: 2, color: Colors.white))
            : const Text('Post', style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold)),
        ),
      ],
    ),
    body: Padding(
      padding: const EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          if (_error != null) Container(
            padding: const EdgeInsets.all(12),
            margin: const EdgeInsets.only(bottom: 12),
            decoration: BoxDecoration(color: AppColors.error.withValues(alpha: 0.1), borderRadius: BorderRadius.circular(8)),
            child: Text(_error!, style: const TextStyle(color: AppColors.error)),
          ),
          TextField(
            controller: _ctrl,
            maxLines: 10,
            autofocus: true,
            decoration: const InputDecoration(
              hintText: 'Shiriki mawazo yako kuhusu AFCON 2027...',
              border: OutlineInputBorder(),
            ),
          ),
          const SizedBox(height: 12),
          const Text('💡 Kumbuka: Maudhui yasiyofaa yanaweza kuripotiwa na kuondolewa.',
            style: TextStyle(fontSize: 11, color: AppColors.grey700)),
        ],
      ),
    ),
  );
}
