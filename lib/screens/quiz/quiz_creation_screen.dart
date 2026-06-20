import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:ai_quiz_master/core/theme/app_colors.dart';
import 'package:ai_quiz_master/core/constants/app_constants.dart';
import 'package:ai_quiz_master/core/utils/extensions.dart';
import 'package:ai_quiz_master/providers/providers.dart';
import 'package:ai_quiz_master/providers/quiz/quiz_provider.dart' hide quizProvider;

class QuizCreationScreen extends ConsumerWidget {
  const QuizCreationScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final quizState = ref.watch(quizProvider);
    final notifier = ref.read(quizProvider.notifier);

    ref.listen(quizProvider, (QuizState? prev, QuizState next) {
      if (prev?.currentQuiz == null && next.currentQuiz != null) {
        final quiz = next.currentQuiz!;
        context.push('/quiz/${quiz.id}', extra: {
          'quiz': quiz,
          'questions': quiz.questions,
        });
      }
    });

    return Scaffold(
      appBar: AppBar(
        title: const Text('Create Quiz'),
      ),
      body: Stack(
        children: [
          ListView(
            padding: const EdgeInsets.fromLTRB(16, 8, 16, 100),
            children: [
              _SectionLabel(text: 'Category'),
              const SizedBox(height: 10),
              _CategorySelector(
                selectedCategory: quizState.selectedCategory,
                isCustom: quizState.customTopic != null,
                onCategorySelected: (cat) => notifier.setCategory(cat),
                onCustomSelected: () => notifier.toggleCustomTopic(),
              ),
              if (quizState.customTopic != null) ...[
                const SizedBox(height: 14),
                _CustomTopicField(
                  value: quizState.customTopic,
                  onChanged: (v) => notifier.setCustomTopic(v),
                ),
              ],
              const SizedBox(height: 24),
              _SectionLabel(text: 'Difficulty'),
              const SizedBox(height: 10),
              _DifficultySelector(
                selectedDifficulty: quizState.selectedDifficulty,
                onDifficultySelected: (diff) =>
                    notifier.setDifficulty(diff),
              ),
              const SizedBox(height: 24),
              _SectionLabel(text: 'Number of Questions'),
              const SizedBox(height: 10),
              _QuestionCountSelector(
                selectedCount: quizState.selectedQuestionCount,
                onCountSelected: (count) => notifier.setQuestionCount(count),
              ),
              const SizedBox(height: 24),
              _SelectionPreview(state: quizState),
              const SizedBox(height: 16),
            ],
          ),
          if (quizState.error != null)
            Positioned(
              left: 16,
              right: 16,
              bottom: 100,
              child: _ErrorBanner(
                message: quizState.error!,
                onRetry: () => notifier.generateQuiz(userId: ref.read(currentUserIdProvider) ?? ''),
              ),
            ),
          Positioned(
            left: 16,
            right: 16,
            bottom: 24,
            child: _GenerateButton(
              isLoading: quizState.isLoading,
              canGenerate: quizState.canGenerate,
              onGenerate: () => notifier.generateQuiz(userId: ref.read(currentUserIdProvider) ?? ''),
            ),
          ),
          if (quizState.isLoading) const _LoadingOverlay(),
        ],
      ),
    );
  }
}

class _SectionLabel extends StatelessWidget {
  final String text;
  const _SectionLabel({required this.text});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(left: 4),
      child: Text(
        text,
        style: const TextStyle(
          fontSize: 15,
          fontWeight: FontWeight.w600,
          color: AppColors.textPrimary,
        ),
      ),
    );
  }
}

class _CategorySelector extends StatelessWidget {
  final String? selectedCategory;
  final bool isCustom;
  final ValueChanged<String> onCategorySelected;
  final VoidCallback onCustomSelected;

  const _CategorySelector({
    required this.selectedCategory,
    required this.isCustom,
    required this.onCategorySelected,
    required this.onCustomSelected,
  });

  @override
  Widget build(BuildContext context) {
    final categories = AppConstants.categories;
    return SizedBox(
      height: 42,
      child: ListView.separated(
        scrollDirection: Axis.horizontal,
        itemCount: categories.length + 1,
        separatorBuilder: (_, __) => const SizedBox(width: 8),
        itemBuilder: (context, index) {
          if (index == categories.length) {
            final isSelected = isCustom;
            return _CategoryChip(
              label: 'Custom',
              icon: Icons.edit_note_rounded,
              isSelected: isSelected,
              onTap: onCustomSelected,
            );
          }
          final cat = categories[index];
          final isSelected = selectedCategory == cat['name'] && !isCustom;
          return _CategoryChip(
            label: cat['name'] as String,
            emoji: _categoryEmoji(cat['id'] as String),
            isSelected: isSelected,
            onTap: () => onCategorySelected(cat['name'] as String),
          );
        },
      ),
    );
  }

  String _categoryEmoji(String id) {
    return switch (id) {
      'flutter' => '🔷',
      'dart' => '🎯',
      'react' => '⚛️',
      'nodejs' => '💚',
      'mern' => '🧩',
      'java' => '☕',
      'python' => '🐍',
      'cyber_security' => '🔒',
      'machine_learning' => '🤖',
      'ai' => '🧠',
      'mathematics' => '📐',
      'english' => '📖',
      'general_knowledge' => '🌍',
      _ => '📚',
    };
  }
}

class _CategoryChip extends StatelessWidget {
  final String label;
  final IconData? icon;
  final String? emoji;
  final bool isSelected;
  final VoidCallback onTap;

  const _CategoryChip({
    required this.label,
    this.icon,
    this.emoji,
    required this.isSelected,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 200),
        padding: const EdgeInsets.symmetric(horizontal: 16),
        decoration: BoxDecoration(
          color: isSelected ? AppColors.primary : AppColors.surfaceVariant,
          borderRadius: BorderRadius.circular(22),
          border: Border.all(
            color: isSelected ? AppColors.primary : AppColors.outline,
            width: isSelected ? 0 : 1,
          ),
        ),
        alignment: Alignment.center,
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            if (emoji != null)
              Text(emoji!, style: const TextStyle(fontSize: 16)),
            if (icon != null) Icon(icon, size: 18, color: AppColors.textSecondary),
            if (emoji != null || icon != null) const SizedBox(width: 6),
            Text(
              label,
              style: TextStyle(
                fontSize: 13,
                fontWeight: FontWeight.w600,
                color: isSelected
                    ? AppColors.textOnPrimary
                    : AppColors.textPrimary,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _CustomTopicField extends StatefulWidget {
  final String? value;
  final ValueChanged<String> onChanged;
  const _CustomTopicField({required this.value, required this.onChanged});

  @override
  State<_CustomTopicField> createState() => _CustomTopicFieldState();
}

class _CustomTopicFieldState extends State<_CustomTopicField> {
  late TextEditingController _controller;

  @override
  void initState() {
    super.initState();
    _controller = TextEditingController(text: widget.value ?? '');
    _controller.addListener(() => widget.onChanged(_controller.text));
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: BoxDecoration(
        color: AppColors.surfaceVariant,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: AppColors.primary.withAlpha(80)),
      ),
      padding: const EdgeInsets.symmetric(horizontal: 16),
      child: TextField(
        controller: _controller,
        decoration: const InputDecoration(
          hintText: 'e.g. Flutter State Management',
          border: InputBorder.none,
          enabledBorder: InputBorder.none,
          focusedBorder: InputBorder.none,
          contentPadding: EdgeInsets.symmetric(vertical: 14),
        ),
        style: const TextStyle(
          fontSize: 14,
          color: AppColors.textPrimary,
        ),
      ),
    );
  }
}

class _DifficultySelector extends StatelessWidget {
  final String? selectedDifficulty;
  final ValueChanged<String> onDifficultySelected;

  const _DifficultySelector({
    required this.selectedDifficulty,
    required this.onDifficultySelected,
  });

  @override
  Widget build(BuildContext context) {
    final difficulties = AppConstants.difficultyLevels;
    return Row(
      children: difficulties.map((diff) {
        final isSelected = selectedDifficulty == diff;
        final config = _difficultyConfig(diff);
        return Expanded(
          child: Padding(
            padding: EdgeInsets.only(
              left: diff == difficulties.first ? 0 : 4,
              right: diff == difficulties.last ? 0 : 4,
            ),
            child: _DifficultyCard(
              label: diff,
              color: config.color,
              bgColor: config.bgColor,
              icon: config.icon,
              isSelected: isSelected,
              onTap: () => onDifficultySelected(diff),
            ),
          ),
        );
      }).toList(),
    );
  }

  _DiffConfig _difficultyConfig(String difficulty) {
    return switch (difficulty) {
      'Beginner' => _DiffConfig(
          color: AppColors.success,
          bgColor: AppColors.successContainer,
          icon: Icons.eco_rounded,
        ),
      'Intermediate' => _DiffConfig(
          color: AppColors.info,
          bgColor: AppColors.infoContainer,
          icon: Icons.auto_graph_rounded,
        ),
      'Advanced' => _DiffConfig(
          color: AppColors.warning,
          bgColor: AppColors.warningContainer,
          icon: Icons.rocket_launch_rounded,
        ),
      'Expert' => _DiffConfig(
          color: AppColors.error,
          bgColor: AppColors.errorContainer,
          icon: Icons.workspace_premium_rounded,
        ),
      _ => _DiffConfig(
          color: AppColors.textTertiary,
          bgColor: AppColors.surfaceVariant,
          icon: Icons.help_outline_rounded,
        ),
    };
  }
}

class _DiffConfig {
  final Color color;
  final Color bgColor;
  final IconData icon;

  const _DiffConfig({
    required this.color,
    required this.bgColor,
    required this.icon,
  });
}

class _DifficultyCard extends StatelessWidget {
  final String label;
  final Color color;
  final Color bgColor;
  final IconData icon;
  final bool isSelected;
  final VoidCallback onTap;

  const _DifficultyCard({
    required this.label,
    required this.color,
    required this.bgColor,
    required this.icon,
    required this.isSelected,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 200),
        padding: const EdgeInsets.symmetric(vertical: 14, horizontal: 6),
        decoration: BoxDecoration(
          color: isSelected ? bgColor : AppColors.surfaceVariant,
          borderRadius: BorderRadius.circular(12),
          border: Border.all(
            color: isSelected ? color : AppColors.outline,
            width: isSelected ? 2 : 1,
          ),
        ),
        child: Column(
          children: [
            Icon(
              icon,
              size: 22,
              color: isSelected ? color : AppColors.textTertiary,
            ),
            const SizedBox(height: 6),
            Text(
              label,
              textAlign: TextAlign.center,
              style: TextStyle(
                fontSize: 11,
                fontWeight: FontWeight.w600,
                color: isSelected ? color : AppColors.textSecondary,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _QuestionCountSelector extends StatelessWidget {
  final int selectedCount;
  final ValueChanged<int> onCountSelected;

  const _QuestionCountSelector({
    required this.selectedCount,
    required this.onCountSelected,
  });

  @override
  Widget build(BuildContext context) {
    final counts = AppConstants.questionCounts;
    return Row(
      children: counts.map((count) {
        final isSelected = selectedCount == count;
        return Expanded(
          child: Padding(
            padding: EdgeInsets.symmetric(
              horizontal: count == counts.first ? 0 : 4,
            ),
            child: GestureDetector(
              onTap: () => onCountSelected(count),
              child: AnimatedContainer(
                duration: const Duration(milliseconds: 200),
                padding: const EdgeInsets.symmetric(vertical: 10),
                decoration: BoxDecoration(
                  color: isSelected ? AppColors.primary : AppColors.surfaceVariant,
                  borderRadius: BorderRadius.circular(10),
                  border: Border.all(
                    color: isSelected ? AppColors.primary : AppColors.outline,
                    width: isSelected ? 0 : 1,
                  ),
                ),
                alignment: Alignment.center,
                child: Text(
                  '$count',
                  style: TextStyle(
                    fontSize: 15,
                    fontWeight: FontWeight.w700,
                    color: isSelected
                        ? AppColors.textOnPrimary
                        : AppColors.textPrimary,
                  ),
                ),
              ),
            ),
          ),
        );
      }).toList(),
    );
  }
}

class _SelectionPreview extends StatelessWidget {
  final QuizState state;

  const _SelectionPreview({required this.state});

  @override
  Widget build(BuildContext context) {
    final topic = state.customTopic != null
        ? (state.customTopic?.isNotEmpty == true
            ? state.customTopic!
            : 'Custom Topic')
        : state.selectedCategory.isEmpty
            ? 'a topic'
            : state.selectedCategory;
    final difficulty = state.selectedDifficulty.isEmpty
        ? 'any difficulty'
        : state.selectedDifficulty;
    final count = state.selectedQuestionCount;

    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        gradient: LinearGradient(
          colors: [
            AppColors.primary.withAlpha(20),
            AppColors.primaryContainer,
          ],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: AppColors.primary.withAlpha(60)),
      ),
      child: Row(
        children: [
          Container(
            width: 44,
            height: 44,
            decoration: BoxDecoration(
              color: AppColors.primary.withAlpha(30),
              borderRadius: BorderRadius.circular(12),
            ),
            child: const Icon(
              Icons.auto_awesome_rounded,
              color: AppColors.primary,
              size: 22,
            ),
          ),
          const SizedBox(width: 14),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text(
                  'Quiz Summary',
                  style: TextStyle(
                    fontSize: 13,
                    fontWeight: FontWeight.w500,
                    color: AppColors.textSecondary,
                  ),
                ),
                const SizedBox(height: 2),
                Text(
                  '$count $difficulty $topic questions',
                  style: const TextStyle(
                    fontSize: 15,
                    fontWeight: FontWeight.w700,
                    color: AppColors.textPrimary,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _GenerateButton extends StatelessWidget {
  final bool isLoading;
  final bool canGenerate;
  final VoidCallback onGenerate;

  const _GenerateButton({
    required this.isLoading,
    required this.canGenerate,
    required this.onGenerate,
  });

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: double.infinity,
      height: 52,
      child: ElevatedButton(
        onPressed: canGenerate && !isLoading ? onGenerate : null,
        style: ElevatedButton.styleFrom(
          backgroundColor: AppColors.primary,
          foregroundColor: AppColors.textOnPrimary,
          disabledBackgroundColor: AppColors.outline,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(14),
          ),
          elevation: canGenerate && !isLoading ? 2 : 0,
          shadowColor: AppColors.primary.withAlpha(100),
        ),
        child: isLoading
            ? const SizedBox(
                width: 22,
                height: 22,
                child: CircularProgressIndicator(
                  strokeWidth: 2.5,
                  color: AppColors.textOnPrimary,
                ),
              )
            : const Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Icon(Icons.auto_awesome_rounded, size: 20),
                  SizedBox(width: 8),
                  Text(
                    'Generate Quiz',
                    style: TextStyle(
                      fontSize: 16,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ],
              ),
      ),
    );
  }
}

class _ErrorBanner extends StatelessWidget {
  final String message;
  final VoidCallback onRetry;

  const _ErrorBanner({
    required this.message,
    required this.onRetry,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: AppColors.errorContainer,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: AppColors.error.withAlpha(60)),
      ),
      child: Row(
        children: [
          const Icon(Icons.error_outline, color: AppColors.error, size: 20),
          const SizedBox(width: 10),
          Expanded(
            child: Text(
              message,
              style: const TextStyle(
                fontSize: 12,
                color: AppColors.onErrorContainer,
              ),
            ),
          ),
          TextButton(
            onPressed: onRetry,
            style: TextButton.styleFrom(
              foregroundColor: AppColors.error,
              padding: const EdgeInsets.symmetric(horizontal: 12),
            ),
            child: const Text(
              'Retry',
              style: TextStyle(fontWeight: FontWeight.w600, fontSize: 12),
            ),
          ),
        ],
      ),
    );
  }
}

class _LoadingOverlay extends StatelessWidget {
  const _LoadingOverlay();

  @override
  Widget build(BuildContext context) {
    return Container(
      color: AppColors.scrim,
      child: Center(
        child: Container(
          padding: const EdgeInsets.symmetric(horizontal: 32, vertical: 28),
          decoration: BoxDecoration(
            color: AppColors.background,
            borderRadius: BorderRadius.circular(20),
            boxShadow: [
              BoxShadow(
                color: AppColors.shadow,
                blurRadius: 20,
                offset: const Offset(0, 8),
              ),
            ],
          ),
          child: const Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              SizedBox(
                width: 44,
                height: 44,
                child: CircularProgressIndicator(
                  strokeWidth: 3,
                  color: AppColors.primary,
                ),
              ),
              SizedBox(height: 16),
              Text(
                'Generating your quiz...',
                style: TextStyle(
                  fontSize: 16,
                  fontWeight: FontWeight.w600,
                  color: AppColors.textPrimary,
                ),
              ),
              SizedBox(height: 4),
              Text(
                'Using AI to craft the perfect questions',
                style: TextStyle(
                  fontSize: 12,
                  color: AppColors.textTertiary,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
