import 'package:flutter/material.dart';
import '../../../core/theme/app_colors.dart';
import '../../tourism/data/tourism_models.dart';
import '../../tourism/data/tourism_repository.dart';

class BusinessDetailsScreen extends StatefulWidget {
  final String businessId;
  const BusinessDetailsScreen({super.key, required this.businessId});
  @override
  State<BusinessDetailsScreen> createState() => _S();
}

class _S extends State<BusinessDetailsScreen> {
  late Future<Business> _future;
  int _selectedRating = 5;
  final _commentCtrl = TextEditingController();
  bool _submitting = false;

  @override
  void initState() {
    super.initState();
    _future = TourismRepository().getBusiness(widget.businessId);
  }

  Future<void> _submitReview() async {
    setState(() => _submitting = true);
    try {
      await TourismRepository().addReview(
        widget.businessId, _selectedRating,
        _commentCtrl.text.trim().isEmpty ? null : _commentCtrl.text.trim(),
      );
      _commentCtrl.clear();
      setState(() => _future = TourismRepository().getBusiness(widget.businessId));
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Review imewasilishwa. Asante!')),
        );
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Hitilafu: $e')),
        );
      }
    } finally {
      if (mounted) setState(() => _submitting = false);
    }
  }

  @override
  Widget build(BuildContext c) => Scaffold(
    appBar: AppBar(title: const Text('Business')),
    body: FutureBuilder<Business>(
      future: _future,
      builder: (c, snap) {
        if (snap.connectionState == ConnectionState.waiting) {
          return const Center(child: CircularProgressIndicator());
        }
        if (snap.hasError) return Center(child: Text('Hitilafu: ${snap.error}'));
        final b = snap.data!;
        return ListView(
          padding: const EdgeInsets.all(16),
          children: [
            Row(
              children: [
                CircleAvatar(
                  radius: 32,
                  backgroundColor: AppColors.secondary.withValues(alpha: 0.1),
                  child: const Icon(Icons.storefront, color: AppColors.secondary, size: 32),
                ),
                const SizedBox(width: 16),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(b.name, style: const TextStyle(fontSize: 20, fontWeight: FontWeight.bold)),
                      const SizedBox(height: 4),
                      Text(b.countryName, style: const TextStyle(color: AppColors.grey700)),
                      if (b.reviews.isNotEmpty)
                        Row(children: [
                          const Icon(Icons.star, color: Colors.amber, size: 16),
                          const SizedBox(width: 4),
                          Text('${b.averageRating.toStringAsFixed(1)} (${b.reviews.length})'),
                        ]),
                    ],
                  ),
                ),
              ],
            ),
            const SizedBox(height: 24),
            if (b.description != null) ...[
              const Text('Kuhusu', style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold)),
              const SizedBox(height: 8),
              Text(b.description!),
              const SizedBox(height: 24),
            ],
            if (b.phone != null) ListTile(
              leading: const Icon(Icons.phone, color: AppColors.primary),
              title: Text(b.phone!),
              contentPadding: EdgeInsets.zero,
            ),
            if (b.email != null) ListTile(
              leading: const Icon(Icons.email, color: AppColors.primary),
              title: Text(b.email!),
              contentPadding: EdgeInsets.zero,
            ),
            const Divider(height: 32),
            const Text('Reviews', style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold)),
            const SizedBox(height: 8),
            // Add review form
            Card(
              child: Padding(
                padding: const EdgeInsets.all(12),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Text('Ongeza review yako', style: TextStyle(fontWeight: FontWeight.w600)),
                    const SizedBox(height: 8),
                    Row(
                      children: List.generate(5, (i) => IconButton(
                        icon: Icon(
                          i < _selectedRating ? Icons.star : Icons.star_border,
                          color: Colors.amber,
                        ),
                        onPressed: () => setState(() => _selectedRating = i + 1),
                      )),
                    ),
                    TextField(
                      controller: _commentCtrl,
                      decoration: const InputDecoration(hintText: 'Maoni (si lazima)'),
                      maxLines: 2,
                    ),
                    const SizedBox(height: 8),
                    ElevatedButton(
                      onPressed: _submitting ? null : _submitReview,
                      child: _submitting
                        ? const SizedBox(width: 16, height: 16, child: CircularProgressIndicator(strokeWidth: 2, color: Colors.white))
                        : const Text('Wasilisha Review'),
                    ),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 12),
            if (b.reviews.isEmpty)
              const Text('Hakuna reviews bado.', style: TextStyle(color: AppColors.grey700))
            else
              ...b.reviews.map((r) => Card(
                margin: const EdgeInsets.only(bottom: 8),
                child: ListTile(
                  leading: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: List.generate(r.rating, (_) => const Icon(Icons.star, size: 12, color: Colors.amber)),
                  ),
                  title: Text(r.comment ?? '(no comment)'),
                ),
              )),
          ],
        );
      },
    ),
  );
}
