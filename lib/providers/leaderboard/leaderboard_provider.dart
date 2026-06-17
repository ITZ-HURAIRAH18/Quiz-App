import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/errors/failure.dart';
import '../../models/leaderboard_entry.dart';
import '../providers.dart';
import '../../repositories/leaderboard_repository.dart';

class LeaderboardState {
  final List<LeaderboardEntry> globalEntries;
  final List<LeaderboardEntry> categoryEntries;
  final List<LeaderboardEntry> weeklyEntries;
  final List<LeaderboardEntry> monthlyEntries;
  final int? userRank;
  final bool isLoading;
  final String? error;
  final String selectedCategory;

  const LeaderboardState({
    this.globalEntries = const [],
    this.categoryEntries = const [],
    this.weeklyEntries = const [],
    this.monthlyEntries = const [],
    this.userRank,
    this.isLoading = false,
    this.error,
    this.selectedCategory = 'Flutter',
  });

  LeaderboardState copyWith({
    List<LeaderboardEntry>? globalEntries,
    List<LeaderboardEntry>? categoryEntries,
    List<LeaderboardEntry>? weeklyEntries,
    List<LeaderboardEntry>? monthlyEntries,
    int? userRank,
    bool? isLoading,
    String? error,
    String? selectedCategory,
    bool clearError = false,
  }) {
    return LeaderboardState(
      globalEntries: globalEntries ?? this.globalEntries,
      categoryEntries: categoryEntries ?? this.categoryEntries,
      weeklyEntries: weeklyEntries ?? this.weeklyEntries,
      monthlyEntries: monthlyEntries ?? this.monthlyEntries,
      userRank: userRank ?? this.userRank,
      isLoading: isLoading ?? this.isLoading,
      error: clearError ? null : error ?? this.error,
      selectedCategory: selectedCategory ?? this.selectedCategory,
    );
  }
}

class LeaderboardNotifier extends StateNotifier<LeaderboardState> {
  final LeaderboardRepository _leaderboardRepository;

  LeaderboardNotifier({
    required LeaderboardRepository leaderboardRepository,
  }) : _leaderboardRepository = leaderboardRepository,
       super(const LeaderboardState());

  Future<void> loadGlobal() async {
    state = state.copyWith(isLoading: true, clearError: true);
    final result = await _leaderboardRepository.getGlobalLeaderboard();
    if (result.isRight) {
      final entries = result.right;
      state = state.copyWith(
        globalEntries: entries,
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

  Future<void> loadCategory(String category) async {
    state = state.copyWith(
      isLoading: true,
      selectedCategory: category,
      clearError: true,
    );
    final result = await _leaderboardRepository.getCategoryLeaderboard(
      category,
    );
    if (result.isRight) {
      final entries = result.right;
      state = state.copyWith(
        categoryEntries: entries,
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

  Future<void> loadWeekly() async {
    state = state.copyWith(isLoading: true, clearError: true);
    final result = await _leaderboardRepository.getWeeklyLeaderboard();
    if (result.isRight) {
      final entries = result.right;
      state = state.copyWith(
        weeklyEntries: entries,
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

  Future<void> loadMonthly() async {
    state = state.copyWith(isLoading: true, clearError: true);
    final result = await _leaderboardRepository.getMonthlyLeaderboard();
    if (result.isRight) {
      final entries = result.right;
      state = state.copyWith(
        monthlyEntries: entries,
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

  Future<void> loadUserRank(String userId) async {
    final result = await _leaderboardRepository.getUserRank(userId);
    if (result.isRight) {
      final rank = result.right;
      state = state.copyWith(userRank: rank);
    } else {
      final failure = result.left;
      state = state.copyWith(error: failure.message);
    }
  }

  void setCategory(String category) {
    state = state.copyWith(selectedCategory: category);
  }
}

final leaderboardStateProvider =
    StateNotifierProvider<LeaderboardNotifier, LeaderboardState>((ref) {
  return LeaderboardNotifier(
    leaderboardRepository: ref.read(leaderboardRepositoryProvider),
  );
});
