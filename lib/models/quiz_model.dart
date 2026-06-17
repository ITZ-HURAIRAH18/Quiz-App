import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:equatable/equatable.dart';
import 'package:json_annotation/json_annotation.dart';
import 'question_model.dart';

part 'quiz_model.g.dart';

@JsonSerializable(explicitToJson: true)
class QuizModel extends Equatable {
  final String id;
  final String category;
  final String difficulty;
  final int questionCount;
  final int timeLimit;
  final List<QuestionModel> questions;

  @JsonKey(fromJson: _dateTimeFromJson, toJson: _dateTimeToJson)
  final DateTime? createdAt;

  final String userId;
  final bool isCustomTopic;
  final String? customTopic;

  const QuizModel({
    required this.id,
    this.category = 'General',
    this.difficulty = 'medium',
    this.questionCount = 0,
    this.timeLimit = 10,
    this.questions = const [],
    this.createdAt,
    required this.userId,
    this.isCustomTopic = false,
    this.customTopic,
  });

  factory QuizModel.fromJson(Map<String, dynamic> json) =>
      _$QuizModelFromJson(json);

  Map<String, dynamic> toJson() => _$QuizModelToJson(this);

  static QuizModel? fromFirestore(DocumentSnapshot<Map<String, dynamic>>? doc) {
    if (doc == null || !doc.exists) return null;
    return QuizModel.fromJson(doc.data()!);
  }

  Map<String, dynamic> toFirestore() {
    final json = toJson();
    if (json['createdAt'] != null) {
      json['createdAt'] = Timestamp.fromDate(
        DateTime.parse(json['createdAt'] as String),
      );
    }
    return json;
  }

  QuizModel copyWith({
    String? id,
    String? category,
    String? difficulty,
    int? questionCount,
    int? timeLimit,
    List<QuestionModel>? questions,
    DateTime? createdAt,
    String? userId,
    bool? isCustomTopic,
    String? customTopic,
  }) {
    return QuizModel(
      id: id ?? this.id,
      category: category ?? this.category,
      difficulty: difficulty ?? this.difficulty,
      questionCount: questionCount ?? this.questionCount,
      timeLimit: timeLimit ?? this.timeLimit,
      questions: questions ?? this.questions,
      createdAt: createdAt ?? this.createdAt,
      userId: userId ?? this.userId,
      isCustomTopic: isCustomTopic ?? this.isCustomTopic,
      customTopic: customTopic ?? this.customTopic,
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
        category,
        difficulty,
        questionCount,
        timeLimit,
        questions,
        createdAt,
        userId,
        isCustomTopic,
        customTopic,
      ];
}
