import 'package:flutter_dotenv/flutter_dotenv.dart';

class ApiConstants {
  ApiConstants._();

  static const String baseUrl = 'https://us-central1-ai-quiz-master-7109d.cloudfunctions.net';
  static const String geminiApiBaseUrl = 'https://generativelanguage.googleapis.com/v1beta';
  static String get geminiApiKey => dotenv.env['GEMINI_API_KEY'] ?? '';

  static const String generateQuiz = '/generateQuiz';
  static const String generateQuizFeedback = '/generateQuizFeedback';
  static const String generateExplanation = '/generateExplanation';
  static const String generateHint = '/generateHint';

  static const String usersCollection = 'users';
  static const String quizzesCollection = 'quizzes';
  static const String resultsCollection = 'results';
  static const String leaderboardsCollection = 'leaderboards';
  static const String badgesCollection = 'badges';
  static const String notificationsCollection = 'notifications';

  static const String loginEndpoint = '/auth/login';
  static const String signupEndpoint = '/auth/signup';
  static const String forgotPasswordEndpoint = '/auth/forgotPassword';
  static const String resetPasswordEndpoint = '/auth/resetPassword';

  static const String userProfileEndpoint = '/user/profile';
  static const String userStatsEndpoint = '/user/stats';
  static const String userBadgesEndpoint = '/user/badges';

  static const String leaderboardGlobalEndpoint = '/leaderboard/global';
  static const String leaderboardFriendsEndpoint = '/leaderboard/friends';

  static const String quizHistoryEndpoint = '/quiz/history';
  static const String quizResultsEndpoint = '/quiz/results';

  static const String notificationsEndpoint = '/notifications';
  static const String notificationTokenEndpoint = '/notifications/token';

  static const Map<String, String> headers = {
    'Content-Type': 'application/json',
    'Accept': 'application/json',
  };

  static const Duration connectTimeout = Duration(seconds: 15);
  static const Duration receiveTimeout = Duration(seconds: 30);
  static const Duration sendTimeout = Duration(seconds: 20);

  static const int maxRetries = 3;
  static const Duration retryDelay = Duration(seconds: 2);

  static const int cacheMaxAge = 300;
  static const int pageSize = 20;
}
