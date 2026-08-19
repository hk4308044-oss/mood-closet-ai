import 'package:flutter/material.dart';

/// App-wide color palette extracted precisely from PDF design screenshots.
class AppColors {
  // Primary Gradient & Brand Colors
  static const Color primaryPurple = Color(0xFF7C3AED);
  static const Color primaryPurpleDark = Color(0xFF6D28D9);
  static const Color primaryPurpleLight = Color(0xFFA78BFA);
  static const Color primaryPurpleBg = Color(0xFFF3E8FF);
  
  static const Color accentPink = Color(0xFFEC4899);
  static const Color accentPinkLight = Color(0xFFFCE7F3);

  // Background Colors
  static const Color background = Color(0xFFF8FAFC);
  static const Color cardBackground = Color(0xFFFFFFFF);
  static const Color surface = Color(0xFFFFFFFF);

  // Text Colors
  static const Color textPrimary = Color(0xFF1E1B4B);
  static const Color textSecondary = Color(0xFF64748B);
  static const Color textMuted = Color(0xFF94A3B8);

  // Status & Badge Colors
  static const Color matchGreen = Color(0xFF10B981);
  static const Color matchGreenBg = Color(0xFFD1FAE5);

  static const Color weatherYellow = Color(0xFFF59E0B);
  static const Color weatherBadgeBg = Color(0xFFEFF6FF);

  static const Color logoutRed = Color(0xFFEF4444);
  static const Color logoutRedBg = Color(0xFFFEE2E2);

  // Icon Soft Backgrounds (Page 6 Quick Actions)
  static const Color iconBlueBg = Color(0xFFEEF2FF);
  static const Color iconPinkBg = Color(0xFFFFF1F2);
  static const Color iconYellowBg = Color(0xFFFEF3C7);
  static const Color iconTealBg = Color(0xFFE6FFFA);

  // Border & Divider Colors
  static const Color borderLight = Color(0xFFE2E8F0);
  static const Color inputBorder = Color(0xFFCBD5E1);

  // Gradients
  static const LinearGradient splashGradient = LinearGradient(
    begin: Alignment.topCenter,
    end: Alignment.bottomCenter,
    colors: [
      Color(0xFF6B21A8),
      Color(0xFF8B5CF6),
      Color(0xFFEC4899),
    ],
  );

  static const LinearGradient purpleGradient = LinearGradient(
    begin: Alignment.centerLeft,
    end: Alignment.centerRight,
    colors: [
      Color(0xFF7C3AED),
      Color(0xFF9333EA),
    ],
  );

  static const LinearGradient heroCardOverlay = LinearGradient(
    begin: Alignment.topCenter,
    end: Alignment.bottomCenter,
    colors: [
      Colors.transparent,
      Color(0x990F172A),
      Color(0xF00F172A),
    ],
  );
}
