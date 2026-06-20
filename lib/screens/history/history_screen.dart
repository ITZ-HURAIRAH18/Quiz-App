import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:shimmer/shimmer.dart';
import 'package:intl/intl.dart';

import '../../core/theme/app_colors.dart';
import '../../core/router/app_router.dart';
import '../../models/quiz_result_model.dart';
import '../../providers/providers.dart';

enum HistoryFilter { all, recent, category }

class HistoryScreen extends ConsumerStatefulWidget {
  const HistoryScreen({super.key});

  @override
  ConsumerState<HistoryScreen> createState() => _HistoryScreenState();
}

class _HistoryScreenState extends ConsumerState<HistoryScreen> {
  HistoryFilter _selectedFilter = HistoryFilter.all;
  String? _selectedCategory;
  final Set<String> _expandedIds = {};

  @override
  Widget build(BuildContext context) {
    final historyAsync = ref.watch(quizHistoryProvider);

    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        title: Text(
          'Quiz History',
          style: GoogleFonts.poppins(
            fontSize: 18,
            fontWeight: FontWeight.w600,
            color: AppColors.textPrimary,
          ),
        ),
        centerTitle: true,
        actions: [IconButton(icon: const Icon(Icons.search), onPressed: () {})],
      ),
      body: Column(
        children: [
          _buildSummaryStats(),
          _buildFilterChips(),
          Expanded(
            child: historyAsync.when(
              loading: () => _buildShimmerList(),
              error: (error, _) => _buildErrorState(error.toString()),
              data: (results) => results.isEmpty
                  ? _buildEmptyState()
                  : _buildHistoryList(_filterResults(results)),
            ),
          ),
        ],
      ),
    );
  }

  List<QuizResultModel> _filterResults(List<QuizResultModel> results) {
    var filtered = List<QuizResultModel>.from(results);
    switch (_selectedFilter) {
      case HistoryFilter.recent:
        final sevenDaysAgo = DateTime.now().subtract(const Duration(days: 7));
        filtered = filtered
            .where(
              (r) =>
                  r.completedAt != null && r.completedAt!.isAfter(sevenDaysAgo),
            )
            .toList();
        break;
      case HistoryFilter.category:
        if (_selectedCategory != null) {
          filtered = filtered
              .where((r) => r.category == _selectedCategory)
              .toList();
        }
        break;
      default:
        break;
    }
    return filtered;
  }

  Widget _buildSummaryStats() {
    final historyAsync = ref.watch(quizHistoryProvider);
    return historyAsync.when(
      loading: () => const SizedBox.shrink(),
      error: (_, __) => const SizedBox.shrink(),
      data: (results) {
        final total = results.length;
        final avgScore = total > 0
            ? results.fold(0.0, (sum, r) => sum + r.percentage) / total
            : 0.0;
        final bestScore = total > 0
            ? results.fold(
                0.0,
                (max, r) => r.percentage > max ? r.percentage : max,
              )
            : 0.0;
        final totalXp = results.fold(0, (sum, r) => sum + r.xpEarned);

        return Container(
          padding: const EdgeInsets.all(16),
          margin: const EdgeInsets.fromLTRB(16, 8, 16, 0),
          decoration: BoxDecoration(
            gradient: LinearGradient(
              colors: [AppColors.secondary, AppColors.secondaryLight],
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
            ),
            borderRadius: BorderRadius.circular(16),
          ),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.spaceAround,
            children: [
              _buildStatItem('Total', '$total', Icons.quiz_outlined),
              _buildStatItem(
                'Avg',
                '${avgScore.toStringAsFixed(0)}%',
                Icons.trending_up,
              ),
              _buildStatItem(
                'Best',
                '${bestScore.toStringAsFixed(0)}%',
                Icons.emoji_events,
              ),
              _buildStatItem('XP', '$totalXp', Icons.star_outline),
            ],
          ),
        );
      },
    );
  }

  Widget _buildStatItem(String label, String value, IconData icon) {
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        Icon(icon, color: Colors.white.withValues(alpha: 0.7), size: 18),
        const SizedBox(height: 4),
        Text(
          value,
          style: GoogleFonts.poppins(
            fontSize: 16,
            fontWeight: FontWeight.w700,
            color: Colors.white,
          ),
        ),
        Text(
          label,
          style: GoogleFonts.inter(
            fontSize: 10,
            color: Colors.white.withValues(alpha: 0.6),
          ),
        ),
      ],
    );
  }

  Widget _buildFilterChips() {
    final categories = ref
        .watch(quizHistoryProvider)
        .whenData(
          (results) => results.map((r) => r.category).toSet().toList()..sort(),
        );

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
      child: SingleChildScrollView(
        scrollDirection: Axis.horizontal,
        child: Row(
          children: [
            _buildFilterChip('All', HistoryFilter.all, null),
            const SizedBox(width: 8),
            _buildFilterChip('Recent 7d', HistoryFilter.recent, null),
            const SizedBox(width: 8),
            ...categories
                .whenData(
                  (cats) => cats.map(
                    (cat) => Padding(
                      padding: const EdgeInsets.only(right: 8),
                      child: _buildFilterChip(cat, HistoryFilter.category, cat),
                    ),
                  ),
                )
                .maybeWhen(
                  data: (widgets) => widgets,
                  orElse: () => <Widget>[],
                ),
          ],
        ),
      ),
    );
  }

  Widget _buildFilterChip(
    String label,
    HistoryFilter filter,
    String? category,
  ) {
    final selected =
        _selectedFilter == filter &&
        (filter != HistoryFilter.category || _selectedCategory == category);
    return FilterChip(
      label: Text(
        label,
        style: GoogleFonts.inter(
          fontSize: 12,
          fontWeight: FontWeight.w500,
          color: selected ? AppColors.primary : AppColors.textSecondary,
        ),
      ),
      selected: selected,
      onSelected: (_) {
        setState(() {
          _selectedFilter = filter;
          _selectedCategory = category;
        });
      },
      backgroundColor: AppColors.surfaceVariant,
      selectedColor: AppColors.primaryContainer,
      checkmarkColor: AppColors.primary,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(8),
        side: BorderSide.none,
      ),
      padding: const EdgeInsets.symmetric(horizontal: 4),
    );
  }

  Widget _buildHistoryList(List<QuizResultModel> results) {
    return RefreshIndicator(
      onRefresh: () => ref.refresh(quizHistoryProvider.future),
      color: AppColors.primary,
      child: ListView.builder(
        padding: const EdgeInsets.fromLTRB(16, 8, 16, 80),
        itemCount: results.length,
        itemBuilder: (context, index) {
          final result = results[index];
          final isExpanded = _expandedIds.contains(result.id);
          return Dismissible(
            key: Key(result.id),
            direction: DismissDirection.endToStart,
            background: Container(
              alignment: Alignment.centerRight,
              padding: const EdgeInsets.only(right: 20),
              margin: const EdgeInsets.only(bottom: 12),
              decoration: BoxDecoration(
                color: AppColors.error,
                borderRadius: BorderRadius.circular(16),
              ),
              child: const Icon(
                Icons.delete_outline,
                color: Colors.white,
                size: 28,
              ),
            ),
            confirmDismiss: (_) async {
              return await showDialog<bool>(
                context: context,
                builder: (ctx) => AlertDialog(
                  title: Text(
                    'Delete Result',
                    style: GoogleFonts.poppins(fontWeight: FontWeight.w600),
                  ),
                  content: Text(
                    'Are you sure you want to delete this quiz result?',
                    style: GoogleFonts.inter(),
                  ),
                  actions: [
                    TextButton(
                      onPressed: () => Navigator.of(ctx).pop(false),
                      child: Text(
                        'Cancel',
                        style: GoogleFonts.inter(
                          color: AppColors.textSecondary,
                        ),
                      ),
                    ),
                    TextButton(
                      onPressed: () => Navigator.of(ctx).pop(true),
                      child: Text(
                        'Delete',
                        style: GoogleFonts.inter(color: AppColors.error),
                      ),
                    ),
                  ],
                ),
              );
            },
            onDismissed: (_) {
              ref.read(quizRepositoryProvider).deleteQuizResult(result.id);
              ref.invalidate(quizHistoryProvider);
            },
            child: _buildHistoryCard(result, isExpanded),
          );
        },
      ),
    );
  }

  Widget _buildHistoryCard(QuizResultModel result, bool isExpanded) {
    final percentage = result.percentage;
    final isPassing = percentage >= 60;
    final dateStr = result.completedAt != null
        ? DateFormat('MMM d, yyyy - h:mm a').format(result.completedAt!)
        : 'Unknown date';
    final timeTaken = result.timeTaken;
    final minutes = timeTaken ~/ 60;
    final seconds = timeTaken % 60;

    return Container(
      margin: const EdgeInsets.only(bottom: 12),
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
      child: Material(
        color: Colors.transparent,
        borderRadius: BorderRadius.circular(16),
        child: InkWell(
          borderRadius: BorderRadius.circular(16),
          onTap: () {
            setState(() {
              if (isExpanded) {
                _expandedIds.remove(result.id);
              } else {
                _expandedIds.add(result.id);
              }
            });
          },
          child: Padding(
            padding: const EdgeInsets.all(16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            dateStr,
                            style: GoogleFonts.inter(
                              fontSize: 12,
                              color: AppColors.textTertiary,
                            ),
                          ),
                          const SizedBox(height: 4),
                          Row(
                            children: [
                              _buildChip(result.category, AppColors.info),
                              const SizedBox(width: 6),
                              _buildChip(
                                result.difficulty,
                                result.difficulty == 'Beginner'
                                    ? AppColors.primary
                                    : result.difficulty == 'Advanced' ||
                                          result.difficulty == 'Expert'
                                    ? AppColors.warning
                                    : AppColors.info,
                              ),
                            ],
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(width: 12),
                    Column(
                      crossAxisAlignment: CrossAxisAlignment.end,
                      children: [
                        Text(
                          '${percentage.toStringAsFixed(0)}%',
                          style: GoogleFonts.poppins(
                            fontSize: 22,
                            fontWeight: FontWeight.w700,
                            color: isPassing
                                ? AppColors.primary
                                : AppColors.wrongRed,
                          ),
                        ),
                        Text(
                          '${result.correctCount}/${result.totalQuestions}',
                          style: GoogleFonts.inter(
                            fontSize: 11,
                            color: AppColors.textTertiary,
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
                const SizedBox(height: 8),
                Row(
                  children: [
                    Icon(
                      Icons.timer_outlined,
                      size: 14,
                      color: AppColors.textTertiary,
                    ),
                    const SizedBox(width: 4),
                    Text(
                      '${minutes}m ${seconds}s',
                      style: GoogleFonts.inter(
                        fontSize: 11,
                        color: AppColors.textTertiary,
                      ),
                    ),
                    const SizedBox(width: 16),
                    Icon(
                      Icons.star_outline,
                      size: 14,
                      color: AppColors.warning,
                    ),
                    const SizedBox(width: 4),
                    Text(
                      '+${result.xpEarned} XP',
                      style: GoogleFonts.inter(
                        fontSize: 11,
                        color: AppColors.warning,
                      ),
                    ),
                    const Spacer(),
                    Icon(
                      isExpanded ? Icons.expand_less : Icons.expand_more,
                      color: AppColors.textTertiary,
                      size: 20,
                    ),
                  ],
                ),
                if (isExpanded) ...[
                  const Divider(height: 24),
                  Row(
                    children: [
                      Expanded(
                        child: OutlinedButton.icon(
                          onPressed: () {},
                          icon: const Icon(Icons.visibility_outlined, size: 16),
                          label: Text(
                            'View Details',
                            style: GoogleFonts.inter(
                              fontSize: 12,
                              fontWeight: FontWeight.w500,
                            ),
                          ),
                          style: OutlinedButton.styleFrom(
                            foregroundColor: AppColors.primary,
                            side: const BorderSide(color: AppColors.primary),
                            padding: const EdgeInsets.symmetric(vertical: 10),
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(10),
                            ),
                          ),
                        ),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: OutlinedButton.icon(
                          onPressed: () {
                            context.push(
                              '/quiz/${result.quizId}',
                              extra: result,
                            );
                          },
                          icon: const Icon(Icons.refresh, size: 16),
                          label: Text(
                            'Retake Quiz',
                            style: GoogleFonts.inter(
                              fontSize: 12,
                              fontWeight: FontWeight.w500,
                            ),
                          ),
                          style: OutlinedButton.styleFrom(
                            foregroundColor: AppColors.textSecondary,
                            side: const BorderSide(color: AppColors.outline),
                            padding: const EdgeInsets.symmetric(vertical: 10),
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(10),
                            ),
                          ),
                        ),
                      ),
                    ],
                  ),
                ],
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildChip(String label, Color color) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.1),
        borderRadius: BorderRadius.circular(6),
      ),
      child: Text(
        label,
        style: GoogleFonts.inter(
          fontSize: 10,
          fontWeight: FontWeight.w500,
          color: color,
        ),
      ),
    );
  }

  Widget _buildShimmerList() {
    return ListView.builder(
      padding: const EdgeInsets.fromLTRB(16, 8, 16, 80),
      itemCount: 6,
      itemBuilder: (context, index) {
        return Shimmer.fromColors(
          baseColor: AppColors.surfaceVariant,
          highlightColor: AppColors.surface,
          child: Container(
            margin: const EdgeInsets.only(bottom: 12),
            height: 100,
            decoration: BoxDecoration(
              color: AppColors.background,
              borderRadius: BorderRadius.circular(16),
            ),
          ),
        );
      },
    );
  }

  Widget _buildErrorState(String message) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(32),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(Icons.cloud_off, size: 64, color: AppColors.textTertiary),
            const SizedBox(height: 16),
            Text(
              'Something went wrong',
              style: GoogleFonts.poppins(
                fontSize: 18,
                fontWeight: FontWeight.w600,
                color: AppColors.textPrimary,
              ),
            ),
            const SizedBox(height: 8),
            Text(
              message,
              textAlign: TextAlign.center,
              style: GoogleFonts.inter(
                fontSize: 14,
                color: AppColors.textSecondary,
              ),
            ),
            const SizedBox(height: 16),
            ElevatedButton(
              onPressed: () => ref.refresh(quizHistoryProvider.future),
              child: const Text('Retry'),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildEmptyState() {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(32),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(
              Icons.quiz_outlined,
              size: 80,
              color: AppColors.textTertiary.withValues(alpha: 0.4),
            ),
            const SizedBox(height: 20),
            Text(
              'No quizzes yet',
              style: GoogleFonts.poppins(
                fontSize: 20,
                fontWeight: FontWeight.w600,
                color: AppColors.textPrimary,
              ),
            ),
            const SizedBox(height: 8),
            Text(
              'Start your first quiz!',
              style: GoogleFonts.inter(
                fontSize: 14,
                color: AppColors.textSecondary,
              ),
            ),
            const SizedBox(height: 24),
            ElevatedButton.icon(
              onPressed: () => context.push(AppRouter.quizCreation),
              icon: const Icon(Icons.add),
              label: const Text('Start a Quiz'),
              style: ElevatedButton.styleFrom(
                backgroundColor: AppColors.primary,
                foregroundColor: Colors.white,
                padding: const EdgeInsets.symmetric(
                  horizontal: 24,
                  vertical: 14,
                ),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(12),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
