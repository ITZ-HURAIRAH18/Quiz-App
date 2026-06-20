import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:ai_quiz_master/core/theme/app_colors.dart';
import 'package:ai_quiz_master/core/constants/app_constants.dart';
import 'package:ai_quiz_master/core/utils/helpers.dart';
import 'package:ai_quiz_master/core/utils/extensions.dart';
import 'package:ai_quiz_master/models/user_model.dart';
import 'package:ai_quiz_master/models/quiz_result_model.dart';
import 'package:ai_quiz_master/core/router/app_router.dart';
import 'package:ai_quiz_master/providers/auth/auth_provider.dart';
import 'package:ai_quiz_master/providers/user/user_provider.dart';

class DashboardScreen extends ConsumerWidget {
  const DashboardScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final authState = ref.watch(authProvider);
    final userState = ref.watch(userProvider);

    return Scaffold(
      appBar: AppBar(
        title: const Text(AppConstants.appName),
        actions: [
          IconButton(
            icon: const Icon(Icons.notifications_outlined),
            onPressed: () => context.push('/notifications'),
          ),
        ],
      ),
      body: RefreshIndicator(
        onRefresh: () async {
          ref.invalidate(userProvider);
        },
        color: AppColors.primary,
        child: ListView(
          padding: const EdgeInsets.fromLTRB(16, 8, 16, 24),
          children: [
            _WelcomeSection(
              userName: userState.userProfile?.name ?? authState.user?.name,
              photoUrl: userState.userProfile?.photoUrl ?? authState.user?.photoUrl,
            ),
            const SizedBox(height: 20),
            _StatsCards(user: userState.userProfile),
            const SizedBox(height: 20),
            _XpProgressSection(user: userState.userProfile),
            const SizedBox(height: 24),
            const _SectionHeader(title: 'Quick Actions'),
            const SizedBox(height: 12),
            const _QuickActions(),
            const SizedBox(height: 24),
            const _SectionHeader(title: 'Recent Activity'),
            const SizedBox(height: 12),
            _RecentActivity(),
          ],
        ),
      ),
    );
  }
}

class _WelcomeSection extends StatelessWidget {
  final String? userName;
  final String? photoUrl;

  const _WelcomeSection({this.userName, this.photoUrl});

  @override
  Widget build(BuildContext context) {
    final initials = generateAvatarInitials(userName ?? 'User');
    final greeting = _greeting();
    return Row(
      children: [
        CircleAvatar(
          radius: 26,
          backgroundColor: AppColors.primaryContainer,
          backgroundImage:
              (photoUrl != null && photoUrl!.isNotEmpty) ? NetworkImage(photoUrl!) : null,
          child: (photoUrl == null || photoUrl!.isEmpty)
              ? Text(
                  initials,
                  style: const TextStyle(
                    color: AppColors.primary,
                    fontWeight: FontWeight.w600,
                    fontSize: 16,
                  ),
                )
              : null,
        ),
        const SizedBox(width: 14),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                greeting,
                style: const TextStyle(
                  fontSize: 13,
                  color: AppColors.textTertiary,
                  fontWeight: FontWeight.w500,
                ),
              ),
              const SizedBox(height: 2),
              Text(
                userName ?? 'there!',
                style: const TextStyle(
                  fontSize: 20,
                  fontWeight: FontWeight.w700,
                  color: AppColors.textPrimary,
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }

  String _greeting() {
    final hour = DateTime.now().hour;
    if (hour < 12) return 'Good Morning ☀️';
    if (hour < 17) return 'Good Afternoon 🌤️';
    return 'Good Evening 🌙';
  }
}

class _StatsCards extends StatelessWidget {
  final UserModel? user;

  const _StatsCards({this.user});

  @override
  Widget build(BuildContext context) {
    final stats = [
      _StatData(
        icon: Icons.quiz_outlined,
        value: '${user?.completedQuizzes ?? 0}',
        label: 'Quizzes',
        color: AppColors.info,
      ),
      _StatData(
        icon: Icons.trending_up_rounded,
        value: '${user?.averageScore.toStringAsFixed(0) ?? 0}%',
        label: 'Avg Score',
        color: AppColors.primary,
      ),
      _StatData(
        icon: Icons.bolt_rounded,
        value: '${user?.xp ?? 0}',
        label: 'XP',
        color: AppColors.warning,
      ),
      _StatData(
        icon: Icons.military_tech_rounded,
        value: '${user?.level ?? 1}',
        label: 'Level',
        color: AppColors.success,
      ),
      _StatData(
        icon: Icons.leaderboard_outlined,
        value: '—',
        label: 'Global Rank',
        color: AppColors.secondary,
      ),
      _StatData(
        icon: Icons.local_fire_department_rounded,
        value: '${user?.streak ?? 0}',
        label: 'Streak',
        color: AppColors.error,
      ),
    ];

    return SizedBox(
      height: 110,
      child: ListView.separated(
        scrollDirection: Axis.horizontal,
        itemCount: stats.length,
        separatorBuilder: (_, __) => const SizedBox(width: 10),
        itemBuilder: (context, index) {
          final stat = stats[index];
          return _StatCard(stat: stat);
        },
      ),
    );
  }
}

class _StatData {
  final IconData icon;
  final String value;
  final String label;
  final Color color;

  const _StatData({
    required this.icon,
    required this.value,
    required this.label,
    required this.color,
  });
}

class _StatCard extends StatelessWidget {
  final _StatData stat;

  const _StatCard({required this.stat});

  @override
  Widget build(BuildContext context) {
    return Container(
      width: 100,
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: AppColors.surfaceContainerHigh,
        borderRadius: BorderRadius.circular(14),
        boxShadow: [
          BoxShadow(
            color: AppColors.shadow,
            blurRadius: 8,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Container(
            width: 32,
            height: 32,
            decoration: BoxDecoration(
              color: stat.color.withAlpha(25),
              borderRadius: BorderRadius.circular(8),
            ),
            child: Icon(stat.icon, size: 18, color: stat.color),
          ),
          const SizedBox(height: 6),
          Text(
            stat.value,
            style: TextStyle(
              fontSize: 16,
              fontWeight: FontWeight.w700,
              color: stat.color,
            ),
          ),
          Text(
            stat.label,
            style: const TextStyle(
              fontSize: 10,
              fontWeight: FontWeight.w500,
              color: AppColors.textTertiary,
            ),
          ),
        ],
      ),
    );
  }
}

class _XpProgressSection extends StatelessWidget {
  final UserModel? user;

  const _XpProgressSection({this.user});

  @override
  Widget build(BuildContext context) {
    final xp = user?.xp ?? 0;
    final level = user?.level ?? 1;
    final progress = getProgressToNextLevel(xp);
    final nextLevelXp = getNextLevelXP(level);

    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: AppColors.surfaceContainerHigh,
        borderRadius: BorderRadius.circular(16),
        boxShadow: [
          BoxShadow(
            color: AppColors.shadow,
            blurRadius: 8,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              const Text(
                'Level Progress',
                style: TextStyle(
                  fontSize: 14,
                  fontWeight: FontWeight.w600,
                  color: AppColors.textPrimary,
                ),
              ),
              Text(
                'Level $level',
                style: const TextStyle(
                  fontSize: 13,
                  fontWeight: FontWeight.w600,
                  color: AppColors.primary,
                ),
              ),
            ],
          ),
          const SizedBox(height: 10),
          ClipRRect(
            borderRadius: BorderRadius.circular(6),
            child: LinearProgressIndicator(
              value: progress,
              minHeight: 8,
              backgroundColor: AppColors.surfaceVariant,
              valueColor: const AlwaysStoppedAnimation<Color>(
                AppColors.primary,
              ),
            ),
          ),
          const SizedBox(height: 6),
          Text(
            '$xp / $nextLevelXp XP',
            style: const TextStyle(
              fontSize: 11,
              color: AppColors.textTertiary,
              fontWeight: FontWeight.w500,
            ),
          ),
        ],
      ),
    );
  }
}

class _SectionHeader extends StatelessWidget {
  final String title;
  const _SectionHeader({required this.title});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(left: 4),
      child: Text(
        title,
        style: const TextStyle(
          fontSize: 16,
          fontWeight: FontWeight.w700,
          color: AppColors.textPrimary,
        ),
      ),
    );
  }
}

class _QuickActions extends StatelessWidget {
  const _QuickActions();

  @override
  Widget build(BuildContext context) {
    final actions = [
      _ActionData(
        icon: Icons.psychology_rounded,
        label: 'Start Quiz',
        color: AppColors.primary,
        route: AppRouter.quizCreation,
      ),
      _ActionData(
        icon: Icons.history_rounded,
        label: 'History',
        color: AppColors.info,
        route: AppRouter.history,
      ),
      _ActionData(
        icon: Icons.emoji_events_rounded,
        label: 'Leaderboard',
        color: AppColors.warning,
        route: AppRouter.leaderboard,
      ),
      _ActionData(
        icon: Icons.person_rounded,
        label: 'Profile',
        color: AppColors.secondary,
        route: AppRouter.profile,
      ),
      _ActionData(
        icon: Icons.settings_rounded,
        label: 'Settings',
        color: AppColors.textTertiary,
        route: AppRouter.settingsProfile,
      ),
      _ActionData(
        icon: Icons.workspace_premium_rounded,
        label: 'Badges',
        color: AppColors.bronze,
        route: AppRouter.profile,
      ),
    ];

    return GridView.builder(
      shrinkWrap: true,
      physics: const NeverScrollableScrollPhysics(),
      gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
        crossAxisCount: 3,
        mainAxisSpacing: 10,
        crossAxisSpacing: 10,
        childAspectRatio: 0.85,
      ),
      itemCount: actions.length,
      itemBuilder: (context, index) {
        final action = actions[index];
        return _ActionCard(action: action);
      },
    );
  }
}

class _ActionData {
  final IconData icon;
  final String label;
  final Color color;
  final String route;

  const _ActionData({
    required this.icon,
    required this.label,
    required this.color,
    required this.route,
  });
}

class _ActionCard extends StatelessWidget {
  final _ActionData action;

  const _ActionCard({required this.action});

  @override
  Widget build(BuildContext context) {
    return Material(
      color: Colors.transparent,
      child: InkWell(
        borderRadius: BorderRadius.circular(16),
        onTap: () => context.push(action.route),
        child: Container(
          decoration: BoxDecoration(
            color: AppColors.surfaceContainerHigh,
            borderRadius: BorderRadius.circular(16),
            boxShadow: [
              BoxShadow(
                color: AppColors.shadow,
                blurRadius: 8,
                offset: const Offset(0, 2),
              ),
            ],
          ),
          padding: const EdgeInsets.all(12),
          child: FittedBox(
            fit: BoxFit.scaleDown,
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Container(
                  width: 40,
                  height: 40,
                  decoration: BoxDecoration(
                    color: action.color.withAlpha(25),
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: Icon(action.icon, size: 22, color: action.color),
                ),
                const SizedBox(height: 8),
                Text(
                  action.label,
                  textAlign: TextAlign.center,
                  style: const TextStyle(
                    fontSize: 11,
                    fontWeight: FontWeight.w600,
                    color: AppColors.textPrimary,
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

class _RecentActivity extends ConsumerWidget {
  const _RecentActivity();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final recentAsync = ref.watch(recentResultsProvider);

    return recentAsync.when(
      loading: () => const Center(
        child: Padding(
          padding: EdgeInsets.all(24),
          child: CircularProgressIndicator(strokeWidth: 2),
        ),
      ),
      error: (_, __) => const SizedBox.shrink(),
      data: (recentResults) {
        if (recentResults.isEmpty) {
      return Container(
        padding: const EdgeInsets.symmetric(vertical: 32, horizontal: 16),
        decoration: BoxDecoration(
          color: AppColors.surfaceContainerHigh,
          borderRadius: BorderRadius.circular(16),
          boxShadow: [
            BoxShadow(
              color: AppColors.shadow,
              blurRadius: 8,
              offset: const Offset(0, 2),
            ),
          ],
        ),
        child: Column(
          children: [
            Icon(
              Icons.assignment_outlined,
              size: 40,
              color: AppColors.textTertiary.withAlpha(100),
            ),
            const SizedBox(height: 12),
            const Text(
              'No quizzes yet',
              style: TextStyle(
                fontSize: 15,
                fontWeight: FontWeight.w600,
                color: AppColors.textSecondary,
              ),
            ),
            const SizedBox(height: 4),
            const Text(
              'Complete a quiz to see your activity here',
              style: TextStyle(
                fontSize: 12,
                color: AppColors.textTertiary,
              ),
            ),
          ],
        ),
      );
    }

    return Column(
      children: recentResults.map((result) {
        return _RecentResultCard(result: result);
      }).toList(),
    );
      },
    );
  }
}

final recentResultsProvider = FutureProvider<List<QuizResultModel>>((ref) async {
  return [];
});

class _RecentResultCard extends StatelessWidget {
  final QuizResultModel result;

  const _RecentResultCard({required this.result});

  @override
  Widget build(BuildContext context) {
    final isPassed = result.percentage >= 40;
    return Container(
      margin: const EdgeInsets.only(bottom: 8),
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: AppColors.surfaceContainerHigh,
        borderRadius: BorderRadius.circular(14),
        boxShadow: [
          BoxShadow(
            color: AppColors.shadow,
            blurRadius: 6,
            offset: const Offset(0, 1),
          ),
        ],
      ),
      child: Row(
        children: [
          Container(
            width: 44,
            height: 44,
            decoration: BoxDecoration(
              color: (isPassed ? AppColors.success : AppColors.error)
                  .withAlpha(25),
              borderRadius: BorderRadius.circular(12),
            ),
            child: Icon(
              isPassed ? Icons.check_circle_rounded : Icons.cancel_rounded,
              color: isPassed ? AppColors.success : AppColors.error,
              size: 22,
            ),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  '${result.category} - ${result.difficulty}',
                  style: const TextStyle(
                    fontSize: 14,
                    fontWeight: FontWeight.w600,
                    color: AppColors.textPrimary,
                  ),
                ),
                const SizedBox(height: 2),
                Text(
                  '${result.correctCount}/${result.totalQuestions} correct',
                  style: const TextStyle(
                    fontSize: 12,
                    color: AppColors.textTertiary,
                  ),
                ),
              ],
            ),
          ),
          Column(
            crossAxisAlignment: CrossAxisAlignment.end,
            children: [
              Text(
                '${result.percentage.toStringAsFixed(0)}%',
                style: TextStyle(
                  fontSize: 16,
                  fontWeight: FontWeight.w700,
                  color:
                      isPassed ? AppColors.success : AppColors.error,
                ),
              ),
              if (result.completedAt != null)
                Text(
                  result.completedAt!.timeAgo,
                  style: const TextStyle(
                    fontSize: 11,
                    color: AppColors.textTertiary,
                  ),
                ),
            ],
          ),
        ],
      ),
    );
  }
}
