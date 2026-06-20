import 'dart:async';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:ai_quiz_master/core/theme/app_colors.dart';
import 'package:ai_quiz_master/core/utils/extensions.dart';
import 'package:ai_quiz_master/models/quiz_model.dart';
import 'package:ai_quiz_master/models/question_model.dart';
import 'package:ai_quiz_master/providers/quiz/quiz_session_provider.dart';

class QuizScreen extends ConsumerStatefulWidget {
  final String quizId;

  const QuizScreen({super.key, required this.quizId});

  @override
  ConsumerState<QuizScreen> createState() => _QuizScreenState();
}

class _QuizScreenState extends ConsumerState<QuizScreen>
    with TickerProviderStateMixin {
  late String _quizId;
  late PageController _pageController;
  late AnimationController _questionAnimController;
  late Animation<double> _questionSlideAnimation;
  Timer? _timerTicker;
  int _remainingSeconds = 0;
  int _totalSeconds = 0;
  bool _initialized = false;

  @override
  void initState() {
    super.initState();
    _quizId = widget.quizId;
    _pageController = PageController();
    _questionAnimController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 300),
    );
    _questionSlideAnimation = CurvedAnimation(
      parent: _questionAnimController,
      curve: Curves.easeOutCubic,
    );
    _questionAnimController.forward();
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
  }

  @override
  void dispose() {
    _pageController.dispose();
    _questionAnimController.dispose();
    _timerTicker?.cancel();
    super.dispose();
  }

  void _startLocalTimer(int totalSeconds) {
    _totalSeconds = totalSeconds;
    _remainingSeconds = totalSeconds;
    _timerTicker?.cancel();
    _timerTicker = Timer.periodic(const Duration(seconds: 1), (timer) {
      if (!mounted) {
        timer.cancel();
        return;
      }
      setState(() {
        _remainingSeconds--;
      });
      ref.read(quizSessionProvider(_quizId).notifier).tick(_remainingSeconds);
      if (_remainingSeconds <= 0) {
        timer.cancel();
        _autoSubmit();
      }
    });
  }

  void _syncTimer() {
    final state = ref.read(quizSessionProvider(_quizId));
    final quiz = state.quiz;
    if (quiz == null) return;
    if (_remainingSeconds <= 0 && state.remainingSeconds > 0) {
      _startLocalTimer(state.remainingSeconds);
    }
  }

  bool _navigatingToResults = false;
  bool _hasSubmitted = false;

  void _autoSubmit() {
    if (_hasSubmitted) return;
    _hasSubmitted = true;
    _timerTicker?.cancel();
    ref.read(quizSessionProvider(_quizId).notifier).submitQuiz();
  }

  Future<bool> _onWillPop() async {
    final result = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Leave Quiz?'),
        content: const Text(
          'Your progress will be lost if you leave this quiz.',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx, false),
            child: const Text('Stay'),
          ),
          TextButton(
            onPressed: () => Navigator.pop(ctx, true),
            child: const Text('Leave'),
          ),
        ],
      ),
    );
    return result ?? false;
  }

  @override
  Widget build(BuildContext context) {
    final state = ref.watch(quizSessionProvider(_quizId));

    if (!_initialized) {
      _initialized = true;
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (!mounted) return;
        final rawExtra = GoRouterState.of(context).extra;
        if (rawExtra is Map<String, dynamic> && rawExtra['quiz'] is QuizModel) {
          ref
              .read(quizSessionProvider(_quizId).notifier)
              .setQuiz(rawExtra['quiz'] as QuizModel);
        } else {
          ref.read(quizSessionProvider(_quizId).notifier).loadQuiz(_quizId);
        }
      });
    }

    if (state.isLoading) {
      return const Scaffold(body: Center(child: CircularProgressIndicator()));
    }

    if (state.error != null) {
      return Scaffold(
        appBar: AppBar(title: const Text('Quiz')),
        body: Center(
          child: Padding(
            padding: const EdgeInsets.all(24),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                const Icon(
                  Icons.error_outline,
                  size: 56,
                  color: AppColors.error,
                ),
                const SizedBox(height: 16),
                Text(
                  'Failed to load quiz',
                  style: context.textTheme.titleLarge,
                ),
                const SizedBox(height: 8),
                Text(
                  state.error!,
                  textAlign: TextAlign.center,
                  style: context.textTheme.bodyMedium,
                ),
                const SizedBox(height: 24),
                ElevatedButton.icon(
                  onPressed: () {
                    _initialized = false;
                    ref.invalidate(quizSessionProvider(_quizId));
                  },
                  icon: const Icon(Icons.refresh),
                  label: const Text('Retry'),
                ),
              ],
            ),
          ),
        ),
      );
    }

    final quiz = state.quiz;
    if (quiz == null) {
      return const Scaffold(body: Center(child: Text('Quiz not found')));
    }

    if (quiz.questions.isEmpty) {
      return Scaffold(
        appBar: AppBar(title: const Text('Quiz')),
        body: Center(
          child: Padding(
            padding: const EdgeInsets.all(24),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                const Icon(
                  Icons.quiz_outlined,
                  size: 56,
                  color: AppColors.textTertiary,
                ),
                const SizedBox(height: 16),
                Text(
                  'No questions available',
                  style: context.textTheme.titleLarge,
                ),
                const SizedBox(height: 8),
                const Text(
                  'Create a new quiz and try again.',
                  textAlign: TextAlign.center,
                ),
                const SizedBox(height: 24),
                ElevatedButton.icon(
                  onPressed: () => context.go('/quiz/create'),
                  icon: const Icon(Icons.add),
                  label: const Text('Create Quiz'),
                ),
              ],
            ),
          ),
        ),
      );
    }

    if (state.isCompleted) {
      if (!_navigatingToResults) {
        _navigatingToResults = true;
        WidgetsBinding.instance.addPostFrameCallback((_) {
          if (mounted && state.result != null) {
            context.replace(
              '/quiz/$_quizId/results',
              extra: {'result': state.result, 'questions': quiz.questions},
            );
          }
        });
      }
      return const Scaffold(body: Center(child: CircularProgressIndicator()));
    }

    if (_remainingSeconds <= 0 && state.remainingSeconds > 0) {
      _syncTimer();
    }

    final questions = quiz.questions;
    final currentIndex = state.currentQuestionIndex;
    final currentQuestion = questions[currentIndex];
    final progress = _totalSeconds > 0
        ? _remainingSeconds / _totalSeconds
        : 1.0;

    return PopScope(
      canPop: false,
      onPopInvokedWithResult: (didPop, _) {
        if (didPop) return;
        _onWillPop().then((shouldPop) {
          if (shouldPop && context.mounted) {
            Navigator.of(context).pop();
          }
        });
      },
      child: Scaffold(
        appBar: _buildAppBar(quiz.category, currentIndex, questions.length),
        body: Column(
          children: [
            _TimerBar(progress: progress, remainingSeconds: _remainingSeconds),
            Expanded(
              child: _QuestionArea(
                pageController: _pageController,
                questions: questions,
                currentIndex: currentIndex,
                answers: state.answers,
                onPageChanged: (index) {
                  _questionAnimController.reset();
                  _questionAnimController.forward();
                  ref
                      .read(quizSessionProvider(_quizId).notifier)
                      .goToQuestion(index);
                },
                onAnswerSelected: (index, answer) {
                  ref
                      .read(quizSessionProvider(_quizId).notifier)
                      .answerQuestion(index, answer);
                },
                slideAnimation: _questionSlideAnimation,
              ),
            ),
            _BottomBar(
              currentIndex: currentIndex,
              totalQuestions: questions.length,
              currentQuestion: currentQuestion,
              onPrevious: () {
                if (currentIndex > 0) {
                  _pageController.previousPage(
                    duration: const Duration(milliseconds: 300),
                    curve: Curves.easeInOutCubic,
                  );
                }
              },
              onMarkForReview: () {
                ref
                    .read(quizSessionProvider(_quizId).notifier)
                    .toggleMarkQuestion(currentIndex);
              },
              onSkip: () {
                ref
                    .read(quizSessionProvider(_quizId).notifier)
                    .skipQuestion(currentIndex);
                if (currentIndex < questions.length - 1) {
                  _pageController.nextPage(
                    duration: const Duration(milliseconds: 300),
                    curve: Curves.easeInOutCubic,
                  );
                }
              },
              onNext: () {
                if (currentIndex < questions.length - 1) {
                  _pageController.nextPage(
                    duration: const Duration(milliseconds: 300),
                    curve: Curves.easeInOutCubic,
                  );
                }
              },
              onOpenNavigator: () => _showQuestionNavigator(state),
              onSubmit: () => _showSubmitConfirmDialog(),
              isLastQuestion: currentIndex == questions.length - 1,
              isQuestionMarked: state.markedQuestions.contains(currentIndex),
            ),
          ],
        ),
      ),
    );
  }

  PreferredSizeWidget _buildAppBar(
    String category,
    int currentIndex,
    int total,
  ) {
    final minutes = (_remainingSeconds ~/ 60).toString().padLeft(2, '0');
    final seconds = (_remainingSeconds % 60).toString().padLeft(2, '0');
    final isLowTime = _remainingSeconds <= 30;

    return AppBar(
      title: Text(
        category,
        style: const TextStyle(fontSize: 16, fontWeight: FontWeight.w600),
      ),
      centerTitle: true,
      actions: [
        Container(
          margin: const EdgeInsets.only(right: 12),
          padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
          decoration: BoxDecoration(
            color: isLowTime
                ? AppColors.errorContainer
                : AppColors.primaryContainer,
            borderRadius: BorderRadius.circular(8),
          ),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              Icon(
                isLowTime ? Icons.timer_off_rounded : Icons.timer_outlined,
                size: 16,
                color: isLowTime ? AppColors.error : AppColors.primary,
              ),
              const SizedBox(width: 4),
              Text(
                '$minutes:$seconds',
                style: TextStyle(
                  fontSize: 14,
                  fontWeight: FontWeight.w700,
                  fontFeatures: const [FontFeature.tabularFigures()],
                  color: isLowTime ? AppColors.error : AppColors.primary,
                ),
              ),
            ],
          ),
        ),
        Padding(
          padding: const EdgeInsets.only(right: 8),
          child: Center(
            child: Text(
              '${currentIndex + 1}/$total',
              style: const TextStyle(
                fontSize: 14,
                fontWeight: FontWeight.w600,
                color: AppColors.textSecondary,
              ),
            ),
          ),
        ),
      ],
    );
  }

  void _showQuestionNavigator(QuizSessionState state) {
    final quiz = state.quiz!;
    final questions = quiz.questions;
    final currentIndex = state.currentQuestionIndex;

    showDialog(
      context: context,
      builder: (ctx) => Dialog(
        insetPadding: const EdgeInsets.symmetric(horizontal: 24),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
        child: Container(
          padding: const EdgeInsets.all(20),
          constraints: const BoxConstraints(maxHeight: 400),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  const Text(
                    'Question Navigator',
                    style: TextStyle(
                      fontSize: 17,
                      fontWeight: FontWeight.w600,
                      color: AppColors.textPrimary,
                    ),
                  ),
                  IconButton(
                    icon: const Icon(Icons.close, size: 20),
                    onPressed: () => Navigator.pop(ctx),
                    visualDensity: VisualDensity.compact,
                  ),
                ],
              ),
              const SizedBox(height: 16),
              const _NavigatorLegend(),
              const SizedBox(height: 12),
              Flexible(
                child: GridView.builder(
                  shrinkWrap: true,
                  physics: const BouncingScrollPhysics(),
                  gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                    crossAxisCount: 5,
                    mainAxisSpacing: 8,
                    crossAxisSpacing: 8,
                    childAspectRatio: 1,
                  ),
                  itemCount: questions.length,
                  itemBuilder: (context, index) {
                    final isCurrent = index == currentIndex;
                    final isAnswered = state.answers.containsKey(index);
                    final isMarked = state.markedQuestions.contains(index);

                    Color bgColor;
                    Color textColor;
                    if (isCurrent) {
                      bgColor = AppColors.info;
                      textColor = AppColors.textOnPrimary;
                    } else if (isAnswered) {
                      bgColor = AppColors.success;
                      textColor = AppColors.textOnPrimary;
                    } else if (isMarked) {
                      bgColor = AppColors.warning;
                      textColor = AppColors.textPrimary;
                    } else {
                      bgColor = AppColors.surfaceVariant;
                      textColor = AppColors.textSecondary;
                    }

                    return GestureDetector(
                      onTap: () {
                        Navigator.pop(ctx);
                        _pageController.animateToPage(
                          index,
                          duration: const Duration(milliseconds: 300),
                          curve: Curves.easeInOutCubic,
                        );
                      },
                      child: Container(
                        decoration: BoxDecoration(
                          color: bgColor,
                          borderRadius: BorderRadius.circular(8),
                        ),
                        alignment: Alignment.center,
                        child: Text(
                          '${index + 1}',
                          style: TextStyle(
                            fontSize: 14,
                            fontWeight: FontWeight.w600,
                            color: textColor,
                          ),
                        ),
                      ),
                    );
                  },
                ),
              ),
              const SizedBox(height: 16),
              SizedBox(
                width: double.infinity,
                child: ElevatedButton(
                  onPressed: () {
                    Navigator.pop(ctx);
                    _showSubmitConfirmDialog();
                  },
                  style: ElevatedButton.styleFrom(
                    backgroundColor: AppColors.primary,
                    foregroundColor: AppColors.textOnPrimary,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(12),
                    ),
                  ),
                  child: const Text('Submit Quiz'),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  void _showSubmitConfirmDialog() {
    final state = ref.read(quizSessionProvider(_quizId));
    if (state.quiz == null) return;

    final answered = state.answers.length;
    final total = state.quiz!.questions.length;
    final unanswered = total - answered;

    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
        title: const Text('Submit Quiz?'),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text('Are you sure you want to submit?'),
            const SizedBox(height: 12),
            _SubmitStatRow(
              label: 'Answered',
              value: '$answered',
              color: AppColors.success,
            ),
            const SizedBox(height: 6),
            _SubmitStatRow(
              label: 'Unanswered',
              value: '$unanswered',
              color: unanswered > 0 ? AppColors.warning : AppColors.success,
            ),
            if (unanswered > 0) ...[
              const SizedBox(height: 8),
              const Text(
                'Unanswered questions will be marked as skipped.',
                style: TextStyle(fontSize: 12, color: AppColors.textTertiary),
              ),
            ],
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx),
            child: const Text('Review'),
          ),
          ElevatedButton(
            onPressed: () {
              Navigator.pop(ctx);
              _autoSubmit();
            },
            style: ElevatedButton.styleFrom(
              backgroundColor: AppColors.primary,
              foregroundColor: AppColors.textOnPrimary,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(10),
              ),
            ),
            child: const Text('Submit'),
          ),
        ],
      ),
    );
  }
}

class _SubmitStatRow extends StatelessWidget {
  final String label;
  final String value;
  final Color color;

  const _SubmitStatRow({
    required this.label,
    required this.value,
    required this.color,
  });

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Text(
          label,
          style: const TextStyle(fontSize: 14, color: AppColors.textSecondary),
        ),
        Container(
          padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 2),
          decoration: BoxDecoration(
            color: color.withAlpha(25),
            borderRadius: BorderRadius.circular(6),
          ),
          child: Text(
            value,
            style: TextStyle(
              fontSize: 14,
              fontWeight: FontWeight.w700,
              color: color,
            ),
          ),
        ),
      ],
    );
  }
}

class _TimerBar extends StatelessWidget {
  final double progress;
  final int remainingSeconds;

  const _TimerBar({required this.progress, required this.remainingSeconds});

  @override
  Widget build(BuildContext context) {
    final isLowTime = remainingSeconds <= 30;
    return TweenAnimationBuilder<double>(
      tween: Tween(begin: progress, end: progress),
      duration: const Duration(milliseconds: 300),
      builder: (context, value, _) {
        return ClipRRect(
          borderRadius: BorderRadius.zero,
          child: LinearProgressIndicator(
            value: value.clamp(0.0, 1.0),
            minHeight: 3,
            backgroundColor: AppColors.surfaceVariant,
            valueColor: AlwaysStoppedAnimation<Color>(
              isLowTime ? AppColors.error : AppColors.primary,
            ),
          ),
        );
      },
    );
  }
}

class _QuestionArea extends StatelessWidget {
  final PageController pageController;
  final List<QuestionModel> questions;
  final int currentIndex;
  final Map<int, String> answers;
  final ValueChanged<int> onPageChanged;
  final void Function(int, String) onAnswerSelected;
  final Animation<double> slideAnimation;

  const _QuestionArea({
    required this.pageController,
    required this.questions,
    required this.currentIndex,
    required this.answers,
    required this.onPageChanged,
    required this.onAnswerSelected,
    required this.slideAnimation,
  });

  @override
  Widget build(BuildContext context) {
    return PageView.builder(
      controller: pageController,
      itemCount: questions.length,
      onPageChanged: onPageChanged,
      itemBuilder: (context, index) {
        final question = questions[index];
        final selectedAnswer = answers[index];
        return SingleChildScrollView(
          padding: const EdgeInsets.fromLTRB(20, 20, 20, 8),
          child: Column(
            children: [
              _QuestionNumberIndicator(
                current: index + 1,
                total: questions.length,
              ),
              const SizedBox(height: 20),
              _QuestionText(text: question.question),
              const SizedBox(height: 24),
              ...List.generate(question.options.length, (optIndex) {
                final label = String.fromCharCode(65 + optIndex);
                final option = question.options[optIndex];
                final isSelected = selectedAnswer == option;
                return Padding(
                  padding: const EdgeInsets.only(bottom: 10),
                  child: _OptionButton(
                    label: label,
                    text: option,
                    isSelected: isSelected,
                    onTap: () => onAnswerSelected(index, option),
                  ),
                );
              }),
            ],
          ),
        );
      },
    );
  }
}

class _QuestionNumberIndicator extends StatelessWidget {
  final int current;
  final int total;

  const _QuestionNumberIndicator({required this.current, required this.total});

  @override
  Widget build(BuildContext context) {
    return AnimatedSwitcher(
      duration: const Duration(milliseconds: 200),
      transitionBuilder: (child, animation) {
        return FadeTransition(
          opacity: animation,
          child: ScaleTransition(scale: animation, child: child),
        );
      },
      child: Container(
        key: ValueKey(current),
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 6),
        decoration: BoxDecoration(
          color: AppColors.primaryContainer,
          borderRadius: BorderRadius.circular(20),
        ),
        child: Text(
          'Question $current of $total',
          style: const TextStyle(
            fontSize: 13,
            fontWeight: FontWeight.w600,
            color: AppColors.primary,
          ),
        ),
      ),
    );
  }
}

class _QuestionText extends StatelessWidget {
  final String text;
  const _QuestionText({required this.text});

  @override
  Widget build(BuildContext context) {
    return AnimatedSwitcher(
      duration: const Duration(milliseconds: 250),
      transitionBuilder: (child, animation) {
        return FadeTransition(opacity: animation, child: child);
      },
      child: Text(
        text,
        key: ValueKey(text),
        textAlign: TextAlign.center,
        style: const TextStyle(
          fontSize: 18,
          fontWeight: FontWeight.w600,
          color: AppColors.textPrimary,
          height: 1.45,
        ),
      ),
    );
  }
}

class _OptionButton extends StatefulWidget {
  final String label;
  final String text;
  final bool isSelected;
  final VoidCallback onTap;

  const _OptionButton({
    required this.label,
    required this.text,
    required this.isSelected,
    required this.onTap,
  });

  @override
  State<_OptionButton> createState() => _OptionButtonState();
}

class _OptionButtonState extends State<_OptionButton>
    with SingleTickerProviderStateMixin {
  late AnimationController _scaleController;
  late Animation<double> _scaleAnimation;

  @override
  void initState() {
    super.initState();
    _scaleController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 150),
    );
    _scaleAnimation = Tween<double>(begin: 1.0, end: 0.97).animate(
      CurvedAnimation(parent: _scaleController, curve: Curves.easeInOut),
    );
  }

  @override
  void dispose() {
    _scaleController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: _scaleAnimation,
      builder: (context, child) {
        return GestureDetector(
          onTapDown: (_) => _scaleController.forward(),
          onTapUp: (_) {
            _scaleController.reverse();
            widget.onTap();
          },
          onTapCancel: () => _scaleController.reverse(),
          child: Transform.scale(scale: _scaleAnimation.value, child: child),
        );
      },
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 200),
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
        decoration: BoxDecoration(
          color: widget.isSelected
              ? AppColors.primaryContainer
              : AppColors.surfaceVariant,
          borderRadius: BorderRadius.circular(14),
          border: Border.all(
            color: widget.isSelected ? AppColors.primary : AppColors.outline,
            width: widget.isSelected ? 2 : 1,
          ),
        ),
        child: Row(
          children: [
            Container(
              width: 32,
              height: 32,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                color: widget.isSelected
                    ? AppColors.primary
                    : Colors.transparent,
                border: widget.isSelected
                    ? null
                    : Border.all(color: AppColors.outline),
              ),
              alignment: Alignment.center,
              child: widget.isSelected
                  ? const Icon(Icons.check, size: 18, color: Colors.white)
                  : Text(
                      widget.label,
                      style: const TextStyle(
                        fontSize: 13,
                        fontWeight: FontWeight.w600,
                        color: AppColors.textSecondary,
                      ),
                    ),
            ),
            const SizedBox(width: 14),
            Expanded(
              child: Text(
                widget.text,
                style: TextStyle(
                  fontSize: 14,
                  fontWeight: FontWeight.w500,
                  color: widget.isSelected
                      ? AppColors.primary
                      : AppColors.textPrimary,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _BottomBar extends StatelessWidget {
  final int currentIndex;
  final int totalQuestions;
  final QuestionModel currentQuestion;
  final VoidCallback onPrevious;
  final VoidCallback onMarkForReview;
  final VoidCallback onSkip;
  final VoidCallback onNext;
  final VoidCallback onOpenNavigator;
  final VoidCallback onSubmit;
  final bool isLastQuestion;
  final bool isQuestionMarked;

  const _BottomBar({
    required this.currentIndex,
    required this.totalQuestions,
    required this.currentQuestion,
    required this.onPrevious,
    required this.onMarkForReview,
    required this.onSkip,
    required this.onNext,
    required this.onOpenNavigator,
    required this.onSubmit,
    required this.isLastQuestion,
    required this.isQuestionMarked,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: EdgeInsets.only(
        left: 8,
        right: 8,
        top: 8,
        bottom: context.bottomPadding + 4,
      ),
      decoration: const BoxDecoration(
        color: AppColors.background,
        border: Border(top: BorderSide(color: AppColors.outlineVariant)),
      ),
      child: SingleChildScrollView(
        scrollDirection: Axis.horizontal,
        physics: const BouncingScrollPhysics(),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            _BarButton(
              icon: Icons.chevron_left_rounded,
              label: 'Prev',
              onTap: currentIndex > 0 ? onPrevious : null,
            ),
            Container(width: 1, height: 28, color: AppColors.outlineVariant),
            _BarButton(
              icon: isQuestionMarked ? Icons.flag_rounded : Icons.flag_outlined,
              label: 'Review',
              iconColor: isQuestionMarked
                  ? AppColors.warning
                  : AppColors.textTertiary,
              onTap: onMarkForReview,
            ),
            Container(width: 1, height: 28, color: AppColors.outlineVariant),
            _BarButton(
              icon: Icons.skip_next_rounded,
              label: 'Skip',
              onTap: onSkip,
            ),
            Container(width: 1, height: 28, color: AppColors.outlineVariant),
            _BarButton(
              icon: Icons.chevron_right_rounded,
              label: 'Next',
              onTap: currentIndex < totalQuestions - 1 ? onNext : null,
            ),
            Container(width: 1, height: 28, color: AppColors.outlineVariant),
            _BarButton(
              icon: Icons.grid_view_rounded,
              label: 'Grid',
              onTap: onOpenNavigator,
            ),
            if (isLastQuestion) ...[
              Container(width: 1, height: 28, color: AppColors.outlineVariant),
              _BarButton(
                icon: Icons.check_circle_rounded,
                label: 'Submit',
                iconColor: AppColors.primary,
                onTap: onSubmit,
              ),
            ],
          ],
        ),
      ),
    );
  }
}

class _BarButton extends StatelessWidget {
  final IconData icon;
  final String label;
  final Color? iconColor;
  final VoidCallback? onTap;

  const _BarButton({
    required this.icon,
    required this.label,
    this.iconColor,
    this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final isActive = onTap != null;
    return Material(
      color: Colors.transparent,
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(10),
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Icon(
                icon,
                size: 20,
                color:
                    iconColor ??
                    (isActive ? AppColors.textPrimary : AppColors.textTertiary),
              ),
              const SizedBox(height: 2),
              Text(
                label,
                style: TextStyle(
                  fontSize: 10,
                  fontWeight: FontWeight.w500,
                  color: isActive
                      ? AppColors.textSecondary
                      : AppColors.textTertiary,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _NavigatorLegend extends StatelessWidget {
  const _NavigatorLegend();

  @override
  Widget build(BuildContext context) {
    return Wrap(
      alignment: WrapAlignment.center,
      runSpacing: 6,
      spacing: 10,
      children: [
        _LegendDot(color: AppColors.info, label: 'Current'),
        _LegendDot(color: AppColors.success, label: 'Answered'),
        _LegendDot(color: AppColors.warning, label: 'Marked'),
        _LegendDot(color: AppColors.surfaceVariant, label: 'Unanswered'),
      ],
    );
  }
}

class _LegendDot extends StatelessWidget {
  final Color color;
  final String label;

  const _LegendDot({required this.color, required this.label});

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Container(
          width: 10,
          height: 10,
          decoration: BoxDecoration(
            color: color,
            borderRadius: BorderRadius.circular(3),
          ),
        ),
        const SizedBox(width: 4),
        Text(
          label,
          style: const TextStyle(
            fontSize: 10,
            color: AppColors.textTertiary,
            fontWeight: FontWeight.w500,
          ),
        ),
      ],
    );
  }
}
