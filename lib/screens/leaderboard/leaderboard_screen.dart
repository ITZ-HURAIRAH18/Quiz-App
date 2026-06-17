import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:shimmer/shimmer.dart';
import 'package:cached_network_image/cached_network_image.dart';

import '../../core/theme/app_colors.dart';
import '../../core/router/app_router.dart';
import '../../models/leaderboard_entry.dart';
import '../../providers/providers.dart';
import '../../core/utils/helpers.dart';

class LeaderboardScreen extends ConsumerStatefulWidget {
  const LeaderboardScreen({super.key});

  @override
  ConsumerState<LeaderboardScreen> createState() => _LeaderboardScreenState();
}

class _LeaderboardScreenState extends ConsumerState<LeaderboardScreen> {
  String? _selectedCategory;

  @override
  Widget build(BuildContext context) {
    final leaderboardAsync = ref.watch(leaderboardProvider);
    final selectedPeriod = ref.watch(selectedLeaderboardPeriodProvider);
    final currentUserId = ref.watch(currentUserIdProvider);

    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        title: Text(
          'Leaderboard',
          style: GoogleFonts.poppins(
            fontSize: 18,
            fontWeight: FontWeight.w600,
            color: AppColors.textPrimary,
          ),
        ),
        centerTitle: true,
      ),
      body: Column(
        children: [
          _buildPeriodToggle(),
          _buildCategoryFilter(),
          Expanded(
            child: leaderboardAsync.when(
              loading: () => _buildShimmerList(),
              error: (error, _) => _buildErrorState(error.toString()),
              data: (entries) => entries.isEmpty
                  ? _buildEmptyState()
                  : _buildPodiumAndList(entries, currentUserId),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildPeriodToggle() {
    final selectedPeriod = ref.watch(selectedLeaderboardPeriodProvider);
    return Container(
      padding: const EdgeInsets.fromLTRB(16, 8, 16, 4),
      child: Row(
        children: LeaderboardPeriod.values.map((period) {
          final isSelected = period == selectedPeriod;
          return Expanded(
            child: GestureDetector(
              onTap: () => ref.read(selectedLeaderboardPeriodProvider.notifier).state = period,
              child: Container(
                padding: const EdgeInsets.symmetric(vertical: 10),
                margin: const EdgeInsets.symmetric(horizontal: 4),
                decoration: BoxDecoration(
                  color: isSelected ? AppColors.primaryContainer : AppColors.surfaceVariant,
                  borderRadius: BorderRadius.circular(10),
                  border: isSelected
                      ? Border.all(color: AppColors.primary.withValues(alpha: 0.3))
                      : null,
                ),
                child: Text(
                  period.name[0].toUpperCase() + period.name.substring(1),
                  textAlign: TextAlign.center,
                  style: GoogleFonts.inter(
                    fontSize: 12,
                    fontWeight: FontWeight.w600,
                    color: isSelected ? AppColors.primary : AppColors.textSecondary,
                  ),
                ),
              ),
            ),
          );
        }).toList(),
      ),
    );
  }

  Widget _buildCategoryFilter() {
    final categories = [
      'All', 'Flutter', 'Dart', 'Python', 'JavaScript',
      'General', 'Science', 'History',
    ];
    return Container(
      padding: const EdgeInsets.fromLTRB(16, 4, 16, 8),
      height: 42,
      child: ListView.separated(
        scrollDirection: Axis.horizontal,
        itemCount: categories.length,
        separatorBuilder: (_, __) => const SizedBox(width: 8),
        itemBuilder: (context, index) {
          final cat = categories[index];
          final isSelected = (index == 0 && _selectedCategory == null) ||
              _selectedCategory == cat;
          return FilterChip(
            label: Text(
              cat,
              style: GoogleFonts.inter(
                fontSize: 11,
                fontWeight: FontWeight.w500,
                color: isSelected ? AppColors.primary : AppColors.textSecondary,
              ),
            ),
            selected: isSelected,
            onSelected: (_) {
              setState(() {
                _selectedCategory = index == 0 ? null : cat;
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
        },
      ),
    );
  }

  Widget _buildPodiumAndList(List<LeaderboardEntry> entries, String? currentUserId) {
    final top3 = entries.take(3).toList();
    final rest = entries.skip(3).toList();

    return RefreshIndicator(
      onRefresh: () => ref.refresh(leaderboardProvider.future),
      color: AppColors.primary,
      child: ListView(
        padding: const EdgeInsets.fromLTRB(16, 8, 16, 80),
        children: [
          if (top3.isNotEmpty) _buildPodium(top3, currentUserId),
          ...rest.map((entry) => _buildLeaderboardItem(entry, currentUserId)),
          if (currentUserId != null && entries.every((e) => e.userId != currentUserId))
            _buildCurrentUserCard(currentUserId),
        ],
      ),
    );
  }

  Widget _buildPodium(List<LeaderboardEntry> top3, String? currentUserId) {
    final order = top3.length >= 3
        ? [top3[1], top3[0], top3[2]]
        : top3;
    final colors = [AppColors.silver, AppColors.gold, AppColors.bronze];
    final heights = [0.75, 1.0, 0.6];

    return Container(
      height: 250,
      margin: const EdgeInsets.only(bottom: 16),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.end,
        children: List.generate(order.length, (index) {
          final entry = order[index];
          final isFirst = index == 1;
          return Expanded(
            child: GestureDetector(
              onTap: () {},
              child: Container(
                margin: EdgeInsets.only(
                  top: isFirst ? 0 : 20,
                  bottom: 0,
                ),
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.end,
                  children: [
                    _buildPodiumAvatar(entry, colors[index], isFirst),
                    const SizedBox(height: 8),
                    Container(
                      height: 80 * heights[index],
                      width: double.infinity,
                      decoration: BoxDecoration(
                        color: colors[index].withValues(alpha: 0.15),
                        borderRadius: BorderRadius.vertical(
                          top: Radius.circular(12),
                        ),
                        border: Border.all(
                          color: colors[index].withValues(alpha: 0.3),
                        ),
                      ),
                      child: Column(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          Text(
                            entry.userName.length > 8
                                ? '${entry.userName.substring(0, 8)}..'
                                : entry.userName,
                            style: GoogleFonts.poppins(
                              fontSize: isFirst ? 13 : 11,
                              fontWeight: FontWeight.w600,
                              color: AppColors.textPrimary,
                            ),
                          ),
                          const SizedBox(height: 2),
                          Text(
                            '${entry.xp} XP',
                            style: GoogleFonts.inter(
                              fontSize: 11,
                              fontWeight: FontWeight.w600,
                              color: colors[index],
                            ),
                          ),
                          Text(
                            'Lv.${entry.level}',
                            style: GoogleFonts.inter(
                              fontSize: 10,
                              color: AppColors.textTertiary,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
            ),
          );
        }),
      ),
    );
  }

  Widget _buildPodiumAvatar(LeaderboardEntry entry, Color borderColor, bool isFirst) {
    return Container(
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        border: Border.all(color: borderColor, width: 3),
        boxShadow: [
          BoxShadow(
            color: borderColor.withValues(alpha: 0.3),
            blurRadius: 8,
          ),
        ],
      ),
      child: CircleAvatar(
        radius: isFirst ? 28 : 22,
        backgroundColor: AppColors.surfaceVariant,
        backgroundImage: entry.userPhotoUrl != null && entry.userPhotoUrl!.isNotEmpty
            ? CachedNetworkImageProvider(entry.userPhotoUrl!)
            : null,
        child: entry.userPhotoUrl == null || entry.userPhotoUrl!.isEmpty
            ? Text(
                generateAvatarInitials(entry.userName),
                style: GoogleFonts.poppins(
                  fontSize: isFirst ? 18 : 14,
                  fontWeight: FontWeight.w600,
                  color: AppColors.textSecondary,
                ),
              )
            : null,
      ),
    );
  }

  Widget _buildLeaderboardItem(LeaderboardEntry entry, String? currentUserId) {
    final isCurrentUser = entry.userId == currentUserId;
    return Container(
      margin: const EdgeInsets.only(bottom: 8),
      decoration: BoxDecoration(
        color: isCurrentUser
            ? AppColors.primaryContainer.withValues(alpha: 0.3)
            : AppColors.surfaceContainerHigh,
        borderRadius: BorderRadius.circular(14),
        border: isCurrentUser
            ? Border.all(color: AppColors.primary.withValues(alpha: 0.4))
            : null,
        boxShadow: [
          if (!isCurrentUser)
            BoxShadow(
              color: AppColors.shadow,
              blurRadius: 4,
              offset: const Offset(0, 1),
            ),
        ],
      ),
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
        child: Row(
          children: [
            SizedBox(
              width: 28,
              child: Text(
                '${entry.rank}',
                textAlign: TextAlign.center,
                style: GoogleFonts.poppins(
                  fontSize: 14,
                  fontWeight: FontWeight.w700,
                  color: isCurrentUser ? AppColors.primary : AppColors.textSecondary,
                ),
              ),
            ),
            const SizedBox(width: 10),
            Stack(
              children: [
                CircleAvatar(
                  radius: 18,
                  backgroundColor: AppColors.surfaceVariant,
                  backgroundImage: entry.userPhotoUrl != null && entry.userPhotoUrl!.isNotEmpty
                      ? CachedNetworkImageProvider(entry.userPhotoUrl!)
                      : null,
                  child: entry.userPhotoUrl == null || entry.userPhotoUrl!.isEmpty
                      ? Text(
                          generateAvatarInitials(entry.userName),
                          style: GoogleFonts.poppins(
                            fontSize: 11,
                            fontWeight: FontWeight.w600,
                            color: AppColors.textSecondary,
                          ),
                        )
                      : null,
                ),
              ],
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Flexible(
                        child: Text(
                          entry.userName,
                          overflow: TextOverflow.ellipsis,
                          style: GoogleFonts.poppins(
                            fontSize: 13,
                            fontWeight: FontWeight.w600,
                            color: isCurrentUser ? AppColors.primary : AppColors.textPrimary,
                          ),
                        ),
                      ),
                      const SizedBox(width: 6),
                      Container(
                        padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
                        decoration: BoxDecoration(
                          color: AppColors.infoContainer,
                          borderRadius: BorderRadius.circular(6),
                        ),
                        child: Text(
                          'Lv.${entry.level}',
                          style: GoogleFonts.inter(
                            fontSize: 9,
                            fontWeight: FontWeight.w600,
                            color: AppColors.info,
                          ),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 4),
                  ClipRRect(
                    borderRadius: BorderRadius.circular(4),
                    child: LinearProgressIndicator(
                      value: (entry.score % 100) / 100,
                      backgroundColor: AppColors.surfaceVariant,
                      valueColor: AlwaysStoppedAnimation<Color>(
                        isCurrentUser ? AppColors.primary : AppColors.info,
                      ),
                      minHeight: 4,
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(width: 12),
            Text(
              '${entry.xp} XP',
              style: GoogleFonts.poppins(
                fontSize: 13,
                fontWeight: FontWeight.w600,
                color: isCurrentUser ? AppColors.primary : AppColors.textSecondary,
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildCurrentUserCard(String userId) {
    return Container(
      margin: const EdgeInsets.only(top: 16, bottom: 8),
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: AppColors.primaryContainer.withValues(alpha: 0.2),
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: AppColors.primary.withValues(alpha: 0.3)),
      ),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(Icons.emoji_events_outlined, color: AppColors.primary, size: 24),
          const SizedBox(width: 12),
          Text(
            'You\'re not on this leaderboard yet',
            style: GoogleFonts.inter(
              fontSize: 13,
              color: AppColors.textSecondary,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildShimmerList() {
    return ListView.builder(
      padding: const EdgeInsets.fromLTRB(16, 8, 16, 80),
      itemCount: 8,
      itemBuilder: (context, index) {
        return Shimmer.fromColors(
          baseColor: AppColors.surfaceVariant,
          highlightColor: AppColors.surface,
          child: Container(
            margin: const EdgeInsets.only(bottom: 8),
            height: 64,
            decoration: BoxDecoration(
              color: AppColors.background,
              borderRadius: BorderRadius.circular(14),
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
              'Unable to load leaderboard',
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
              onPressed: () => ref.refresh(leaderboardProvider.future),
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
            Icon(Icons.leaderboard_outlined, size: 80, color: AppColors.textTertiary.withValues(alpha: 0.4)),
            const SizedBox(height: 20),
            Text(
              'No entries yet',
              style: GoogleFonts.poppins(
                fontSize: 20,
                fontWeight: FontWeight.w600,
                color: AppColors.textPrimary,
              ),
            ),
            const SizedBox(height: 8),
            Text(
              'Complete quizzes to appear here!',
              style: GoogleFonts.inter(
                fontSize: 14,
                color: AppColors.textSecondary,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
