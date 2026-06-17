// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'user_model.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

UserModel _$UserModelFromJson(Map<String, dynamic> json) => UserModel(
  uid: json['uid'] as String,
  name: json['name'] as String?,
  email: json['email'] as String?,
  photoUrl: json['photoUrl'] as String?,
  xp: (json['xp'] as num?)?.toInt() ?? 0,
  level: (json['level'] as num?)?.toInt() ?? 1,
  streak: (json['streak'] as num?)?.toInt() ?? 0,
  createdAt: UserModel._dateTimeFromJson(json['createdAt']),
  lastLogin: UserModel._dateTimeFromJson(json['lastLogin']),
  badges:
      (json['badges'] as List<dynamic>?)?.map((e) => e as String).toList() ??
      const [],
  completedQuizzes: (json['completedQuizzes'] as num?)?.toInt() ?? 0,
  averageScore: (json['averageScore'] as num?)?.toDouble() ?? 0.0,
  totalCorrect: (json['totalCorrect'] as num?)?.toInt() ?? 0,
  totalWrong: (json['totalWrong'] as num?)?.toInt() ?? 0,
  settings: json['settings'] == null
      ? null
      : UserSettings.fromJson(json['settings'] as Map<String, dynamic>),
);

Map<String, dynamic> _$UserModelToJson(UserModel instance) => <String, dynamic>{
  'uid': instance.uid,
  'name': instance.name,
  'email': instance.email,
  'photoUrl': instance.photoUrl,
  'xp': instance.xp,
  'level': instance.level,
  'streak': instance.streak,
  'createdAt': UserModel._dateTimeToJson(instance.createdAt),
  'lastLogin': UserModel._dateTimeToJson(instance.lastLogin),
  'badges': instance.badges,
  'completedQuizzes': instance.completedQuizzes,
  'averageScore': instance.averageScore,
  'totalCorrect': instance.totalCorrect,
  'totalWrong': instance.totalWrong,
  'settings': instance.settings?.toJson(),
};
