import 'package:intl/intl.dart';

import '../constants/app_constants.dart';

String formatDate(DateTime date, {String? format}) {
  final formatter = DateFormat(format ?? 'MMM d, yyyy');
  return formatter.format(date);
}

String formatTimeDuration(Duration duration) {
  if (duration.inHours > 0) {
    final hours = duration.inHours;
    final minutes = duration.inMinutes.remainder(60);
    return '${hours}h ${minutes}m';
  } else if (duration.inMinutes > 0) {
    final minutes = duration.inMinutes;
    final seconds = duration.inSeconds.remainder(60);
    return '${minutes}m ${seconds}s';
  } else {
    return '${duration.inSeconds}s';
  }
}

double calculatePercentage(int correct, int total) {
  if (total == 0) return 0;
  return (correct / total) * 100;
}

int getLevelFromXP(int xp) {
  int level = 1;
  for (int i = 1; i <= AppConstants.levelThresholds.length; i++) {
    if (xp >= AppConstants.levelThresholds[i]!) {
      level = i;
    } else {
      break;
    }
  }
  return level;
}

int getNextLevelXP(int currentLevel) {
  final nextLevel = currentLevel + 1;
  if (nextLevel > AppConstants.levelThresholds.length) {
    return AppConstants.levelThresholds.values.last;
  }
  return AppConstants.levelThresholds[nextLevel]!;
}

double getProgressToNextLevel(int xp) {
  final currentLevel = getLevelFromXP(xp);
  if (currentLevel >= AppConstants.levelThresholds.length) return 1.0;
  final currentLevelXP = AppConstants.levelThresholds[currentLevel]!;
  final nextLevelXP = getNextLevelXP(currentLevel);
  final xpInCurrentLevel = xp - currentLevelXP;
  final xpRequiredForNext = nextLevelXP - currentLevelXP;
  if (xpRequiredForNext == 0) return 1.0;
  return (xpInCurrentLevel / xpRequiredForNext).clamp(0.0, 1.0);
}

double getBadgeProgress(int current, int required) {
  if (required <= 0) return 1.0;
  return (current / required).clamp(0.0, 1.0);
}

List<T> shuffleList<T>(List<T> list) {
  final shuffled = List<T>.from(list);
  shuffled.shuffle();
  return shuffled;
}

String truncateText(String text, int maxLength) {
  if (text.length <= maxLength) return text;
  return '${text.substring(0, maxLength)}...';
}

String generateAvatarInitials(String name) {
  if (name.isEmpty) return '?';
  final parts = name.trim().split(RegExp(r'\s+'));
  if (parts.length >= 2) {
    return '${parts.first[0]}${parts.last[0]}'.toUpperCase();
  }
  return name[0].toUpperCase();
}

String formatNumber(dynamic number) {
  final num value = (number is num) ? number : 0;
  final formatter = NumberFormat.compact();
  return formatter.format(value);
}
