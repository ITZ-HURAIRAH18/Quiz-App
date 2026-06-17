import 'package:flutter/material.dart';

import '../../core/theme/app_colors.dart';

class EmptyState extends StatelessWidget {
  final String title;
  final String? subtitle;
  final IconData icon;
  final Color? iconColor;
  final String? actionLabel;
  final VoidCallback? onAction;
  final Widget? illustration;

  const EmptyState({
    super.key,
    required this.title,
    this.subtitle,
    this.icon = Icons.inbox_outlined,
    this.iconColor,
    this.actionLabel,
    this.onAction,
    this.illustration,
  });

  @override
  Widget build(BuildContext context) {
    return Center(
      child: SingleChildScrollView(
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 32, vertical: 48),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              if (illustration != null)
                illustration!
              else
                Container(
                  width: 80,
                  height: 80,
                  decoration: BoxDecoration(
                    color: (iconColor ?? AppColors.textTertiary).withValues(alpha: 0.1),
                    shape: BoxShape.circle,
                  ),
                  child: Icon(
                    icon,
                    size: 36,
                    color: iconColor ?? AppColors.textTertiary,
                  ),
                ),
              const SizedBox(height: 20),
              Text(
                title,
                style: const TextStyle(
                  fontSize: 18,
                  fontWeight: FontWeight.w600,
                  color: AppColors.textPrimary,
                ),
                textAlign: TextAlign.center,
              ),
              if (subtitle != null) ...[
                const SizedBox(height: 8),
                Text(
                  subtitle!,
                  style: const TextStyle(
                    fontSize: 14,
                    color: AppColors.textSecondary,
                    height: 1.4,
                  ),
                  textAlign: TextAlign.center,
                ),
              ],
              if (actionLabel != null && onAction != null) ...[
                const SizedBox(height: 24),
                SizedBox(
                  height: 44,
                  child: ElevatedButton(
                    onPressed: onAction,
                    style: ElevatedButton.styleFrom(
                      backgroundColor: AppColors.primary,
                      foregroundColor: AppColors.textOnPrimary,
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(12),
                      ),
                      padding: const EdgeInsets.symmetric(horizontal: 28),
                    ),
                    child: Text(
                      actionLabel!,
                      style: const TextStyle(
                        fontSize: 15,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ),
                ),
              ],
            ],
          ),
        ),
      ),
    );
  }
}

enum EmptyStateType {
  history,
  leaderboard,
  badges,
  search,
  bookmarks,
  friends,
  notifications,
  quizAttempts,
}

extension EmptyStateTypeExtension on EmptyStateType {
  EmptyState getWidget({
    VoidCallback? onAction,
    String? customMessage,
  }) {
    switch (this) {
      case EmptyStateType.history:
        return EmptyState(
          icon: Icons.history_outlined,
          title: 'No Quiz History Yet',
          subtitle: customMessage ?? 'Complete your first quiz to see it here.',
          actionLabel: onAction != null ? 'Take a Quiz' : null,
          onAction: onAction,
        );
      case EmptyStateType.leaderboard:
        return EmptyState(
          icon: Icons.leaderboard_outlined,
          iconColor: AppColors.gold,
          title: 'No Rankings Yet',
          subtitle: customMessage ?? 'Be the first to take a quiz and top the leaderboard!',
          actionLabel: onAction != null ? 'Start Playing' : null,
          onAction: onAction,
        );
      case EmptyStateType.badges:
        return EmptyState(
          icon: Icons.emoji_events_outlined,
          iconColor: AppColors.gold,
          title: 'No Badges Yet',
          subtitle: customMessage ?? 'Complete quizzes and challenges to earn badges.',
          actionLabel: onAction != null ? 'Explore Quizzes' : null,
          onAction: onAction,
        );
      case EmptyStateType.search:
        return EmptyState(
          icon: Icons.search_off_outlined,
          title: 'No Results Found',
          subtitle: customMessage ?? 'Try adjusting your search or filter criteria.',
        );
      case EmptyStateType.bookmarks:
        return EmptyState(
          icon: Icons.bookmark_border_outlined,
          title: 'No Bookmarks Yet',
          subtitle: customMessage ?? 'Save quizzes you like to access them quickly.',
          actionLabel: onAction != null ? 'Discover Quizzes' : null,
          onAction: onAction,
        );
      case EmptyStateType.friends:
        return EmptyState(
          icon: Icons.people_outline,
          title: 'No Friends Yet',
          subtitle: customMessage ?? 'Invite friends or search for users to connect.',
          actionLabel: onAction != null ? 'Invite Friends' : null,
          onAction: onAction,
        );
      case EmptyStateType.notifications:
        return EmptyState(
          icon: Icons.notifications_outlined,
          title: 'No Notifications',
          subtitle: customMessage ?? 'You\'re all caught up!',
        );
      case EmptyStateType.quizAttempts:
        return EmptyState(
          icon: Icons.assignment_outlined,
          title: 'No Attempts Yet',
          subtitle: customMessage ?? 'Start a quiz to track your progress here.',
          actionLabel: onAction != null ? 'Start Quiz' : null,
          onAction: onAction,
        );
    }
  }
}
