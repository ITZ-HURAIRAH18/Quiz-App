import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/errors/failure.dart';
import '../../models/badge_model.dart';
import '../../models/user_model.dart';
import '../providers.dart';
import '../../repositories/badge_repository.dart';

class BadgeState {
  final List<BadgeModel> badges;
  final BadgeModel? recentBadge;
  final bool isLoading;
  final String? error;

  const BadgeState({
    this.badges = const [],
    this.recentBadge,
    this.isLoading = false,
    this.error,
  });

  BadgeState copyWith({
    List<BadgeModel>? badges,
    BadgeModel? recentBadge,
    bool? isLoading,
    String? error,
    bool clearError = false,
  }) {
    return BadgeState(
      badges: badges ?? this.badges,
      recentBadge: recentBadge ?? this.recentBadge,
      isLoading: isLoading ?? this.isLoading,
      error: clearError ? null : error ?? this.error,
    );
  }
}

class BadgeNotifier extends StateNotifier<BadgeState> {
  final BadgeRepository _badgeRepository;

  BadgeNotifier({
    required BadgeRepository badgeRepository,
  }) : _badgeRepository = badgeRepository,
       super(const BadgeState());

  Future<void> loadBadges(String userId) async {
    state = state.copyWith(isLoading: true, clearError: true);
    final result = await _badgeRepository.getUserBadges(userId);
    if (result.isRight) {
      final badges = result.right;
      state = state.copyWith(
        badges: badges,
        isLoading: false,
      );
    } else {
      final failure = result.left;
      state = state.copyWith(
        isLoading: false,
        error: failure.message,
      );
    }
  }

  Future<void> checkAndAwardBadges({
    required String userId,
    required UserModel user,
  }) async {
    state = state.copyWith(isLoading: true, clearError: true);
    final result = await _badgeRepository.checkAndAwardBadges(
      userId,
      user,
    );
    if (result.isRight) {
      final newBadges = result.right;
      final allBadges = [...state.badges, ...newBadges];
      state = state.copyWith(
        badges: allBadges,
        recentBadge: newBadges.isNotEmpty ? newBadges.last : null,
        isLoading: false,
      );
    } else {
      final failure = result.left;
      state = state.copyWith(
        isLoading: false,
        error: failure.message,
      );
    }
  }
}

final badgeStateProvider = StateNotifierProvider<BadgeNotifier, BadgeState>((ref) {
  return BadgeNotifier(
    badgeRepository: ref.read(badgeRepositoryProvider),
  );
});
