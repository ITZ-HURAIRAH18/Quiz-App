import 'dart:async';
import 'dart:math';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:uuid/uuid.dart';

import '../../core/constants/app_constants.dart';
import '../../core/errors/failure.dart';
import '../../models/quiz_model.dart';
import '../../models/quiz_result_model.dart';
import '../providers.dart';
import '../../repositories/quiz_repository.dart';

const _uuid = Uuid();

class QuizState {
  final QuizModel? currentQuiz;
  final bool isLoading;
  final String? error;
  final String selectedCategory;
  final String selectedDifficulty;
  final int selectedQuestionCount;
  final String? customTopic;
  final int currentQuestionIndex;
  final Map<int, String> answers;
  final Set<int> markedQuestions;
  final int timeRemaining;
  final bool isQuizActive;
  final bool showResults;

  bool get canGenerate =>
      selectedCategory.isNotEmpty &&
      selectedDifficulty.isNotEmpty &&
      selectedQuestionCount > 0;

  const QuizState({
    this.currentQuiz,
    this.isLoading = false,
    this.error,
    this.selectedCategory = 'Flutter',
    this.selectedDifficulty = 'Beginner',
    this.selectedQuestionCount = 10,
    this.customTopic,
    this.currentQuestionIndex = 0,
    this.answers = const {},
    this.markedQuestions = const {},
    this.timeRemaining = 0,
    this.isQuizActive = false,
    this.showResults = false,
  });

  QuizState copyWith({
    QuizModel? currentQuiz,
    bool? isLoading,
    String? error,
    String? selectedCategory,
    String? selectedDifficulty,
    int? selectedQuestionCount,
    String? customTopic,
    int? currentQuestionIndex,
    Map<int, String>? answers,
    Set<int>? markedQuestions,
    int? timeRemaining,
    bool? isQuizActive,
    bool? showResults,
    bool clearError = false,
    bool clearQuiz = false,
  }) {
    return QuizState(
      currentQuiz: clearQuiz ? null : currentQuiz ?? this.currentQuiz,
      isLoading: isLoading ?? this.isLoading,
      error: clearError ? null : error ?? this.error,
      selectedCategory: selectedCategory ?? this.selectedCategory,
      selectedDifficulty: selectedDifficulty ?? this.selectedDifficulty,
      selectedQuestionCount: selectedQuestionCount ?? this.selectedQuestionCount,
      customTopic: clearQuiz ? null : customTopic ?? this.customTopic,
      currentQuestionIndex: clearQuiz ? 0 : currentQuestionIndex ?? this.currentQuestionIndex,
      answers: clearQuiz ? const {} : answers ?? this.answers,
      markedQuestions: clearQuiz ? const {} : markedQuestions ?? this.markedQuestions,
      timeRemaining: clearQuiz ? 0 : timeRemaining ?? this.timeRemaining,
      isQuizActive: clearQuiz ? false : isQuizActive ?? this.isQuizActive,
      showResults: clearQuiz ? false : showResults ?? this.showResults,
    );
  }
}

class QuizNotifier extends StateNotifier<QuizState> {
  final QuizRepository _quizRepository;
  Timer? _timer;

  QuizNotifier({
    required QuizRepository quizRepository,
  }) : _quizRepository = quizRepository,
       super(const QuizState());

  @override
  void dispose() {
    _timer?.cancel();
    super.dispose();
  }

  void setCategory(String category) {
    state = state.copyWith(selectedCategory: category);
  }

  void setDifficulty(String difficulty) {
    state = state.copyWith(selectedDifficulty: difficulty);
  }

  void setQuestionCount(int count) {
    state = state.copyWith(selectedQuestionCount: count);
  }

  void setCustomTopic(String? topic) {
    state = state.copyWith(customTopic: topic);
  }

  void toggleCustomTopic() {
    if (state.customTopic != null) {
      state = state.copyWith(customTopic: null);
    } else {
      state = state.copyWith(customTopic: '');
    }
  }

  Future<void> generateQuiz({required String userId}) async {
    state = state.copyWith(isLoading: true, clearError: true, clearQuiz: true);
    final result = await _quizRepository.generateQuiz(
      category: state.selectedCategory,
      difficulty: state.selectedDifficulty,
      count: state.selectedQuestionCount,
      customTopic: state.customTopic,
      userId: userId,
    );
    if (result.isRight) {
      final quiz = result.right;
      state = state.copyWith(
        currentQuiz: quiz,
        isLoading: false,
      );
    } else {
      final failure = result.left;
      state = state.copyWith(
        isLoading: false,
        error: failure.message,
      );
    }
  }

  void startQuiz() {
    if (state.currentQuiz == null) return;
    _timer?.cancel();
    state = state.copyWith(
      isQuizActive: true,
      timeRemaining: state.currentQuiz!.timeLimit,
      currentQuestionIndex: 0,
      showResults: false,
    );
    _timer = Timer.periodic(const Duration(seconds: 1), (_) => tickTimer());
  }

  void answerQuestion(int questionIndex, String answer) {
    final updatedAnswers = Map<int, String>.from(state.answers);
    updatedAnswers[questionIndex] = answer;
    state = state.copyWith(answers: updatedAnswers);
  }

  void markForReview(int questionIndex) {
    final updated = Set<int>.from(state.markedQuestions);
    if (updated.contains(questionIndex)) {
      updated.remove(questionIndex);
    } else {
      updated.add(questionIndex);
    }
    state = state.copyWith(markedQuestions: updated);
  }

  void nextQuestion() {
    if (state.currentQuiz == null) return;
    final nextIndex = state.currentQuestionIndex + 1;
    if (nextIndex < state.currentQuiz!.questions.length) {
      state = state.copyWith(currentQuestionIndex: nextIndex);
    }
  }

  void previousQuestion() {
    if (state.currentQuestionIndex > 0) {
      state = state.copyWith(currentQuestionIndex: state.currentQuestionIndex - 1);
    }
  }

  void skipQuestion() {
    if (state.currentQuiz == null) return;
    final nextIndex = state.currentQuestionIndex + 1;
    if (nextIndex < state.currentQuiz!.questions.length) {
      final updatedAnswers = Map<int, String>.from(state.answers);
      updatedAnswers.remove(state.currentQuestionIndex);
      state = state.copyWith(
        currentQuestionIndex: nextIndex,
        answers: updatedAnswers,
      );
    }
  }

  Future<void> submitQuiz() async {
    _timer?.cancel();
    if (state.currentQuiz == null) return;

    state = state.copyWith(isLoading: true);
    try {
      final quiz = state.currentQuiz!;
      int correctCount = 0;
      int wrongCount = 0;
      int skippedCount = 0;

      for (int i = 0; i < quiz.questions.length; i++) {
        final answer = state.answers[i];
        if (answer == null) {
          skippedCount++;
        } else if (answer == quiz.questions[i].correctAnswer) {
          correctCount++;
        } else {
          wrongCount++;
        }
      }

      final totalQuestions = quiz.questions.length;
      final percentage = totalQuestions > 0
          ? (correctCount / totalQuestions) * 100
          : 0.0;
      final score = correctCount;
      final timeTaken = quiz.timeLimit - state.timeRemaining;
      final totalCorrect = correctCount;
      final totalWrong = wrongCount;
      final totalSkipped = skippedCount;

      int xpEarned = correctCount * AppConstants.xpValues['correctAnswer']!;
      xpEarned += AppConstants.xpValues['quizCompletion']!;
      if (percentage == 100.0) {
        xpEarned += AppConstants.xpValues['perfectScore']!;
      }

      final result = QuizResultModel(
        id: _uuid.v4(),
        quizId: quiz.id,
        userId: quiz.userId,
        category: quiz.category,
        difficulty: quiz.difficulty,
        score: score,
        totalQuestions: totalQuestions,
        correctCount: totalCorrect,
        wrongCount: totalWrong,
        skippedCount: totalSkipped,
        percentage: double.parse(percentage.toStringAsFixed(1)),
        timeTaken: max(0, timeTaken),
        xpEarned: xpEarned,
        answers: state.answers.map((key, value) => MapEntry(key.toString(), value)),
        completedAt: DateTime.now(),
      );

      await _quizRepository.saveQuizResult(result);

      state = state.copyWith(
        isLoading: false,
        isQuizActive: false,
        showResults: true,
      );
    } catch (e) {
      state = state.copyWith(
        isLoading: false,
        error: 'Failed to submit quiz: ${e.toString()}',
      );
    }
  }

  void tickTimer() {
    if (state.timeRemaining <= 0) {
      _timer?.cancel();
      submitQuiz();
      return;
    }
    state = state.copyWith(timeRemaining: state.timeRemaining - 1);
  }

  void resetQuiz() {
    _timer?.cancel();
    state = state.copyWith(clearQuiz: true);
  }
}

final quizStateProvider = StateNotifierProvider.autoDispose<QuizNotifier, QuizState>((ref) {
  return QuizNotifier(
    quizRepository: ref.read(quizRepositoryProvider),
  );
});

final quizProvider = quizStateProvider;
