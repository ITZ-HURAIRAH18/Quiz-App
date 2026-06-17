import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/errors/failure.dart';
import '../../models/quiz_result_model.dart';
import '../providers.dart';
import '../../repositories/quiz_repository.dart';

class QuizHistoryState {
  final List<QuizResultModel> results;
  final bool isLoading;
  final String? error;
  final QuizResultModel? selectedResult;

  const QuizHistoryState({
    this.results = const [],
    this.isLoading = false,
    this.error,
    this.selectedResult,
  });

  QuizHistoryState copyWith({
    List<QuizResultModel>? results,
    bool? isLoading,
    String? error,
    QuizResultModel? selectedResult,
    bool clearError = false,
  }) {
    return QuizHistoryState(
      results: results ?? this.results,
      isLoading: isLoading ?? this.isLoading,
      error: clearError ? null : error ?? this.error,
      selectedResult: selectedResult ?? this.selectedResult,
    );
  }
}

class QuizHistoryNotifier extends StateNotifier<QuizHistoryState> {
  final QuizRepository _quizRepository;

  QuizHistoryNotifier({
    required QuizRepository quizRepository,
  }) : _quizRepository = quizRepository,
       super(const QuizHistoryState());

  Future<void> loadHistory(String userId) async {
    state = state.copyWith(isLoading: true, clearError: true);
    final result = await _quizRepository.getQuizHistory(userId);
    if (result.isRight) {
      final results = result.right;
      state = state.copyWith(
        results: results,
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

  Future<void> loadResultDetail(String resultId) async {
    state = state.copyWith(isLoading: true, clearError: true);
    final result = await _quizRepository.getQuizResult(resultId);
    if (result.isRight) {
      final selectedResult = result.right;
      state = state.copyWith(
        selectedResult: selectedResult,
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

  Future<void> deleteResult(String resultId) async {
    state = state.copyWith(isLoading: true, clearError: true);
    final result = await _quizRepository.deleteQuiz(resultId);
    if (result.isRight) {
      state = state.copyWith(
        isLoading: false,
        results: state.results.where((r) => r.id != resultId).toList(),
        selectedResult: state.selectedResult?.id == resultId
            ? null
            : state.selectedResult,
      );
    } else {
      final failure = result.left;
      state = state.copyWith(
        isLoading: false,
        error: failure.message,
      );
    }
  }
}

final quizHistoryStateProvider =
    StateNotifierProvider.autoDispose<QuizHistoryNotifier, QuizHistoryState>(
        (ref) {
  return QuizHistoryNotifier(
    quizRepository: ref.read(quizRepositoryProvider),
  );
});
