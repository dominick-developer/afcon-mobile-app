import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import '../../../core/theme/app_colors.dart';

class NearMeSection extends StatelessWidget {
  const NearMeSection({super.key});

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            const Icon(Icons.near_me, size: 20, color: AppColors.green),
            const SizedBox(width: 8),
            const Text('Near Me',
                style: TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.w900,
                    color: AppColors.ink)),
            const Spacer(),
            TextButton(
              onPressed: () => context.push('/explore/map'),
              child: const Text('See Map',
                  style: TextStyle(
                      fontSize: 12,
                      color: AppColors.green,
                      fontWeight: FontWeight.w900)),
            ),
          ],
        ),
        const SizedBox(height: 12),
        SizedBox(
          height: 110,
          child: ListView.separated(
            scrollDirection: Axis.horizontal,
            itemCount: 4,
            separatorBuilder: (_, __) => const SizedBox(width: 10),
            itemBuilder: (_, i) {
              final items = [
                ('Restaurants', Icons.restaurant, Colors.orange, '/explore'),
                ('Hotels', Icons.hotel, Colors.blue, '/accommodations'),
                ('ATMs', Icons.atm, Colors.green, '/explore'),
                ('Attractions', Icons.landscape, Colors.purple, '/explore'),
              ];
              final item = items[i];
              return Container(
                width: 110,
                padding: const EdgeInsets.all(12),
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(14),
                  border: Border.all(color: AppColors.border),
                ),
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Icon(item.$2, color: item.$3, size: 28),
                    const SizedBox(height: 8),
                    Text(item.$1,
                        style: const TextStyle(
                            fontSize: 11,
                            fontWeight: FontWeight.w800,
                            color: AppColors.ink)),
                  ],
                ),
              );
            },
          ),
        ),
      ],
    );
  }
}