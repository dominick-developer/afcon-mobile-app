import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import '../../../core/theme/app_colors.dart';
import '../../../shared/widgets/dashboard_scaffold.dart';
import '../../../shared/widgets/stat_card.dart';
import '../../../shared/widgets/quick_action_card.dart';
import '../../../shared/widgets/section_header.dart';
import '../../../shared/widgets/empty_state.dart';
import '../../../shared/widgets/error_state.dart';
import '../../../shared/widgets/verification_badge.dart';
import '../../../shared/widgets/profile_completion_card.dart';
import '../../authentication/data/auth_repository.dart';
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
  String _selectedNav = 'home';

  @override
  void initState() {
    super.initState();
    _future = _repo.getMyBusinesses();
  }

  Future<void> _refresh() async {
    setState(() => _future = _repo.getMyBusinesses());
    await _future;
  }

  Future<void> _handleLogout() async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (c) => AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
        title: const Text('Logout'),
        content: const Text('Are you sure you want to logout?'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(c, false),
            child: const Text('Cancel'),
          ),
          TextButton(
            onPressed: () => Navigator.pop(c, true),
            child: const Text('Logout',
                style: TextStyle(color: AppColors.error)),
          ),
        ],
      ),
    );
    if (confirmed != true) return;
    await AuthRepository().logout();
    if (mounted) context.go('/login');
  }

  @override
  Widget build(BuildContext context) {
    return FutureBuilder<List<Business>>(
      future: _future,
      builder: (context, snap) {
        final businesses = snap.data ?? const <Business>[];
        final primary = businesses.isNotEmpty ? businesses.first : null;

        return DashboardScaffold(
          title: 'Provider Dashboard',
          subtitle: primary?.name ?? 'Set up your provider profile',
          headerIcon: Icons.handshake_outlined,
          headerColor: AppColors.violet,
          navItems: const [
            DashboardNavItem(
                id: 'home',
                icon: Icons.dashboard_outlined,
                label: 'Dashboard'),
            DashboardNavItem(
                id: 'profile',
                icon: Icons.badge_outlined,
                label: 'My Profile'),
            DashboardNavItem(
                id: 'services',
                icon: Icons.miscellaneous_services_outlined,
                label: 'My Services'),
            DashboardNavItem(
                id: 'bookings',
                icon: Icons.calendar_month_outlined,
                label: 'Bookings'),
            DashboardNavItem(
                id: 'availability',
                icon: Icons.schedule_outlined,
                label: 'Availability'),
            DashboardNavItem(
                id: 'locations',
                icon: Icons.location_on_outlined,
                label: 'Locations'),
            DashboardNavItem(
                id: 'customers',
                icon: Icons.people_outline,
                label: 'Customers'),
            DashboardNavItem(
                id: 'reviews',
                icon: Icons.star_outline,
                label: 'Reviews'),
            DashboardNavItem(
                id: 'marketing',
                icon: Icons.campaign_outlined,
                label: 'Marketing'),
            DashboardNavItem(
                id: 'analytics',
                icon: Icons.analytics_outlined,
                label: 'Analytics'),
            DashboardNavItem(
                id: 'subscription',
                icon: Icons.workspace_premium_outlined,
                label: 'Subscription'),
            DashboardNavItem(
                id: 'settings',
                icon: Icons.settings_outlined,
                label: 'Settings'),
          ],
          selectedNavId: _selectedNav,
          onNavSelected: (id) => setState(() => _selectedNav = id),
          actions: [
            IconButton(
              icon: const Icon(Icons.refresh),
              onPressed: _refresh,
              tooltip: 'Refresh',
            ),
            IconButton(
              icon: const Icon(Icons.logout),
              onPressed: _handleLogout,
              tooltip: 'Logout',
            ),
          ],
          body: _buildBody(snap, businesses, primary),
        );
      },
    );
  }

  Widget _buildBody(
    AsyncSnapshot<List<Business>> snap,
    List<Business> businesses,
    Business? primary,
  ) {
    if (snap.connectionState == ConnectionState.waiting) {
      return const LoadingState();
    }
    if (snap.hasError) {
      return ErrorState(
        message: snap.error.toString(),
        onRetry: _refresh,
      );
    }
    if (businesses.isEmpty) {
      return EmptyState(
        icon: Icons.handshake_outlined,
        title: 'No provider profile yet',
        description:
            'Create your provider profile to start offering services, receiving bookings and managing availability.',
        actionLabel: 'Create Provider Profile',
        accentColor: AppColors.violet,
        onAction: () => context.push('/providers/register'),
      );
    }

    final biz = primary!;
    switch (_selectedNav) {
      case 'profile':
        return _ProfilePage(business: biz, onRefresh: _refresh);
      case 'services':
        return _ServicesPage(business: biz);
      case 'bookings':
        return _BookingsPage(business: biz);
      case 'availability':
        return const _ComingSoonPage(
          icon: Icons.schedule_outlined,
          title: 'Availability',
          description:
              'Manage working hours, service availability windows and capacity. Category-specific availability fields will appear here once endpoints are ready.',
          accentColor: AppColors.info,
        );
      case 'locations':
        return _LocationsPage(business: biz);
      case 'customers':
        return const _ComingSoonPage(
          icon: Icons.people_outline,
          title: 'Customers',
          description:
              'Customer inquiries, booking history and contact records will appear here once the backend endpoints are ready.',
          accentColor: AppColors.accent,
        );
      case 'reviews':
        return const _ComingSoonPage(
          icon: Icons.star_outline,
          title: 'Reviews',
          description:
              'Customer reviews, ratings and your responses will be managed here. Providers cannot remove legitimate negative feedback.',
          accentColor: AppColors.gold,
        );
      case 'marketing':
        return const _ComingSoonPage(
          icon: Icons.campaign_outlined,
          title: 'Marketing',
          description:
              'Promotions, special offers and advertising campaigns for your services.',
          accentColor: AppColors.violet,
        );
      case 'analytics':
        return const _ComingSoonPage(
          icon: Icons.analytics_outlined,
          title: 'Analytics',
          description:
              'Service views, booking conversion and customer insights will appear here once data is collected.',
          accentColor: AppColors.info,
        );
      case 'subscription':
        return _SubscriptionPage(business: biz);
      case 'settings':
        return _SettingsPage(business: biz, onLogout: _handleLogout);
      case 'home':
      default:
        return _HomePage(business: biz, onRefresh: _refresh);
    }
  }
}

// ============================================================
// HOME PAGE
// ============================================================
class _HomePage extends StatelessWidget {
  final Business business;
  final Future<void> Function() onRefresh;
  const _HomePage({required this.business, required this.onRefresh});

  Color _statusColor() {
    switch (business.status.toUpperCase()) {
      case 'VERIFIED':
        return AppColors.success;
      case 'REJECTED':
      case 'SUSPENDED':
        return AppColors.error;
      default:
        return AppColors.warning;
    }
  }

  @override
  Widget build(BuildContext context) {
    return RefreshIndicator(
      onRefresh: onRefresh,
      color: AppColors.violet,
      child: ListView(
        padding: const EdgeInsets.all(20),
        children: [
          const Text(
            'Welcome back',
            style: TextStyle(fontSize: 13, color: AppColors.textTertiary),
          ),
          const SizedBox(height: 2),
          Text(
            business.name,
            style: const TextStyle(
              fontSize: 24,
              fontWeight: FontWeight.w900,
              color: AppColors.ink,
              letterSpacing: -0.5,
            ),
          ),
          const SizedBox(height: 16),

          // Verification banner
          Container(
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              color: _statusColor().withValues(alpha: 0.08),
              borderRadius: BorderRadius.circular(16),
              border:
                  Border.all(color: _statusColor().withValues(alpha: 0.25)),
            ),
            child: Row(
              children: [
                Icon(Icons.verified_user_outlined,
                    color: _statusColor(), size: 28),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        children: [
                          Text(
                            'Provider Status: ',
                            style: TextStyle(
                              fontWeight: FontWeight.w800,
                              fontSize: 14,
                              color: _statusColor(),
                            ),
                          ),
                          VerificationBadge(
                              status: business.status, compact: true),
                        ],
                      ),
                      if (business.status.toUpperCase() != 'VERIFIED')
                        const Padding(
                          padding: EdgeInsets.only(top: 4),
                          child: Text(
                            'Some service features are limited until verification is complete.',
                            style: TextStyle(fontSize: 12),
                          ),
                        ),
                    ],
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 12),

          ProfileCompletionCard(
            percent: business.completionPercent,
            hint: business.status.toUpperCase() != 'VERIFIED'
                ? 'Complete your profile and submit verification to start offering services.'
                : 'Your profile is verified and active.',
          ),
          const SizedBox(height: 24),

          // Overview stats
          const SectionHeader(
            title: 'Overview',
            subtitle: 'Live provider status',
          ),
          StatGrid(
            children: [
              StatCard(
                icon: Icons.pending_actions,
                label: 'Pending Verifications',
                value: '${business.pendingVerifications}',
                accentColor: AppColors.warning,
              ),
              StatCard(
                icon: Icons.check_circle_outline,
                label: 'Account Status',
                value: business.status,
                accentColor: _statusColor(),
              ),
              StatCard(
                icon: Icons.category_outlined,
                label: 'Service Categories',
                value: '${business.categories.length}',
                accentColor: AppColors.violet,
              ),
              StatCard(
                icon: Icons.trending_up,
                label: 'Profile Score',
                value: '${business.completionPercent}%',
                accentColor: AppColors.success,
              ),
            ],
          ),
          const SizedBox(height: 24),

          // Quick actions
          const SectionHeader(
            title: 'Quick Actions',
            subtitle: 'Your most-used provider tools',
          ),
          QuickActionGrid(
            children: [
              QuickActionCard(
                icon: Icons.calendar_month_outlined,
                label: 'Bookings',
                description: 'Manage reservations',
                color: AppColors.green,
                onTap: () =>
                    context.push('/provider/bookings/${business.id}'),
              ),
              QuickActionCard(
                icon: Icons.local_taxi_outlined,
                label: 'Transport',
                description: 'Manage transport',
                color: AppColors.accent,
                onTap: () =>
                    context.push('/provider/transport/${business.id}'),
              ),
              QuickActionCard(
                icon: Icons.hotel_outlined,
                label: 'Accommodation',
                description: 'Manage stays',
                color: AppColors.violet,
                onTap: () => context.push('/accommodations'),
              ),
              QuickActionCard(
                icon: Icons.workspace_premium_outlined,
                label: 'Subscription',
                description: 'Manage plan',
                color: AppColors.gold,
                onTap: () =>
                    context.push('/subscriptions/plans/${business.id}'),
              ),
            ],
          ),
          const SizedBox(height: 24),

          // Activity
          const SectionHeader(
            title: 'Booking Activity',
            subtitle: 'Latest updates from your services',
          ),
          Container(
            padding: const EdgeInsets.symmetric(vertical: 24),
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(16),
              border: Border.all(color: AppColors.border),
            ),
            child: const EmptyState(
              icon: Icons.timeline,
              title: 'No bookings yet',
              description:
                  'When customers request your services, their bookings will appear here.',
            ),
          ),
        ],
      ),
    );
  }
}

// ============================================================
// MY PROFILE PAGE
// ============================================================
class _ProfilePage extends StatelessWidget {
  final Business business;
  final Future<void> Function() onRefresh;
  const _ProfilePage({required this.business, required this.onRefresh});

  Future<void> _showSubmitVerificationDialog(BuildContext context) async {
    final docTypeCtrl = TextEditingController();
    final docRefCtrl = TextEditingController();
    final formKey = GlobalKey<FormState>();
    bool submitting = false;

    final result = await showDialog<bool>(
      context: context,
      builder: (c) => StatefulBuilder(
        builder: (c, setDialogState) => AlertDialog(
          shape:
              RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
          title: const Text('Submit Verification'),
          content: Form(
            key: formKey,
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                const Text(
                  'Submit a verification document for review.',
                  style: TextStyle(fontSize: 13),
                ),
                const SizedBox(height: 16),
                TextFormField(
                  controller: docTypeCtrl,
                  decoration: const InputDecoration(
                    labelText: 'Document Type',
                    hintText: 'e.g. Operating License',
                  ),
                  validator: (v) =>
                      v == null || v.trim().isEmpty ? 'Required' : null,
                ),
                const SizedBox(height: 12),
                TextFormField(
                  controller: docRefCtrl,
                  decoration: const InputDecoration(
                    labelText: 'Document Reference',
                    hintText: 'URL, ID or reference',
                  ),
                  validator: (v) =>
                      v == null || v.trim().isEmpty ? 'Required' : null,
                ),
              ],
            ),
          ),
          actions: [
            TextButton(
              onPressed: submitting ? null : () => Navigator.pop(c, false),
              child: const Text('Cancel'),
            ),
            ElevatedButton(
              onPressed: submitting
                  ? null
                  : () async {
                      if (!formKey.currentState!.validate()) return;
                      setDialogState(() => submitting = true);
                      try {
                        await BusinessRepository().submitVerification(
                          businessId: business.id,
                          documentType: docTypeCtrl.text.trim(),
                          documentReference: docRefCtrl.text.trim(),
                        );
                        if (c.mounted) Navigator.pop(c, true);
                      } catch (e) {
                        if (c.mounted) {
                          ScaffoldMessenger.of(c).showSnackBar(
                            SnackBar(content: Text('Failed: $e')),
                          );
                        }
                        setDialogState(() => submitting = false);
                      }
                    },
              style: ElevatedButton.styleFrom(
                backgroundColor: AppColors.violet,
                foregroundColor: Colors.white,
              ),
              child: submitting
                  ? const SizedBox(
                      width: 16,
                      height: 16,
                      child: CircularProgressIndicator(
                          strokeWidth: 2, color: Colors.white),
                    )
                  : const Text('Submit'),
            ),
          ],
        ),
      ),
    );

    if (result == true) {
      await onRefresh();
      if (context.mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('Verification submitted successfully'),
            backgroundColor: AppColors.success,
          ),
        );
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return ListView(
      padding: const EdgeInsets.all(20),
      children: [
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
                        color: AppColors.violet.withValues(alpha: 0.12),
                        child: const Icon(Icons.handshake,
                            color: AppColors.violet, size: 28),
                      ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      business.name,
                      style: const TextStyle(
                          fontSize: 18, fontWeight: FontWeight.w900),
                    ),
                    const SizedBox(height: 4),
                    VerificationBadge(status: business.status),
                  ],
                ),
              ),
            ],
          ),
        ),
        const SizedBox(height: 16),

        _InfoSection(
          title: 'Provider Information',
          rows: [
            _InfoRow(
                label: 'Registration No.',
                value: business.registrationNumber ?? 'Not set'),
            _InfoRow(label: 'Status', value: business.status),
            _InfoRow(
                label: 'Created', value: _formatDate(business.createdAt)),
          ],
        ),
        const SizedBox(height: 12),

        _InfoSection(
          title: 'Contact Information',
          rows: [
            _InfoRow(
                label: 'Phone', value: business.profile?.phone ?? 'Not set'),
            _InfoRow(
                label: 'Email', value: business.profile?.email ?? 'Not set'),
            _InfoRow(
                label: 'Website',
                value: business.profile?.website ?? 'Not set'),
          ],
        ),
        const SizedBox(height: 12),

        _InfoSection(
          title: 'About',
          rows: [
            _InfoRow(
              label: 'Description',
              value: business.profile?.description ?? 'No description yet',
            ),
          ],
        ),
        const SizedBox(height: 12),

        _InfoSection(
          title: 'Service Categories',
          rows: business.categories.isEmpty
              ? [
                  _InfoRow(
                      label: 'Categories',
                      value: 'No categories assigned')
                ]
              : business.categories
                  .map((c) => _InfoRow(label: c.name, value: 'âœ“'))
                  .toList(),
        ),
        const SizedBox(height: 20),

        if (business.status.toUpperCase() != 'VERIFIED')
          ElevatedButton.icon(
            onPressed: () => _showSubmitVerificationDialog(context),
            icon: const Icon(Icons.upload_file),
            label: const Text('Submit Verification Document'),
            style: ElevatedButton.styleFrom(
              backgroundColor: AppColors.violet,
              foregroundColor: Colors.white,
              minimumSize: const Size.fromHeight(52),
              shape: const StadiumBorder(),
            ),
          ),
        const SizedBox(height: 8),
        OutlinedButton.icon(
          onPressed: () => context.push('/businesses/${business.id}'),
          icon: const Icon(Icons.visibility_outlined),
          label: const Text('View Public Profile'),
          style: OutlinedButton.styleFrom(
            minimumSize: const Size.fromHeight(52),
            shape: const StadiumBorder(),
            foregroundColor: AppColors.violet,
            side: const BorderSide(color: AppColors.violet),
          ),
        ),
      ],
    );
  }

  String _formatDate(DateTime d) =>
      '${d.day.toString().padLeft(2, '0')}/${d.month.toString().padLeft(2, '0')}/${d.year}';
}

// ============================================================
// MY SERVICES PAGE
// ============================================================
class _ServicesPage extends StatelessWidget {
  final Business business;
  const _ServicesPage({required this.business});

  @override
  Widget build(BuildContext context) {
    return ListView(
      padding: const EdgeInsets.all(20),
      children: [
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
              const Text(
                'Choose a service type to manage',
                style: TextStyle(
                    fontSize: 15, fontWeight: FontWeight.w900),
              ),
              const SizedBox(height: 4),
              const Text(
                'Your provider category determines which modules you can use.',
                style: TextStyle(
                    fontSize: 12, color: AppColors.textTertiary),
              ),
              const SizedBox(height: 16),
              _ServiceTypeCard(
                icon: Icons.local_taxi_outlined,
                title: 'Transport Services',
                description:
                    'Manage vehicles, routes, capacity and transport requests.',
                color: AppColors.accent,
                onTap: () => context
                    .push('/provider/transport/${business.id}'),
              ),
              const SizedBox(height: 10),
              _ServiceTypeCard(
                icon: Icons.hotel_outlined,
                title: 'Accommodation',
                description:
                    'Manage rooms, units, rates and availability for guests.',
                color: AppColors.violet,
                onTap: () => context.push('/accommodations'),
              ),
              const SizedBox(height: 10),
              _ServiceTypeCard(
                icon: Icons.calendar_month_outlined,
                title: 'Bookings Overview',
                description:
                    'See all incoming and confirmed bookings across services.',
                color: AppColors.green,
                onTap: () =>
                    context.push('/provider/bookings/${business.id}'),
              ),
            ],
          ),
        ),
        const SizedBox(height: 24),
        const SectionHeader(
          title: 'Coming soon',
          subtitle: 'These modules are being built',
        ),
        Container(
          padding: const EdgeInsets.all(16),
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(16),
            border: Border.all(color: AppColors.border),
          ),
          child: Column(
            children: [
              _ComingSoonRow(
                  icon: Icons.tour_outlined,
                  label: 'Tour Packages',
                  color: AppColors.violet),
              const Divider(height: 20, color: AppColors.border),
              _ComingSoonRow(
                  icon: Icons.person_pin_circle_outlined,
                  label: 'Tour Guide Profile',
                  color: AppColors.green),
              const Divider(height: 20, color: AppColors.border),
              _ComingSoonRow(
                  icon: Icons.event_outlined,
                  label: 'Event Organization',
                  color: AppColors.gold),
            ],
          ),
        ),
      ],
    );
  }
}

class _ServiceTypeCard extends StatelessWidget {
  final IconData icon;
  final String title;
  final String description;
  final Color color;
  final VoidCallback onTap;
  const _ServiceTypeCard({
    required this.icon,
    required this.title,
    required this.description,
    required this.color,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return Material(
      color: Colors.transparent,
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(12),
        child: Container(
          padding: const EdgeInsets.all(14),
          decoration: BoxDecoration(
            color: color.withValues(alpha: 0.06),
            borderRadius: BorderRadius.circular(12),
            border: Border.all(color: color.withValues(alpha: 0.2)),
          ),
          child: Row(
            children: [
              Container(
                padding: const EdgeInsets.all(10),
                decoration: BoxDecoration(
                  color: color.withValues(alpha: 0.15),
                  borderRadius: BorderRadius.circular(10),
                ),
                child: Icon(icon, color: color, size: 20),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      title,
                      style: const TextStyle(
                        fontSize: 14,
                        fontWeight: FontWeight.w900,
                        color: AppColors.ink,
                      ),
                    ),
                    const SizedBox(height: 2),
                    Text(
                      description,
                      style: const TextStyle(
                        fontSize: 11,
                        color: AppColors.textTertiary,
                      ),
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                    ),
                  ],
                ),
              ),
              const Icon(Icons.chevron_right,
                  color: AppColors.textTertiary),
            ],
          ),
        ),
      ),
    );
  }
}

class _ComingSoonRow extends StatelessWidget {
  final IconData icon;
  final String label;
  final Color color;
  const _ComingSoonRow({
    required this.icon,
    required this.label,
    required this.color,
  });

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Icon(icon, color: color, size: 20),
        const SizedBox(width: 12),
        Expanded(
          child: Text(
            label,
            style: const TextStyle(
              fontSize: 13,
              fontWeight: FontWeight.w700,
              color: AppColors.ink,
            ),
          ),
        ),
        Container(
          padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
          decoration: BoxDecoration(
            color: AppColors.warning.withValues(alpha: 0.15),
            borderRadius: BorderRadius.circular(6),
          ),
          child: const Text(
            'Soon',
            style: TextStyle(
              fontSize: 10,
              fontWeight: FontWeight.w900,
              color: AppColors.warning,
            ),
          ),
        ),
      ],
    );
  }
}

// ============================================================
// BOOKINGS PAGE
// ============================================================
class _BookingsPage extends StatelessWidget {
  final Business business;
  const _BookingsPage({required this.business});

  @override
  Widget build(BuildContext context) {
    return ListView(
      padding: const EdgeInsets.all(20),
      children: [
        EmptyState(
          icon: Icons.calendar_month_outlined,
          title: 'Booking Management',
          description:
              'Receive, accept and manage customer bookings. Update status, communicate with customers and track booking history.',
          actionLabel: 'Open Booking Manager',
          accentColor: AppColors.green,
          onAction: () =>
              context.push('/provider/bookings/${business.id}'),
        ),
      ],
    );
  }
}

// ============================================================
// LOCATIONS PAGE
// ============================================================
class _LocationsPage extends StatelessWidget {
  final Business business;
  const _LocationsPage({required this.business});

  @override
  Widget build(BuildContext context) {
    return ListView(
      padding: const EdgeInsets.all(20),
      children: [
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
              const Row(
                children: [
                  Icon(Icons.location_on_outlined,
                      color: AppColors.violet, size: 20),
                  SizedBox(width: 8),
                  Text(
                    'Service Locations',
                    style: TextStyle(
                        fontSize: 15, fontWeight: FontWeight.w900),
                  ),
                ],
              ),
              const SizedBox(height: 12),
              _LocationRow(
                label: 'Primary Address',
                value: business.profile?.description ?? 'Not set',
              ),
              const Divider(height: 20, color: AppColors.border),
              _LocationRow(
                label: 'Service Coverage',
                value: 'Set coverage areas for your services',
              ),
              const SizedBox(height: 12),
              const Text(
                'Additional branches and map-based selection coming soon.',
                style: TextStyle(
                    fontSize: 11, color: AppColors.textTertiary),
              ),
            ],
          ),
        ),
      ],
    );
  }
}

class _LocationRow extends StatelessWidget {
  final String label;
  final String value;
  const _LocationRow({required this.label, required this.value});

  @override
  Widget build(BuildContext context) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        SizedBox(
          width: 120,
          child: Text(
            label,
            style: const TextStyle(
              fontSize: 12,
              color: AppColors.textTertiary,
              fontWeight: FontWeight.w600,
            ),
          ),
        ),
        Expanded(
          child: Text(
            value,
            style: const TextStyle(
              fontSize: 13,
              color: AppColors.ink,
              fontWeight: FontWeight.w600,
            ),
          ),
        ),
      ],
    );
  }
}

// ============================================================
// SUBSCRIPTION PAGE
// ============================================================
class _SubscriptionPage extends StatelessWidget {
  final Business business;
  const _SubscriptionPage({required this.business});

  @override
  Widget build(BuildContext context) {
    return ListView(
      padding: const EdgeInsets.all(20),
      children: [
        Container(
          padding: const EdgeInsets.all(20),
          decoration: BoxDecoration(
            gradient: LinearGradient(
              colors: [
                AppColors.violet,
                AppColors.violet.withValues(alpha: 0.7),
              ],
            ),
            borderRadius: BorderRadius.circular(20),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Icon(Icons.workspace_premium,
                  color: Colors.white, size: 32),
              const SizedBox(height: 12),
              const Text(
                'Provider Subscription',
                style: TextStyle(
                  color: Colors.white,
                  fontSize: 20,
                  fontWeight: FontWeight.w900,
                ),
              ),
              const SizedBox(height: 4),
              const Text(
                'Unlock premium provider features with the right plan.',
                style: TextStyle(color: Colors.white, fontSize: 13),
              ),
              const SizedBox(height: 16),
              ElevatedButton(
                onPressed: () => context
                    .push('/subscriptions/plans/${business.id}'),
                style: ElevatedButton.styleFrom(
                  backgroundColor: Colors.white,
                  foregroundColor: AppColors.violet,
                  minimumSize: const Size.fromHeight(48),
                  shape: const StadiumBorder(),
                ),
                child: const Text('View Plans',
                    style: TextStyle(fontWeight: FontWeight.w900)),
              ),
            ],
          ),
        ),
        const SizedBox(height: 16),
        OutlinedButton.icon(
          onPressed: () =>
              context.push('/subscriptions/me/${business.id}'),
          icon: const Icon(Icons.receipt_long),
          label: const Text('My Current Subscription'),
          style: OutlinedButton.styleFrom(
            minimumSize: const Size.fromHeight(52),
            shape: const StadiumBorder(),
            foregroundColor: AppColors.violet,
            side: const BorderSide(color: AppColors.violet),
          ),
        ),
      ],
    );
  }
}

// ============================================================
// SETTINGS PAGE
// ============================================================
class _SettingsPage extends StatelessWidget {
  final Business business;
  final VoidCallback onLogout;
  const _SettingsPage({required this.business, required this.onLogout});

  @override
  Widget build(BuildContext context) {
    return ListView(
      padding: const EdgeInsets.all(20),
      children: [
        Container(
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(16),
            border: Border.all(color: AppColors.border),
          ),
          child: Column(
            children: [
              ListTile(
                leading: const Icon(Icons.badge_outlined,
                    color: AppColors.violet),
                title: const Text('Provider Profile',
                    style: TextStyle(fontWeight: FontWeight.w700)),
                subtitle: Text(business.name),
                trailing: const Icon(Icons.chevron_right),
              ),
              const Divider(height: 1, color: AppColors.border),
              ListTile(
                leading: const Icon(Icons.language,
                    color: AppColors.accent),
                title: const Text('Language',
                    style: TextStyle(fontWeight: FontWeight.w700)),
                subtitle: const Text('English'),
                trailing: const Icon(Icons.chevron_right),
              ),
              const Divider(height: 1, color: AppColors.border),
              ListTile(
                leading: const Icon(Icons.notifications_outlined,
                    color: AppColors.info),
                title: const Text('Notifications',
                    style: TextStyle(fontWeight: FontWeight.w700)),
                subtitle: const Text('Enabled'),
                trailing: const Icon(Icons.chevron_right),
              ),
              const Divider(height: 1, color: AppColors.border),
              ListTile(
                leading: const Icon(Icons.help_outline,
                    color: AppColors.success),
                title: const Text('Help & Support',
                    style: TextStyle(fontWeight: FontWeight.w700)),
                trailing: const Icon(Icons.chevron_right),
              ),
            ],
          ),
        ),
        const SizedBox(height: 20),
        OutlinedButton.icon(
          onPressed: onLogout,
          icon: const Icon(Icons.logout, color: AppColors.error),
          label: const Text('Logout',
              style: TextStyle(color: AppColors.error)),
          style: OutlinedButton.styleFrom(
            minimumSize: const Size.fromHeight(52),
            shape: const StadiumBorder(),
            side: const BorderSide(color: AppColors.error),
          ),
        ),
      ],
    );
  }
}

// ============================================================
// SHARED COMPONENTS
// ============================================================
class _InfoSection extends StatelessWidget {
  final String title;
  final List<Widget> rows;
  const _InfoSection({required this.title, required this.rows});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: AppColors.border),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(title,
              style: const TextStyle(
                  fontSize: 14, fontWeight: FontWeight.w900)),
          const SizedBox(height: 10),
          ...rows,
        ],
      ),
    );
  }
}

class _InfoRow extends StatelessWidget {
  final String label;
  final String value;
  const _InfoRow({required this.label, required this.value});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 6),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          SizedBox(
            width: 110,
            child: Text(
              label,
              style: const TextStyle(
                fontSize: 12,
                color: AppColors.textTertiary,
                fontWeight: FontWeight.w600,
              ),
            ),
          ),
          Expanded(
            child: Text(
              value,
              style: const TextStyle(
                fontSize: 13,
                color: AppColors.ink,
                fontWeight: FontWeight.w600,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _ComingSoonPage extends StatelessWidget {
  final IconData icon;
  final String title;
  final String description;
  final Color accentColor;
  const _ComingSoonPage({
    required this.icon,
    required this.title,
    required this.description,
    this.accentColor = AppColors.info,
  });

  @override
  Widget build(BuildContext context) {
    return ListView(
      padding: const EdgeInsets.all(20),
      children: [
        EmptyState(
          icon: icon,
          title: title,
          description: description,
          accentColor: accentColor,
        ),
      ],
    );
  }
}