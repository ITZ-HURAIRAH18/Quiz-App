import '../core/constants/app_constants.dart';
import '../core/errors/failure.dart';
import '../services/firebase/firestore_service.dart';
import '../services/storage/local_storage_service.dart';

class SettingsRepository {
  final LocalStorageService _localStorageService;
  final FirestoreService _firestoreService;

  SettingsRepository({
    required LocalStorageService localStorageService,
    required FirestoreService firestoreService,
  })  : _localStorageService = localStorageService,
        _firestoreService = firestoreService;

  Future<bool> getThemeMode() async {
    return await _localStorageService.getBool(
      AppConstants.sharedPrefKeys['darkMode']!,
    );
  }

  Future<void> setThemeMode(bool isDark) async {
    await _localStorageService.setBool(
      AppConstants.sharedPrefKeys['darkMode']!,
      isDark,
    );
  }

  Future<bool> getNotificationsEnabled() async {
    return await _localStorageService.getBool(
      AppConstants.sharedPrefKeys['notificationsEnabled']!,
    );
  }

  Future<void> setNotificationsEnabled(bool enabled) async {
    await _localStorageService.setBool(
      AppConstants.sharedPrefKeys['notificationsEnabled']!,
      enabled,
    );
  }

  Future<String> getLanguage() async {
    final lang = await _localStorageService.getString('language');
    return lang ?? 'en';
  }

  Future<void> setLanguage(String lang) async {
    await _localStorageService.setString('language', lang);
  }

  Future<bool> getSoundEnabled() async {
    return await _localStorageService.getBool(
      AppConstants.sharedPrefKeys['soundEnabled']!,
    );
  }

  Future<void> setSoundEnabled(bool enabled) async {
    await _localStorageService.setBool(
      AppConstants.sharedPrefKeys['soundEnabled']!,
      enabled,
    );
  }

  Future<bool> getHapticEnabled() async {
    return await _localStorageService.getBool(
      AppConstants.sharedPrefKeys['hapticEnabled']!,
    );
  }

  Future<void> setHapticEnabled(bool enabled) async {
    await _localStorageService.setBool(
      AppConstants.sharedPrefKeys['hapticEnabled']!,
      enabled,
    );
  }

  Future<Either<Failure, void>> updatePrivacySettings({
    required String userId,
    required Map<String, bool> settings,
  }) async {
    try {
      await _firestoreService.updateDocument(
        collection: 'users',
        docId: userId,
        data: {
          'settings': settings,
        },
      );

      for (final entry in settings.entries) {
        await _localStorageService.setBool(
          'privacy_${entry.key}',
          entry.value,
        );
      }

      return const Right(null);
    } catch (e, s) {
      return Left(
        DatabaseFailure(
          message: 'Failed to update privacy settings: ${e.toString()}',
          stackTrace: s,
        ),
      );
    }
  }

  Future<Either<Failure, Map<String, bool>>> getPrivacySettings(
    String userId,
  ) async {
    try {
      final doc = await _firestoreService.getDocument('users', userId);
      if (!doc.exists) {
        return const Right({
          'showOnLeaderboard': true,
          'showProfilePublic': true,
          'allowFriendRequests': true,
        });
      }

      final data = doc.data()!;
      final settings = data['settings'] as Map<String, dynamic>? ?? {};
      return Right(settings.map((k, v) => MapEntry(k, v as bool)));
    } catch (e, s) {
      return Left(
        DatabaseFailure(
          message: 'Failed to load privacy settings: ${e.toString()}',
          stackTrace: s,
        ),
      );
    }
  }

  Future<void> clearAll() async {
    await _localStorageService.clear();
  }
}
