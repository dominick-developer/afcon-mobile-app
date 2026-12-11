import 'package:flutter/material.dart';
import '../../core/theme/app_colors.dart';

/// Maps a verification status string to a consistent badge.
/// Statuses follow the PRD: NOT_SUBMITTED, PENDING, UNDER_REVIEW,
/// ACTION_REQUIRED, APPROVED, REJECTED, EXPIRED.
class VerificationBadge extends StatelessWidget {
  final String status;
  final bool compact;

  const VerificationBadge({super.key, required this.status, this.compact = false});

  Color get _color {
    switch (status.toUpperCase()) {
      case 'APPROVED':
      case 'VERIFIED':
        return AppColors.success;
      case 'REJECTED':
      case 'SUSPENDED':
        return AppColors.error;
      case 'ACTION_REQUIRED':
        return AppColors.error;
      case 'UNDER_REVIEW':
        return AppColors.info;
      case 'PENDING':
      case 'NOT_SUBMITTED':
      default:
        return AppColors.warning;
    }
  }

  IconData get _icon {
    switch (status.toUpperCase()) {
      case 'APPROVED':
      case 'VERIFIED':
        return Icons.verified;
      case 'REJECTED':
      case 'SUSPENDED':
        return Icons.cancel;
      case 'ACTION_REQUIRED':
        return Icons.error_outline;
      case 'UNDER_REVIEW':
        return Icons.hourglass_bottom;
      case 'PENDING':
      case 'NOT_SUBMITTED':
      default:
        return Icons.pending_outlined;
    }
  }

  String get _label {
    switch (status.toUpperCase()) {
      case 'APPROVED':
        return 'Verified';
      case 'VERIFIED':
        return 'Verified';
      case 'REJECTED':
        return 'Rejected';
      case 'SUSPENDED':
        return 'Suspended';
      case 'ACTION_REQUIRED':
        return 'Action Required';
      case 'UNDER_REVIEW':
        return 'Under Review';
      case 'PENDING':
        return 'Pending';
      case 'NOT_SUBMITTED':
        return 'Not Submitted';
      default:
        return status;
    }
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: EdgeInsets.symmetric(
        horizontal: compact ? 8 : 10,
        vertical: compact ? 3 : 5,
      ),
      decoration: BoxDecoration(
        color: _color.withValues(alpha: 0.12),
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: _color.withValues(alpha: 0.3)),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(_icon, size: compact ? 10 : 12, color: _color),
          const SizedBox(width: 4),
          Text(
            _label,
            style: TextStyle(
              fontSize: compact ? 10 : 11,
              fontWeight: FontWeight.w900,
              color: _color,
            ),
          ),
        ],
      ),
    );
  }
}