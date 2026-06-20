import 'dart:async';
import 'dart:math';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:percent_indicator/percent_indicator.dart';
import 'package:fl_chart/fl_chart.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:lottie/lottie.dart';
import 'package:google_fonts/google_fonts.dart';

import '../../core/theme/app_colors.dart';
import '../../core/router/app_router.dart';
import '../../models/quiz_result_model.dart';
import '../../models/question_model.dart';
import '../../services/gemini/gemini_service.dart';
import '../../providers/providers.dart';
import '../../core/utils/helpers.dart';

class ResultsScreen extends ConsumerStatefulWidget {
  final QuizResultModel result;
  final List<QuestionModel> questions;

  const ResultsScreen({
    super.key,
    required this.result,
    required this.questions,
  });

  @override
  ConsumerState<ResultsScreen> createState() => _ResultsScreenState();
}

class _ResultsScreenState extends ConsumerState<ResultsScreen>
    with SingleTickerProviderStateMixin {
  late AnimationController _scoreController;
  late Animation<double> _scoreAnimation;
  late AnimationController _xpController;
  late Animation<double> _xpAnimation;
  bool _showConfetti = false;
  String _feedback = '';
  bool _loadingFeedback = true;
  bool _showBadgeNotification = false;

  @override
  void initState() {
    super.initState();
    _scoreController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 1500),
    );
    _scoreAnimation = CurvedAnimation(
      parent: _scoreController,
      curve: Curves.easeOutCubic,
    );
    _xpController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 2000),
    );
    _xpAnimation = CurvedAnimation(
      parent: _xpController,
      curve: Curves.easeOutCubic,
    );
    WidgetsBinding.instance.addPostFrameCallback((_) {
      _scoreController.forward();
      _xpController.forward();
      _checkConfetti();
      _loadFeedback();
      _checkNewBadges();
    });
  }

  @override
  void dispose() {
    _scoreController.dispose();
    _xpController.dispose();
    super.dispose();
  }

  void _checkConfetti() {
    if (widget.result.percentage >= 80) {
      setState(() => _showConfetti = true);
    }
  }

  Future<void> _loadFeedback() async {
    try {
      final gemini = ref.read(geminiServiceProvider);
      final feedback = await gemini.generateFeedback(
        widget.questions,
        widget.result.score,
        widget.result.totalQuestions,
        widget.result.id,
      );
      if (mounted) setState(() { _feedback = feedback; _loadingFeedback = false; });
    } catch (_) {
      if (mounted) setState(() => _loadingFeedback = false);
    }
  }

  void _checkNewBadges() {
    Future.delayed(const Duration(seconds: 2), () {
      if (mounted) setState(() => _showBadgeNotification = true);
    });
  }

  Color get _gradeColor {
    switch (widget.result.grade) {
      case 'A': return AppColors.primary;
      case 'B': return AppColors.info;
      case 'C': return AppColors.warning;
      case 'D': return AppColors.bronze;
      case 'F': return AppColors.error;
      default: return AppColors.textSecondary;
    }
  }

  @override
  Widget build(BuildContext context) {
    final result = widget.result;
    final percentage = result.percentage;

    return Scaffold(
      backgroundColor: AppColors.background,
      body: Stack(
        children: [
          CustomScrollView(
            slivers: [
              SliverAppBar(
                expandedHeight: 340,
                pinned: false,
                floating: false,
                backgroundColor: AppColors.background,
                flexibleSpace: FlexibleSpaceBar(
                  background: _buildScoreHero(result, percentage),
                ),
              ),
              SliverToBoxAdapter(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    _buildGradeBadge(result.grade, percentage),
                    _buildStatsGrid(result),
                    _buildXpEarned(result.xpEarned),
                    _buildPerformanceChart(result, widget.questions),
                    _buildFeedbackSection(),
                    _buildActionButtons(),
                    const SizedBox(height: 40),
                  ],
                ),
              ),
            ],
          ),
          if (_showConfetti)
            Positioned.fill(
              child: Lottie.network(
                'https://assets5.lottiefiles.com/packages/lf20_u4yrau.json',
                repeat: false,
                fit: BoxFit.cover,
              ),
            ),
          if (_showBadgeNotification)
            Positioned(
              top: MediaQuery.of(context).padding.top + 60,
              left: 16,
              right: 16,
              child: _buildBadgeNotification(),
            ),
        ],
      ),
    );
  }

  Widget _buildScoreHero(QuizResultModel result, double percentage) {
    final minutes = result.timeTaken ~/ 60;
    final seconds = result.timeTaken % 60;
    return Container(
      padding: EdgeInsets.only(top: MediaQuery.of(context).padding.top + 60),
      decoration: BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          colors: [
            AppColors.secondary,
            AppColors.secondaryLight,
            AppColors.background,
          ],
        ),
      ),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          AnimatedBuilder(
            animation: _scoreAnimation,
            builder: (context, child) {
              final animatedPercent = _scoreAnimation.value * percentage;
              return CircularPercentIndicator(
                radius: 72,
                percent: animatedPercent / 100,
                lineWidth: 10,
                animation: false,
                circularStrokeCap: CircularStrokeCap.round,
                progressColor: percentage >= 60
                    ? AppColors.primary
                    : percentage >= 40
                        ? AppColors.warning
                        : AppColors.error,
                backgroundColor: AppColors.surfaceVariant,
                center: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Text(
                      '${animatedPercent.toStringAsFixed(0)}%',
                      style: GoogleFonts.poppins(
                        fontSize: 32,
                        fontWeight: FontWeight.w700,
                        color: AppColors.textOnPrimary,
                      ),
                    ),
                    Text(
                      result.grade,
                      style: GoogleFonts.poppins(
                        fontSize: 20,
                        fontWeight: FontWeight.w600,
                        color: _gradeColor,
                      ),
                    ),
                  ],
                ),
              );
            },
          ),
          const SizedBox(height: 8),
          Text(
            '${result.correctCount} / ${result.totalQuestions} Correct',
            style: GoogleFonts.inter(
              fontSize: 14,
              color: AppColors.textOnPrimary.withValues(alpha: 0.8),
            ),
          ),
          Text(
            'Time: ${minutes}m ${seconds}s',
            style: GoogleFonts.inter(
              fontSize: 12,
              color: AppColors.textOnPrimary.withValues(alpha: 0.6),
            ),
          ),
        ],
      ),
    ).animate().fadeIn(duration: 600.ms).slideY(begin: -0.1, end: 0);
  }

  Widget _buildGradeBadge(String grade, double percentage) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 8),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 8),
            decoration: BoxDecoration(
              color: _gradeColor.withValues(alpha: 0.1),
              borderRadius: BorderRadius.circular(20),
              border: Border.all(color: _gradeColor.withValues(alpha: 0.3)),
            ),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                Icon(
                  grade == 'A' || grade == 'B'
                      ? Icons.emoji_events
                      : grade == 'C'
                          ? Icons.sentiment_satisfied
                          : Icons.sentiment_dissatisfied,
                  color: _gradeColor,
                  size: 20,
                ),
                const SizedBox(width: 8),
                Text(
                  'Grade $grade',
                  style: GoogleFonts.poppins(
                    fontSize: 16,
                    fontWeight: FontWeight.w600,
                    color: _gradeColor,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    ).animate().fadeIn(delay: 300.ms, duration: 400.ms);
  }

  Widget _buildStatsGrid(QuizResultModel result) {
    return Padding(
      padding: const EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'Statistics',
            style: GoogleFonts.poppins(
              fontSize: 16,
              fontWeight: FontWeight.w600,
              color: AppColors.textPrimary,
            ),
          ),
          const SizedBox(height: 12),
          Row(
            children: [
              Expanded(child: _buildStatCard('Total', '${result.totalQuestions}', AppColors.textSecondary, Icons.quiz_outlined)),
              const SizedBox(width: 8),
              Expanded(child: _buildStatCard('Correct', '${result.correctCount}', AppColors.correctGreen, Icons.check_circle_outline)),
            ],
          ),
          const SizedBox(height: 8),
          Row(
            children: [
              Expanded(child: _buildStatCard('Wrong', '${result.wrongCount}', AppColors.wrongRed, Icons.cancel_outlined)),
              const SizedBox(width: 8),
              Expanded(child: _buildStatCard('Skipped', '${result.skippedCount}', AppColors.textTertiary, Icons.skip_next)),
            ],
          ),
          const SizedBox(height: 8),
          Row(
            children: [
              Expanded(child: _buildStatCard('Percentage', '${result.percentage.toStringAsFixed(1)}%', AppColors.info, Icons.pie_chart_outline)),
              const SizedBox(width: 8),
              Expanded(child: _buildStatCard('XP Earned', '+${result.xpEarned}', AppColors.primary, Icons.star_outline)),
            ],
          ),
        ],
      ),
    ).animate().fadeIn(delay: 500.ms, duration: 400.ms);
  }

  Widget _buildStatCard(String label, String value, Color color, IconData icon) {
    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.08),
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: color.withValues(alpha: 0.15)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(icon, color: color, size: 20),
          const SizedBox(height: 8),
          Text(
            value,
            style: GoogleFonts.poppins(
              fontSize: 18,
              fontWeight: FontWeight.w700,
              color: color,
            ),
          ),
          Text(
            label,
            style: GoogleFonts.inter(
              fontSize: 11,
              color: AppColors.textSecondary,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildXpEarned(int xp) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
      child: Container(
        width: double.infinity,
        padding: const EdgeInsets.all(20),
        decoration: BoxDecoration(
          gradient: LinearGradient(
            colors: [
              AppColors.primary.withValues(alpha: 0.1),
              AppColors.primaryLight.withValues(alpha: 0.05),
            ],
          ),
          borderRadius: BorderRadius.circular(16),
          border: Border.all(color: AppColors.primary.withValues(alpha: 0.2)),
        ),
        child: Row(
          children: [
            Icon(Icons.auto_awesome, color: AppColors.primary, size: 28),
            const SizedBox(width: 12),
            Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Experience Points',
                  style: GoogleFonts.inter(
                    fontSize: 12,
                    color: AppColors.textSecondary,
                  ),
                ),
                const SizedBox(height: 2),
                AnimatedBuilder(
                  animation: _xpAnimation,
                  builder: (context, child) {
                    final animatedXp = (_xpAnimation.value * xp).toInt();
                    return Text(
                      '+$animatedXp XP',
                      style: GoogleFonts.poppins(
                        fontSize: 24,
                        fontWeight: FontWeight.w700,
                        color: AppColors.primary,
                      ),
                    );
                  },
                ),
              ],
            ),
          ],
        ),
      ),
    ).animate().fadeIn(delay: 700.ms, duration: 400.ms);
  }

  Widget _buildPerformanceChart(QuizResultModel result, List<QuestionModel> questions) {
    final categoryData = <String, int>{};
    for (final q in questions) {
      final cat = result.category;
      final isCorrect = result.answers[q.id] == q.correctAnswer;
      categoryData[cat] = (categoryData[cat] ?? 0) + (isCorrect ? 1 : -1);
    }

    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
      child: Container(
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          color: AppColors.surface,
          borderRadius: BorderRadius.circular(16),
          border: Border.all(color: AppColors.outlineVariant),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'Performance by Category',
              style: GoogleFonts.poppins(
                fontSize: 14,
                fontWeight: FontWeight.w600,
                color: AppColors.textPrimary,
              ),
            ),
            const SizedBox(height: 16),
            SizedBox(
              height: 180,
              child: BarChart(
                BarChartData(
                  alignment: BarChartAlignment.spaceAround,
                  maxY: widget.questions.length.toDouble(),
                  barTouchData: BarTouchData(enabled: true),
                  titlesData: FlTitlesData(
                    show: true,
                    bottomTitles: AxisTitles(
                      sideTitles: SideTitles(
                        showTitles: true,
                        getTitlesWidget: (value, meta) {
                          final keys = categoryData.keys.toList();
                          if (value.toInt() >= 0 && value.toInt() < keys.length) {
                            return Padding(
                              padding: const EdgeInsets.only(top: 8),
                              child: Text(
                                keys[value.toInt()].length > 4
                                    ? '${keys[value.toInt()].substring(0, 4)}..'
                                    : keys[value.toInt()],
                                style: GoogleFonts.inter(fontSize: 9, color: AppColors.textTertiary),
                              ),
                            );
                          }
                          return const SizedBox.shrink();
                        },
                      ),
                    ),
                    leftTitles: AxisTitles(
                      sideTitles: SideTitles(showTitles: true, reservedSize: 28, getTitlesWidget: (value, meta) {
                        return Text('${value.toInt()}', style: GoogleFonts.inter(fontSize: 10, color: AppColors.textTertiary));
                      }),
                    ),
                    topTitles: AxisTitles(sideTitles: SideTitles(showTitles: false)),
                    rightTitles: AxisTitles(sideTitles: SideTitles(showTitles: false)),
                  ),
                  gridData: FlGridData(
                    show: true,
                    drawVerticalLine: false,
                    horizontalInterval: 1,
                    getDrawingHorizontalLine: (value) => FlLine(
                      color: AppColors.outlineVariant,
                      strokeWidth: 1,
                    ),
                  ),
                  borderData: FlBorderData(show: false),
                  barGroups: categoryData.entries.toList().asMap().entries.map((entry) {
                    final correct = max(0, entry.value.value);
                    final wrong = max(0, -entry.value.value);
                    return BarChartGroupData(
                      x: entry.key,
                      barRods: [
                        BarChartRodData(
                          toY: correct.toDouble(),
                          color: AppColors.correctGreen,
                          width: 12,
                          borderRadius: const BorderRadius.only(
                            topLeft: Radius.circular(4),
                            topRight: Radius.circular(4),
                          ),
                        ),
                        BarChartRodData(
                          toY: wrong.toDouble(),
                          color: AppColors.wrongRed,
                          width: 12,
                          borderRadius: const BorderRadius.only(
                            topLeft: Radius.circular(4),
                            topRight: Radius.circular(4),
                          ),
                        ),
                      ],
                    );
                  }).toList(),
                ),
              ),
            ),
          ],
        ),
      ),
    ).animate().fadeIn(delay: 900.ms, duration: 400.ms);
  }

  Widget _buildFeedbackSection() {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'AI Feedback',
            style: GoogleFonts.poppins(
              fontSize: 16,
              fontWeight: FontWeight.w600,
              color: AppColors.textPrimary,
            ),
          ),
          const SizedBox(height: 12),
          if (_loadingFeedback)
            Container(
              padding: const EdgeInsets.all(20),
              decoration: BoxDecoration(
                color: AppColors.surface,
                borderRadius: BorderRadius.circular(16),
              ),
              child: Row(
                children: [
                  SizedBox(
                    width: 20,
                    height: 20,
                    child: CircularProgressIndicator(
                      strokeWidth: 2,
                      color: AppColors.primary,
                    ),
                  ),
                  const SizedBox(width: 12),
                  Text(
                    'Analyzing your performance...',
                    style: GoogleFonts.inter(
                      fontSize: 14,
                      color: AppColors.textSecondary,
                    ),
                  ),
                ],
              ),
            )
          else if (_feedback.isNotEmpty)
            Container(
              width: double.infinity,
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: AppColors.primaryContainer.withValues(alpha: 0.3),
                borderRadius: BorderRadius.circular(16),
                border: Border.all(color: AppColors.primaryContainer),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Icon(Icons.auto_awesome, color: AppColors.primary, size: 18),
                      const SizedBox(width: 8),
                      Text(
                        'Gemini Analysis',
                        style: GoogleFonts.poppins(
                          fontSize: 14,
                          fontWeight: FontWeight.w600,
                          color: AppColors.primary,
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 12),
                  Text(
                    _feedback,
                    style: GoogleFonts.inter(
                      fontSize: 13,
                      color: AppColors.textSecondary,
                      height: 1.6,
                    ),
                  ),
                ],
              ),
            ),
        ],
      ),
    ).animate().fadeIn(delay: 1100.ms, duration: 400.ms);
  }

  Widget _buildBadgeNotification() {
    return Material(
      elevation: 8,
      borderRadius: BorderRadius.circular(16),
      color: AppColors.primaryContainer,
      child: Container(
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(16),
          gradient: LinearGradient(
            colors: [
              AppColors.primaryContainer,
              AppColors.primaryLight.withValues(alpha: 0.2),
            ],
          ),
        ),
        child: Row(
          children: [
            Container(
              padding: const EdgeInsets.all(10),
              decoration: BoxDecoration(
                color: AppColors.primary,
                borderRadius: BorderRadius.circular(12),
              ),
              child: const Icon(Icons.emoji_events, color: Colors.white, size: 28),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                mainAxisSize: MainAxisSize.min,
                children: [
                  Text(
                    'New Badge Unlocked!',
                    style: GoogleFonts.poppins(
                      fontSize: 14,
                      fontWeight: FontWeight.w600,
                      color: AppColors.onPrimaryContainer,
                    ),
                  ),
                  Text(
                    'Great work! Keep it up!',
                    style: GoogleFonts.inter(
                      fontSize: 12,
                      color: AppColors.onPrimaryContainer.withValues(alpha: 0.7),
                    ),
                  ),
                ],
              ),
            ),
            IconButton(
              icon: Icon(Icons.close, color: AppColors.onPrimaryContainer, size: 20),
              onPressed: () => setState(() => _showBadgeNotification = false),
            ),
          ],
        ),
      ),
    ).animate().fadeIn().slideY(begin: -1, end: 0);
  }

  Widget _buildActionButtons() {
    return Padding(
      padding: const EdgeInsets.all(16),
      child: Column(
        children: [
          SizedBox(
            width: double.infinity,
            child: ElevatedButton.icon(
              onPressed: () => context.push('/quiz/${widget.result.quizId}/review', extra: {
                'result': widget.result,
                'questions': widget.questions,
              }),
              icon: const Icon(Icons.rate_review_outlined),
              label: const Text('Review Answers'),
              style: ElevatedButton.styleFrom(
                backgroundColor: AppColors.primary,
                foregroundColor: Colors.white,
                padding: const EdgeInsets.symmetric(vertical: 14),
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
              ),
            ),
          ),
          const SizedBox(height: 12),
          SizedBox(
            width: double.infinity,
            child: OutlinedButton.icon(
              onPressed: () => context.go('/quiz/create', extra: {
                'category': widget.result.category,
                'difficulty': widget.result.difficulty,
              }),
              icon: const Icon(Icons.refresh),
              label: const Text('Retake Quiz'),
              style: OutlinedButton.styleFrom(
                foregroundColor: AppColors.primary,
                side: const BorderSide(color: AppColors.primary),
                padding: const EdgeInsets.symmetric(vertical: 14),
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
              ),
            ),
          ),
          const SizedBox(height: 12),
          SizedBox(
            width: double.infinity,
            child: OutlinedButton.icon(
              onPressed: () {},
              icon: const Icon(Icons.share_outlined),
              label: const Text('Share Results'),
              style: OutlinedButton.styleFrom(
                foregroundColor: AppColors.textSecondary,
                side: BorderSide(color: AppColors.outline),
                padding: const EdgeInsets.symmetric(vertical: 14),
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
              ),
            ),
          ),
          const SizedBox(height: 12),
          SizedBox(
            width: double.infinity,
            child: TextButton.icon(
              onPressed: () => context.go(AppRouter.dashboard),
              icon: const Icon(Icons.home_outlined),
              label: const Text('Back to Dashboard'),
              style: TextButton.styleFrom(
                foregroundColor: AppColors.textSecondary,
                padding: const EdgeInsets.symmetric(vertical: 10),
              ),
            ),
          ),
        ],
      ),
    ).animate().fadeIn(delay: 1300.ms, duration: 400.ms);
  }
}
