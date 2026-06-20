import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../models/quiz_model.dart';
import '../../models/quiz_result_model.dart';
import '../../repositories/quiz_repository.dart';
import '../providers.dart';

class QuizSessionState {
  final QuizModel? quiz;
  final int currentQuestionIndex;
  final Map<int, String> answers;
  final Set<int> markedQuestions;
  final int remainingSeconds;
  final bool isCompleted;
  final QuizResultModel? result;
  final bool isLoading;
  final String? error;

  const QuizSessionState({
    this.quiz,
    this.currentQuestionIndex = 0,
    this.answers = const {},
    this.markedQuestions = const {},
    this.remainingSeconds = 0,
    this.isCompleted = false,
    this.result,
    this.isLoading = true,
    this.error,
  });

  QuizSessionState copyWith({
    QuizModel? quiz,
    int? currentQuestionIndex,
    Map<int, String>? answers,
    Set<int>? markedQuestions,
    int? remainingSeconds,
    bool? isCompleted,
    QuizResultModel? result,
    bool? isLoading,
    String? error,
    bool clearError = false,
  }) {
    return QuizSessionState(
      quiz: quiz ?? this.quiz,
      currentQuestionIndex: currentQuestionIndex ?? this.currentQuestionIndex,
      answers: answers ?? this.answers,
      markedQuestions: markedQuestions ?? this.markedQuestions,
      remainingSeconds: remainingSeconds ?? this.remainingSeconds,
      isCompleted: isCompleted ?? this.isCompleted,
      result: result ?? this.result,
      isLoading: isLoading ?? this.isLoading,
      error: clearError ? null : error ?? this.error,
    );
  }
}

class QuizSessionNotifier extends StateNotifier<QuizSessionState> {
  final QuizRepository _quizRepository;

  QuizSessionNotifier({required QuizRepository quizRepository})
      : _quizRepository = quizRepository,
        super(const QuizSessionState());

  void setQuiz(QuizModel quiz) {
    final timeLimitMinutes = _getTimeLimit(quiz.questionCount);
    state = state.copyWith(
      quiz: quiz,
      remainingSeconds: timeLimitMinutes * 60,
      isLoading: false,
    );
  }

  Future<void> loadQuiz(String quizId) async {
    state = state.copyWith(isLoading: true, clearError: true);
    try {
      final result = await _quizRepository.getCachedQuiz(quizId);
      if (result.isRight) {
        final quiz = result.right;
        if (quiz != null) {
          final timeLimitMinutes = _getTimeLimit(quiz.questionCount);
          state = state.copyWith(
            quiz: quiz,
            remainingSeconds: timeLimitMinutes * 60,
            isLoading: false,
          );
        } else {
          state = state.copyWith(
            isLoading: false,
            error: 'Quiz not found',
          );
        }
      } else {
        state = state.copyWith(
          isLoading: false,
          error: result.left.message,
        );
      }
    } catch (e) {
      state = state.copyWith(
        isLoading: false,
        error: e.toString(),
      );
    }
  }

  void answerQuestion(int questionIndex, String answer) {
    final newAnswers = Map<int, String>.from(state.answers);
    newAnswers[questionIndex] = answer;
    state = state.copyWith(answers: newAnswers);
  }

  void toggleMarkQuestion(int questionIndex) {
    final newMarked = Set<int>.from(state.markedQuestions);
    if (newMarked.contains(questionIndex)) {
      newMarked.remove(questionIndex);
    } else {
      newMarked.add(questionIndex);
    }
    state = state.copyWith(markedQuestions: newMarked);
  }

  void goToQuestion(int index) {
    if (index >= 0 && index < (state.quiz?.questions.length ?? 0)) {
      state = state.copyWith(currentQuestionIndex: index);
    }
  }

  void skipQuestion(int questionIndex) {
    final newAnswers = Map<int, String>.from(state.answers);
    newAnswers.remove(questionIndex);
    state = state.copyWith(answers: newAnswers);
    nextQuestion();
  }

  void nextQuestion() {
    goToQuestion(state.currentQuestionIndex + 1);
  }

  void previousQuestion() {
    goToQuestion(state.currentQuestionIndex - 1);
  }

  void tick(int seconds) {
    if (state.remainingSeconds > 0) {
      state = state.copyWith(remainingSeconds: state.remainingSeconds - 1);
      if (state.remainingSeconds <= 0) {
        submitQuiz();
      }
    }
  }

  Future<void> submitQuiz() async {
    final quiz = state.quiz;
    if (quiz == null) return;

    state = state.copyWith(isLoading: true, isCompleted: true);

    int correctCount = 0;
    int wrongCount = 0;
    int skippedCount = 0;
    final Map<String, String> stringAnswers = {};

    for (int i = 0; i < quiz.questions.length; i++) {
      final question = quiz.questions[i];
      final answer = state.answers[i];
      stringAnswers[question.id] = answer ?? '';

      if (answer == null || answer.isEmpty) {
        skippedCount++;
      } else if (answer == question.correctAnswer) {
        correctCount++;
      } else {
        wrongCount++;
      }
    }

    final total = quiz.questions.length;
    final percentage = total > 0 ? (correctCount / total) * 100 : 0.0;
    final timeTaken = _getTimeLimit(quiz.questionCount) * 60 - state.remainingSeconds;

    int xpEarned = 0;
    xpEarned += correctCount * 10; // +10 per correct answer
    xpEarned += 50; // +50 quiz completion
    if (percentage >= 100) xpEarned += 100; // +100 perfect score bonus

    final result = QuizResultModel(
      id: DateTime.now().millisecondsSinceEpoch.toString(),
      quizId: quiz.id,
      userId: quiz.userId,
      category: quiz.category,
      difficulty: quiz.difficulty,
      score: correctCount,
      totalQuestions: total,
      correctCount: correctCount,
      wrongCount: wrongCount,
      skippedCount: skippedCount,
      percentage: percentage,
      timeTaken: timeTaken,
      xpEarned: xpEarned,
      answers: stringAnswers,
      completedAt: DateTime.now(),
    );

    state = state.copyWith(
      result: result,
      isLoading: false,
    );

    // Save result asynchronously
    try {
      await _quizRepository.saveQuizResult(result);
    } catch (_) {}
  }

  int _getTimeLimit(int questionCount) {
    if (questionCount <= 10) return 5;
    if (questionCount <= 20) return 10;
    if (questionCount <= 30) return 15;
    return 25;
  }
}

final quizSessionProvider =
    StateNotifierProvider.family<QuizSessionNotifier, QuizSessionState, String>(
  (ref, quizId) {
    return QuizSessionNotifier(
      quizRepository: ref.read(quizRepositoryProvider),
    );
  },
);
