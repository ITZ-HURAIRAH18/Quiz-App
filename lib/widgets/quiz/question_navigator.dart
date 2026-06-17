import 'package:flutter/material.dart';

import '../../core/theme/app_colors.dart';

enum QuestionStatus { unanswered, answered, marked, current, skipped }

class QuestionNavigator extends StatelessWidget {
  final int totalQuestions;
  final int currentIndex;
  final List<QuestionStatus> statuses;
  final ValueChanged<int>? onQuestionTap;
  final int crossAxisCount;

  const QuestionNavigator({
    super.key,
    required this.totalQuestions,
    required this.currentIndex,
    required this.statuses,
    this.onQuestionTap,
    this.crossAxisCount = 5,
  });

  Color _getColor(QuestionStatus status, int index) {
    if (index == currentIndex) return AppColors.info;
    switch (status) {
      case QuestionStatus.answered:
        return AppColors.primary;
      case QuestionStatus.marked:
        return AppColors.warning;
      case QuestionStatus.current:
        return AppColors.info;
      case QuestionStatus.skipped:
        return AppColors.outline;
      case QuestionStatus.unanswered:
        return AppColors.surfaceVariant;
    }
  }

  Color _getTextColor(QuestionStatus status, int index) {
    if (index == currentIndex) return AppColors.textOnPrimary;
    switch (status) {
      case QuestionStatus.answered:
        return AppColors.textOnPrimary;
      case QuestionStatus.marked:
        return AppColors.textPrimary;
      case QuestionStatus.current:
        return AppColors.textOnPrimary;
      case QuestionStatus.skipped:
        return AppColors.textTertiary;
      case QuestionStatus.unanswered:
        return AppColors.textSecondary;
    }
  }

  IconData? _getIcon(QuestionStatus status) {
    switch (status) {
      case QuestionStatus.marked:
        return Icons.flag;
      default:
        return null;
    }
  }

  String _getStatusLabel(int index) {
    if (statuses.isEmpty || index >= statuses.length) {
      return 'Not answered';
    }
    switch (statuses[index]) {
      case QuestionStatus.answered:
        return 'Answered';
      case QuestionStatus.marked:
        return 'Marked for review';
      case QuestionStatus.current:
        return 'Current question';
      case QuestionStatus.skipped:
        return 'Skipped';
      case QuestionStatus.unanswered:
        return 'Not answered';
    }
  }

  @override
  Widget build(BuildContext context) {
    return Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        _buildLegend(),
        const SizedBox(height: 16),
        GridView.builder(
          shrinkWrap: true,
          physics: const NeverScrollableScrollPhysics(),
          gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
            crossAxisCount: crossAxisCount,
            mainAxisSpacing: 8,
            crossAxisSpacing: 8,
            childAspectRatio: 1,
          ),
          itemCount: totalQuestions,
          itemBuilder: (_, index) {
            final status = index < statuses.length
                ? statuses[index]
                : QuestionStatus.unanswered;
            return _QuestionNumber(
              number: index + 1,
              color: _getColor(status, index),
              textColor: _getTextColor(status, index),
              icon: _getIcon(status),
              isCurrent: index == currentIndex,
              onTap: onQuestionTap != null ? () => onQuestionTap!(index) : null,
              tooltip: 'Q${index + 1} - ${_getStatusLabel(index)}',
            );
          },
        ),
      ],
    );
  }

  Widget _buildLegend() {
    return Wrap(
      spacing: 12,
      runSpacing: 4,
      children: [
        _LegendItem(color: AppColors.primary, label: 'Answered'),
        _LegendItem(color: AppColors.warning, label: 'Marked'),
        _LegendItem(color: AppColors.info, label: 'Current'),
        _LegendItem(color: AppColors.outline, label: 'Skipped'),
        _LegendItem(color: AppColors.surfaceVariant, label: 'Unanswered'),
      ],
    );
  }
}

class _QuestionNumber extends StatelessWidget {
  final int number;
  final Color color;
  final Color textColor;
  final IconData? icon;
  final bool isCurrent;
  final VoidCallback? onTap;
  final String tooltip;

  const _QuestionNumber({
    required this.number,
    required this.color,
    required this.textColor,
    this.icon,
    this.isCurrent = false,
    this.onTap,
    required this.tooltip,
  });

  @override
  Widget build(BuildContext context) {
    return Tooltip(
      message: tooltip,
      child: Material(
        color: Colors.transparent,
        child: InkWell(
          onTap: onTap,
          borderRadius: BorderRadius.circular(10),
          child: Container(
            decoration: BoxDecoration(
              color: color,
              borderRadius: BorderRadius.circular(10),
              border: isCurrent
                  ? Border.all(color: AppColors.info, width: 2)
                  : null,
            ),
            child: Stack(
              children: [
                Center(
                  child: Text(
                    '$number',
                    style: TextStyle(
                      fontSize: 14,
                      fontWeight: FontWeight.w600,
                      color: textColor,
                    ),
                  ),
                ),
                if (icon != null)
                  Positioned(
                    top: 2,
                    right: 2,
                    child: Icon(
                      icon,
                      size: 10,
                      color: textColor,
                    ),
                  ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _LegendItem extends StatelessWidget {
  final Color color;
  final String label;

  const _LegendItem({required this.color, required this.label});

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
            borderRadius: BorderRadius.circular(2),
          ),
        ),
        const SizedBox(width: 4),
        Text(
          label,
          style: const TextStyle(
            fontSize: 10,
            color: AppColors.textTertiary,
          ),
        ),
      ],
    );
  }
}
