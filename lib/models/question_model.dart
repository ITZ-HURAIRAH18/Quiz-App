import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:equatable/equatable.dart';
import 'package:json_annotation/json_annotation.dart';

part 'question_model.g.dart';

@JsonSerializable()
class QuestionModel extends Equatable {
  final String id;
  final String question;
  final List<String> options;
  final String correctAnswer;
  final String explanation;

  final String? userAnswer;

  final bool? isCorrect;

  final bool isMarked;

  final int? timeTaken;

  const QuestionModel({
    required this.id,
    required this.question,
    required this.options,
    required this.correctAnswer,
    this.explanation = '',
    this.userAnswer,
    this.isCorrect,
    this.isMarked = false,
    this.timeTaken,
  });

  factory QuestionModel.fromJson(Map<String, dynamic> json) =>
      _$QuestionModelFromJson(json);

  Map<String, dynamic> toJson() => _$QuestionModelToJson(this);

  static QuestionModel? fromFirestore(
      DocumentSnapshot<Map<String, dynamic>>? doc) {
    if (doc == null || !doc.exists) return null;
    return QuestionModel.fromJson(doc.data()!);
  }

  Map<String, dynamic> toFirestore() => toJson();

  QuestionModel copyWith({
    String? id,
    String? question,
    List<String>? options,
    String? correctAnswer,
    String? explanation,
    String? userAnswer,
    bool? isCorrect,
    bool? isMarked,
    int? timeTaken,
  }) {
    return QuestionModel(
      id: id ?? this.id,
      question: question ?? this.question,
      options: options ?? this.options,
      correctAnswer: correctAnswer ?? this.correctAnswer,
      explanation: explanation ?? this.explanation,
      userAnswer: userAnswer ?? this.userAnswer,
      isCorrect: isCorrect ?? this.isCorrect,
      isMarked: isMarked ?? this.isMarked,
      timeTaken: timeTaken ?? this.timeTaken,
    );
  }

  @override
  List<Object?> get props => [
        id,
        question,
        options,
        correctAnswer,
        explanation,
        userAnswer,
        isCorrect,
        isMarked,
        timeTaken,
      ];
}
