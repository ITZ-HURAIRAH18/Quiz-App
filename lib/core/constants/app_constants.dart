import 'package:flutter/material.dart';

class AppConstants {
  AppConstants._();

  static const String appName = 'AI Quiz Master';
  static const String appVersion = '1.0.0';

  static const Color primaryColor = Color(0xFF22C55E);
  static const Color secondaryColor = Color(0xFF0F172A);
  static const Color backgroundColor = Colors.white;

  static const String geminiApiEndpoint = 'generateQuiz';
  static const String cloudFunctionsRegion = 'us-central1';

  static const Map<String, int> xpValues = {
    'correctAnswer': 10,
    'quizCompletion': 50,
    'perfectScore': 100,
    'dailyLogin': 20,
  };

  static const Map<int, int> levelThresholds = {
    1: 0,
    2: 100,
    3: 250,
    4: 450,
    5: 700,
    6: 1000,
    7: 1350,
    8: 1750,
    9: 2200,
    10: 2700,
    11: 3250,
    12: 3850,
    13: 4500,
    14: 5200,
    15: 5950,
    16: 6750,
    17: 7600,
    18: 8500,
    19: 9450,
    20: 10500,
  };

  static const List<int> questionCounts = [10, 20, 30, 50];

  static const List<String> difficultyLevels = [
    'Beginner',
    'Intermediate',
    'Advanced',
    'Expert',
  ];

  static const List<Map<String, String>> categories = [
    {'id': 'flutter', 'name': 'Flutter', 'icon': 'flutter'},
    {'id': 'dart', 'name': 'Dart', 'icon': 'dart'},
    {'id': 'react', 'name': 'React', 'icon': 'react'},
    {'id': 'nodejs', 'name': 'NodeJS', 'icon': 'nodejs'},
    {'id': 'mern', 'name': 'MERN', 'icon': 'mern'},
    {'id': 'java', 'name': 'Java', 'icon': 'java'},
    {'id': 'python', 'name': 'Python', 'icon': 'python'},
    {'id': 'cyber_security', 'name': 'Cyber Security', 'icon': 'security'},
    {'id': 'machine_learning', 'name': 'Machine Learning', 'icon': 'ml'},
    {'id': 'ai', 'name': 'Artificial Intelligence', 'icon': 'ai'},
    {'id': 'mathematics', 'name': 'Mathematics', 'icon': 'math'},
    {'id': 'english', 'name': 'English', 'icon': 'english'},
    {'id': 'general_knowledge', 'name': 'General Knowledge', 'icon': 'gk'},
  ];

  static const Map<String, Map<String, dynamic>> badgeDefinitions = {
    'first_quiz': {
      'name': 'First Steps',
      'icon': 'emoji_events',
      'description': 'Complete your first quiz',
      'requirement': {'type': 'quizzes_completed', 'count': 1},
    },
    'quiz_master': {
      'name': 'Quiz Master',
      'icon': 'stars',
      'description': 'Complete 50 quizzes',
      'requirement': {'type': 'quizzes_completed', 'count': 50},
    },
    'perfect_score': {
      'name': 'Perfect Score',
      'icon': 'workspace_premium',
      'description': 'Get 100% on any quiz',
      'requirement': {'type': 'perfect_scores', 'count': 1},
    },
    'speed_demon': {
      'name': 'Speed Demon',
      'icon': 'bolt',
      'description': 'Complete a quiz in under 2 minutes',
      'requirement': {'type': 'speed_run', 'count': 1},
    },
    'streak_7': {
      'name': 'Weekly Warrior',
      'icon': 'local_fire_department',
      'description': 'Maintain a 7-day login streak',
      'requirement': {'type': 'login_streak', 'count': 7},
    },
    'streak_30': {
      'name': 'Monthly Legend',
      'icon': 'whatshot',
      'description': 'Maintain a 30-day login streak',
      'requirement': {'type': 'login_streak', 'count': 30},
    },
    'category_expert': {
      'name': 'Category Expert',
      'icon': 'school',
      'description': 'Master all categories',
      'requirement': {'type': 'categories_mastered', 'count': 13},
    },
    'level_10': {
      'name': 'Rising Star',
      'icon': 'trending_up',
      'description': 'Reach level 10',
      'requirement': {'type': 'level', 'count': 10},
    },
    'level_20': {
      'name': 'Grand Master',
      'icon': 'military_tech',
      'description': 'Reach level 20',
      'requirement': {'type': 'level', 'count': 20},
    },
    'social_butterfly': {
      'name': 'Social Butterfly',
      'icon': 'diversity_3',
      'description': 'Share 10 quiz results',
      'requirement': {'type': 'shares', 'count': 10},
    },
  };

  static const Map<String, String> firebaseCollections = {
    'users': 'users',
    'quizzes': 'quizzes',
    'results': 'results',
    'leaderboards': 'leaderboards',
    'badges': 'badges',
    'notifications': 'notifications',
  };

  static const Map<String, String> sharedPrefKeys = {
    'onboardingComplete': 'onboarding_complete',
    'userId': 'user_id',
    'authToken': 'auth_token',
    'darkMode': 'dark_mode',
    'notificationsEnabled': 'notifications_enabled',
    'lastLoginDate': 'last_login_date',
    'dailyStreak': 'daily_streak',
    'soundEnabled': 'sound_enabled',
    'hapticEnabled': 'haptic_enabled',
  };

  static const Map<String, int> animationDurations = {
    'fast': 200,
    'normal': 350,
    'slow': 600,
    'pageTransition': 300,
  };
}
