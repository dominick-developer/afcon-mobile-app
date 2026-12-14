import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import '../../../core/theme/app_colors.dart';
import '../../../shared/widgets/dashboard_scaffold.dart';
import '../../businesses/data/business_models.dart';
import '../../businesses/data/business_repository.dart';

class BusinessDashboardScreen extends StatefulWidget {
  const BusinessDashboardScreen({super.key});
  @override
  State<BusinessDashboardScreen> createState() => _BusinessDashboardScreenState();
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

  @override
  Widget build(BuildContext context) {
    return FutureBuilder<List<Business>>(
      future: _future,
      builder: (context, snap) {
        final businesses = snap.data ?? [];
        final primary = businesses.isNotEmpty ? businesses.first : null;

        return DashboardScaffold(
          title: 'Business Dashboard',
          subtitle: primary?.name ?? 'Store',
          headerIcon: Icons.storefront,
          headerColor: AppColors.navy,
          navItems: const [
            DashboardNavItem(id: 'home', icon: Icons.dashboard_outlined, label: 'Dashboard'),
            DashboardNavItem(id: 'profile', icon: Icons.store_outlined, label: 'My Business'),
            DashboardNavItem(id: 'products', icon: Icons.inventory_2_outlined, label: 'Products'),
            DashboardNavItem(id: 'orders', icon: Icons.receipt_long_outlined, label: 'Orders'),
            DashboardNavItem(id: 'customers', icon: Icons.people_outline, label: 'Customers'),
            DashboardNavItem(id: 'marketing', icon: Icons.campaign_outlined, label: 'Marketing'),
            DashboardNavItem(id: 'analytics', icon: Icons.analytics_outlined, label: 'Analytics'),
            DashboardNavItem(id: 'subscription', icon: Icons.workspace_premium_outlined, label: 'Subscription'),
            DashboardNavItem(id: 'reviews', icon: Icons.star_outline, label: 'Reviews'),
            DashboardNavItem(id: 'settings', icon: Icons.settings_outlined, label: 'Settings'),
          ],
          selectedNavId: _selectedNav,
          onNavSelected: (id) => setState(() => _selectedNav = id),
          actions: [
            IconButton(icon: const Icon(Icons.notifications_none, color: AppColors.ink), onPressed: () {}),
            const SizedBox(width: 8),
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
              decoration: BoxDecoration(color: Colors.white, border: Border.all(color: AppColors.border), borderRadius: BorderRadius.circular(20)),
              child: const Row(
                children: [Text('EN', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 12)), Icon(Icons.keyboard_arrow_down, size: 16)],
              ),
            )
          ],
          body: primary == null 
            ? const Center(child: Text("No business found. Please create one."))
            : _buildDashboardContent(primary),
        );
      },
    );
  }

  Widget _buildDashboardContent(Business biz) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        // Header Info
        Row(
          children: [
            Container(
              width: 50, height: 50,
              decoration: BoxDecoration(color: Colors.orange.shade100, borderRadius: BorderRadius.circular(12)),
              child: const Icon(Icons.store, color: Colors.orange),
            ),
            const SizedBox(width: 12),
            Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Text(biz.name, style: const TextStyle(fontSize: 18, fontWeight: FontWeight.w900)),
                    const SizedBox(width: 8),
                    Container(
                      padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
                      decoration: BoxDecoration(color: AppColors.pastelGreen, borderRadius: BorderRadius.circular(6)),
                      child: const Text('Verified', style: TextStyle(color: Colors.green, fontSize: 10, fontWeight: FontWeight.bold)),
                    )
                  ],
                ),
                const SizedBox(height: 4),
                const Row(
                  children: [
                    Icon(Icons.location_on, size: 12, color: AppColors.textSecondary),
                    SizedBox(width: 4),
                    Text('Dar es Salaam, Tanzania', style: TextStyle(fontSize: 12, color: AppColors.textSecondary)),
                  ],
                )
              ],
            )
          ],
        ),
        const SizedBox(height: 32),
        
        // Page Title + Button
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            const Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text('Business Dashboard', style: TextStyle(fontSize: 24, fontWeight: FontWeight.w900)),
                Text('Grow your business with AFCON PAMOJA 2027', style: TextStyle(fontSize: 13, color: AppColors.textSecondary)),
              ],
            ),
            ElevatedButton.icon(
              onPressed: () {},
              icon: const Icon(Icons.add, size: 18),
              label: const Text('Add Product'),
              style: ElevatedButton.styleFrom(
                backgroundColor: AppColors.gold, foregroundColor: AppColors.navy,
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
                padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
              ),
            )
          ],
        ),
        const SizedBox(height: 24),

        // Stats Row
        Row(
          children: [
            _buildStatCard('Total Products', '24', Icons.inventory, Colors.blue, AppColors.pastelBlue),
            const SizedBox(width: 16),
            _buildStatCard('New Orders', '12', Icons.shopping_cart, Colors.green, AppColors.pastelGreen),
            const SizedBox(width: 16),
            _buildStatCard('Pending Orders', '5', Icons.access_time, Colors.orange, AppColors.pastelOrange),
            const SizedBox(width: 16),
            _buildStatCard('Profile Views', '3.2K', Icons.visibility, Colors.purple, AppColors.pastelPurple),
          ],
        ),
        const SizedBox(height: 32),

        // Quick Actions
        const Text('Quick Actions', style: TextStyle(fontSize: 16, fontWeight: FontWeight.w900)),
        const SizedBox(height: 16),
        Row(
          children: [
            _buildQuickAction('Add Product', Icons.add_box, AppColors.pastelBlue, Colors.blue),
            const SizedBox(width: 16),
            _buildQuickAction('Manage Orders', Icons.shopping_bag, AppColors.pastelGreen, Colors.green),
            const SizedBox(width: 16),
            _buildQuickAction('Promote Business', Icons.campaign, AppColors.pastelOrange, Colors.orange),
            const SizedBox(width: 16),
            _buildQuickAction('View Analytics', Icons.bar_chart, AppColors.pastelPurple, Colors.purple),
          ],
        ),
        const SizedBox(height: 32),

        // Bottom Section (Activity & Chart)
        Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Recent Activity
            Expanded(
              flex: 1,
              child: Container(
                padding: const EdgeInsets.all(20),
                decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(16), border: Border.all(color: AppColors.border)),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Text('Recent Activity', style: TextStyle(fontSize: 16, fontWeight: FontWeight.w900)),
                        Text('View All →', style: TextStyle(fontSize: 12, color: Colors.blue, fontWeight: FontWeight.bold)),
                      ],
                    ),
                    const SizedBox(height: 16),
                    _buildActivityItem('New order #ORD-1024', '2 min ago', Icons.receipt, Colors.orange),
                    _buildActivityItem('Customer inquiry', '5 min ago', Icons.message, Colors.blue),
                    _buildActivityItem('Product updated', '10 min ago', Icons.edit, Colors.orange),
                  ],
                ),
              ),
            ),
            const SizedBox(width: 24),
            // Sales Performance Chart
            Expanded(
              flex: 1,
              child: Container(
                padding: const EdgeInsets.all(20),
                decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(16), border: Border.all(color: AppColors.border)),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Text('Business Performance', style: TextStyle(fontSize: 16, fontWeight: FontWeight.w900)),
                        Text('Last 30 Days', style: TextStyle(fontSize: 12, color: AppColors.textSecondary)),
                      ],
                    ),
                    const SizedBox(height: 24),
                    SizedBox(
                      height: 120,
                      child: Row(
                        crossAxisAlignment: CrossAxisAlignment.end,
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          _buildBar(0.4, 'Mon'), _buildBar(0.6, 'Tue'), _buildBar(0.8, 'Wed'),
                          _buildBar(1.0, 'Thu'), _buildBar(0.5, 'Fri'), _buildBar(0.7, 'Sat'), _buildBar(0.9, 'Sun'),
                        ],
                      ),
                    )
                  ],
                ),
              ),
            )
          ],
        )
      ],
    );
  }

  Widget _buildStatCard(String title, String value, IconData icon, Color iconColor, Color bgColor) {
    return Expanded(
      child: Container(
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(16), border: Border.all(color: AppColors.border)),
        child: Row(
          children: [
            Container(
              padding: const EdgeInsets.all(10),
              decoration: BoxDecoration(color: bgColor, borderRadius: BorderRadius.circular(10)),
              child: Icon(icon, color: iconColor, size: 20),
            ),
            const SizedBox(width: 12),
            Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(title, style: const TextStyle(fontSize: 11, color: AppColors.textSecondary, fontWeight: FontWeight.w600)),
                Text(value, style: const TextStyle(fontSize: 20, fontWeight: FontWeight.w900)),
              ],
            )
          ],
        ),
      ),
    );
  }

  Widget _buildQuickAction(String title, IconData icon, Color bgColor, Color iconColor) {
    return Expanded(
      child: Container(
        padding: const EdgeInsets.symmetric(vertical: 20),
        decoration: BoxDecoration(color: bgColor, borderRadius: BorderRadius.circular(16)),
        child: Column(
          children: [
            Icon(icon, color: iconColor, size: 28),
            const SizedBox(height: 12),
            Text(title, style: const TextStyle(fontSize: 12, fontWeight: FontWeight.w800, color: AppColors.ink)),
          ],
        ),
      ),
    );
  }

  Widget _buildActivityItem(String title, String time, IconData icon, Color color) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 16),
      child: Row(
        children: [
          Container(padding: const EdgeInsets.all(8), decoration: BoxDecoration(color: color.withOpacity(0.1), borderRadius: BorderRadius.circular(8)), child: Icon(icon, color: color, size: 16)),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(title, style: const TextStyle(fontSize: 13, fontWeight: FontWeight.w700)),
                Text(time, style: const TextStyle(fontSize: 11, color: AppColors.textSecondary)),
              ],
            ),
          )
        ],
      ),
    );
  }

  Widget _buildBar(double heightFactor, String label) {
    return Column(
      mainAxisAlignment: MainAxisAlignment.end,
      children: [
        Container(
          width: 20,
          height: 100 * heightFactor,
          decoration: BoxDecoration(color: Colors.blue.shade400, borderRadius: BorderRadius.circular(6)),
        ),
        const SizedBox(height: 8),
        Text(label, style: const TextStyle(fontSize: 10, color: AppColors.textSecondary)),
      ],
    );
  }
}