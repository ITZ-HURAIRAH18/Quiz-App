import 'package:shared_preferences/shared_preferences.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';

enum OnboardingStatus { notStarted, inProgress, completed }

class LocalStorageService {
  SharedPreferences? _prefs;
  final FlutterSecureStorage _secureStorage;

  LocalStorageService({
    SharedPreferences? prefs,
    FlutterSecureStorage? secureStorage,
  })  : _prefs = prefs,
        _secureStorage = secureStorage ?? const FlutterSecureStorage();

  Future<void> _ensurePrefs() async {
    _prefs ??= await SharedPreferences.getInstance();
  }

  Future<void> saveOnboardingStatus(OnboardingStatus status) async {
    await _ensurePrefs();
    await _prefs!.setString('onboarding_status', status.name);
  }

  Future<OnboardingStatus?> getOnboardingStatus() async {
    await _ensurePrefs();
    final value = _prefs!.getString('onboarding_status');
    if (value == null) return null;
    return OnboardingStatus.values.firstWhere(
      (e) => e.name == value,
      orElse: () => OnboardingStatus.notStarted,
    );
  }

  Future<void> saveAuthToken(String token) async {
    await _secureStorage.write(key: 'auth_token', value: token);
  }

  Future<String?> getAuthToken() async {
    return await _secureStorage.read(key: 'auth_token');
  }

  Future<void> clearAuthData() async {
    await _ensurePrefs();
    await _secureStorage.delete(key: 'auth_token');
    await _prefs!.remove('user_id');
  }

  Future<void> saveThemeMode(bool isDark) async {
    await _ensurePrefs();
    await _prefs!.setBool('dark_mode', isDark);
  }

  Future<bool?> getThemeMode() async {
    await _ensurePrefs();
    return _prefs!.getBool('dark_mode');
  }

  Future<void> saveLanguage(String lang) async {
    await _ensurePrefs();
    await _prefs!.setString('language', lang);
  }

  Future<String?> getLanguage() async {
    await _ensurePrefs();
    return _prefs!.getString('language');
  }

  Future<void> clearAll() async {
    await _ensurePrefs();
    await _prefs!.clear();
    await _secureStorage.deleteAll();
  }

  Future<bool> getBool(String key, {bool defaultValue = false}) async {
    await _ensurePrefs();
    return _prefs!.getBool(key) ?? defaultValue;
  }

  Future<void> setBool(String key, bool value) async {
    await _ensurePrefs();
    await _prefs!.setBool(key, value);
  }

  Future<String?> getString(String key) async {
    await _ensurePrefs();
    return _prefs!.getString(key);
  }

  Future<void> setString(String key, String value) async {
    await _ensurePrefs();
    await _prefs!.setString(key, value);
  }

  Future<int> getInt(String key, {int defaultValue = 0}) async {
    await _ensurePrefs();
    return _prefs!.getInt(key) ?? defaultValue;
  }

  Future<void> setInt(String key, int value) async {
    await _ensurePrefs();
    await _prefs!.setInt(key, value);
  }

  Future<void> remove(String key) async {
    await _ensurePrefs();
    await _prefs!.remove(key);
  }

  Future<void> clear() async {
    await _ensurePrefs();
    await _prefs!.clear();
  }
}
