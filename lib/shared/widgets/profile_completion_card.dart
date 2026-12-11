import 'package:flutter/material.dart';
import '../../core/theme/app_colors.dart';

class ProfileCompletionCard extends StatelessWidget {
  final int percent;
  final String? hint;
  final VoidCallback? onImprove;

  const ProfileCompletionCard({
    super.key,
    required this.percent,
    this.hint,
    this.onImprove,
  });

  @override
  Widget build(BuildContext context) {
    final clamped = percent.clamp(0, 100);
    final color = clamped >= 100
        ? AppColors.success
        : (clamped >= 60 ? AppColors.info : AppColors.warning);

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
          Row(
            children: [
              Icon(Icons.checklist_rtl, color: color, size: 18),
              const SizedBox(width: 8),
              const Text(
                'Profile completeness',
                style: TextStyle(
                  fontSize: 13,
                  fontWeight: FontWeight.w900,
                  color: AppColors.ink,
                ),
              ),
              const Spacer(),
              Text(
                '$clamped%',
                style: TextStyle(
                  fontSize: 16,
                  fontWeight: FontWeight.w900,
                  color: color,
                ),
              ),
            ],
          ),
          const SizedBox(height: 10),
          ClipRRect(
            borderRadius: BorderRadius.circular(8),
            child: LinearProgressIndicator(
              value: clamped / 100,
              minHeight: 8,
              backgroundColor: AppColors.border,
              valueColor: AlwaysStoppedAnimation(color),
            ),
          ),
          if (hint != null || onImprove != null) ...[
            const SizedBox(height: 10),
            Row(
              children: [
                Expanded(
                  child: Text(
                    hint ?? 'Complete your profile to unlock all features',
                    style: const TextStyle(
                      fontSize: 11,
                      color: AppColors.textTertiary,
                    ),
                  ),
                ),
                if (onImprove != null && clamped < 100)
                  TextButton(
                    onPressed: onImprove,
                    child: const Text(
                      'Improve',
                      style: TextStyle(
                        fontSize: 12,
                        fontWeight: FontWeight.w900,
                        color: AppColors.green,
                      ),
                    ),
                  ),
              ],
            ),
          ],
        ],
      ),
    );
  }
}