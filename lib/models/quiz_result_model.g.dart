// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'quiz_result_model.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

QuizResultModel _$QuizResultModelFromJson(Map<String, dynamic> json) =>
    QuizResultModel(
      id: json['id'] as String,
      quizId: json['quizId'] as String,
      userId: json['userId'] as String,
      category: json['category'] as String? ?? 'General',
      difficulty: json['difficulty'] as String? ?? 'medium',
      score: (json['score'] as num?)?.toInt() ?? 0,
      totalQuestions: (json['totalQuestions'] as num?)?.toInt() ?? 0,
      correctCount: (json['correctCount'] as num?)?.toInt() ?? 0,
      wrongCount: (json['wrongCount'] as num?)?.toInt() ?? 0,
      skippedCount: (json['skippedCount'] as num?)?.toInt() ?? 0,
      percentage: (json['percentage'] as num?)?.toDouble() ?? 0.0,
      timeTaken: (json['timeTaken'] as num?)?.toInt() ?? 0,
      xpEarned: (json['xpEarned'] as num?)?.toInt() ?? 0,
      answers:
          (json['answers'] as Map<String, dynamic>?)?.map(
            (k, e) => MapEntry(k, e as String),
          ) ??
          const {},
      completedAt: QuizResultModel._dateTimeFromJson(json['completedAt']),
    );

Map<String, dynamic> _$QuizResultModelToJson(QuizResultModel instance) =>
    <String, dynamic>{
      'id': instance.id,
      'quizId': instance.quizId,
      'userId': instance.userId,
      'category': instance.category,
      'difficulty': instance.difficulty,
      'score': instance.score,
      'totalQuestions': instance.totalQuestions,
      'correctCount': instance.correctCount,
      'wrongCount': instance.wrongCount,
      'skippedCount': instance.skippedCount,
      'percentage': instance.percentage,
      'timeTaken': instance.timeTaken,
      'xpEarned': instance.xpEarned,
      'answers': instance.answers,
      'completedAt': QuizResultModel._dateTimeToJson(instance.completedAt),
    };
