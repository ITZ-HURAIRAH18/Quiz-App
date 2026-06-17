import 'package:firebase_analytics/firebase_analytics.dart';

class AnalyticsService {
  final FirebaseAnalytics _analytics;

  AnalyticsService({FirebaseAnalytics? analytics})
      : _analytics = analytics ?? FirebaseAnalytics.instance;

  Future<void> logQuizStarted(String category, String difficulty) async {
    await _analytics.logEvent(
      name: 'quiz_started',
      parameters: {
        'category': category,
        'difficulty': difficulty,
      },
    );
  }

  Future<void> logQuizCompleted(
      String category, int score, int total) async {
    await _analytics.logEvent(
      name: 'quiz_completed',
      parameters: {
        'category': category,
        'score': score,
        'total': total,
        'percentage': total > 0 ? (score / total * 100).round() : 0,
      },
    );
  }

  Future<void> logLogin(String method) async {
    await _analytics.logLogin(loginMethod: method);
  }

  Future<void> logSignUp(String method) async {
    await _analytics.logSignUp(signUpMethod: method);
  }

  Future<void> logBadgeEarned(String badgeName) async {
    await _analytics.logEvent(
      name: 'badge_earned',
      parameters: {'badge_name': badgeName},
    );
  }

  Future<void> logScreenView(String screenName) async {
    await _analytics.logScreenView(
      screenName: screenName,
      screenClass: screenName,
    );
  }

  Future<void> logShare(String contentType) async {
    await _analytics.logShare(
      contentType: contentType,
      itemId: contentType,
      method: 'share',
    );
  }

  Future<void> setUserProperties(String userId, String name) async {
    await _analytics.setUserId(id: userId);
    await _analytics.setUserProperty(name: 'user_name', value: name);
  }
}
