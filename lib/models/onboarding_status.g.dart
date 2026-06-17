// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'onboarding_status.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

OnboardingStatus _$OnboardingStatusFromJson(Map<String, dynamic> json) =>
    OnboardingStatus(
      isCompleted: json['isCompleted'] as bool? ?? false,
      completedScreens:
          (json['completedScreens'] as List<dynamic>?)
              ?.map((e) => (e as num).toInt())
              .toList() ??
          const [],
      lastScreen: (json['lastScreen'] as num?)?.toInt() ?? 0,
    );

Map<String, dynamic> _$OnboardingStatusToJson(OnboardingStatus instance) =>
    <String, dynamic>{
      'isCompleted': instance.isCompleted,
      'completedScreens': instance.completedScreens,
      'lastScreen': instance.lastScreen,
    };
