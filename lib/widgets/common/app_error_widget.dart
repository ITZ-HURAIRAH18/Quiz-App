import 'package:flutter/material.dart';

import '../../core/theme/app_colors.dart';

enum ErrorType { generic, network, server, timeout, notFound }

class AppErrorWidget extends StatelessWidget {
  final String title;
  final String? message;
  final ErrorType type;
  final VoidCallback? onRetry;
  final String? retryLabel;
  final Widget? illustration;
  final bool fullScreen;

  const AppErrorWidget({
    super.key,
    this.title = 'Something went wrong',
    this.message,
    this.type = ErrorType.generic,
    this.onRetry,
    this.retryLabel,
    this.illustration,
    this.fullScreen = true,
  });

  IconData get _icon {
    switch (type) {
      case ErrorType.generic:
        return Icons.error_outline;
      case ErrorType.network:
        return Icons.cloud_off_outlined;
      case ErrorType.server:
        return Icons.dns_outlined;
      case ErrorType.timeout:
        return Icons.timer_off_outlined;
      case ErrorType.notFound:
        return Icons.search_off_outlined;
    }
  }

  Color get _iconColor {
    switch (type) {
      case ErrorType.network:
        return AppColors.warning;
      case ErrorType.server:
        return AppColors.error;
      case ErrorType.timeout:
        return AppColors.warning;
      case ErrorType.notFound:
        return AppColors.textTertiary;
      case ErrorType.generic:
        return AppColors.error;
    }
  }

  String get _defaultMessage {
    switch (type) {
      case ErrorType.generic:
        return 'An unexpected error occurred. Please try again.';
      case ErrorType.network:
        return 'No internet connection. Please check your network and try again.';
      case ErrorType.server:
        return 'Our servers are having trouble. Please try again later.';
      case ErrorType.timeout:
        return 'The request timed out. Please check your connection and try again.';
      case ErrorType.notFound:
        return 'The content you\'re looking for could not be found.';
    }
  }

  @override
  Widget build(BuildContext context) {
    final content = Column(
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        if (illustration != null)
          illustration!
        else
          Container(
            width: 80,
            height: 80,
            decoration: BoxDecoration(
              color: _iconColor.withValues(alpha: 0.1),
              shape: BoxShape.circle,
            ),
            child: Icon(
              _icon,
              size: 40,
              color: _iconColor,
            ),
          ),
        const SizedBox(height: 24),
        Text(
          title,
          style: const TextStyle(
            fontSize: 18,
            fontWeight: FontWeight.w600,
            color: AppColors.textPrimary,
          ),
          textAlign: TextAlign.center,
        ),
        const SizedBox(height: 8),
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 32),
          child: Text(
            message ?? _defaultMessage,
            style: const TextStyle(
              fontSize: 14,
              color: AppColors.textSecondary,
              height: 1.4,
            ),
            textAlign: TextAlign.center,
          ),
        ),
        if (onRetry != null) ...[
          const SizedBox(height: 24),
          _RetryButton(
            label: retryLabel ?? 'Try Again',
            onPressed: onRetry!,
          ),
        ],
      ],
    );

    if (fullScreen) {
      return Center(child: SingleChildScrollView(child: content));
    }

    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 24),
      child: content,
    );
  }
}

class _RetryButton extends StatefulWidget {
  final String label;
  final VoidCallback onPressed;

  const _RetryButton({
    required this.label,
    required this.onPressed,
  });

  @override
  State<_RetryButton> createState() => _RetryButtonState();
}

class _RetryButtonState extends State<_RetryButton> {
  bool _loading = false;

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      height: 44,
      child: ElevatedButton(
        onPressed: _loading
            ? null
            : () async {
                setState(() => _loading = true);
                widget.onPressed();
                await Future.delayed(const Duration(seconds: 1));
                if (mounted) {
                  setState(() => _loading = false);
                }
              },
        style: ElevatedButton.styleFrom(
          backgroundColor: AppColors.primary,
          foregroundColor: AppColors.textOnPrimary,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(12),
          ),
          padding: const EdgeInsets.symmetric(horizontal: 32),
        ),
        child: _loading
            ? const SizedBox(
                width: 20,
                height: 20,
                child: CircularProgressIndicator(
                  strokeWidth: 2,
                  color: AppColors.textOnPrimary,
                ),
              )
            : Text(
                widget.label,
                style: const TextStyle(
                  fontSize: 15,
                  fontWeight: FontWeight.w600,
                ),
              ),
      ),
    );
  }
}
