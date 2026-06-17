import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:equatable/equatable.dart';
import 'package:json_annotation/json_annotation.dart';

part 'quiz_result_model.g.dart';

@JsonSerializable()
class QuizResultModel extends Equatable {
  final String id;
  final String quizId;
  final String userId;
  final String category;
  final String difficulty;
  final int score;
  final int totalQuestions;
  final int correctCount;
  final int wrongCount;
  final int skippedCount;
  final double percentage;
  final int timeTaken;
  final int xpEarned;
  final Map<String, String> answers;

  @JsonKey(fromJson: _dateTimeFromJson, toJson: _dateTimeToJson)
  final DateTime? completedAt;

  const QuizResultModel({
    required this.id,
    required this.quizId,
    required this.userId,
    this.category = 'General',
    this.difficulty = 'medium',
    this.score = 0,
    this.totalQuestions = 0,
    this.correctCount = 0,
    this.wrongCount = 0,
    this.skippedCount = 0,
    this.percentage = 0.0,
    this.timeTaken = 0,
    this.xpEarned = 0,
    this.answers = const {},
    this.completedAt,
  });

  factory QuizResultModel.empty() => const QuizResultModel(
    id: '',
    quizId: '',
    userId: '',
  );

  bool get isPassed => percentage >= 40.0;

  String get grade {
    if (percentage >= 90.0) return 'A';
    if (percentage >= 75.0) return 'B';
    if (percentage >= 60.0) return 'C';
    if (percentage >= 40.0) return 'D';
    return 'F';
  }

  factory QuizResultModel.fromJson(Map<String, dynamic> json) =>
      _$QuizResultModelFromJson(json);

  Map<String, dynamic> toJson() => _$QuizResultModelToJson(this);

  static QuizResultModel? fromFirestore(
      DocumentSnapshot<Map<String, dynamic>>? doc) {
    if (doc == null || !doc.exists) return null;
    return QuizResultModel.fromJson(doc.data()!);
  }

  Map<String, dynamic> toFirestore() {
    final json = toJson();
    if (json['completedAt'] != null) {
      json['completedAt'] = Timestamp.fromDate(
        DateTime.parse(json['completedAt'] as String),
      );
    }
    return json;
  }

  QuizResultModel copyWith({
    String? id,
    String? quizId,
    String? userId,
    String? category,
    String? difficulty,
    int? score,
    int? totalQuestions,
    int? correctCount,
    int? wrongCount,
    int? skippedCount,
    double? percentage,
    int? timeTaken,
    int? xpEarned,
    Map<String, String>? answers,
    DateTime? completedAt,
  }) {
    return QuizResultModel(
      id: id ?? this.id,
      quizId: quizId ?? this.quizId,
      userId: userId ?? this.userId,
      category: category ?? this.category,
      difficulty: difficulty ?? this.difficulty,
      score: score ?? this.score,
      totalQuestions: totalQuestions ?? this.totalQuestions,
      correctCount: correctCount ?? this.correctCount,
      wrongCount: wrongCount ?? this.wrongCount,
      skippedCount: skippedCount ?? this.skippedCount,
      percentage: percentage ?? this.percentage,
      timeTaken: timeTaken ?? this.timeTaken,
      xpEarned: xpEarned ?? this.xpEarned,
      answers: answers ?? this.answers,
      completedAt: completedAt ?? this.completedAt,
    );
  }

  static DateTime? _dateTimeFromJson(dynamic value) {
    if (value == null) return null;
    if (value is Timestamp) return value.toDate();
    if (value is String) return DateTime.parse(value);
    if (value is DateTime) return value;
    return null;
  }

  static String? _dateTimeToJson(DateTime? date) {
    return date?.toIso8601String();
  }

  @override
  List<Object?> get props => [
        id,
        quizId,
        userId,
        category,
        difficulty,
        score,
        totalQuestions,
        correctCount,
        wrongCount,
        skippedCount,
        percentage,
        timeTaken,
        xpEarned,
        answers,
        completedAt,
      ];
}
