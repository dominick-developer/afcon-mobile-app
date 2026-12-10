import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import '../../../core/theme/app_colors.dart';
import '../../authentication/data/auth_repository.dart';

class HomeScreen extends StatelessWidget {
  const HomeScreen({super.key});

  Future<void> _logout(BuildContext c) async {
    await AuthRepository().logout();
    if (c.mounted) c.go('/login');
  }

  @override
  Widget build(BuildContext c) => Scaffold(
    body: SafeArea(
      child: Column(
        children: [
          Container(
            padding: const EdgeInsets.all(20),
            color: AppColors.primary,
            child: Row(
              children: [
                const Icon(Icons.sports_soccer, color: Colors.white, size: 32),
                const SizedBox(width: 12),
                const Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text('AFCON PAMOJA',
                          style: TextStyle(color: Colors.white,
                              fontWeight: FontWeight.bold, fontSize: 16)),
                      Text('2027',
                          style: TextStyle(color: AppColors.accent, fontSize: 12)),
                    ],
                  ),
                ),
                IconButton(
                  icon: const Icon(Icons.logout, color: Colors.white),
                  onPressed: () => _logout(c),
                ),
              ],
            ),
          ),
          Expanded(
            child: ListView(
              padding: const EdgeInsets.all(16),
              children: const [
                Text('Karibu!',
                    style: TextStyle(fontSize: 24, fontWeight: FontWeight.bold)),
                SizedBox(height: 8),
                Text('Platform yako ya AFCON 2027 iko tayari.',
                    style: TextStyle(color: AppColors.grey700)),
                SizedBox(height: 24),

                // Section: Football (Sprint 3)
                _SectionHeader(title: '⚽ Football Centre'),
                _Card(title: 'Fixtures & Matches', subtitle: 'Ratiba ya mechi', route: '/football'),
                _Card(title: 'Standings', subtitle: 'Msimamo wa makundi', route: '/football/standings'),
                _Card(title: 'Teams', subtitle: 'Timu zinazoshiriki', route: '/football/teams'),

                SizedBox(height: 16),
                // Section: Tourism (Sprint 4)
                _SectionHeader(title: '🌍 Tourism'),
                _Card(title: 'Explore Destinations', subtitle: 'Vivutio vya TZ, KE, UG', route: '/explore'),
                _Card(title: 'Saved Places', subtitle: 'Mahali ulizohifadhi', route: '/explore/saved'),

                SizedBox(height: 16),
                // Section: Business (Sprint 4)
                _SectionHeader(title: '🏪 Business'),
                _Card(title: 'Business Directory', subtitle: 'Biashara zilizothibitishwa', route: '/businesses'),
                _Card(title: 'Register Business', subtitle: 'Sajili biashara yako', route: '/businesses/register'),
                _Card(title: 'My Businesses', subtitle: 'Biashara zangu', route: '/businesses/mine'),

                SizedBox(height: 16),
                _SectionHeader(title: '🛒 Marketplace'),
                _Card(title: 'Shop Products', subtitle: 'Bidhaa kwa ajili ya AFCON', route: '/marketplace'),
                _Card(title: 'My Cart', subtitle: 'Bidhaa ulizochagua', route: '/marketplace/cart'),
                _Card(title: 'My Orders', subtitle: 'Historia ya orders', route: '/marketplace/orders'),
                _Card(title: 'Seller Dashboard', subtitle: 'Duka lako', route: '/marketplace/seller'),

                SizedBox(height: 16),
                _SectionHeader(title: '🏨 Accommodation'),
                _Card(title: 'Find a Stay', subtitle: 'Hoteli na malazi', route: '/accommodations'),
                _Card(title: 'My Bookings', subtitle: 'Bookings zangu', route: '/bookings/me'),

                SizedBox(height: 16),
                _SectionHeader(title: '🚗 Transport'),
                _Card(title: 'Find Transport', subtitle: 'Teksi, transfer, van', route: '/transport'),
                _Card(title: 'My Requests', subtitle: 'Maombi yangu', route: '/transport/requests/me'),

                SizedBox(height: 16),
                _SectionHeader(title: '📣 Community'),
                _Card(title: 'Community Feed', subtitle: 'Mashabiki wa AFCON', route: '/community'),
                _Card(title: 'Fan Groups', subtitle: 'Vikundi vya mashabiki', route: '/community/groups'),
                _Card(title: 'Predictions', subtitle: 'Tabiri matokeo', route: '/community/predictions'),

                SizedBox(height: 16),
                _SectionHeader(title: '🎉 Events'),
                _Card(title: 'Upcoming Events', subtitle: 'Fan zones, concerts, culture', route: '/events'),
                _Card(title: 'My Events', subtitle: 'Events nilizojisajili', route: '/events/me'),

              ],
            ),
          ),
        ],
      ),
    ),
  );
}

class _SectionHeader extends StatelessWidget {
  final String title;
  const _SectionHeader({required this.title});
  @override
  Widget build(BuildContext c) => Padding(
    padding: const EdgeInsets.only(bottom: 8),
    child: Text(title, style: const TextStyle(fontSize: 16, fontWeight: FontWeight.bold)),
  );
}

class _Card extends StatelessWidget {
  final String title;
  final String subtitle;
  final String? route;
  const _Card({required this.title, required this.subtitle, this.route});

  @override
  Widget build(BuildContext c) => Card(
    margin: const EdgeInsets.only(bottom: 8),
    child: InkWell(
      onTap: route != null ? () => c.go(route!) : null,
      borderRadius: BorderRadius.circular(16),
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Row(
          children: [
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(title, style: const TextStyle(fontSize: 14, fontWeight: FontWeight.w600)),
                  const SizedBox(height: 4),
                  Text(subtitle, style: const TextStyle(color: AppColors.grey700, fontSize: 12)),
                ],
              ),
            ),
            if (route != null)
              const Icon(Icons.arrow_forward_ios, size: 14, color: AppColors.grey400),
          ],
        ),
      ),
    ),
  );
}
