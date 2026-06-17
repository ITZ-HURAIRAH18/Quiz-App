import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:flutter_animate/flutter_animate.dart';

import 'package:ai_quiz_master/core/theme/app_colors.dart';
import 'package:ai_quiz_master/core/router/app_router.dart';
import 'package:ai_quiz_master/providers/auth/auth_provider.dart';

class OnboardingScreen extends ConsumerStatefulWidget {
  const OnboardingScreen({super.key});

  @override
  ConsumerState<OnboardingScreen> createState() => _OnboardingScreenState();
}

class _OnboardingScreenState extends ConsumerState<OnboardingScreen> {
  final _pageController = PageController();
  int _currentPage = 0;
  int? _previousPage;

  final _pages = const [
    _OnboardingPageData(
      icon: Icons.auto_awesome,
      title: 'Welcome to AI Quiz Master',
      subtitle:
          'Experience the future of learning with AI-powered quizzes that adapt to your knowledge level.',
      gradientColors: [AppColors.primary, AppColors.primaryLight],
    ),
    _OnboardingPageData(
      icon: Icons.psychology,
      title: 'Generate Unlimited AI Quizzes',
      subtitle:
          'Create custom quizzes on any topic instantly. Our AI generates intelligent questions tailored just for you.',
      gradientColors: [Color(0xFF3B82F6), Color(0xFF60A5FA)],
    ),
    _OnboardingPageData(
      icon: Icons.trending_up,
      title: 'Track Progress & Rankings',
      subtitle:
          'Monitor your learning journey with detailed analytics. Watch your scores improve and climb the ranks.',
      gradientColors: [Color(0xFF8B5CF6), Color(0xFFA78BFA)],
    ),
    _OnboardingPageData(
      icon: Icons.public,
      title: 'Compete Globally',
      subtitle:
          'Challenge friends and learners worldwide. Prove your knowledge and earn prestigious badges.',
      gradientColors: [Color(0xFFF59E0B), Color(0xFFFBBF24)],
    ),
  ];

  @override
  void dispose() {
    _pageController.dispose();
    super.dispose();
  }

  void _onPageChanged(int page) {
    setState(() {
      _previousPage = _currentPage;
      _currentPage = page;
    });
  }

  void _onSkip() {
    _pageController.animateToPage(
      _pages.length - 1,
      duration: const Duration(milliseconds: 400),
      curve: Curves.easeInOut,
    );
  }

  void _onNext() {
    if (_currentPage < _pages.length - 1) {
      _pageController.nextPage(
        duration: const Duration(milliseconds: 400),
        curve: Curves.easeInOut,
      );
    }
  }

  void _onGetStarted() {
    ref.read(authProvider.notifier).completeOnboarding();
    context.go(AppRouter.dashboard);
  }

  @override
  Widget build(BuildContext context) {
    final size = MediaQuery.sizeOf(context);
    final isLastPage = _currentPage == _pages.length - 1;
    final showSkip = !isLastPage;

    return Scaffold(
      body: SafeArea(
        child: Column(
          children: [
            if (showSkip)
              Padding(
                padding: EdgeInsets.only(
                  top: 16,
                  right: 16,
                  left: 16,
                ),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    SizedBox(width: 72),
                    TextButton(
                      onPressed: _onSkip,
                      child: Text(
                        'Skip',
                        style: GoogleFonts.inter(
                          fontSize: 14,
                          color: AppColors.textSecondary,
                          fontWeight: FontWeight.w500,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            Expanded(
              child: PageView.builder(
                controller: _pageController,
                onPageChanged: _onPageChanged,
                itemCount: _pages.length + 1,
                itemBuilder: (context, index) {
                  if (index < _pages.length) {
                    return _OnboardingPage(
                      data: _pages[index],
                      pageIndex: index,
                      currentPage: _currentPage,
                      previousPage: _previousPage,
                    );
                  }
                  return _GetStartedPage(onGetStarted: _onGetStarted);
                },
              ),
            ),
            _BottomSection(
              currentPage: _currentPage,
              totalPages: _pages.length + 1,
              showSkip: showSkip,
              isLastPage: isLastPage,
              onSkip: _onSkip,
              onNext: _onNext,
              onGetStarted: _onGetStarted,
            ),
          ],
        ),
      ),
    );
  }
}

class _OnboardingPageData {
  final IconData icon;
  final String title;
  final String subtitle;
  final List<Color> gradientColors;

  const _OnboardingPageData({
    required this.icon,
    required this.title,
    required this.subtitle,
    required this.gradientColors,
  });
}

class _OnboardingPage extends StatelessWidget {
  final _OnboardingPageData data;
  final int pageIndex;
  final int currentPage;
  final int? previousPage;

  const _OnboardingPage({
    required this.data,
    required this.pageIndex,
    required this.currentPage,
    required this.previousPage,
  });

  @override
  Widget build(BuildContext context) {
    final isActive = pageIndex == currentPage;
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 40),
      child: LayoutBuilder(
        builder: (context, constraints) {
          return SingleChildScrollView(
            child: ConstrainedBox(
              constraints: BoxConstraints(minHeight: constraints.maxHeight),
              child: IntrinsicHeight(
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    const Spacer(flex: 2),
                    AnimatedContainer(
                      duration: const Duration(milliseconds: 600),
                      curve: Curves.easeOut,
                      width: isActive ? 180 : 160,
                      height: isActive ? 180 : 160,
                      decoration: BoxDecoration(
                        shape: BoxShape.circle,
                        gradient: LinearGradient(
                          colors: data.gradientColors,
                          begin: Alignment.topLeft,
                          end: Alignment.bottomRight,
                        ),
                        boxShadow: [
                          BoxShadow(
                            color: data.gradientColors.first.withValues(alpha: 0.3),
                            blurRadius: 40,
                            spreadRadius: 5,
                          ),
                        ],
                      ),
                      child: Icon(
                        data.icon,
                        size: 72,
                        color: Colors.white,
                      ),
                    ).animate(target: isActive ? 1 : 0).scale(
                          duration: 400.ms,
                          begin: const Offset(0.8, 0.8),
                        ),
                    const Spacer(),
                    AnimatedOpacity(
                      duration: const Duration(milliseconds: 500),
                      opacity: isActive ? 1.0 : 0.0,
                      child: AnimatedSlide(
                        duration: const Duration(milliseconds: 500),
                        offset: Offset(0, isActive ? 0 : 0.08),
                        child: Column(
                          children: [
                            Text(
                              data.title,
                              textAlign: TextAlign.center,
                              style: GoogleFonts.poppins(
                                fontSize: 26,
                                fontWeight: FontWeight.w700,
                                color: AppColors.textPrimary,
                                letterSpacing: -0.3,
                              ),
                            ),
                            const SizedBox(height: 16),
                            Text(
                              data.subtitle,
                              textAlign: TextAlign.center,
                              style: GoogleFonts.inter(
                                fontSize: 15,
                                height: 1.5,
                                color: AppColors.textSecondary,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                    const Spacer(flex: 2),
                  ],
                ),
              ),
            ),
          );
        },
      ),
    );
  }
}

class _GetStartedPage extends StatelessWidget {
  final VoidCallback onGetStarted;

  const _GetStartedPage({required this.onGetStarted});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 40),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          const Spacer(flex: 2),
          Container(
            width: 200,
            height: 200,
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              gradient: const LinearGradient(
                colors: [AppColors.primary, AppColors.primaryLight],
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
              ),
              boxShadow: [
                BoxShadow(
                  color: AppColors.primary.withValues(alpha: 0.3),
                  blurRadius: 50,
                  spreadRadius: 10,
                ),
              ],
            ),
            child: const Icon(
              Icons.celebration,
              size: 80,
              color: Colors.white,
            ),
          ).animate().scale(
                duration: 600.ms,
                begin: const Offset(0, 0),
                curve: Curves.elasticOut,
              ).then().shake(duration: 400.ms),
          const SizedBox(height: 40),
          Text(
            'You\'re All Set!',
            textAlign: TextAlign.center,
            style: GoogleFonts.poppins(
              fontSize: 28,
              fontWeight: FontWeight.w700,
              color: AppColors.textPrimary,
              letterSpacing: -0.3,
            ),
          ).animate().fadeIn(duration: 400.ms, delay: 300.ms).slideY(
                begin: 0.3,
                end: 0,
                duration: 400.ms,
                delay: 300.ms,
              ),
          const SizedBox(height: 16),
          Text(
            'Start your AI-powered learning journey and unlock your full potential.',
            textAlign: TextAlign.center,
            style: GoogleFonts.inter(
              fontSize: 15,
              height: 1.5,
              color: AppColors.textSecondary,
            ),
          ).animate().fadeIn(duration: 400.ms, delay: 500.ms).slideY(
                begin: 0.3,
                end: 0,
                duration: 400.ms,
                delay: 500.ms,
              ),
          const Spacer(flex: 2),
        ],
      ),
    );
  }
}

class _BottomSection extends StatelessWidget {
  final int currentPage;
  final int totalPages;
  final bool showSkip;
  final bool isLastPage;
  final VoidCallback onSkip;
  final VoidCallback onNext;
  final VoidCallback onGetStarted;

  const _BottomSection({
    required this.currentPage,
    required this.totalPages,
    required this.showSkip,
    required this.isLastPage,
    required this.onSkip,
    required this.onNext,
    required this.onGetStarted,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.fromLTRB(24, 16, 24, 24),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          if (showSkip)
            TextButton(
              onPressed: onSkip,
              child: Text(
                'Skip',
                style: GoogleFonts.inter(
                  fontSize: 15,
                  color: AppColors.textSecondary,
                  fontWeight: FontWeight.w500,
                ),
              ),
            )
          else
            const SizedBox(width: 72),
          _DotIndicator(
            currentPage: currentPage,
            totalPages: totalPages,
          ),
          if (!isLastPage)
            FilledButton(
              onPressed: onNext,
              style: FilledButton.styleFrom(
                backgroundColor: AppColors.primary,
                foregroundColor: Colors.white,
                minimumSize: const Size(72, 48),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(14),
                ),
              ),
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Text(
                    'Next',
                    style: GoogleFonts.inter(
                      fontSize: 15,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                  const SizedBox(width: 4),
                  const Icon(Icons.arrow_forward_rounded, size: 18),
                ],
              ),
            )
          else
            FilledButton(
              onPressed: onGetStarted,
              style: FilledButton.styleFrom(
                backgroundColor: AppColors.primary,
                foregroundColor: Colors.white,
                minimumSize: const Size(72, 48),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(14),
                ),
              ),
              child: Text(
                'Get Started',
                style: GoogleFonts.inter(
                  fontSize: 15,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ),
        ],
      ),
    );
  }
}

class _DotIndicator extends StatelessWidget {
  final int currentPage;
  final int totalPages;

  const _DotIndicator({
    required this.currentPage,
    required this.totalPages,
  });

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: List.generate(totalPages, (index) {
        final isActive = index == currentPage;
        final isPast = index < currentPage;
        return AnimatedContainer(
          duration: const Duration(milliseconds: 300),
          curve: Curves.easeInOut,
          margin: const EdgeInsets.symmetric(horizontal: 4),
          width: isActive ? 28 : 8,
          height: 8,
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(4),
            color: isActive
                ? AppColors.primary
                : isPast
                    ? AppColors.primary.withValues(alpha: 0.4)
                    : AppColors.outline,
          ),
        );
      }),
    );
  }
}
