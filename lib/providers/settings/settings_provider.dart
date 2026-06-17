import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/errors/failure.dart';
import '../providers.dart';
import '../../repositories/settings_repository.dart';

class SettingsState {
  final bool isDarkMode;
  final bool notificationsEnabled;
  final String language;
  final bool isLoading;

  const SettingsState({
    this.isDarkMode = false,
    this.notificationsEnabled = true,
    this.language = 'en',
    this.isLoading = false,
  });

  SettingsState copyWith({
    bool? isDarkMode,
    bool? notificationsEnabled,
    String? language,
    bool? isLoading,
  }) {
    return SettingsState(
      isDarkMode: isDarkMode ?? this.isDarkMode,
      notificationsEnabled: notificationsEnabled ?? this.notificationsEnabled,
      language: language ?? this.language,
      isLoading: isLoading ?? this.isLoading,
    );
  }

  SettingsState clear() {
    return const SettingsState();
  }
}

class SettingsNotifier extends StateNotifier<SettingsState> {
  final SettingsRepository _settingsRepository;

  SettingsNotifier({
    required SettingsRepository settingsRepository,
  }) : _settingsRepository = settingsRepository,
       super(const SettingsState());

  Future<void> loadSettings() async {
    state = state.copyWith(isLoading: true);
    try {
      final isDarkMode = await _settingsRepository.getThemeMode();
      final notificationsEnabled =
          await _settingsRepository.getNotificationsEnabled();
      final language = await _settingsRepository.getLanguage();
      state = SettingsState(
        isDarkMode: isDarkMode,
        notificationsEnabled: notificationsEnabled,
        language: language,
        isLoading: false,
      );
    } catch (e) {
      state = state.copyWith(isLoading: false);
    }
  }

  Future<void> toggleDarkMode() async {
    final newValue = !state.isDarkMode;
    state = state.copyWith(isDarkMode: newValue);
    await _settingsRepository.setThemeMode(newValue);
  }

  Future<void> toggleNotifications() async {
    final newValue = !state.notificationsEnabled;
    state = state.copyWith(notificationsEnabled: newValue);
    await _settingsRepository.setNotificationsEnabled(newValue);
  }

  Future<void> setLanguage(String language) async {
    state = state.copyWith(language: language);
    await _settingsRepository.setLanguage(language);
  }

  Future<void> clearAllData() async {
    state = state.copyWith(isLoading: true);
    try {
      await _settingsRepository.clearAll();
      state = state.clear();
    } catch (e) {
      state = state.copyWith(isLoading: false);
    }
  }
}

final settingsStateProvider =
    StateNotifierProvider<SettingsNotifier, SettingsState>((ref) {
  return SettingsNotifier(
    settingsRepository: ref.read(settingsRepositoryProvider),
  );
});
