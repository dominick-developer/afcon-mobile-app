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

class BusinessDashboardScreen extends StatefulWidget {
  const BusinessDashboardScreen({super.key});

  @override
  State<BusinessDashboardScreen> createState() =>
      _BusinessDashboardScreenState();
}

class _BusinessDashboardScreenState extends State<BusinessDashboardScreen> {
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
          title: 'Business Dashboard',
          subtitle: primary?.name ?? 'Set up your business',
          headerIcon: Icons.storefront,
          headerColor: AppColors.green,
          navItems: const [
            DashboardNavItem(
                id: 'home', icon: Icons.dashboard_outlined, label: 'Dashboard'),
            DashboardNavItem(
                id: 'profile', icon: Icons.store_outlined, label: 'My Business'),
            DashboardNavItem(
                id: 'products',
                icon: Icons.inventory_2_outlined,
                label: 'Products'),
            DashboardNavItem(
                id: 'orders',
                icon: Icons.receipt_long_outlined,
                label: 'Orders'),
            DashboardNavItem(
                id: 'customers',
                icon: Icons.people_outline,
                label: 'Customers'),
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
                id: 'reviews', icon: Icons.star_outline, label: 'Reviews'),
            DashboardNavItem(
                id: 'settings', icon: Icons.settings_outlined, label: 'Settings'),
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
        icon: Icons.storefront,
        title: 'No business profile yet',
        description:
            'Create your first business profile to start managing products, orders and subscriptions.',
        actionLabel: 'Create Business',
        onAction: () => context.push('/businesses/register'),
      );
    }

    final biz = primary!;
    switch (_selectedNav) {
      case 'profile':
        return _ProfilePage(business: biz, onRefresh: _refresh);
      case 'products':
        return _ProductsPage(business: biz);
      case 'orders':
        return _OrdersPage(business: biz);
      case 'customers':
        return const _ComingSoonPage(
          icon: Icons.people_outline,
          title: 'Customers',
          description:
              'Customer inquiries, contact history and communication tools will appear here once the backend endpoints are ready.',
          accentColor: AppColors.accent,
        );
      case 'marketing':
        return const _ComingSoonPage(
          icon: Icons.campaign_outlined,
          title: 'Marketing',
          description:
              'Promotions, special offers and advertising campaigns will be managed here.',
          accentColor: AppColors.violet,
        );
      case 'analytics':
        return const _ComingSoonPage(
          icon: Icons.analytics_outlined,
          title: 'Analytics',
          description:
              'Product views, sales trends and customer insights will appear here once data is collected.',
          accentColor: AppColors.info,
        );
      case 'subscription':
        return _SubscriptionPage(business: biz);
      case 'reviews':
        return const _ComingSoonPage(
          icon: Icons.star_outline,
          title: 'Reviews',
          description:
              'Customer reviews, ratings and your responses will be managed here.',
          accentColor: AppColors.gold,
        );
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
      color: AppColors.green,
      child: ListView(
        padding: const EdgeInsets.all(20),
        children: [
          Text(
            'Welcome back',
            style: const TextStyle(
                fontSize: 13, color: AppColors.textTertiary),
          ),
          const SizedBox(height: 2),
          Text(
            business.name,
            style: const TextStyle(
                fontSize: 24,
                fontWeight: FontWeight.w900,
                color: AppColors.ink,
                letterSpacing: -0.5),
          ),
          const SizedBox(height: 16),

          // Status banner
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
                          Text('Verification: ',
                              style: TextStyle(
                                  fontWeight: FontWeight.w800,
                                  fontSize: 14,
                                  color: _statusColor())),
                          VerificationBadge(
                              status: business.status, compact: true),
                        ],
                      ),
                      if (business.status.toUpperCase() != 'VERIFIED')
                        const Padding(
                          padding: EdgeInsets.only(top: 4),
                          child: Text(
                            'Some features are limited until verification is complete.',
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
                ? 'Complete your profile and submit verification to unlock all features.'
                : 'Your profile is verified and active.',
          ),
          const SizedBox(height: 24),

          // Overview stats
          const SectionHeader(
            title: 'Overview',
            subtitle: 'Live status from your business profile',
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
                label: 'Categories',
                value: '${business.categories.length}',
                accentColor: AppColors.info,
              ),
              StatCard(
                icon: Icons.trending_up,
                label: 'Profile Score',
                value: '${business.completionPercent}%',
                accentColor: AppColors.green,
              ),
            ],
          ),
          const SizedBox(height: 24),

          // Quick actions
          const SectionHeader(
            title: 'Quick Actions',
            subtitle: 'Jump to your most-used tools',
          ),
          QuickActionGrid(
            children: [
              QuickActionCard(
                icon: Icons.inventory_2_outlined,
                label: 'Products',
                description: 'Manage listings',
                color: AppColors.green,
                onTap: () =>
                    context.push('/marketplace/seller/products/${business.id}'),
              ),
              QuickActionCard(
                icon: Icons.receipt_long_outlined,
                label: 'Orders',
                description: 'Fulfil orders',
                color: AppColors.accent,
                onTap: () =>
                    context.push('/marketplace/seller/orders/${business.id}'),
              ),
              QuickActionCard(
                icon: Icons.calendar_month_outlined,
                label: 'Bookings',
                description: 'Manage reservations',
                color: AppColors.violet,
                onTap: () =>
                    context.push('/provider/bookings/${business.id}'),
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
            title: 'Recent Activity',
            subtitle: 'Latest updates from your business',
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
              title: 'No activity yet',
              description:
                  'Customer inquiries, order updates and reviews will appear here as your business grows.',
            ),
          ),
        ],
      ),
    );
  }
}

// ============================================================
// MY BUSINESS PAGE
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
          shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(20)),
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
                    hintText: 'e.g. Business License',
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
        // Header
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
                        child: const Icon(Icons.storefront,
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
                    const SizedBox(height: 4),
                    VerificationBadge(status: business.status),
                  ],
                ),
              ),
            ],
          ),
        ),
        const SizedBox(height: 16),

        // Info section
        _InfoSection(
          title: 'Business Information',
          rows: [
            _InfoRow(
                label: 'Registration No.',
                value: business.registrationNumber ?? 'Not set'),
            _InfoRow(
                label: 'Status',
                value: business.status),
            _InfoRow(
                label: 'Created',
                value: _formatDate(business.createdAt)),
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
          title: 'Description',
          rows: [
            _InfoRow(
              label: 'About',
              value: business.profile?.description ?? 'No description yet',
            ),
          ],
        ),
        const SizedBox(height: 12),

        _InfoSection(
          title: 'Categories',
          rows: business.categories.isEmpty
              ? [
                  _InfoRow(label: 'Categories', value: 'No categories assigned')
                ]
              : business.categories
                  .map((c) => _InfoRow(label: c.name, value: '✓'))
                  .toList(),
        ),
        const SizedBox(height: 20),

        // Actions
        if (business.status.toUpperCase() != 'VERIFIED')
          ElevatedButton.icon(
            onPressed: () => _showSubmitVerificationDialog(context),
            icon: const Icon(Icons.upload_file),
            label: const Text('Submit Verification Document'),
            style: ElevatedButton.styleFrom(
              backgroundColor: AppColors.green,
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
            foregroundColor: AppColors.green,
            side: const BorderSide(color: AppColors.green),
          ),
        ),
      ],
    );
  }

  String _formatDate(DateTime d) =>
      '${d.day.toString().padLeft(2, '0')}/${d.month.toString().padLeft(2, '0')}/${d.year}';
}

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

// ============================================================
// PRODUCTS PAGE — Links to existing ManageProductsScreen
// ============================================================
class _ProductsPage extends StatelessWidget {
  final Business business;
  const _ProductsPage({required this.business});

  @override
  Widget build(BuildContext context) {
    return ListView(
      padding: const EdgeInsets.all(20),
      children: [
        EmptyState(
          icon: Icons.inventory_2_outlined,
          title: 'Product Management',
          description:
              'Add, edit and manage your product listings. Products you publish will appear in the marketplace for customers to discover.',
          actionLabel: 'Open Product Manager',
          accentColor: AppColors.green,
          onAction: () => context
              .push('/marketplace/seller/products/${business.id}'),
        ),
      ],
    );
  }
}

// ============================================================
// ORDERS PAGE — Links to existing ManageOrdersScreen
// ============================================================
class _OrdersPage extends StatelessWidget {
  final Business business;
  const _OrdersPage({required this.business});

  @override
  Widget build(BuildContext context) {
    return ListView(
      padding: const EdgeInsets.all(20),
      children: [
        EmptyState(
          icon: Icons.receipt_long_outlined,
          title: 'Order Management',
          description:
              'Confirm, process and fulfil customer orders. Track order status from confirmation to delivery.',
          actionLabel: 'Open Order Manager',
          accentColor: AppColors.accent,
          onAction: () =>
              context.push('/marketplace/seller/orders/${business.id}'),
        ),
      ],
    );
  }
}

// ============================================================
// SUBSCRIPTION PAGE — Links to existing SubscriptionPlansScreen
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
                AppColors.gold,
                AppColors.gold.withValues(alpha: 0.7),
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
                'Subscription Plans',
                style: TextStyle(
                  color: Colors.white,
                  fontSize: 20,
                  fontWeight: FontWeight.w900,
                ),
              ),
              const SizedBox(height: 4),
              const Text(
                'Unlock premium features for your business with the right plan.',
                style: TextStyle(color: Colors.white, fontSize: 13),
              ),
              const SizedBox(height: 16),
              ElevatedButton(
                onPressed: () => context
                    .push('/subscriptions/plans/${business.id}'),
                style: ElevatedButton.styleFrom(
                  backgroundColor: Colors.white,
                  foregroundColor: AppColors.gold,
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
            foregroundColor: AppColors.green,
            side: const BorderSide(color: AppColors.green),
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
                leading: const Icon(Icons.store_outlined,
                    color: AppColors.green),
                title: const Text('Business Profile',
                    style: TextStyle(fontWeight: FontWeight.w700)),
                subtitle: Text(business.name),
                trailing: const Icon(Icons.chevron_right),
              ),
              const Divider(height: 1, color: AppColors.border),
              ListTile(
                leading:
                    const Icon(Icons.language, color: AppColors.accent),
                title: const Text('Language',
                    style: TextStyle(fontWeight: FontWeight.w700)),
                subtitle: const Text('English'),
                trailing: const Icon(Icons.chevron_right),
              ),
              const Divider(height: 1, color: AppColors.border),
              ListTile(
                leading: const Icon(Icons.notifications_outlined,
                    color: AppColors.violet),
                title: const Text('Notifications',
                    style: TextStyle(fontWeight: FontWeight.w700)),
                subtitle: const Text('Enabled'),
                trailing: const Icon(Icons.chevron_right),
              ),
              const Divider(height: 1, color: AppColors.border),
              ListTile(
                leading: const Icon(Icons.help_outline,
                    color: AppColors.info),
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
// COMING SOON PAGE (shared)
// ============================================================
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