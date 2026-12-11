import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../features/authentication/data/auth_repository.dart';

/// Provides the current authenticated user (with profile data).
/// Returns `null` when not logged in or on any fetch error.
/// 
/// Usage:
///   - `ref.watch(currentUserProvider)` — reactive (auto-refresh on invalidate)
///   - `ref.invalidate(currentUserProvider)` — force refetch (after login/logout)
final currentUserProvider = FutureProvider<CurrentUser?>((ref) async {
  try {
    final repo = AuthRepository();
    if (!await repo.isLoggedIn()) return null;
    return await repo.me();
  } catch (_) {
    return null;
  }
});