import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:flutter_animate/flutter_animate.dart';

import 'package:ai_quiz_master/core/theme/app_colors.dart';
import 'package:ai_quiz_master/core/router/app_router.dart';
import 'package:ai_quiz_master/providers/auth/auth_provider.dart';
import 'package:ai_quiz_master/core/constants/app_constants.dart';

class SplashScreen extends ConsumerStatefulWidget {
  const SplashScreen({super.key});

  @override
  ConsumerState<SplashScreen> createState() => _SplashScreenState();
}

class _SplashScreenState extends ConsumerState<SplashScreen>
    with SingleTickerProviderStateMixin {
  late final AnimationController _pulseController;

  @override
  void initState() {
    super.initState();
    _pulseController = AnimationController(
      vsync: this,
      duration: const Duration(seconds: 2),
    )..repeat(reverse: true);
    _initializeApp();
  }

  Future<void> _initializeApp() async {
    await Future.delayed(const Duration(seconds: 2));
    if (!mounted) return;
    final authState = ref.read(authProvider);
    if (authState.isAuthenticated && authState.isOnboardingComplete) {
      context.go(AppRouter.dashboard);
    } else if (authState.isAuthenticated && !authState.isOnboardingComplete) {
      context.go(AppRouter.onboarding);
    } else {
      context.go(AppRouter.login);
    }
  }

  @override
  void dispose() {
    _pulseController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final size = MediaQuery.sizeOf(context);
    return Scaffold(
      body: Container(
        width: double.infinity,
        height: double.infinity,
        decoration: const BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
            colors: [
              AppColors.secondary,
              Color(0xFF020617),
            ],
          ),
        ),
        child: SafeArea(
          child: Stack(
            alignment: Alignment.center,
            children: [
              Positioned(
                top: -size.height * 0.1,
                right: -size.width * 0.2,
                child: Container(
                  width: size.width * 0.6,
                  height: size.width * 0.6,
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    gradient: RadialGradient(
                      colors: [
                        AppColors.primary.withValues(alpha: 0.15),
                        Colors.transparent,
                      ],
                    ),
                  ),
                ),
              ),
              Positioned(
                bottom: -size.height * 0.08,
                left: -size.width * 0.15,
                child: Container(
                  width: size.width * 0.5,
                  height: size.width * 0.5,
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    gradient: RadialGradient(
                      colors: [
                        AppColors.primary.withValues(alpha: 0.1),
                        Colors.transparent,
                      ],
                    ),
                  ),
                ),
              ),
              Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  const Spacer(flex: 3),
                  AnimatedBuilder(
                    animation: _pulseController,
                    builder: (context, child) {
                      return Transform.scale(
                        scale: 1 + _pulseController.value * 0.08,
                        child: Container(
                          width: 120,
                          height: 120,
                          decoration: BoxDecoration(
                            shape: BoxShape.circle,
                            color: AppColors.primary.withValues(alpha: 0.1),
                            border: Border.all(
                              color: AppColors.primary.withValues(alpha: 0.3),
                              width: 2,
                            ),
                            boxShadow: [
                              BoxShadow(
                                color: AppColors.primary.withValues(alpha: 0.2),
                                blurRadius: 40,
                                spreadRadius: 8,
                              ),
                            ],
                          ),
                          child: child,
                        ),
                      );
                    },
                    child: const Icon(
                      Icons.auto_awesome,
                      size: 56,
                      color: AppColors.primary,
                    ),
                  ).animate().scale(
                        duration: 800.ms,
                        begin: Offset.zero,
                        end: const Offset(1, 1),
                        curve: Curves.elasticOut,
                      ).then().fadeIn(),
                  const SizedBox(height: 32),
                  ShaderMask(
                    shaderCallback: (bounds) => const LinearGradient(
                      colors: [AppColors.primary, AppColors.primaryLight],
                    ).createShader(bounds),
                    child: Text(
                      'AI Quiz Master',
                      style: GoogleFonts.poppins(
                        fontSize: 36,
                        fontWeight: FontWeight.w700,
                        color: Colors.white,
                        letterSpacing: -0.5,
                      ),
                    ),
                  ).animate().fadeIn(duration: 600.ms, delay: 400.ms).slideY(
                        begin: 0.3,
                        end: 0,
                        duration: 600.ms,
                        delay: 400.ms,
                      ),
                  const SizedBox(height: 12),
                  Text(
                    'Powered by Artificial Intelligence',
                    style: GoogleFonts.inter(
                      fontSize: 14,
                      color: AppColors.textTertiary,
                      letterSpacing: 0.5,
                    ),
                  ).animate().fadeIn(duration: 600.ms, delay: 700.ms).slideY(
                        begin: 0.3,
                        end: 0,
                        duration: 600.ms,
                        delay: 700.ms,
                      ),
                  const Spacer(flex: 2),
                  SizedBox(
                    width: 32,
                    height: 32,
                    child: CircularProgressIndicator(
                      strokeWidth: 2.5,
                      valueColor: AlwaysStoppedAnimation<Color>(
                        AppColors.primary.withValues(alpha: 0.7),
                      ),
                    ),
                  ).animate().fadeIn(duration: 500.ms, delay: 1200.ms),
                  const SizedBox(height: 24),
                  Text(
                    'v${AppConstants.appVersion}',
                    style: GoogleFonts.inter(
                      fontSize: 12,
                      color: AppColors.textTertiary.withValues(alpha: 0.5),
                    ),
                  ).animate().fadeIn(duration: 400.ms, delay: 1500.ms),
                  const Spacer(),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}
