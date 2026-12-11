import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/widgets/brand_widgets.dart';
import '../../businesses/data/business_models.dart';
import '../../businesses/data/business_repository.dart';

class BusinessDashboardScreen extends StatefulWidget {
  const BusinessDashboardScreen({super.key});

  @override
  State<BusinessDashboardScreen> createState() =>
      _BusinessDashboardScreenState();
}

class _BusinessDashboardScreenState extends State<BusinessDashboardScreen> {
  final _repo = BusinessRepository();
  late Future<List<Business>> _future;

  @override
  void initState() {
    super.initState();
    _future = _repo.getMyBusinesses();
  }

  Future<void> _refresh() async {
    setState(() => _future = _repo.getMyBusinesses());
    await _future;
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.pale,
      appBar: AppBar(
        title: const Text('Business Dashboard'),
        actions: [
          IconButton(
            icon: const Icon(Icons.refresh),
            onPressed: _refresh,
          ),
        ],
      ),
      body: RefreshIndicator(
        onRefresh: _refresh,
        child: FutureBuilder<List<Business>>(
          future: _future,
          builder: (context, snap) {
            if (snap.connectionState == ConnectionState.waiting) {
              return const Center(child: CircularProgressIndicator());
            }
            if (snap.hasError) {
              return _ErrorView(
                message: snap.error.toString(),
                onRetry: _refresh,
              );
            }
            final businesses = snap.data ?? [];
            if (businesses.isEmpty) {
              return _EmptyView(onCreate: () => context.push('/businesses/register'));
            }
            return _BusinessList(
              businesses: businesses,
              onRefresh: _refresh,
            );
          },
        ),
      ),
    );
  }
}

class _BusinessList extends StatelessWidget {
  final List<Business> businesses;
  final Future<void> Function() onRefresh;
  const _BusinessList({required this.businesses, required this.onRefresh});

  @override
  Widget build(BuildContext context) {
    final primary = businesses.first;
    return ListView(
      padding: const EdgeInsets.all(20),
      children: [
        // Verification status card
        Container(
          padding: const EdgeInsets.all(16),
          decoration: BoxDecoration(
            color: _statusColor(primary.status).withValues(alpha: 0.1),
            borderRadius: BorderRadius.circular(16),
            border: Border.all(
              color: _statusColor(primary.status).withValues(alpha: 0.3),
            ),
          ),
          child: Row(
            children: [
              Icon(_statusIcon(primary.status),
                  color: _statusColor(primary.status), size: 32),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Verification: ${primary.status}',
                      style: TextStyle(
                        color: _statusColor(primary.status),
                        fontWeight: FontWeight.w900,
                        fontSize: 15,
                      ),
                    ),
                    if (primary.pendingVerifications > 0)
                      Text(
                        '${primary.pendingVerifications} pending submission(s)',
                        style: TextStyle(
                          color: _statusColor(primary.status),
                          fontSize: 12,
                        ),
                      )
                    else if (primary.status == 'PENDING')
                      const Text(
                        'Submit verification documents to get verified',
                        style: TextStyle(fontSize: 12),
                      ),
                  ],
                ),
              ),
            ],
          ),
        ),
        const SizedBox(height: 16),

        // Profile completion
        Container(
          padding: const EdgeInsets.all(16),
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(16),
            border: Border.all(color: AppColors.border),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  const Text('Profile completion',
                      style: TextStyle(fontWeight: FontWeight.w800)),
                  const Spacer(),
                  Text('${primary.completionPercent}%',
                      style: const TextStyle(
                          fontWeight: FontWeight.w900,
                          color: AppColors.green)),
                ],
              ),
              const SizedBox(height: 8),
              ClipRRect(
                borderRadius: BorderRadius.circular(8),
                child: LinearProgressIndicator(
                  value: primary.completionPercent / 100,
                  minHeight: 8,
                  backgroundColor: AppColors.border,
                  valueColor:
                      const AlwaysStoppedAnimation(AppColors.green),
                ),
              ),
            ],
          ),
        ),
        const SizedBox(height: 16),

        // Business header
        Container(
          padding: const EdgeInsets.all(16),
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(16),
            border: Border.all(color: AppColors.border),
          ),
          child: Row(
            children: [
              ClipRRect(
                borderRadius: BorderRadius.circular(12),
                child: (primary.profile?.logoUrl?.isNotEmpty == true)
                    ? Image.network(primary.profile!.logoUrl!,
                        width: 56, height: 56, fit: BoxFit.cover)
                    : Container(
                        width: 56,
                        height: 56,
                        color: AppColors.primarySoft,
                        child: const Icon(Icons.storefront,
                            color: AppColors.green, size: 28),
                      ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(primary.name,
                        style: const TextStyle(
                            fontSize: 18, fontWeight: FontWeight.w900)),
                    if (primary.profile?.description?.isNotEmpty == true)
                      Text(
                        primary.profile!.description!,
                        maxLines: 2,
                        overflow: TextOverflow.ellipsis,
                        style: const TextStyle(
                            fontSize: 12, color: AppColors.textSecondary),
                      ),
                  ],
                ),
              ),
            ],
          ),
        ),
        const SizedBox(height: 24),

        const Text('Quick Actions',
            style: TextStyle(fontSize: 16, fontWeight: FontWeight.w900)),
        const SizedBox(height: 12),

        GridView.count(
          crossAxisCount: 2,
          shrinkWrap: true,
          physics: const NeverScrollableScrollPhysics(),
          mainAxisSpacing: 12,
          crossAxisSpacing: 12,
          childAspectRatio: 1.3,
          children: [
            _ActionCard(
              icon: Icons.inventory_2_outlined,
              label: 'Products',
              color: AppColors.green,
              onTap: () => context.push(
                  '/marketplace/seller/products/${primary.id}'),
            ),
            _ActionCard(
              icon: Icons.receipt_long_outlined,
              label: 'Orders',
              color: AppColors.accent,
              onTap: () => context.push(
                  '/marketplace/seller/orders/${primary.id}'),
            ),
            _ActionCard(
              icon: Icons.calendar_month_outlined,
              label: 'Bookings',
              color: AppColors.violet,
              onTap: () =>
                  context.push('/provider/bookings/${primary.id}'),
            ),
            _ActionCard(
              icon: Icons.workspace_premium_outlined,
              label: 'Subscription',
              color: AppColors.gold,
              onTap: () =>
                  context.push('/subscriptions/plans/${primary.id}'),
            ),
          ],
        ),
        const SizedBox(height: 24),

        // All businesses list
        if (businesses.length > 1) ...[
          const Text('All Businesses',
              style: TextStyle(fontSize: 16, fontWeight: FontWeight.w900)),
          const SizedBox(height: 12),
          ...businesses.map((b) => Container(
                margin: const EdgeInsets.only(bottom: 8),
                padding: const EdgeInsets.all(12),
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(12),
                  border: Border.all(color: AppColors.border),
                ),
                child: Row(
                  children: [
                    const Icon(Icons.storefront, color: AppColors.green),
                    const SizedBox(width: 12),
                    Expanded(child: Text(b.name)),
                    Text(b.status,
                        style: TextStyle(
                            fontSize: 11,
                            fontWeight: FontWeight.w800,
                            color: _statusColor(b.status))),
                  ],
                ),
              )),
          const SizedBox(height: 16),
        ],

        // Add new business
        TextButton.icon(
          onPressed: () => context.push('/businesses/register'),
          icon: const Icon(Icons.add_business, color: AppColors.green),
          label: const Text('Add Another Business',
              style: TextStyle(
                  color: AppColors.green, fontWeight: FontWeight.w900)),
        ),
      ],
    );
  }

  Color _statusColor(String status) {
    switch (status) {
      case 'VERIFIED':
        return AppColors.green;
      case 'REJECTED':
      case 'SUSPENDED':
        return AppColors.error;
      default:
        return AppColors.warning;
    }
  }

  IconData _statusIcon(String status) {
    switch (status) {
      case 'VERIFIED':
        return Icons.verified;
      case 'REJECTED':
      case 'SUSPENDED':
        return Icons.cancel;
      default:
        return Icons.pending_outlined;
    }
  }
}

class _ActionCard extends StatelessWidget {
  final IconData icon;
  final String label;
  final Color color;
  final VoidCallback onTap;
  const _ActionCard({
    required this.icon,
    required this.label,
    required this.color,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(16),
      child: Container(
        padding: const EdgeInsets.all(14),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(16),
          border: Border.all(color: AppColors.border),
        ),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(icon, color: color, size: 32),
            const SizedBox(height: 8),
            Text(label,
                style: const TextStyle(
                    fontWeight: FontWeight.w800, fontSize: 13)),
          ],
        ),
      ),
    );
  }
}

class _EmptyView extends StatelessWidget {
  final VoidCallback onCreate;
  const _EmptyView({required this.onCreate});

  @override
  Widget build(BuildContext context) {
    return ListView(
      padding: const EdgeInsets.all(32),
      children: [
        const SizedBox(height: 60),
        const Center(child: BrandMark(size: 100)),
        const SizedBox(height: 24),
        const Text('Welcome to your Business Dashboard',
            textAlign: TextAlign.center,
            style: TextStyle(fontSize: 22, fontWeight: FontWeight.w900)),
        const SizedBox(height: 12),
        const Text(
          'You haven\'t created a business yet.\nCreate your first business profile to start selling, managing orders and bookings.',
          textAlign: TextAlign.center,
          style: TextStyle(fontSize: 14, color: AppColors.textSecondary),
        ),
        const SizedBox(height: 32),
        ElevatedButton.icon(
          onPressed: onCreate,
          icon: const Icon(Icons.add_business),
          label: const Text('Create Business Profile'),
        ),
      ],
    );
  }
}

class _ErrorView extends StatelessWidget {
  final String message;
  final VoidCallback onRetry;
  const _ErrorView({required this.message, required this.onRetry});

  @override
  Widget build(BuildContext context) {
    return ListView(
      padding: const EdgeInsets.all(32),
      children: [
        const SizedBox(height: 60),
        const Icon(Icons.cloud_off, size: 64, color: AppColors.error),
        const SizedBox(height: 16),
        Text(
          'Could not load businesses\n\n$message',
          textAlign: TextAlign.center,
          style: const TextStyle(color: AppColors.textSecondary),
        ),
        const SizedBox(height: 24),
        ElevatedButton.icon(
          onPressed: onRetry,
          icon: const Icon(Icons.refresh),
          label: const Text('Try Again'),
        ),
      ],
    );
  }
}