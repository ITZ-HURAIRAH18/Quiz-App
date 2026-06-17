import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/errors/failure.dart';
import '../../models/user_model.dart';
import '../providers.dart';
import '../../repositories/auth_repository.dart';
import '../../services/storage/local_storage_service.dart';

class AuthState {
  final bool isAuthenticated;
  final UserModel? user;
  final bool isLoading;
  final String? error;
  final bool isOnboardingComplete;

  const AuthState({
    this.isAuthenticated = false,
    this.user,
    this.isLoading = false,
    this.error,
    this.isOnboardingComplete = false,
  });

  AuthState copyWith({
    bool? isAuthenticated,
    UserModel? user,
    bool? isLoading,
    String? error,
    bool? isOnboardingComplete,
    bool clearError = false,
  }) {
    return AuthState(
      isAuthenticated: isAuthenticated ?? this.isAuthenticated,
      user: user ?? this.user,
      isLoading: isLoading ?? this.isLoading,
      error: clearError ? null : error ?? this.error,
      isOnboardingComplete: isOnboardingComplete ?? this.isOnboardingComplete,
    );
  }
}

class AuthNotifier extends StateNotifier<AuthState> {
  final AuthRepository _authRepository;
  final LocalStorageService _localStorageService;

  AuthNotifier({
    required AuthRepository authRepository,
    required LocalStorageService localStorageService,
  })  : _authRepository = authRepository,
        _localStorageService = localStorageService,
        super(const AuthState());

  Future<void> checkAuthState() async {
    state = state.copyWith(isLoading: true, clearError: true);
    try {
      final onboarding = await _localStorageService.getOnboardingStatus();
      final isOnboardingComplete = onboarding == OnboardingStatus.completed;

      final firebaseUser = _authRepository.getCurrentUser();
      if (firebaseUser == null) {
        state = state.copyWith(
          isAuthenticated: false,
          user: null,
          isLoading: false,
          isOnboardingComplete: isOnboardingComplete,
        );
        return;
      }

      final userDoc = await _authRepository.streamUser().first;
      state = state.copyWith(
        isAuthenticated: true,
        user: userDoc ?? firebaseUser,
        isLoading: false,
        isOnboardingComplete: isOnboardingComplete,
      );
    } catch (e) {
      state = state.copyWith(
        isLoading: false,
        error: e.toString(),
      );
    }
  }

  Future<void> signUp({
    required String name,
    required String email,
    required String password,
  }) async {
    state = state.copyWith(isLoading: true, clearError: true);
    final result = await _authRepository.signUp(
      name: name,
      email: email,
      password: password,
    );
    if (result.isRight) {
      final user = result.right;
      state = state.copyWith(
        isAuthenticated: true,
        user: user,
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

  Future<void> signIn({
    required String email,
    required String password,
  }) async {
    state = state.copyWith(isLoading: true, clearError: true);
    final result = await _authRepository.signIn(
      email: email,
      password: password,
    );
    if (result.isRight) {
      final user = result.right;
      state = state.copyWith(
        isAuthenticated: true,
        user: user,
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

  Future<void> signInWithGoogle() async {
    state = state.copyWith(isLoading: true, clearError: true);
    final result = await _authRepository.signInWithGoogle();
    if (result.isRight) {
      final user = result.right;
      state = state.copyWith(
        isAuthenticated: true,
        user: user,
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

  Future<void> signOut() async {
    state = state.copyWith(isLoading: true, clearError: true);
    final result = await _authRepository.signOut();
    if (result.isRight) {
      state = state.copyWith(
        isAuthenticated: false,
        user: null,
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

  Future<void> deleteAccount() async {
    state = state.copyWith(isLoading: true, clearError: true);
    final result = await _authRepository.deleteAccount();
    if (result.isRight) {
      await _localStorageService.saveOnboardingStatus(OnboardingStatus.notStarted);
      state = state.copyWith(
        isAuthenticated: false,
        user: null,
        isLoading: false,
        isOnboardingComplete: false,
      );
    } else {
      final failure = result.left;
      state = state.copyWith(
        isLoading: false,
        error: failure.message,
      );
    }
  }

  Future<void> sendPasswordResetEmail({required String email}) async {
    final result = await _authRepository.sendPasswordResetEmail(email: email);
    if (result.isLeft) {
      throw result.left;
    }
  }

  Future<void> signInWithApple() async {
    state = state.copyWith(isLoading: true, clearError: true);
    final result = await _authRepository.signInWithApple();
    if (result.isRight) {
      final user = result.right;
      state = state.copyWith(
        isAuthenticated: true,
        user: user,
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

  Future<void> completeOnboarding() async {
    try {
      await _localStorageService.saveOnboardingStatus(OnboardingStatus.completed);
      state = state.copyWith(isOnboardingComplete: true);
    } catch (e) {
      state = state.copyWith(error: 'Failed to save onboarding status');
    }
  }
}

final authStateProvider = StateNotifierProvider<AuthNotifier, AuthState>((ref) {
  return AuthNotifier(
    authRepository: ref.read(authRepositoryProvider),
    localStorageService: ref.read(localStorageServiceProvider),
  );
});

final authProvider = authStateProvider;
