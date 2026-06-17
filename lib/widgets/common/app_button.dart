import 'package:flutter/material.dart';

import '../../core/theme/app_colors.dart';

class AppButton {
  AppButton._();

  static Widget primary({
    required String label,
    required VoidCallback? onPressed,
    bool loading = false,
    double? width,
    double height = 48,
    IconData? icon,
    Color? backgroundColor,
    Color? foregroundColor,
  }) {
    return SizedBox(
      width: width,
      height: height,
      child: ElevatedButton(
        onPressed: loading ? null : onPressed,
        style: ElevatedButton.styleFrom(
          backgroundColor: backgroundColor ?? AppColors.primary,
          foregroundColor: foregroundColor ?? AppColors.textOnPrimary,
          disabledBackgroundColor: AppColors.outline,
          disabledForegroundColor: AppColors.textTertiary,
          elevation: 0,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(12),
          ),
          padding: const EdgeInsets.symmetric(horizontal: 24),
        ),
        child: _ButtonContent(
          loading: loading,
          label: label,
          icon: icon,
        ),
      ),
    );
  }

  static Widget secondary({
    required String label,
    required VoidCallback? onPressed,
    bool loading = false,
    double? width,
    double height = 48,
    IconData? icon,
    Color? foregroundColor,
    Color? borderColor,
  }) {
    return SizedBox(
      width: width,
      height: height,
      child: OutlinedButton(
        onPressed: loading ? null : onPressed,
        style: OutlinedButton.styleFrom(
          foregroundColor: foregroundColor ?? AppColors.primary,
          side: BorderSide(
            color: borderColor ?? AppColors.primary,
          ),
          disabledForegroundColor: AppColors.textTertiary,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(12),
          ),
          padding: const EdgeInsets.symmetric(horizontal: 24),
        ),
        child: _ButtonContent(
          loading: loading,
          label: label,
          icon: icon,
        ),
      ),
    );
  }

  static Widget social({
    required String label,
    required VoidCallback? onPressed,
    required Widget icon,
    bool loading = false,
    double? width,
    double height = 48,
    Color? backgroundColor,
    Color? foregroundColor,
    Color? borderColor,
  }) {
    return SizedBox(
      width: width,
      height: height,
      child: OutlinedButton(
        onPressed: loading ? null : onPressed,
        style: OutlinedButton.styleFrom(
          backgroundColor: backgroundColor ?? AppColors.background,
          foregroundColor: foregroundColor ?? AppColors.textPrimary,
          side: BorderSide(
            color: borderColor ?? AppColors.outline,
          ),
          disabledBackgroundColor: AppColors.surfaceVariant,
          disabledForegroundColor: AppColors.textTertiary,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(12),
          ),
          padding: const EdgeInsets.symmetric(horizontal: 24),
        ),
        child: loading
            ? const SizedBox(
                width: 20,
                height: 20,
                child: CircularProgressIndicator(
                  strokeWidth: 2,
                  color: AppColors.textPrimary,
                ),
              )
            : Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  icon,
                  const SizedBox(width: 12),
                  Text(
                    label,
                    style: const TextStyle(
                      fontSize: 15,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ],
              ),
      ),
    );
  }

  static Widget icon({
    required VoidCallback? onPressed,
    required IconData icon,
    double size = 44,
    double iconSize = 20,
    Color? backgroundColor,
    Color? foregroundColor,
  }) {
    return Material(
      color: backgroundColor ?? AppColors.surfaceVariant,
      borderRadius: BorderRadius.circular(12),
      child: InkWell(
        onTap: onPressed,
        borderRadius: BorderRadius.circular(12),
        child: Container(
          width: size,
          height: size,
          alignment: Alignment.center,
          child: Icon(
            icon,
            size: iconSize,
            color: foregroundColor ?? AppColors.textPrimary,
          ),
        ),
      ),
    );
  }

  static Widget text({
    required String label,
    required VoidCallback? onPressed,
    Color? color,
    double fontSize = 14,
    FontWeight fontWeight = FontWeight.w500,
    bool loading = false,
  }) {
    return GestureDetector(
      onTap: loading ? null : onPressed,
      child: loading
          ? const SizedBox(
              width: 16,
              height: 16,
              child: CircularProgressIndicator(
                strokeWidth: 2,
                color: AppColors.primary,
              ),
            )
          : Text(
              label,
              style: TextStyle(
                fontSize: fontSize,
                fontWeight: fontWeight,
                color: color ?? AppColors.primary,
              ),
            ),
    );
  }
}

class _ButtonContent extends StatelessWidget {
  final bool loading;
  final String label;
  final IconData? icon;

  const _ButtonContent({
    required this.loading,
    required this.label,
    this.icon,
  });

  @override
  Widget build(BuildContext context) {
    if (loading) {
      return const SizedBox(
        width: 20,
        height: 20,
        child: CircularProgressIndicator(
          strokeWidth: 2.5,
          color: AppColors.textOnPrimary,
        ),
      );
    }

    if (icon != null) {
      return Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, size: 18),
          const SizedBox(width: 8),
          Text(
            label,
            style: const TextStyle(
              fontSize: 15,
              fontWeight: FontWeight.w600,
            ),
          ),
        ],
      );
    }

    return Text(
      label,
      style: const TextStyle(
        fontSize: 15,
        fontWeight: FontWeight.w600,
      ),
    );
  }
}
