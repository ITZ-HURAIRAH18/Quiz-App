import 'package:flutter/material.dart';

import '../../core/theme/app_colors.dart';

enum OptionState { unselected, selected, correct, wrong, disabled }

class QuestionOption extends StatelessWidget {
  final String label;
  final String text;
  final OptionState state;
  final VoidCallback? onTap;
  final int index;
  final bool showIcon;

  const QuestionOption({
    super.key,
    required this.label,
    required this.text,
    this.state = OptionState.unselected,
    this.onTap,
    this.index = 0,
    this.showIcon = true,
  });

  static const _labels = ['A', 'B', 'C', 'D'];

  Color get _borderColor {
    switch (state) {
      case OptionState.unselected:
        return AppColors.outline;
      case OptionState.selected:
        return AppColors.primary;
      case OptionState.correct:
        return AppColors.correctGreen;
      case OptionState.wrong:
        return AppColors.wrongRed;
      case OptionState.disabled:
        return AppColors.outlineVariant;
    }
  }

  Color get _bgColor {
    switch (state) {
      case OptionState.unselected:
        return AppColors.background;
      case OptionState.selected:
        return AppColors.primaryContainer;
      case OptionState.correct:
        return AppColors.successContainer;
      case OptionState.wrong:
        return AppColors.errorContainer;
      case OptionState.disabled:
        return AppColors.surfaceVariant;
    }
  }

  Color get _labelBgColor {
    switch (state) {
      case OptionState.unselected:
        return AppColors.surfaceVariant;
      case OptionState.selected:
        return AppColors.primary;
      case OptionState.correct:
        return AppColors.correctGreen;
      case OptionState.wrong:
        return AppColors.wrongRed;
      case OptionState.disabled:
        return AppColors.outline;
    }
  }

  Color get _labelTextColor {
    switch (state) {
      case OptionState.unselected:
        return AppColors.textSecondary;
      case OptionState.selected:
        return AppColors.textOnPrimary;
      case OptionState.correct:
        return AppColors.textOnPrimary;
      case OptionState.wrong:
        return AppColors.textOnPrimary;
      case OptionState.disabled:
        return AppColors.textOnPrimary;
    }
  }

  Color get _textColor {
    switch (state) {
      case OptionState.unselected:
        return AppColors.textPrimary;
      case OptionState.selected:
        return AppColors.textPrimary;
      case OptionState.correct:
        return AppColors.correctGreen;
      case OptionState.wrong:
        return AppColors.wrongRed;
      case OptionState.disabled:
        return AppColors.textTertiary;
    }
  }

  IconData? get _stateIcon {
    switch (state) {
      case OptionState.correct:
        return Icons.check_circle;
      case OptionState.wrong:
        return Icons.cancel;
      default:
        return null;
    }
  }

  @override
  Widget build(BuildContext context) {
    final isActive =
        state != OptionState.disabled && onTap != null;

    return GestureDetector(
      onTap: isActive ? onTap : null,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 200),
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
        decoration: BoxDecoration(
          color: _bgColor,
          borderRadius: BorderRadius.circular(12),
          border: Border.all(color: _borderColor, width: state == OptionState.unselected ? 1 : 2),
        ),
        child: Row(
          children: [
            if (showIcon)
              Container(
                width: 32,
                height: 32,
                decoration: BoxDecoration(
                  color: _labelBgColor,
                  shape: BoxShape.circle,
                ),
                alignment: Alignment.center,
                child: Text(
                  label,
                  style: TextStyle(
                    fontSize: 13,
                    fontWeight: FontWeight.w600,
                    color: _labelTextColor,
                  ),
                ),
              ),
            if (showIcon) const SizedBox(width: 12),
            Expanded(
              child: Text(
                text,
                style: TextStyle(
                  fontSize: 15,
                  fontWeight: FontWeight.w500,
                  color: _textColor,
                  height: 1.3,
                ),
              ),
            ),
            if (_stateIcon != null)
              Icon(
                _stateIcon,
                size: 22,
                color: _textColor,
              ),
          ],
        ),
      ),
    );
  }
}
