import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:package_info_plus/package_info_plus.dart';
import 'package:url_launcher/url_launcher.dart';

import '../../core/theme/app_colors.dart';
import '../../core/router/app_router.dart';
import '../../providers/providers.dart';

class SettingsScreen extends ConsumerStatefulWidget {
  const SettingsScreen({super.key});

  @override
  ConsumerState<SettingsScreen> createState() => _SettingsScreenState();
}

class _SettingsScreenState extends ConsumerState<SettingsScreen> {
  bool _darkMode = false;
  bool _notificationsEnabled = true;
  bool _quizReminders = true;
  bool _dailyStreak = true;
  bool _showOnLeaderboard = true;
  bool _showProfileToOthers = true;
  String _language = 'en';
  String _appVersion = '';

  @override
  void initState() {
    super.initState();
    _loadSettings();
    _loadAppVersion();
  }

  Future<void> _loadSettings() async {
    final settingsRepo = ref.read(settingsRepositoryProvider);
    final darkMode = await settingsRepo.getThemeMode();
    final notifications = await settingsRepo.getNotificationsEnabled();
    final lang = await settingsRepo.getLanguage();
    if (mounted) {
      setState(() {
        _darkMode = darkMode;
        _notificationsEnabled = notifications;
        _language = lang;
      });
    }
  }

  Future<void> _loadAppVersion() async {
    try {
      final info = await PackageInfo.fromPlatform();
      if (mounted) setState(() => _appVersion = '${info.version}+${info.buildNumber}');
    } catch (_) {
      if (mounted) setState(() => _appVersion = '1.0.0');
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        title: Text(
          'Settings',
          style: GoogleFonts.poppins(
            fontSize: 18,
            fontWeight: FontWeight.w600,
            color: AppColors.textPrimary,
          ),
        ),
        centerTitle: true,
      ),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(16, 8, 16, 80),
        children: [
          _buildSectionHeader('Appearance'),
          _buildSettingTile(
            icon: Icons.dark_mode_outlined,
            title: 'Dark Mode',
            subtitle: 'Switch to dark theme',
            trailing: Switch.adaptive(
              value: _darkMode,
              activeColor: AppColors.primary,
              onChanged: (value) async {
                setState(() => _darkMode = value);
                await ref.read(settingsRepositoryProvider).setThemeMode(value);
                ref.read(darkModeProvider.notifier).state = value;
              },
            ),
          ),
          const SizedBox(height: 24),
          _buildSectionHeader('Notifications'),
          _buildSettingTile(
            icon: Icons.notifications_outlined,
            title: 'Enable Notifications',
            subtitle: 'Receive push notifications',
            trailing: Switch.adaptive(
              value: _notificationsEnabled,
              activeColor: AppColors.primary,
              onChanged: (value) async {
                setState(() => _notificationsEnabled = value);
                await ref.read(settingsRepositoryProvider).setNotificationsEnabled(value);
              },
            ),
          ),
          _buildSettingTile(
            icon: Icons.repeat_outlined,
            title: 'Quiz Reminders',
            subtitle: 'Get reminded to take quizzes',
            trailing: Switch.adaptive(
              value: _quizReminders,
              activeColor: AppColors.primary,
              onChanged: (value) => setState(() => _quizReminders = value),
            ),
          ),
          _buildSettingTile(
            icon: Icons.local_fire_department_outlined,
            title: 'Daily Streak Reminder',
            subtitle: 'Don\'t break your streak',
            trailing: Switch.adaptive(
              value: _dailyStreak,
              activeColor: AppColors.primary,
              onChanged: (value) => setState(() => _dailyStreak = value),
            ),
          ),
          const SizedBox(height: 24),
          _buildSectionHeader('Language'),
          _buildSettingTile(
            icon: Icons.language_outlined,
            title: 'App Language',
            subtitle: _getLanguageName(_language),
            trailing: Container(
              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
              decoration: BoxDecoration(
                color: AppColors.surfaceVariant,
                borderRadius: BorderRadius.circular(8),
              ),
              child: DropdownButtonHideUnderline(
                child: DropdownButton<String>(
                  value: _language,
                  icon: const Icon(Icons.expand_more, size: 18),
                  style: GoogleFonts.inter(fontSize: 13, color: AppColors.textPrimary),
                  items: [
                    _buildLanguageItem('en', 'English'),
                    _buildLanguageItem('es', 'Spanish'),
                    _buildLanguageItem('fr', 'French'),
                    _buildLanguageItem('de', 'German'),
                    _buildLanguageItem('it', 'Italian'),
                    _buildLanguageItem('pt', 'Portuguese'),
                    _buildLanguageItem('hi', 'Hindi'),
                    _buildLanguageItem('zh', 'Chinese'),
                    _buildLanguageItem('ja', 'Japanese'),
                    _buildLanguageItem('ar', 'Arabic'),
                  ],
                  onChanged: (value) async {
                    if (value != null) {
                      setState(() => _language = value);
                      await ref.read(settingsRepositoryProvider).setLanguage(value);
                    }
                  },
                ),
              ),
            ),
          ),
          const SizedBox(height: 24),
          _buildSectionHeader('Privacy'),
          _buildSettingTile(
            icon: Icons.leaderboard_outlined,
            title: 'Show on Leaderboard',
            subtitle: 'Your scores appear on public leaderboard',
            trailing: Switch.adaptive(
              value: _showOnLeaderboard,
              activeColor: AppColors.primary,
              onChanged: (value) {
                setState(() => _showOnLeaderboard = value);
                _updatePrivacySettings();
              },
            ),
          ),
          _buildSettingTile(
            icon: Icons.visibility_outlined,
            title: 'Show Profile to Others',
            subtitle: 'Your profile is visible to other users',
            trailing: Switch.adaptive(
              value: _showProfileToOthers,
              activeColor: AppColors.primary,
              onChanged: (value) {
                setState(() => _showProfileToOthers = value);
                _updatePrivacySettings();
              },
            ),
          ),
          const SizedBox(height: 24),
          _buildSectionHeader('Account'),
          _buildSettingTile(
            icon: Icons.lock_outline,
            title: 'Change Password',
            subtitle: 'Update your account password',
            onTap: () => _showChangePasswordDialog(),
          ),
          _buildSettingTile(
            icon: Icons.delete_forever_outlined,
            title: 'Delete Account',
            subtitle: 'Permanently remove your account and data',
            titleColor: AppColors.error,
            onTap: () => _showDeleteAccountDialog(),
          ),
          const SizedBox(height: 24),
          _buildSectionHeader('About'),
          _buildSettingTile(
            icon: Icons.info_outline,
            title: 'App Version',
            subtitle: _appVersion,
          ),
          _buildSettingTile(
            icon: Icons.star_outline,
            title: 'Rate the App',
            subtitle: 'Leave a review on the store',
            onTap: () async {
              final uri = Uri.parse('https://play.google.com/store/apps/details?id=com.example.app');
              if (await canLaunchUrl(uri)) {
                await launchUrl(uri);
              }
            },
          ),
          _buildSettingTile(
            icon: Icons.share_outlined,
            title: 'Share App',
            subtitle: 'Tell your friends about this app',
            onTap: () {},
          ),
          _buildSettingTile(
            icon: Icons.privacy_tip_outlined,
            title: 'Privacy Policy',
            subtitle: 'Read our privacy policy',
            onTap: () async {
              final uri = Uri.parse('https://example.com/privacy');
              if (await canLaunchUrl(uri)) {
                await launchUrl(uri);
              }
            },
          ),
          _buildSettingTile(
            icon: Icons.description_outlined,
            title: 'Terms of Service',
            subtitle: 'Read our terms of service',
            onTap: () async {
              final uri = Uri.parse('https://example.com/terms');
              if (await canLaunchUrl(uri)) {
                await launchUrl(uri);
              }
            },
          ),
          const SizedBox(height: 32),
          SizedBox(
            width: double.infinity,
            child: OutlinedButton.icon(
              onPressed: () => _showSignOutDialog(),
              icon: const Icon(Icons.logout),
              label: Text(
                'Sign Out',
                style: GoogleFonts.inter(
                  fontSize: 16,
                  fontWeight: FontWeight.w600,
                  color: AppColors.error,
                ),
              ),
              style: OutlinedButton.styleFrom(
                foregroundColor: AppColors.error,
                side: const BorderSide(color: AppColors.error),
                padding: const EdgeInsets.symmetric(vertical: 14),
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
              ),
            ),
          ),
          const SizedBox(height: 16),
        ],
      ),
    );
  }

  Widget _buildSectionHeader(String title) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 8),
      child: Text(
        title,
        style: GoogleFonts.poppins(
          fontSize: 14,
          fontWeight: FontWeight.w600,
          color: AppColors.primary,
        ),
      ),
    );
  }

  Widget _buildSettingTile({
    required IconData icon,
    required String title,
    String? subtitle,
    Widget? trailing,
    Color? titleColor,
    VoidCallback? onTap,
  }) {
    return Container(
      margin: const EdgeInsets.only(bottom: 4),
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(12),
      ),
      child: ListTile(
        leading: Container(
          padding: const EdgeInsets.all(8),
          decoration: BoxDecoration(
            color: AppColors.primaryContainer.withValues(alpha: 0.3),
            borderRadius: BorderRadius.circular(10),
          ),
          child: Icon(icon, color: AppColors.primary, size: 20),
        ),
        title: Text(
          title,
          style: GoogleFonts.inter(
            fontSize: 14,
            fontWeight: FontWeight.w500,
            color: titleColor ?? AppColors.textPrimary,
          ),
        ),
        subtitle: subtitle != null
            ? Text(
                subtitle,
                style: GoogleFonts.inter(
                  fontSize: 12,
                  color: AppColors.textTertiary,
                ),
              )
            : null,
        trailing: trailing ?? Icon(Icons.chevron_right, color: AppColors.textTertiary, size: 20),
        onTap: onTap,
        contentPadding: const EdgeInsets.symmetric(horizontal: 12, vertical: 2),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      ),
    );
  }

  DropdownMenuItem<String> _buildLanguageItem(String code, String name) {
    return DropdownMenuItem(
      value: code,
      child: Text(name, style: GoogleFonts.inter(fontSize: 13)),
    );
  }

  String _getLanguageName(String code) {
    const languages = {
      'en': 'English', 'es': 'Spanish', 'fr': 'French',
      'de': 'German', 'it': 'Italian', 'pt': 'Portuguese',
      'hi': 'Hindi', 'zh': 'Chinese', 'ja': 'Japanese', 'ar': 'Arabic',
    };
    return languages[code] ?? 'English';
  }

  Future<void> _updatePrivacySettings() async {
    final userId = ref.read(currentUserIdProvider);
    if (userId == null) return;
    await ref.read(settingsRepositoryProvider).updatePrivacySettings(
      userId: userId,
      settings: {
        'showOnLeaderboard': _showOnLeaderboard,
        'showProfilePublic': _showProfileToOthers,
      },
    );
  }

  void _showChangePasswordDialog() {
    final currentCtrl = TextEditingController();
    final newCtrl = TextEditingController();
    final confirmCtrl = TextEditingController();

    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        title: Text('Change Password', style: GoogleFonts.poppins(fontWeight: FontWeight.w600)),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            TextField(
              controller: currentCtrl,
              obscureText: true,
              decoration: const InputDecoration(labelText: 'Current Password', prefixIcon: Icon(Icons.lock_outline)),
            ),
            const SizedBox(height: 12),
            TextField(
              controller: newCtrl,
              obscureText: true,
              decoration: const InputDecoration(labelText: 'New Password', prefixIcon: Icon(Icons.lock)),
            ),
            const SizedBox(height: 12),
            TextField(
              controller: confirmCtrl,
              obscureText: true,
              decoration: const InputDecoration(labelText: 'Confirm Password', prefixIcon: Icon(Icons.lock)),
            ),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(ctx).pop(),
            child: Text('Cancel', style: GoogleFonts.inter(color: AppColors.textSecondary)),
          ),
          TextButton(
            onPressed: () => Navigator.of(ctx).pop(),
            child: Text('Change', style: GoogleFonts.inter(color: AppColors.primary)),
          ),
        ],
      ),
    );
  }

  void _showDeleteAccountDialog() {
    final confirmed = false;
    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        title: Text('Delete Account', style: GoogleFonts.poppins(fontWeight: FontWeight.w600)),
        content: Text(
          'Are you sure you want to delete your account? This action cannot be undone. All your data, including quiz history and progress, will be permanently removed.',
          style: GoogleFonts.inter(fontSize: 14, color: AppColors.textSecondary, height: 1.5),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(ctx).pop(),
            child: Text('Cancel', style: GoogleFonts.inter(color: AppColors.textSecondary)),
          ),
          TextButton(
            onPressed: () async {
              Navigator.of(ctx).pop();
              final authRepo = ref.read(authRepositoryProvider);
              final result = await authRepo.deleteAccount();
              result.fold(
                (failure) => ScaffoldMessenger.of(context).showSnackBar(
                  SnackBar(content: Text(failure.message), backgroundColor: AppColors.error),
                ),
                (_) {
                  ScaffoldMessenger.of(context).showSnackBar(
                    const SnackBar(content: Text('Account deleted successfully')),
                  );
                  context.go(AppRouter.login);
                },
              );
            },
            child: Text('Delete', style: GoogleFonts.inter(color: AppColors.error)),
          ),
        ],
      ),
    );
  }

  void _showSignOutDialog() {
    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        title: Text('Sign Out', style: GoogleFonts.poppins(fontWeight: FontWeight.w600)),
        content: Text('Are you sure you want to sign out?', style: GoogleFonts.inter(fontSize: 14, color: AppColors.textSecondary)),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(ctx).pop(),
            child: Text('Cancel', style: GoogleFonts.inter(color: AppColors.textSecondary)),
          ),
          TextButton(
            onPressed: () async {
              Navigator.of(ctx).pop();
              final authRepo = ref.read(authRepositoryProvider);
              final result = await authRepo.signOut();
              result.fold(
                (failure) => ScaffoldMessenger.of(context).showSnackBar(
                  SnackBar(content: Text(failure.message), backgroundColor: AppColors.error),
                ),
                (_) => context.go(AppRouter.login),
              );
            },
            child: Text('Sign Out', style: GoogleFonts.inter(color: AppColors.error)),
          ),
        ],
      ),
    );
  }
}
