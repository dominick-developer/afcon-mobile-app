import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/widgets/brand_widgets.dart';
import '../../businesses/data/business_models.dart';
import '../../businesses/data/business_repository.dart';

class ProviderDashboardScreen extends StatefulWidget {
  const ProviderDashboardScreen({super.key});

  @override
  State<ProviderDashboardScreen> createState() =>
      _ProviderDashboardScreenState();
}

class _ProviderDashboardScreenState extends State<ProviderDashboardScreen> {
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
        title: const Text('Provider Dashboard'),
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
              return _ProviderErrorView(
                  message: snap.error.toString(), onRetry: _refresh);
            }
            final businesses = snap.data ?? [];
            if (businesses.isEmpty) {
              return _ProviderEmptyView(
                onCreate: () => context.push('/businesses/register'),
              );
            }
            return _ProviderContent(
              business: businesses.first,
              allBusinesses: businesses,
            );
          },
        ),
      ),
    );
  }
}

class _ProviderContent extends StatelessWidget {
  final Business business;
  final List<Business> allBusinesses;
  const _ProviderContent({required this.business, required this.allBusinesses});

  @override
  Widget build(BuildContext context) {
    return ListView(
      padding: const EdgeInsets.all(20),
      children: [
        // Verification banner
        Container(
          padding: const EdgeInsets.all(16),
          decoration: BoxDecoration(
            color: AppColors.violet.withValues(alpha: 0.1),
            borderRadius: BorderRadius.circular(16),
            border: Border.all(color: AppColors.violet.withValues(alpha: 0.3)),
          ),
          child: Row(
            children: [
              const Icon(Icons.workspace_premium,
                  color: AppColors.violet, size: 32),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text('Provider Status: ${business.status}',
                        style: const TextStyle(
                            fontWeight: FontWeight.w900,
                            color: AppColors.violet,
                            fontSize: 15)),
                    Text(
                      business.status == 'VERIFIED'
                          ? 'You can offer services to customers'
                          : 'Complete verification to start offering services',
                      style: const TextStyle(fontSize: 12),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
        const SizedBox(height: 16),

        // Provider identity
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
                child: (business.profile?.logoUrl?.isNotEmpty == true)
                    ? Image.network(business.profile!.logoUrl!,
                        width: 56, height: 56, fit: BoxFit.cover)
                    : Container(
                        width: 56,
                        height: 56,
                        color: AppColors.primarySoft,
                        child: const Icon(Icons.handshake,
                            color: AppColors.green, size: 28),
                      ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(business.name,
                        style: const TextStyle(
                            fontSize: 18, fontWeight: FontWeight.w900)),
                    Text('Profile: ${business.completionPercent}% complete',
                        style: const TextStyle(
                            fontSize: 12,
                            color: AppColors.textSecondary)),
                  ],
                ),
              ),
            ],
          ),
        ),
        const SizedBox(height: 24),

        const Text('Provider Services',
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
            _ProviderAction(
              icon: Icons.calendar_month_outlined,
              label: 'Bookings',
              color: AppColors.green,
              onTap: () =>
                  context.push('/provider/bookings/${business.id}'),
            ),
            _ProviderAction(
              icon: Icons.local_taxi_outlined,
              label: 'Transport',
              color: AppColors.accent,
              onTap: () =>
                  context.push('/provider/transport/${business.id}'),
            ),
            _ProviderAction(
              icon: Icons.hotel_outlined,
              label: 'Accommodation',
              color: AppColors.violet,
              onTap: () => context.push('/accommodations'),
            ),
            _ProviderAction(
              icon: Icons.workspace_premium_outlined,
              label: 'Subscription',
              color: AppColors.gold,
              onTap: () =>
                  context.push('/subscriptions/plans/${business.id}'),
            ),
          ],
        ),
        const SizedBox(height: 24),

        // Coverage areas / service info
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
              const Text('Service Information',
                  style: TextStyle(
                      fontWeight: FontWeight.w900, fontSize: 15)),
              const SizedBox(height: 8),
              _InfoRow(
                  icon: Icons.location_on_outlined,
                  label: 'Main location',
                  value: business.profile?.description ?? 'Not set'),
              _InfoRow(
                  icon: Icons.phone_outlined,
                  label: 'Contact',
                  value: business.profile?.phone ?? 'Not set'),
              _InfoRow(
                  icon: Icons.email_outlined,
                  label: 'Email',
                  value: business.profile?.email ?? 'Not set'),
            ],
          ),
        ),
        const SizedBox(height: 24),

        if (allBusinesses.length > 1) ...[
          const Text('All Provider Profiles',
              style: TextStyle(fontSize: 16, fontWeight: FontWeight.w900)),
          const SizedBox(height: 8),
          ...allBusinesses.map((b) => ListTile(
                leading: const Icon(Icons.handshake, color: AppColors.green),
                title: Text(b.name),
                subtitle: Text('Status: ${b.status}'),
                trailing: const Icon(Icons.chevron_right),
              )),
          const SizedBox(height: 12),
        ],

        TextButton.icon(
          onPressed: () => context.push('/businesses/register'),
          icon: const Icon(Icons.add, color: AppColors.green),
          label: const Text('Add Another Provider Profile',
              style: TextStyle(
                  color: AppColors.green, fontWeight: FontWeight.w900)),
        ),
      ],
    );
  }
}

class _InfoRow extends StatelessWidget {
  final IconData icon;
  final String label;
  final String value;
  const _InfoRow({
    required this.icon,
    required this.label,
    required this.value,
  });

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 6),
      child: Row(
        children: [
          Icon(icon, size: 16, color: AppColors.textSecondary),
          const SizedBox(width: 8),
          Text('$label: ',
              style: const TextStyle(
                  fontSize: 12,
                  color: AppColors.textSecondary,
                  fontWeight: FontWeight.w600)),
          Expanded(
            child: Text(value,
                style: const TextStyle(fontSize: 13),
                overflow: TextOverflow.ellipsis),
          ),
        ],
      ),
    );
  }
}

class _ProviderAction extends StatelessWidget {
  final IconData icon;
  final String label;
  final Color color;
  final VoidCallback onTap;
  const _ProviderAction({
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

class _ProviderEmptyView extends StatelessWidget {
  final VoidCallback onCreate;
  const _ProviderEmptyView({required this.onCreate});

  @override
  Widget build(BuildContext context) {
    return ListView(
      padding: const EdgeInsets.all(32),
      children: [
        const SizedBox(height: 60),
        const Center(child: BrandMark(size: 100)),
        const SizedBox(height: 24),
        const Text('Welcome to your Provider Dashboard',
            textAlign: TextAlign.center,
            style: TextStyle(fontSize: 22, fontWeight: FontWeight.w900)),
        const SizedBox(height: 12),
        const Text(
          'You haven\'t created a provider profile yet.\nSet up your services to start receiving bookings and inquiries.',
          textAlign: TextAlign.center,
          style: TextStyle(fontSize: 14, color: AppColors.textSecondary),
        ),
        const SizedBox(height: 32),
        ElevatedButton.icon(
          onPressed: onCreate,
          icon: const Icon(Icons.add),
          label: const Text('Create Provider Profile'),
        ),
      ],
    );
  }
}

class _ProviderErrorView extends StatelessWidget {
  final String message;
  final VoidCallback onRetry;
  const _ProviderErrorView({required this.message, required this.onRetry});

  @override
  Widget build(BuildContext context) {
    return ListView(
      padding: const EdgeInsets.all(32),
      children: [
        const SizedBox(height: 60),
        const Icon(Icons.cloud_off, size: 64, color: AppColors.error),
        const SizedBox(height: 16),
        Text('Could not load provider data\n\n$message',
            textAlign: TextAlign.center,
            style: const TextStyle(color: AppColors.textSecondary)),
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