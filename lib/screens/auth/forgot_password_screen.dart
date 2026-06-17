import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:flutter_animate/flutter_animate.dart';

import 'package:ai_quiz_master/core/theme/app_colors.dart';
import 'package:ai_quiz_master/core/utils/extensions.dart';
import 'package:ai_quiz_master/core/utils/validators.dart';
import 'package:ai_quiz_master/providers/auth/auth_provider.dart';

class ForgotPasswordScreen extends ConsumerStatefulWidget {
  const ForgotPasswordScreen({super.key});

  @override
  ConsumerState<ForgotPasswordScreen> createState() =>
      _ForgotPasswordScreenState();
}

class _ForgotPasswordScreenState extends ConsumerState<ForgotPasswordScreen> {
  final _formKey = GlobalKey<FormState>();
  final _emailController = TextEditingController();
  bool _isLoading = false;
  bool _isSuccess = false;

  @override
  void dispose() {
    _emailController.dispose();
    super.dispose();
  }

  Future<void> _onSendResetLink() async {
    if (!_formKey.currentState!.validate()) return;
    setState(() => _isLoading = true);
    try {
      await ref.read(authProvider.notifier).sendPasswordResetEmail(
            email: _emailController.text.trim(),
          );
      if (!mounted) return;
      setState(() => _isSuccess = true);
    } catch (e) {
      if (!mounted) return;
      context.showSnackBar(
        e.toString(),
        color: AppColors.error,
      );
    } finally {
      if (mounted) setState(() => _isLoading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final size = MediaQuery.sizeOf(context);
    final bottomInset = MediaQuery.viewInsetsOf(context).bottom;

    return Scaffold(
      appBar: AppBar(
        leading: IconButton(
          icon: const Icon(Icons.arrow_back_rounded),
          onPressed: () => GoRouter.of(context).pop(),
        ),
      ),
      body: SafeArea(
        child: SingleChildScrollView(
          padding: EdgeInsets.only(
            left: 24,
            right: 24,
            top: 16,
            bottom: bottomInset > 0 ? bottomInset + 24 : 24,
          ),
          child: Form(
            key: _formKey,
            child: _isSuccess ? _buildSuccessView() : _buildFormView(size),
          ),
        ),
      ),
    );
  }

  Widget _buildFormView(Size size) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        _buildHeader().animate().fadeIn(duration: 500.ms).slideY(
              begin: -0.2,
              end: 0,
              duration: 500.ms,
            ),
        SizedBox(height: size.height * 0.05),
        _buildDescription().animate().fadeIn(
              duration: 400.ms,
              delay: 200.ms,
            ),
        const SizedBox(height: 24),
        _buildEmailField().animate().fadeIn(
              duration: 400.ms,
              delay: 300.ms,
            ).slideX(begin: 0.1, end: 0, duration: 400.ms, delay: 300.ms),
        const SizedBox(height: 32),
        _buildSendButton().animate().fadeIn(
              duration: 400.ms,
              delay: 400.ms,
            ).slideY(begin: 0.2, end: 0, duration: 400.ms, delay: 400.ms),
        const SizedBox(height: 24),
        _buildBackToLogin().animate().fadeIn(
              duration: 400.ms,
              delay: 500.ms,
            ),
      ],
    );
  }

  Widget _buildHeader() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Container(
          width: 56,
          height: 56,
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(16),
            color: AppColors.warning.withValues(alpha: 0.1),
          ),
          child: const Icon(
            Icons.lock_reset_rounded,
            color: AppColors.warning,
            size: 28,
          ),
        ),
        const SizedBox(height: 24),
        Text(
          'Forgot Password?',
          style: GoogleFonts.poppins(
            fontSize: 26,
            fontWeight: FontWeight.w700,
            color: AppColors.textPrimary,
            letterSpacing: -0.3,
          ),
        ),
      ],
    );
  }

  Widget _buildDescription() {
    return Text(
      "Don't worry! Enter your email address and we'll send you a link to reset your password.",
      style: GoogleFonts.inter(
        fontSize: 15,
        height: 1.5,
        color: AppColors.textSecondary,
      ),
    );
  }

  Widget _buildEmailField() {
    return TextFormField(
      controller: _emailController,
      keyboardType: TextInputType.emailAddress,
      textInputAction: TextInputAction.done,
      onFieldSubmitted: (_) => _onSendResetLink(),
      validator: Validators.validateEmail,
      style: GoogleFonts.inter(fontSize: 15),
      decoration: const InputDecoration(
        labelText: 'Email',
        hintText: 'Enter your registered email',
        prefixIcon: Icon(Icons.email_outlined),
      ),
    );
  }

  Widget _buildSendButton() {
    return SizedBox(
      width: double.infinity,
      height: 52,
      child: FilledButton(
        onPressed: _isLoading ? null : _onSendResetLink,
        style: FilledButton.styleFrom(
          backgroundColor: AppColors.primary,
          disabledBackgroundColor: AppColors.primary.withValues(alpha: 0.5),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(14),
          ),
          elevation: 2,
          shadowColor: AppColors.primary.withValues(alpha: 0.4),
        ),
        child: _isLoading
            ? const SizedBox(
                width: 22,
                height: 22,
                child: CircularProgressIndicator(
                  strokeWidth: 2.5,
                  color: Colors.white,
                ),
              )
            : Text(
                'Send Reset Link',
                style: GoogleFonts.inter(
                  fontSize: 16,
                  fontWeight: FontWeight.w600,
                ),
              ),
      ),
    );
  }

  Widget _buildBackToLogin() {
    return Center(
      child: TextButton(
        onPressed: () => GoRouter.of(context).pop(),
        style: TextButton.styleFrom(
          foregroundColor: AppColors.primary,
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            const Icon(Icons.arrow_back_rounded, size: 18),
            const SizedBox(width: 6),
            Text(
              'Back to Login',
              style: GoogleFonts.inter(
                fontSize: 14,
                fontWeight: FontWeight.w500,
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildSuccessView() {
    return Center(
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 24),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            const Spacer(flex: 3),
            Container(
              width: 140,
              height: 140,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                color: AppColors.successContainer,
                boxShadow: [
                  BoxShadow(
                    color: AppColors.success.withValues(alpha: 0.2),
                    blurRadius: 40,
                    spreadRadius: 8,
                  ),
                ],
              ),
              child: const Icon(
                Icons.check_circle_rounded,
                size: 72,
                color: AppColors.success,
              ),
            ).animate().scale(
                  duration: 600.ms,
                  begin: const Offset(0, 0),
                  curve: Curves.elasticOut,
                ),
            const SizedBox(height: 40),
            Text(
              'Email Sent!',
              textAlign: TextAlign.center,
              style: GoogleFonts.poppins(
                fontSize: 26,
                fontWeight: FontWeight.w700,
                color: AppColors.textPrimary,
              ),
            ).animate().fadeIn(duration: 400.ms, delay: 300.ms).slideY(
                  begin: 0.3,
                  end: 0,
                  duration: 400.ms,
                  delay: 300.ms,
                ),
            const SizedBox(height: 16),
            Text(
              'We\'ve sent a password reset link to\n${_emailController.text.trim()}',
              textAlign: TextAlign.center,
              style: GoogleFonts.inter(
                fontSize: 15,
                height: 1.6,
                color: AppColors.textSecondary,
              ),
            ).animate().fadeIn(duration: 400.ms, delay: 500.ms).slideY(
                  begin: 0.3,
                  end: 0,
                  duration: 400.ms,
                  delay: 500.ms,
                ),
            const SizedBox(height: 40),
            SizedBox(
              width: double.infinity,
              height: 52,
              child: OutlinedButton(
                onPressed: () => GoRouter.of(context).pop(),
                style: OutlinedButton.styleFrom(
                  foregroundColor: AppColors.primary,
                  side: const BorderSide(color: AppColors.primary),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(14),
                  ),
                ),
                child: Text(
                  'Back to Login',
                  style: GoogleFonts.inter(
                    fontSize: 16,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ),
            ).animate().fadeIn(duration: 400.ms, delay: 700.ms).slideY(
                  begin: 0.3,
                  end: 0,
                  duration: 400.ms,
                  delay: 700.ms,
                ),
            const Spacer(flex: 2),
          ],
        ),
      ),
    );
  }
}
