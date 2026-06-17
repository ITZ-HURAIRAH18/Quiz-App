// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'badge_model.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

BadgeModel _$BadgeModelFromJson(Map<String, dynamic> json) => BadgeModel(
  id: json['id'] as String,
  name: json['name'] as String,
  description: json['description'] as String,
  icon: json['icon'] as String,
  requirement: json['requirement'] as String,
  requirementValue: (json['requirementValue'] as num?)?.toInt() ?? 0,
  xpReward: (json['xpReward'] as num?)?.toInt() ?? 0,
  unlockedAt: BadgeModel._dateTimeFromJson(json['unlockedAt']),
  isUnlocked: json['isUnlocked'] as bool? ?? false,
);

Map<String, dynamic> _$BadgeModelToJson(BadgeModel instance) =>
    <String, dynamic>{
      'id': instance.id,
      'name': instance.name,
      'description': instance.description,
      'icon': instance.icon,
      'requirement': instance.requirement,
      'requirementValue': instance.requirementValue,
      'xpReward': instance.xpReward,
      'unlockedAt': BadgeModel._dateTimeToJson(instance.unlockedAt),
      'isUnlocked': instance.isUnlocked,
    };
