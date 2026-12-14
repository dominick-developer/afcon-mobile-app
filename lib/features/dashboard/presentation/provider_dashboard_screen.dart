import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import '../../../core/theme/app_colors.dart';
import '../../../shared/widgets/dashboard_scaffold.dart';
import '../../businesses/data/business_models.dart';
import '../../businesses/data/business_repository.dart';

class ProviderDashboardScreen extends StatefulWidget {
  const ProviderDashboardScreen({super.key});
  @override
  State<ProviderDashboardScreen> createState() => _ProviderDashboardScreenState();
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

  @override
  Widget build(BuildContext context) {
    return FutureBuilder<List<Business>>(
      future: _future,
      builder: (context, snap) {
        final businesses = snap.data ?? [];
        final primary = businesses.isNotEmpty ? businesses.first : null;

        return DashboardScaffold(
          title: 'Provider Dashboard',
          subtitle: primary?.name ?? 'Provider',
          headerIcon: Icons.handshake,
          headerColor: AppColors.navy,
          navItems: const [
            DashboardNavItem(id: 'home', icon: Icons.dashboard_outlined, label: 'Dashboard'),
            DashboardNavItem(id: 'profile', icon: Icons.badge_outlined, label: 'My Profile'),
            DashboardNavItem(id: 'services', icon: Icons.miscellaneous_services_outlined, label: 'My Services'),
            DashboardNavItem(id: 'bookings', icon: Icons.calendar_month_outlined, label: 'Bookings'),
            DashboardNavItem(id: 'availability', icon: Icons.schedule_outlined, label: 'Availability'),
            DashboardNavItem(id: 'locations', icon: Icons.location_on_outlined, label: 'Locations'),
            DashboardNavItem(id: 'customers', icon: Icons.people_outline, label: 'Customers'),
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
            ? const Center(child: Text("No provider found."))
            : _buildProviderContent(primary),
        );
      },
    );
  }

  Widget _buildProviderContent(Business biz) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        // Hero Banner
        Container(
          width: double.infinity,
          height: 180,
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(20),
            image: const DecorationImage(
              image: NetworkImage('https://images.unsplash.com/photo-1571003123894-1f0594d2b5d9?q=80&w=2000&auto=format&fit=crop'), // Beach/Hotel image
              fit: BoxFit.cover,
            ),
          ),
          child: Container(
            padding: const EdgeInsets.all(24),
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(20),
              gradient: LinearGradient(
                colors: [AppColors.navy.withOpacity(0.8), Colors.transparent],
                begin: Alignment.centerLeft,
                end: Alignment.centerRight,
              ),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                const Text('Deliver great experiences\nfor our visitors', style: TextStyle(color: Colors.white, fontSize: 22, fontWeight: FontWeight.w900, height: 1.2)),
                const SizedBox(height: 12),
                ElevatedButton(
                  onPressed: () {},
                  style: ElevatedButton.styleFrom(backgroundColor: AppColors.gold, foregroundColor: AppColors.navy, shape: const StadiumBorder()),
                  child: const Text('Manage Services →', style: TextStyle(fontWeight: FontWeight.bold)),
                )
              ],
            ),
          ),
        ),
        const SizedBox(height: 32),

        // Provider Info + Stats
        Row(
          children: [
            Container(
              width: 50, height: 50,
              decoration: BoxDecoration(color: Colors.blue.shade100, borderRadius: BorderRadius.circular(12)),
              child: const Icon(Icons.hotel, color: Colors.blue),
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
                const Text('Zanzibar, Tanzania', style: TextStyle(fontSize: 12, color: AppColors.textSecondary)),
              ],
            ),
            const Spacer(),
            Row(
              children: [
                _buildStatCard('Active Services', '8', Icons.bed, Colors.blue, AppColors.pastelBlue),
                const SizedBox(width: 12),
                _buildStatCard('New Requests', '3', Icons.calendar_today, Colors.green, AppColors.pastelGreen),
                const SizedBox(width: 12),
                _buildStatCard('Confirmed', '12', Icons.check_circle, Colors.teal, AppColors.pastelGreen),
                const SizedBox(width: 12),
                _buildStatCard('Rating', '4.8 ★', Icons.star, Colors.orange, AppColors.pastelOrange),
              ],
            )
          ],
        ),
        const SizedBox(height: 32),

        // Activity + Quick Actions
        Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Expanded(
              flex: 1,
              child: Container(
                padding: const EdgeInsets.all(20),
                decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(16), border: Border.all(color: AppColors.border)),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Text('Booking Activity', style: TextStyle(fontSize: 16, fontWeight: FontWeight.w900)),
                    const SizedBox(height: 16),
                    _buildActivityItem('New booking request – Deluxe Room', '2 min ago', Icons.calendar_today, Colors.red),
                    _buildActivityItem('Booking confirmed – Safari Tour', '10 min ago', Icons.check_circle, Colors.blue),
                    _buildActivityItem('Booking completed – City Tour', '1 hour ago', Icons.check_circle_outline, Colors.orange),
                  ],
                ),
              ),
            ),
            const SizedBox(width: 24),
            Expanded(
              flex: 1,
              child: Column(
                children: [
                  const Text('Quick Actions', style: TextStyle(fontSize: 16, fontWeight: FontWeight.w900), textAlign: TextAlign.left),
                  const SizedBox(height: 16),
                  Row(
                    children: [
                      _buildQuickAction('Add Service', Icons.add, Colors.green.shade100, Colors.green),
                      const SizedBox(width: 12),
                      _buildQuickAction('Manage Bookings', Icons.calendar_month, Colors.blue.shade100, Colors.blue),
                    ],
                  ),
                  const SizedBox(height: 12),
                  Row(
                    children: [
                      _buildQuickAction('Update Availability', Icons.access_time, Colors.orange.shade100, Colors.orange),
                      const SizedBox(width: 12),
                      _buildQuickAction('View Reviews', Icons.star, Colors.purple.shade100, Colors.purple),
                    ],
                  ),
                ],
              ),
            )
          ],
        )
      ],
    );
  }

  Widget _buildStatCard(String title, String value, IconData icon, Color iconColor, Color bgColor) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(16), border: Border.all(color: AppColors.border)),
      child: Row(
        children: [
          Container(padding: const EdgeInsets.all(8), decoration: BoxDecoration(color: bgColor, borderRadius: BorderRadius.circular(8)), child: Icon(icon, color: iconColor, size: 18)),
          const SizedBox(width: 12),
          Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(title, style: const TextStyle(fontSize: 10, color: AppColors.textSecondary, fontWeight: FontWeight.w600)),
              Text(value, style: const TextStyle(fontSize: 16, fontWeight: FontWeight.w900)),
            ],
          )
        ],
      ),
    );
  }

  Widget _buildQuickAction(String title, IconData icon, Color bgColor, Color iconColor) {
    return Expanded(
      child: Container(
        padding: const EdgeInsets.symmetric(vertical: 16),
        decoration: BoxDecoration(color: bgColor, borderRadius: BorderRadius.circular(16)),
        child: Column(
          children: [
            Icon(icon, color: iconColor, size: 24),
            const SizedBox(height: 8),
            Text(title, style: const TextStyle(fontSize: 11, fontWeight: FontWeight.w800, color: AppColors.ink), textAlign: TextAlign.center),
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
          Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [Text(title, style: const TextStyle(fontSize: 12, fontWeight: FontWeight.w700)), Text(time, style: const TextStyle(fontSize: 10, color: AppColors.textSecondary))])),
        ],
      ),
    );
  }
}