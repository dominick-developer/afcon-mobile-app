import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../../core/theme/app_colors.dart';
import '../providers/current_user_provider.dart';

/// Wrap a screen requiring a specific account type.
/// - Not logged in → /login
/// - Wrong account type → user's own dashboard
class AccountTypeGuard extends ConsumerWidget {
  final String requiredAccountType;
  final Widget child;

  const AccountTypeGuard({
    super.key,
    required this.requiredAccountType,
    required this.child,
  });

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final userAsync = ref.watch(currentUserProvider);

    return userAsync.when(
      loading: () => const Scaffold(
        backgroundColor: AppColors.pale,
        body: Center(
            child: CircularProgressIndicator(color: AppColors.green)),
      ),
      error: (_, __) => const Scaffold(
        backgroundColor: AppColors.pale,
        body: Center(child: Text('Failed to load your session')),
      ),
      data: (user) {
        if (user == null) {
          WidgetsBinding.instance.addPostFrameCallback((_) {
            if (context.mounted) context.go('/login');
          });
          return const SizedBox.shrink();
        }
        if (user.accountType != requiredAccountType) {
          WidgetsBinding.instance.addPostFrameCallback((_) {
            if (context.mounted) context.go(user.dashboardDestination);
          });
          return const SizedBox.shrink();
        }
        return child;
      },
    );
  }
}