import '../../data/hardcoded_questions.dart';
import '../../models/question_model.dart';

class GeminiService {
  Future<List<QuestionModel>> generateQuiz({
    required String category,
    required String difficulty,
    required int count,
    String? customTopic,
    required String userId,
  }) async {
    return HardcodedQuestions.getQuestions(
      category: category,
      difficulty: difficulty,
      count: count,
      customTopic: customTopic,
    );
  }

  Future<String> generateFeedback(
    List<QuestionModel> questions,
    int score,
    int total,
    String resultId,
  ) async {
    return 'Great effort! Keep practicing to improve your scores.';
  }
}

class QuizGenerationException implements Exception {
  final String message;
  const QuizGenerationException(this.message);

  @override
  String toString() => message;
}
