import 'package:flutter/material.dart';
import '../constants/app_colors.dart';
import '../constants/app_images.dart';
import '../models/user_profile.dart';
import '../services/auth_service.dart';
import '../services/settings_service.dart';
import '../utils/app_routes.dart';

/// Page 7 – Profile & Settings screen.
class ProfileScreen extends StatefulWidget {
  const ProfileScreen({super.key});

  @override
  State<ProfileScreen> createState() => _ProfileScreenState();
}

class _ProfileScreenState extends State<ProfileScreen> {
  final AuthService _authService = AuthService();
  final SettingsService _settingsService = SettingsService();

  @override
  Widget build(BuildContext context) {
    final user = UserProfile.currentUser;
    final firebaseUser = _authService.currentUser;

    return Scaffold(
      backgroundColor: Theme.of(context).scaffoldBackgroundColor,
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.symmetric(horizontal: 22),
          child: ListenableBuilder(
            listenable: _settingsService,
            builder: (context, _) {
              return Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const SizedBox(height: 22),

                  // ── Page title ──
                  Text(
                    'Profile',
                    style: TextStyle(
                      fontSize: 26,
                      fontWeight: FontWeight.w800,
                      color: Theme.of(context).colorScheme.onSurface,
                      letterSpacing: -0.4,
                    ),
                  ),

                  const SizedBox(height: 28),

                  // ── Profile Header Card ──
                  Center(
                    child: Column(
                      children: [
                        Stack(
                          children: [
                            Container(
                              width: 100,
                              height: 100,
                              decoration: BoxDecoration(
                                shape: BoxShape.circle,
                                border: Border.all(
                                    color: AppColors.primaryPurple, width: 3),
                                boxShadow: [
                                  BoxShadow(
                                    color: AppColors.primaryPurple
                                        .withValues(alpha: 0.25),
                                    blurRadius: 20,
                                    offset: const Offset(0, 6),
                                  ),
                                ],
                              ),
                              child: ClipOval(
                                child: Image.asset(
                                  AppImages.userAvatar,
                                  fit: BoxFit.cover,
                                  errorBuilder: (context, error, stackTrace) =>
                                      Container(
                                    color: AppColors.primaryPurpleBg,
                                    child: const Icon(Icons.person_rounded,
                                        color: AppColors.primaryPurple, size: 50),
                                  ),
                                ),
                              ),
                            ),
                            Positioned(
                              bottom: 0,
                              right: 0,
                              child: Container(
                                width: 30,
                                height: 30,
                                decoration: BoxDecoration(
                                  gradient: AppColors.purpleGradient,
                                  shape: BoxShape.circle,
                                  border:
                                      Border.all(color: Colors.white, width: 2),
                                  boxShadow: [
                                    BoxShadow(
                                      color: AppColors.primaryPurple
                                          .withValues(alpha: 0.4),
                                      blurRadius: 8,
                                    ),
                                  ],
                                ),
                                child: const Icon(
                                  Icons.camera_alt_rounded,
                                  color: Colors.white,
                                  size: 15,
                                ),
                              ),
                            ),
                          ],
                        ),

                        const SizedBox(height: 14),

                        Text(
                          firebaseUser?.email ?? user.name,
                          style: TextStyle(
                            fontSize: 20,
                            fontWeight: FontWeight.w800,
                            color: Theme.of(context).colorScheme.onSurface,
                          ),
                        ),
                        const SizedBox(height: 4),
                        Text(
                          firebaseUser != null ? 'Logged In User' : '${user.title} • ${user.membership}',
                          style: const TextStyle(
                            fontSize: 13,
                            color: AppColors.textSecondary,
                          ),
                        ),

                        const SizedBox(height: 14),

                        // Gold Member Badge
                        Container(
                          padding: const EdgeInsets.symmetric(
                              horizontal: 18, vertical: 7),
                          decoration: BoxDecoration(
                            gradient: const LinearGradient(
                              colors: [Color(0xFFF59E0B), Color(0xFFD97706)],
                            ),
                            borderRadius: BorderRadius.circular(30),
                            boxShadow: [
                              BoxShadow(
                                color: const Color(0xFFF59E0B).withValues(alpha: 0.35),
                                blurRadius: 12,
                                offset: const Offset(0, 4),
                              ),
                            ],
                          ),
                          child: const Row(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              Icon(Icons.workspace_premium_rounded,
                                  color: Colors.white, size: 16),
                              SizedBox(width: 6),
                              Text(
                                'Gold Member',
                                style: TextStyle(
                                  color: Colors.white,
                                  fontWeight: FontWeight.w700,
                                  fontSize: 13,
                                ),
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
                  ),

                  const SizedBox(height: 32),

                  // ── General Settings ──
                  _sectionLabel('GENERAL SETTINGS'),
                  const SizedBox(height: 12),
                  _settingsCard(context, [
                    _settingsTile(
                      context: context,
                      icon: Icons.dark_mode_rounded,
                      iconColor: const Color(0xFF6366F1),
                      iconBg: const Color(0xFFEEF2FF),
                      title: 'Dark Mode',
                      trailing: Switch(
                        value: _settingsService.isDarkMode,
                        onChanged: (v) => _settingsService.toggleDarkMode(v),
                        activeThumbColor: Colors.white,
                        activeTrackColor: AppColors.primaryPurple,
                      ),
                    ),
                    _divider(),
                    _settingsTile(
                      context: context,
                      icon: Icons.language_rounded,
                      iconColor: const Color(0xFF0EA5E9),
                      iconBg: const Color(0xFFE0F2FE),
                      title: 'Language',
                      trailing: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Text(
                            _settingsService.language,
                            style: const TextStyle(
                              color: AppColors.textSecondary,
                              fontSize: 14,
                            ),
                          ),
                          const Icon(Icons.chevron_right_rounded,
                              color: AppColors.textMuted, size: 20),
                        ],
                      ),
                      onTap: () {},
                    ),
                    _divider(),
                    _settingsTile(
                      context: context,
                      icon: Icons.notifications_rounded,
                      iconColor: const Color(0xFFF59E0B),
                      iconBg: const Color(0xFFFEF3C7),
                      title: 'Notifications',
                      trailing: Switch(
                        value: _settingsService.notificationsEnabled,
                        onChanged: (v) => _settingsService.toggleNotifications(v),
                        activeThumbColor: Colors.white,
                        activeTrackColor: AppColors.primaryPurple,
                      ),
                    ),
                  ]),

              const SizedBox(height: 20),

              // ── Account Group ──
              _sectionLabel('ACCOUNT'),
              const SizedBox(height: 12),
              _settingsCard(context, [
                _settingsTile(
                  context: context,
                  icon: Icons.edit_outlined,
                  iconColor: AppColors.primaryPurple,
                  iconBg: AppColors.primaryPurpleBg,
                  title: 'Edit Profile',
                  trailing: const Icon(Icons.chevron_right_rounded,
                      color: AppColors.textMuted, size: 20),
                  onTap: () {},
                ),
                _divider(),
                _settingsTile(
                  context: context,
                  icon: Icons.shield_outlined,
                  iconColor: AppColors.matchGreen,
                  iconBg: AppColors.matchGreenBg,
                  title: 'Privacy & Security',
                  trailing: const Icon(Icons.chevron_right_rounded,
                      color: AppColors.textMuted, size: 20),
                  onTap: () {},
                ),
              ]),

              const SizedBox(height: 28),

              // ── Logout Button ──
              GestureDetector(
                behavior: HitTestBehavior.opaque,
                onTap: () async {
                  await _authService.signOut();
                  if (context.mounted) {
                    Navigator.pushNamedAndRemoveUntil(
                        context, AppRoutes.login, (route) => false);
                  }
                },
                child: Container(
                  width: double.infinity,
                  height: 54,
                  decoration: BoxDecoration(
                    color: AppColors.logoutRedBg,
                    borderRadius: BorderRadius.circular(16),
                    border: Border.all(
                        color: AppColors.logoutRed.withValues(alpha: 0.3)),
                  ),
                  child: const Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Icon(Icons.logout_rounded,
                          color: AppColors.logoutRed, size: 20),
                      SizedBox(width: 10),
                      Text(
                        'Logout',
                        style: TextStyle(
                          fontSize: 16,
                          fontWeight: FontWeight.w700,
                          color: AppColors.logoutRed,
                        ),
                      ),
                    ],
                  ),
                ),
              ),

              const SizedBox(height: 30),
            ],
              );
            },
          ),
        ),
      ),
    );
  }

  Widget _sectionLabel(String text) {
    return Text(
      text,
      style: const TextStyle(
        fontSize: 12,
        fontWeight: FontWeight.w700,
        color: AppColors.textMuted,
        letterSpacing: 1.5,
      ),
    );
  }

  Widget _settingsCard(BuildContext context, List<Widget> children) {
    return Container(
      decoration: BoxDecoration(
        color: Theme.of(context).cardTheme.color,
        borderRadius: BorderRadius.circular(18),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.05),
            blurRadius: 12,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Column(children: children),
    );
  }

  Widget _settingsTile({
    required BuildContext context,
    required IconData icon,
    required Color iconColor,
    required Color iconBg,
    required String title,
    required Widget trailing,
    VoidCallback? onTap,
  }) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(18),
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
        child: Row(
          children: [
            Container(
              width: 40,
              height: 40,
              decoration: BoxDecoration(
                color: iconBg,
                borderRadius: BorderRadius.circular(12),
              ),
              child: Icon(icon, color: iconColor, size: 20),
            ),
            const SizedBox(width: 14),
            Expanded(
              child: Text(
                title,
                style: TextStyle(
                  fontSize: 15,
                  fontWeight: FontWeight.w600,
                  color: Theme.of(context).colorScheme.onSurface,
                ),
              ),
            ),
            trailing,
          ],
        ),
      ),
    );
  }

  Widget _divider() {
    return const Divider(
      height: 1,
      thickness: 1,
      indent: 70,
      color: AppColors.borderLight,
    );
  }
}
