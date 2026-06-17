import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:http/http.dart' as http;
import 'package:shared_preferences/shared_preferences.dart';

import '../models/quiz_result_model.dart';
import '../models/leaderboard_entry.dart';
import '../models/badge_model.dart';
import '../models/user_model.dart';
import '../repositories/quiz_repository.dart';
import '../repositories/leaderboard_repository.dart';
import '../repositories/badge_repository.dart';
import '../repositories/user_repository.dart';
import '../repositories/settings_repository.dart';
import '../repositories/auth_repository.dart';
import '../services/firebase/firestore_service.dart';
import '../services/firebase/storage_service.dart';
import '../services/gemini/gemini_service.dart';
import '../services/storage/local_storage_service.dart';
import '../services/auth/auth_service.dart';
import '../core/errors/failure.dart';
import 'auth/auth_provider.dart';
import 'quiz/quiz_provider.dart';

final sharedPreferencesProvider = Provider<SharedPreferences>((ref) {
  throw UnimplementedError('Must override');
});

final firestoreServiceProvider = Provider<FirestoreService>((ref) {
  return FirestoreService();
});

final localStorageServiceProvider = Provider<LocalStorageService>((ref) {
  return LocalStorageService();
});

final storageServiceProvider = Provider<StorageService>((ref) {
  return StorageService();
});

final geminiServiceProvider = Provider<GeminiService>((ref) {
  return GeminiService(httpClient: http.Client());
});

final authServiceProvider = Provider<AuthService>((ref) {
  return AuthService();
});

final quizRepositoryProvider = Provider<QuizRepository>((ref) {
  return QuizRepository(
    geminiService: ref.read(geminiServiceProvider),
    firestoreService: ref.read(firestoreServiceProvider),
  );
});

final leaderboardRepositoryProvider = Provider<LeaderboardRepository>((ref) {
  return LeaderboardRepository(
    firestoreService: ref.read(firestoreServiceProvider),
  );
});

final badgeRepositoryProvider = Provider<BadgeRepository>((ref) {
  return BadgeRepository(
    firestoreService: ref.read(firestoreServiceProvider),
  );
});

final userRepositoryProvider = Provider<UserRepository>((ref) {
  return UserRepository(
    firestoreService: ref.read(firestoreServiceProvider),
    localStorageService: ref.read(localStorageServiceProvider),
    storageService: ref.read(storageServiceProvider),
  );
});

final settingsRepositoryProvider = Provider<SettingsRepository>((ref) {
  return SettingsRepository(
    localStorageService: ref.read(localStorageServiceProvider),
    firestoreService: ref.read(firestoreServiceProvider),
  );
});

final authRepositoryProvider = Provider<AuthRepository>((ref) {
  return AuthRepository(
    authService: ref.read(authServiceProvider),
    firestoreService: ref.read(firestoreServiceProvider),
  );
});

final currentUserProvider = FutureProvider<UserModel?>((ref) async {
  final auth = ref.read(authRepositoryProvider);
  final user = auth.getCurrentUser();
  if (user == null) return null;
  final repo = ref.read(userRepositoryProvider);
  final result = await repo.getUserProfile(user.uid);
  return result.fold((l) => null, (r) => r);
});

final currentUserIdProvider = Provider<String?>((ref) {
  final auth = ref.read(authRepositoryProvider);
  return auth.getCurrentUser()?.uid;
});

final quizHistoryProvider = FutureProvider<List<QuizResultModel>>((ref) async {
  final userId = ref.read(currentUserIdProvider);
  if (userId == null) return [];
  final repo = ref.read(quizRepositoryProvider);
  final result = await repo.getQuizHistory(userId);
  return result.fold((l) => [], (r) => r);
});

enum LeaderboardPeriod { global, weekly, monthly }

final selectedLeaderboardPeriodProvider = StateProvider<LeaderboardPeriod>(
  (ref) => LeaderboardPeriod.global,
);

final leaderboardProvider = FutureProvider<List<LeaderboardEntry>>((ref) async {
  final period = ref.watch(selectedLeaderboardPeriodProvider);
  final repo = ref.read(leaderboardRepositoryProvider);
  Either<Failure, List<LeaderboardEntry>> result;
  switch (period) {
    case LeaderboardPeriod.weekly:
      result = await repo.getWeeklyLeaderboard();
      break;
    case LeaderboardPeriod.monthly:
      result = await repo.getMonthlyLeaderboard();
      break;
    default:
      result = await repo.getGlobalLeaderboard();
  }
  return result.fold((l) => [], (r) => r);
});

final userBadgesProvider = FutureProvider<List<BadgeModel>>((ref) async {
  final userId = ref.read(currentUserIdProvider);
  if (userId == null) return [];
  final repo = ref.read(badgeRepositoryProvider);
  final result = await repo.getUserBadges(userId);
  return result.fold((l) => [], (r) => r);
});

final darkModeProvider = StateProvider<bool>((ref) => false);

// Provider aliases for screen compatibility
final authProvider = authStateProvider;
final userProvider = currentUserProvider;
final quizProvider = quizStateProvider;

final userRankProvider = FutureProvider<int>((ref) async {
  final userId = ref.read(currentUserIdProvider);
  if (userId == null) return 0;
  final repo = ref.read(leaderboardRepositoryProvider);
  final result = await repo.getUserRank(userId);
  return result.fold((l) => 0, (r) => r);
});
