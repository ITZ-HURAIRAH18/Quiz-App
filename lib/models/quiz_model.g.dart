// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'quiz_model.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

QuizModel _$QuizModelFromJson(Map<String, dynamic> json) => QuizModel(
  id: json['id'] as String,
  category: json['category'] as String? ?? 'General',
  difficulty: json['difficulty'] as String? ?? 'medium',
  questionCount: (json['questionCount'] as num?)?.toInt() ?? 0,
  timeLimit: (json['timeLimit'] as num?)?.toInt() ?? 10,
  questions:
      (json['questions'] as List<dynamic>?)
          ?.map((e) => QuestionModel.fromJson(e as Map<String, dynamic>))
          .toList() ??
      const [],
  createdAt: QuizModel._dateTimeFromJson(json['createdAt']),
  userId: json['userId'] as String,
  isCustomTopic: json['isCustomTopic'] as bool? ?? false,
  customTopic: json['customTopic'] as String?,
);

Map<String, dynamic> _$QuizModelToJson(QuizModel instance) => <String, dynamic>{
  'id': instance.id,
  'category': instance.category,
  'difficulty': instance.difficulty,
  'questionCount': instance.questionCount,
  'timeLimit': instance.timeLimit,
  'questions': instance.questions.map((e) => e.toJson()).toList(),
  'createdAt': QuizModel._dateTimeToJson(instance.createdAt),
  'userId': instance.userId,
  'isCustomTopic': instance.isCustomTopic,
  'customTopic': instance.customTopic,
};
