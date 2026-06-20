import 'package:uuid/uuid.dart';

import '../core/constants/app_constants.dart';
import '../core/errors/failure.dart';
import '../models/quiz_model.dart';
import '../models/quiz_result_model.dart';
import '../services/firebase/firestore_service.dart';
import '../services/gemini/gemini_service.dart';

const _uuid = Uuid();

class QuizRepository {
  final GeminiService _geminiService;
  final FirestoreService _firestoreService;

  QuizRepository({
    required GeminiService geminiService,
    required FirestoreService firestoreService,
  }) : _geminiService = geminiService,
       _firestoreService = firestoreService;

  List<Map<String, String>> getCategories() {
    return AppConstants.categories;
  }

  List<String> getDifficulties() {
    return List<String>.from(AppConstants.difficultyLevels);
  }

  List<int> getQuestionCounts() {
    return List<int>.from(AppConstants.questionCounts);
  }

  Future<Either<Failure, QuizModel>> generateQuiz({
    required String category,
    required String difficulty,
    required int count,
    String? customTopic,
    required String userId,
  }) async {
    try {
      final questions = await _geminiService.generateQuiz(
        category: category,
        difficulty: difficulty,
        count: count,
        customTopic: customTopic,
        userId: userId,
      );

      final quizId = _uuid.v4();
      final timeLimit = _calculateTimeLimit(count, difficulty);

      final quizModel = QuizModel(
        id: quizId,
        category: category,
        difficulty: difficulty,
        questionCount: questions.length,
        questions: questions,
        createdAt: DateTime.now(),
        timeLimit: timeLimit,
        userId: userId,
        isCustomTopic: customTopic != null,
        customTopic: customTopic,
      );

      await _cacheQuiz(quizModel);

      return Right(quizModel);
    } on QuizGenerationException catch (e) {
      return Left(QuizGenerationFailure(message: e.message));
    } catch (e, s) {
      return Left(
        NetworkFailure(
          message: 'Failed to generate quiz: ${e.toString()}',
          stackTrace: s,
        ),
      );
    }
  }

  Future<Either<Failure, QuizModel?>> getCachedQuiz(String quizId) async {
    try {
      final doc = await _firestoreService.getDocument('quizzes', quizId);
      if (!doc.exists) {
        return const Right(null);
      }
      return Right(QuizModel.fromJson(doc.data()!));
    } catch (e, s) {
      return Left(
        CacheFailure(
          message: 'Failed to load quiz: ${e.toString()}',
          stackTrace: s,
        ),
      );
    }
  }

  Future<Either<Failure, void>> saveQuiz(QuizModel quiz) async {
    try {
      await _firestoreService.setDocument('quizzes', quiz.id, quiz.toJson());
      return const Right(null);
    } catch (e, s) {
      return Left(
        DatabaseFailure(
          message: 'Failed to save quiz: ${e.toString()}',
          stackTrace: s,
        ),
      );
    }
  }

  Future<Either<Failure, List<QuizResultModel>>> getQuizHistory(
    String userId,
  ) async {
    try {
      final docs = await _firestoreService.getCollection(
        'results',
        queries: [QueryFilter(field: 'userId', value: userId)],
      );

      final results = docs.map((doc) => QuizResultModel.fromJson(doc)).toList()
        ..sort((a, b) {
          final aDate = a.completedAt ?? DateTime.fromMillisecondsSinceEpoch(0);
          final bDate = b.completedAt ?? DateTime.fromMillisecondsSinceEpoch(0);
          return bDate.compareTo(aDate);
        });

      return Right(results);
    } catch (e, s) {
      return Left(
        DatabaseFailure(
          message: 'Failed to load history: ${e.toString()}',
          stackTrace: s,
        ),
      );
    }
  }

  Future<Either<Failure, QuizResultModel?>> getQuizResult(
    String resultId,
  ) async {
    try {
      final doc = await _firestoreService.getDocument('results', resultId);
      if (!doc.exists) return const Right(null);
      return Right(QuizResultModel.fromJson(doc.data()!));
    } catch (e, s) {
      return Left(
        DatabaseFailure(
          message: 'Failed to load result: ${e.toString()}',
          stackTrace: s,
        ),
      );
    }
  }

  Future<Either<Failure, void>> saveQuizResult(QuizResultModel result) async {
    try {
      await _firestoreService.setDocument(
        'results',
        result.id,
        result.toJson(),
      );
      return const Right(null);
    } catch (e, s) {
      return Left(
        DatabaseFailure(
          message: 'Failed to save result: ${e.toString()}',
          stackTrace: s,
        ),
      );
    }
  }

  Future<Either<Failure, void>> deleteQuiz(String quizId) async {
    try {
      await _firestoreService.deleteDocument('quizzes', quizId);
      return const Right(null);
    } catch (e, s) {
      return Left(
        DatabaseFailure(
          message: 'Failed to delete quiz: ${e.toString()}',
          stackTrace: s,
        ),
      );
    }
  }

  Future<Either<Failure, void>> deleteQuizResult(String resultId) async {
    try {
      await _firestoreService.deleteDocument('results', resultId);
      return const Right(null);
    } catch (e, s) {
      return Left(
        DatabaseFailure(
          message: 'Failed to delete result: ${e.toString()}',
          stackTrace: s,
        ),
      );
    }
  }

  Future<void> _cacheQuiz(QuizModel quiz) async {
    try {
      await _firestoreService.setDocument('quizzes', quiz.id, quiz.toJson());
    } catch (_) {}
  }

  int _calculateTimeLimit(int questionCount, String difficulty) {
    int baseMinutes = 1;
    if (questionCount <= 10)
      baseMinutes = 5;
    else if (questionCount <= 20)
      baseMinutes = 10;
    else if (questionCount <= 30)
      baseMinutes = 15;
    else
      baseMinutes = 25;

    switch (difficulty.toLowerCase()) {
      case 'beginner':
        return baseMinutes;
      case 'intermediate':
        return (baseMinutes * 0.9).ceil();
      case 'advanced':
        return (baseMinutes * 0.75).ceil();
      case 'expert':
        return (baseMinutes * 0.6).ceil();
      default:
        return baseMinutes;
    }
  }
}
