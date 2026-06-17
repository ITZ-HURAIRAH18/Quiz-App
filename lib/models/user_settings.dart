import 'package:equatable/equatable.dart';
import 'package:json_annotation/json_annotation.dart';

part 'user_settings.g.dart';

@JsonSerializable()
class UserSettings extends Equatable {
  final bool isDarkMode;
  final bool notificationsEnabled;
  final String language;
  final Map<String, bool> privacySettings;

  const UserSettings({
    this.isDarkMode = false,
    this.notificationsEnabled = true,
    this.language = 'en',
    this.privacySettings = const {},
  });

  factory UserSettings.fromJson(Map<String, dynamic> json) =>
      _$UserSettingsFromJson(json);

  Map<String, dynamic> toJson() => _$UserSettingsToJson(this);

  static UserSettings? fromFirestore(Map<String, dynamic>? data) {
    if (data == null) return null;
    return UserSettings.fromJson(data);
  }

  Map<String, dynamic> toFirestore() => toJson();

  UserSettings copyWith({
    bool? isDarkMode,
    bool? notificationsEnabled,
    String? language,
    Map<String, bool>? privacySettings,
  }) {
    return UserSettings(
      isDarkMode: isDarkMode ?? this.isDarkMode,
      notificationsEnabled: notificationsEnabled ?? this.notificationsEnabled,
      language: language ?? this.language,
      privacySettings: privacySettings ?? this.privacySettings,
    );
  }

  @override
  List<Object?> get props =>
      [isDarkMode, notificationsEnabled, language, privacySettings];
}
