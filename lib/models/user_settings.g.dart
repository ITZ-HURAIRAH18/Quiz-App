// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'user_settings.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

UserSettings _$UserSettingsFromJson(Map<String, dynamic> json) => UserSettings(
  isDarkMode: json['isDarkMode'] as bool? ?? false,
  notificationsEnabled: json['notificationsEnabled'] as bool? ?? true,
  language: json['language'] as String? ?? 'en',
  privacySettings:
      (json['privacySettings'] as Map<String, dynamic>?)?.map(
        (k, e) => MapEntry(k, e as bool),
      ) ??
      const {},
);

Map<String, dynamic> _$UserSettingsToJson(UserSettings instance) =>
    <String, dynamic>{
      'isDarkMode': instance.isDarkMode,
      'notificationsEnabled': instance.notificationsEnabled,
      'language': instance.language,
      'privacySettings': instance.privacySettings,
    };
