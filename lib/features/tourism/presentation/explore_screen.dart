import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import '../../../core/theme/app_colors.dart';
import 'featured_destinations_section.dart';

class ExploreScreen extends StatefulWidget {
  const ExploreScreen({super.key});
  @override
  State<ExploreScreen> createState() => _ExploreScreenState();
}

class _ExploreScreenState extends State<ExploreScreen> {
  String _selectedCountry = 'TZ';
  final _searchCtrl = TextEditingController();

  static const _countries = [
    ('TZ', 'Tanzania', '🇹🇿'),
    ('KE', 'Kenya', '🇰🇪'),
    ('UG', 'Uganda', '🇺🇬'),
  ];

  static const _groups = [
    {
      'name': 'Discover',
      'icon': Icons.explore,
      'accentColor': Color(0xFF0878D1),
      'items': [
        ('Destinations', Icons.landscape, '/explore/country/TZ?name=Tanzania&flag=%F0%9F%87%B9%F0%9F%87%BF', Color(0xFF0878D1), 'Explore national parks, beaches, mountains and more'),
        ('Businesses', Icons.storefront, '/businesses', Color(0xFF079B62), 'Find local businesses and services'),
        ('Tour Guides', Icons.person_pin_circle, '/tour-guides', Color(0xFF8B5CF6), 'Book professional local guides'),
      ],
    },
    {
      'name': 'Stay & Travel',
      'icon': Icons.hotel,
      'accentColor': Color(0xFF079B62),
      'items': [
        ('Accommodation', Icons.bed, '/accommodations', Color(0xFFF97316), 'Hotels, lodges and guest houses'),
        ('Transport', Icons.directions_car, '/transport', Color(0xFFD97706), 'Car rentals, taxis and transfers'),
        ('Travel Info', Icons.info, '/explore', Color(0xFF0284C7), 'Visa, currency, weather and tips'),
      ],
    },
    {
      'name': 'Eat & Connect',
      'icon': Icons.restaurant,
      'accentColor': Color(0xFFF97316),
      'items': [
        ('Food & Restaurants', Icons.restaurant, '/explore', Color(0xFFDB2777), 'Local food, cafes and restaurants'),
        ('Community', Icons.people, '/community', Color(0xFF079B62), 'Connect with other football fans'),
        ('Marketplace', Icons.shopping_cart, '/marketplace', Color(0xFF8B5CF6), 'Shop local products and souvenirs'),
      ],
    },
    {
      'name': 'AFCON & Events',
      'icon': Icons.sports_soccer,
      'accentColor': Color(0xFFFFC400),
      'items': [
        ('Events', Icons.event, '/events', Color(0xFFFFC400), 'Matches, fan zones and cultural events'),
        ('Football', Icons.sports_soccer, '/football', Color(0xFF079B62), 'Fixtures, results and standings'),
      ],
    },
  ];

  @override
  void dispose() {
    _searchCtrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.pale,
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Text('Explore Africa',
                  style: TextStyle(
                      fontSize: 26,
                      fontWeight: FontWeight.w900,
                      color: AppColors.ink,
                      letterSpacing: -0.5)),
              const SizedBox(height: 4),
              const Text('Discover places, experiences and opportunities.',
                  style: TextStyle(
                      fontSize: 13, color: AppColors.textSecondary)),
              const SizedBox(height: 16),

              // Search bar
              Container(
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(14),
                  border: Border.all(color: AppColors.border),
                ),
                child: TextField(
                  controller: _searchCtrl,
                  readOnly: true,
                  onTap: () => context.push('/explore/search'),
                  decoration: const InputDecoration(
                    hintText: 'Search destinations, hotels, events...',
                    hintStyle: TextStyle(
                        fontSize: 13, color: AppColors.textTertiary),
                    prefixIcon: Icon(Icons.search,
                        color: AppColors.textTertiary, size: 20),
                    border: InputBorder.none,
                    contentPadding: EdgeInsets.symmetric(
                        horizontal: 16, vertical: 14),
                  ),
                ),
              ),
              const SizedBox(height: 16),

              // Country selector — kila country inaenda country_explore_page
              SizedBox(
                height: 44,
                child: ListView.separated(
                  scrollDirection: Axis.horizontal,
                  itemCount: _countries.length,
                  separatorBuilder: (_, __) => const SizedBox(width: 10),
                  itemBuilder: (_, i) {
                    final c = _countries[i];
                    return GestureDetector(
                      onTap: () => context.push(
                        '/explore/country/${c.$1}?name=${Uri.encodeComponent(c.$2)}&flag=${Uri.encodeComponent(c.$3)}',
                      ),
                      child: Container(
                        padding: const EdgeInsets.symmetric(
                            horizontal: 16, vertical: 10),
                        decoration: BoxDecoration(
                          color: Colors.white,
                          borderRadius: BorderRadius.circular(22),
                          border: Border.all(color: AppColors.border),
                        ),
                        child: Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Text(c.$3,
                                style: const TextStyle(fontSize: 18)),
                            const SizedBox(width: 8),
                            Text(c.$2,
                                style: const TextStyle(
                                  fontSize: 13,
                                  fontWeight: FontWeight.w900,
                                  color: AppColors.ink,
                                )),
                            const SizedBox(width: 4),
                            const Icon(Icons.chevron_right,
                                size: 16, color: AppColors.textTertiary),
                          ],
                        ),
                      ),
                    );
                  },
                ),
              ),
              const SizedBox(height: 20),

              // Featured Destinations (kwa Tanzania kwa default)
              const FeaturedDestinationsSection(countryIsoCode: 'TZ'),
              const SizedBox(height: 20),

              // Groups
              ..._groups.map((group) => _buildGroup(group)),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildGroup(Map<String, dynamic> group) {
    final items = group['items'] as List<(String, IconData, String, Color, String)>;
    final accentColor = group['accentColor'] as Color;
    return Padding(
      padding: const EdgeInsets.only(bottom: 20),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                padding: const EdgeInsets.all(6),
                decoration: BoxDecoration(
                  color: accentColor.withValues(alpha: 0.12),
                  borderRadius: BorderRadius.circular(8),
                ),
                child: Icon(group['icon'] as IconData,
                    size: 18, color: accentColor),
              ),
              const SizedBox(width: 10),
              Text(group['name'] as String,
                  style: const TextStyle(
                      fontSize: 15,
                      fontWeight: FontWeight.w900,
                      color: AppColors.ink)),
            ],
          ),
          const SizedBox(height: 10),
          GridView.count(
            crossAxisCount: 2,
            shrinkWrap: true,
            physics: const NeverScrollableScrollPhysics(),
            mainAxisSpacing: 10,
            crossAxisSpacing: 10,
            childAspectRatio: 2.4,
            children: items.map((item) {
              return _shortcutCard(
                label: item.$1,
                icon: item.$2,
                onTap: () => context.push(item.$3),
                iconColor: item.$4,
                description: item.$5,
              );
            }).toList(),
          ),
        ],
      ),
    );
  }

  Widget _shortcutCard({
    required String label,
    required IconData icon,
    required VoidCallback onTap,
    required Color iconColor,
    required String description,
  }) {
    return Material(
      color: Colors.transparent,
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(14),
        child: Container(
          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(14),
            border: Border.all(color: AppColors.border),
          ),
          child: Row(
            children: [
              Container(
                padding: const EdgeInsets.all(8),
                decoration: BoxDecoration(
                  color: iconColor.withValues(alpha: 0.12),
                  borderRadius: BorderRadius.circular(10),
                ),
                child: Icon(icon, color: iconColor, size: 20),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Text(
                      label,
                      style: const TextStyle(
                          fontSize: 12,
                          fontWeight: FontWeight.w800,
                          color: AppColors.ink),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                    ),
                    const SizedBox(height: 2),
                    Text(
                      description,
                      style: const TextStyle(
                          fontSize: 9,
                          color: Color(0xFFF97316),
                          fontWeight: FontWeight.w600),
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}