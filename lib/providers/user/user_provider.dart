import 'dart:io';

import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/errors/failure.dart';
import '../../models/user_model.dart';
import '../providers.dart';
import '../../repositories/user_repository.dart';

class UserState {
  final UserModel? userProfile;
  final Map<String, dynamic>? stats;
  final bool isLoading;
  final String? error;

  const UserState({
    this.userProfile,
    this.stats,
    this.isLoading = false,
    this.error,
  });

  UserState copyWith({
    UserModel? userProfile,
    Map<String, dynamic>? stats,
    bool? isLoading,
    String? error,
    bool clearError = false,
  }) {
    return UserState(
      userProfile: userProfile ?? this.userProfile,
      stats: stats ?? this.stats,
      isLoading: isLoading ?? this.isLoading,
      error: clearError ? null : error ?? this.error,
    );
  }
}

class UserNotifier extends StateNotifier<UserState> {
  final UserRepository _userRepository;

  UserNotifier({
    required UserRepository userRepository,
  }) : _userRepository = userRepository,
       super(const UserState());

  Future<void> loadUserProfile(String userId) async {
    state = state.copyWith(isLoading: true, clearError: true);
    final result = await _userRepository.getUserProfile(userId);
    if (result.isRight) {
      final user = result.right;
      state = state.copyWith(
        userProfile: user,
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

  Future<void> updateProfile({
    required String userId,
    required UserModel updatedUser,
  }) async {
    state = state.copyWith(isLoading: true, clearError: true);
    final result = await _userRepository.updateUserProfile(
      userId,
      updatedUser,
    );
    if (result.isRight) {
      state = state.copyWith(
        userProfile: updatedUser,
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

  Future<void> uploadAvatar({
    required String userId,
    required File image,
  }) async {
    state = state.copyWith(isLoading: true, clearError: true);
    final result = await _userRepository.uploadProfileImage(
      userId,
      image,
    );
    if (result.isRight) {
      final photoUrl = result.right;
      final updated = state.userProfile?.copyWith(photoUrl: photoUrl);
      state = state.copyWith(
        userProfile: updated,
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

  Future<void> getStats(String userId) async {
    state = state.copyWith(isLoading: true, clearError: true);
    final result = await _userRepository.getUserStats(userId);
    if (result.isRight) {
      final stats = result.right;
      state = state.copyWith(
        stats: stats,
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

final userStateProvider = StateNotifierProvider<UserNotifier, UserState>((ref) {
  return UserNotifier(
    userRepository: ref.read(userRepositoryProvider),
  );
});

final userProvider = userStateProvider;
