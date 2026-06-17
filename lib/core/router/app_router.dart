import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../models/quiz_result_model.dart';
import '../../models/question_model.dart';

import '../../screens/splash/splash_screen.dart';
import '../../screens/onboarding/onboarding_screen.dart';
import '../../providers/auth/auth_provider.dart';
import '../../screens/auth/login_screen.dart';
import '../../screens/auth/signup_screen.dart';
import '../../screens/auth/forgot_password_screen.dart';
import '../../screens/dashboard/dashboard_screen.dart';
import '../../screens/quiz/quiz_creation_screen.dart';
import '../../screens/quiz/quiz_screen.dart';
import '../../screens/results/results_screen.dart';
import '../../screens/history/history_screen.dart';
import '../../screens/leaderboard/leaderboard_screen.dart';
import '../../screens/profile/profile_screen.dart';
import '../../screens/settings/settings_screen.dart';

class AppRouter {
  AppRouter._();

  static const String splash = '/';
  static const String onboarding = '/onboarding';
  static const String login = '/auth/login';
  static const String signup = '/auth/signup';
  static const String forgotPassword = '/auth/forgot-password';
  static const String dashboard = '/dashboard';
  static const String quizCreation = '/quiz/create';
  static const String quiz = '/quiz/:quizId';
  static const String results = '/quiz/:quizId/results';
  static const String history = '/history';
  static const String leaderboard = '/leaderboard';
  static const String profile = '/profile';
  static const String settingsProfile = '/settings';

  static final GlobalKey<NavigatorState> _rootNavigatorKey =
      GlobalKey<NavigatorState>();
  static final GlobalKey<NavigatorState> _shellNavigatorKey =
      GlobalKey<NavigatorState>();

  static GoRouter router(Ref ref) {
    final authNotifier = ValueNotifier<AuthState>(ref.read(authProvider));
    ref.listen(authProvider, (_, next) {
      authNotifier.value = next;
    });

    return GoRouter(
      navigatorKey: _rootNavigatorKey,
      initialLocation: splash,
      refreshListenable: authNotifier,
      debugLogDiagnostics: false,
      redirect: (context, state) {
        final authState = ref.read(authProvider);
        final loggedIn = authState.isAuthenticated;
        final onOnboardingComplete = authState.isOnboardingComplete;
        final location = state.uri.path;

        final isAuthRoute = location == login ||
            location == signup ||
            location == forgotPassword;
        final isSplash = location == splash;
        final isOnboarding = location == onboarding;

        if (isSplash) return null;

        if (!loggedIn && !isAuthRoute && !isOnboarding) {
          return login;
        }

        if (loggedIn && !onOnboardingComplete && !isOnboarding) {
          return onboarding;
        }

        if (loggedIn && onOnboardingComplete && (isAuthRoute || isOnboarding)) {
          return dashboard;
        }

        if (loggedIn && onOnboardingComplete && isSplash) {
          return dashboard;
        }

        return null;
      },
      routes: [
        GoRoute(
          path: splash,
          name: 'splash',
          builder: (context, state) => const SplashScreen(),
        ),
        GoRoute(
          path: onboarding,
          name: 'onboarding',
          builder: (context, state) => const OnboardingScreen(),
        ),
        GoRoute(
          path: login,
          name: 'login',
          pageBuilder: (context, state) => _fadeTransition(
            const LoginScreen(),
          ),
        ),
        GoRoute(
          path: signup,
          name: 'signup',
          pageBuilder: (context, state) => _slideTransition(
            const SignUpScreen(),
          ),
        ),
        GoRoute(
          path: forgotPassword,
          name: 'forgotPassword',
          pageBuilder: (context, state) => _slideTransition(
            const ForgotPasswordScreen(),
          ),
        ),
        ShellRoute(
          navigatorKey: _shellNavigatorKey,
          builder: (context, state, child) {
            return ScaffoldWithNavBar(child: child);
          },
          routes: [
            GoRoute(
              path: dashboard,
              name: 'dashboard',
              pageBuilder: (context, state) => _fadeTransition(
                const DashboardScreen(),
              ),
            ),
            GoRoute(
              path: history,
              name: 'history',
              pageBuilder: (context, state) => _slideTransition(
                const HistoryScreen(),
              ),
            ),
            GoRoute(
              path: leaderboard,
              name: 'leaderboard',
              pageBuilder: (context, state) => _slideTransition(
                const LeaderboardScreen(),
              ),
            ),
            GoRoute(
              path: profile,
              name: 'profile',
              pageBuilder: (context, state) => _slideTransition(
                const ProfileScreen(),
              ),
            ),
          ],
        ),
        GoRoute(
          path: quizCreation,
          name: 'quizCreation',
          parentNavigatorKey: _rootNavigatorKey,
          pageBuilder: (context, state) => _slideTransition(
            const QuizCreationScreen(),
          ),
        ),
        GoRoute(
          path: quiz,
          name: 'quiz',
          parentNavigatorKey: _rootNavigatorKey,
          pageBuilder: (context, state) => _slideTransition(
            QuizScreen(quizId: state.pathParameters['quizId'] ?? ''),
          ),
        ),
        GoRoute(
          path: results,
          name: 'results',
          parentNavigatorKey: _rootNavigatorKey,
          pageBuilder: (context, state) {
            final extra = state.extra as Map<String, dynamic>?;
            final result = extra?['result'] as QuizResultModel?;
            final questions = extra?['questions'] as List<QuestionModel>?;
            return _fadeTransition(
              ResultsScreen(
                result: result ?? QuizResultModel.empty(),
                questions: questions ?? [],
              ),
            );
          },
        ),
        GoRoute(
          path: settingsProfile,
          name: 'settings',
          parentNavigatorKey: _rootNavigatorKey,
          pageBuilder: (context, state) => _slideTransition(
            const SettingsScreen(),
          ),
        ),
      ],
    );
  }

  static Page<void> _fadeTransition(Widget child) {
    return CustomTransitionPage(
      child: child,
      transitionsBuilder: (context, animation, secondaryAnimation, child) {
        return FadeTransition(opacity: animation, child: child);
      },
      transitionDuration: const Duration(milliseconds: 300),
    );
  }

  static Page<void> _slideTransition(Widget child) {
    return CustomTransitionPage(
      child: child,
      transitionsBuilder: (context, animation, secondaryAnimation, child) {
        return SlideTransition(
          position: Tween<Offset>(
            begin: const Offset(1, 0),
            end: Offset.zero,
          ).animate(CurvedAnimation(
            parent: animation,
            curve: Curves.easeInOutCubic,
          )),
          child: child,
        );
      },
      transitionDuration: const Duration(milliseconds: 300),
    );
  }
}

class ScaffoldWithNavBar extends ConsumerWidget {
  final Widget child;
  const ScaffoldWithNavBar({super.key, required this.child});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return Scaffold(
      body: child,
      bottomNavigationBar: BottomNavigationBar(
        type: BottomNavigationBarType.fixed,
        currentIndex: _calculateSelectedIndex(context),
        onTap: (index) => _onItemTapped(index, context),
        selectedItemColor: const Color(0xFF22C55E),
        unselectedItemColor: Colors.grey,
        items: const [
          BottomNavigationBarItem(
            icon: Icon(Icons.home_outlined),
            activeIcon: Icon(Icons.home),
            label: 'Home',
          ),
          BottomNavigationBarItem(
            icon: Icon(Icons.history_outlined),
            activeIcon: Icon(Icons.history),
            label: 'History',
          ),
          BottomNavigationBarItem(
            icon: Icon(Icons.emoji_events_outlined),
            activeIcon: Icon(Icons.emoji_events),
            label: 'Leaderboard',
          ),
          BottomNavigationBarItem(
            icon: Icon(Icons.person_outline),
            activeIcon: Icon(Icons.person),
            label: 'Profile',
          ),
        ],
      ),
    );
  }

  int _calculateSelectedIndex(BuildContext context) {
    final location = GoRouterState.of(context).uri.path;
    if (location.startsWith('/history')) return 1;
    if (location.startsWith('/leaderboard')) return 2;
    if (location.startsWith('/profile')) return 3;
    return 0;
  }

  void _onItemTapped(int index, BuildContext context) {
    switch (index) {
      case 0:
        context.go(AppRouter.dashboard);
        break;
      case 1:
        context.go(AppRouter.history);
        break;
      case 2:
        context.go(AppRouter.leaderboard);
        break;
      case 3:
        context.go(AppRouter.profile);
        break;
    }
  }
}
