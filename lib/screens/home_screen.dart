import 'package:flutter/material.dart';
import '../constants/app_colors.dart';
import '../constants/app_images.dart';
import '../models/outfit.dart';
import '../services/wardrobe_service.dart';
import '../utils/app_routes.dart';
import 'main_navigation_screen.dart';

import 'features/mood_journey_screen.dart';
import 'features/outfit_memory_screen.dart';
import 'features/closet_health_screen.dart';
import 'features/fashion_dna_screen.dart';
import 'features/outfit_lifespan_screen.dart';
import 'features/laundry_assistant_screen.dart';
import 'features/outfit_risk_screen.dart';
import 'features/emergency_style_screen.dart';
import 'features/family_closet_screen.dart';
import 'features/style_evolution_screen.dart';
import 'features/confidence_booster_screen.dart';
import 'features/packing_optimizer_screen.dart';
import 'features/outfit_rescue_screen.dart';
import 'features/time_capsule_screen.dart';
import 'features/style_twin_screen.dart';

/// Page 6 – Home Dashboard with greeting, today's outfit hero card, and quick actions.
class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  final List<Map<String, dynamic>> _innovativeFeatures = [
    {'title': 'AI Mood Journey', 'icon': Icons.mood_rounded, 'color': AppColors.primaryPurple, 'screen': const MoodJourneyScreen()},
    {'title': 'Outfit Memory', 'icon': Icons.photo_album_rounded, 'color': AppColors.accentPink, 'screen': const OutfitMemoryScreen()},
    {'title': 'Closet Health', 'icon': Icons.monitor_heart_rounded, 'color': const Color(0xFFF59E0B), 'screen': const ClosetHealthScreen()},
    {'title': 'Fashion DNA', 'icon': Icons.fingerprint_rounded, 'color': const Color(0xFF10B981), 'screen': const FashionDnaScreen()},
    {'title': 'Outfit Lifespan', 'icon': Icons.battery_charging_full_rounded, 'color': const Color(0xFF0EA5E9), 'screen': const OutfitLifespanScreen()},
    {'title': 'Smart Laundry', 'icon': Icons.local_laundry_service_rounded, 'color': AppColors.primaryPurple, 'screen': const LaundryAssistantScreen()},
    {'title': 'Risk Detector', 'icon': Icons.radar_rounded, 'color': AppColors.logoutRed, 'screen': const OutfitRiskScreen()},
    {'title': 'Emergency Style', 'icon': Icons.warning_amber_rounded, 'color': const Color(0xFFF97316), 'screen': const EmergencyStyleScreen()},
    {'title': 'Family Closet', 'icon': Icons.family_restroom_rounded, 'color': const Color(0xFF6366F1), 'screen': const FamilyClosetScreen()},
    {'title': 'Style Evolution', 'icon': Icons.timeline_rounded, 'color': AppColors.accentPink, 'screen': const StyleEvolutionScreen()},
    {'title': 'Confidence Boost', 'icon': Icons.star_rounded, 'color': const Color(0xFFF59E0B), 'screen': const ConfidenceBoosterScreen()},
    {'title': 'Packing Optimizer', 'icon': Icons.flight_takeoff_rounded, 'color': const Color(0xFF10B981), 'screen': const PackingOptimizerScreen()},
    {'title': 'Outfit Rescue', 'icon': Icons.build_circle_rounded, 'color': const Color(0xFF64748B), 'screen': const OutfitRescueScreen()},
    {'title': 'Time Capsule', 'icon': Icons.history_edu_rounded, 'color': AppColors.primaryPurple, 'screen': const TimeCapsuleScreen()},
    {'title': 'Style Twin', 'icon': Icons.people_alt_rounded, 'color': AppColors.accentPink, 'screen': const StyleTwinScreen()},
  ];

  void _navigateToTab(BuildContext context, int index) {
    final navState = context.findAncestorStateOfType<MainNavigationScreenState>();
    if (navState != null) {
      navState.switchTab(index);
    } else {
      Navigator.pushReplacementNamed(context, AppRoutes.mainNav, arguments: index);
    }
  }

  @override
  Widget build(BuildContext context) {
    final defaultOutfit = Outfit.todaysOutfit;

    return Scaffold(
      backgroundColor: AppColors.background,
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.symmetric(horizontal: 22),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const SizedBox(height: 22),

              // ── Header Row ──
              Row(
                children: [
                  GestureDetector(
                    behavior: HitTestBehavior.opaque,
                    onTap: () => _navigateToTab(context, 4),
                    child: Container(
                      width: 48,
                      height: 48,
                      decoration: BoxDecoration(
                        shape: BoxShape.circle,
                        border: Border.all(
                            color: AppColors.primaryPurple, width: 2),
                        boxShadow: [
                          BoxShadow(
                            color:
                                AppColors.primaryPurple.withValues(alpha: 0.2),
                            blurRadius: 12,
                          ),
                        ],
                      ),
                      child: ClipOval(
                        child: Image.asset(
                          AppImages.userAvatar,
                          fit: BoxFit.cover,
                          errorBuilder: (context, error, stackTrace) =>
                              const CircleAvatar(
                            backgroundColor: AppColors.primaryPurpleBg,
                            child: Icon(Icons.person_rounded,
                                color: AppColors.primaryPurple),
                          ),
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(width: 12),
                  const Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          'Good Morning,',
                          style: TextStyle(
                            fontSize: 13,
                            color: AppColors.textSecondary,
                          ),
                        ),
                        Text(
                          'Hareem ✨',
                          style: TextStyle(
                            fontSize: 18,
                            fontWeight: FontWeight.w700,
                            color: AppColors.textPrimary,
                          ),
                        ),
                      ],
                    ),
                  ),
                  // Weather capsule
                  Container(
                    padding: const EdgeInsets.symmetric(
                        horizontal: 14, vertical: 8),
                    decoration: BoxDecoration(
                      color: Colors.white,
                      borderRadius: BorderRadius.circular(30),
                      boxShadow: [
                        BoxShadow(
                          color: Colors.black.withValues(alpha: 0.06),
                          blurRadius: 10,
                        ),
                      ],
                    ),
                    child: const Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Text('☀️', style: TextStyle(fontSize: 16)),
                        SizedBox(width: 6),
                        Text(
                          '32°C',
                          style: TextStyle(
                            fontSize: 13,
                            fontWeight: FontWeight.w600,
                            color: AppColors.textPrimary,
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),

              const SizedBox(height: 28),

              // ── Today's AI Outfit section label ──
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  const Text(
                    "TODAY'S AI OUTFIT",
                    style: TextStyle(
                      fontSize: 12,
                      fontWeight: FontWeight.w700,
                      color: AppColors.textMuted,
                      letterSpacing: 1.5,
                    ),
                  ),
                  Container(
                    padding: const EdgeInsets.symmetric(
                        horizontal: 12, vertical: 4),
                    decoration: BoxDecoration(
                      color: AppColors.matchGreenBg,
                      borderRadius: BorderRadius.circular(30),
                    ),
                    child: const Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Icon(Icons.star_rounded,
                            color: AppColors.matchGreen, size: 14),
                        SizedBox(width: 4),
                        Text(
                          '98% Match',
                          style: TextStyle(
                            color: AppColors.matchGreen,
                            fontSize: 12,
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),

              const SizedBox(height: 14),

              // ── Hero Card ──
              ListenableBuilder(
                listenable: WardrobeService.instance,
                builder: (context, _) {
                  final universityOutfit = WardrobeService.instance.generateOutfit(
                    occasion: 'University',
                    mood: 'Casual',
                    weather: 'Sunny',
                  );

                  final displayItems = universityOutfit.isNotEmpty
                      ? universityOutfit.map((e) => e.name).toList()
                      : defaultOutfit.items;

                  return GestureDetector(
                    behavior: HitTestBehavior.opaque,
                    onTap: () => _navigateToTab(context, 2), // Open AI Stylist tab
                    child: Container(
                      height: 280,
                      width: double.infinity,
                      decoration: BoxDecoration(
                        borderRadius: BorderRadius.circular(24),
                        boxShadow: [
                          BoxShadow(
                            color: Colors.black.withValues(alpha: 0.15),
                            blurRadius: 24,
                            offset: const Offset(0, 10),
                          ),
                        ],
                      ),
                      child: ClipRRect(
                        borderRadius: BorderRadius.circular(24),
                        child: Stack(
                          fit: StackFit.expand,
                          children: [
                            Image.asset(
                              AppImages.todayOutfit,
                              fit: BoxFit.cover,
                              errorBuilder: (context, error, stackTrace) => Container(
                                decoration: const BoxDecoration(
                                  gradient: AppColors.purpleGradient,
                                ),
                                child: const Center(
                                  child: Icon(Icons.checkroom_rounded,
                                      color: Colors.white, size: 60),
                                ),
                              ),
                            ),
                            const DecoratedBox(
                              decoration: BoxDecoration(
                                gradient: AppColors.heroCardOverlay,
                              ),
                            ),
                            Positioned(
                              bottom: 20,
                              left: 20,
                              right: 20,
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(
                                    defaultOutfit.tag,
                                    style: const TextStyle(
                                      fontSize: 11,
                                      fontWeight: FontWeight.w700,
                                      color: Colors.white70,
                                      letterSpacing: 1.5,
                                    ),
                                  ),
                                  const SizedBox(height: 6),
                                  const Text(
                                    'Casual Chic',
                                    style: TextStyle(
                                      fontSize: 24,
                                      fontWeight: FontWeight.w800,
                                      color: Colors.white,
                                    ),
                                  ),
                                  const SizedBox(height: 12),
                                  Wrap(
                                    spacing: 8,
                                    runSpacing: 6,
                                    children: displayItems
                                        .map((item) => _itemChip(item))
                                        .toList(),
                                  ),
                                ],
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                  );
                },
              ),

              const SizedBox(height: 32),
              
              _buildDiscoverFeaturesSection(),
              
              const SizedBox(height: 32),

              // ── Quick Actions ──
              const Text(
                'QUICK ACTIONS',
                style: TextStyle(
                  fontSize: 12,
                  fontWeight: FontWeight.w700,
                  color: AppColors.textMuted,
                  letterSpacing: 1.5,
                ),
              ),
              const SizedBox(height: 16),

              GridView.count(
                shrinkWrap: true,
                physics: const NeverScrollableScrollPhysics(),
                crossAxisCount: 2,
                mainAxisSpacing: 14,
                crossAxisSpacing: 14,
                childAspectRatio: 1.5,
                children: [
                  _quickAction(
                    context,
                    icon: Icons.grid_view_rounded,
                    label: 'Wardrobe',
                    bg: AppColors.iconBlueBg,
                    iconColor: AppColors.primaryPurple,
                    navIndex: 1,
                  ),
                  _quickAction(
                    context,
                    icon: Icons.calendar_month_rounded,
                    label: 'Planner',
                    bg: AppColors.iconPinkBg,
                    iconColor: AppColors.accentPink,
                    navIndex: 3,
                  ),
                  _quickAction(
                    context,
                    icon: Icons.auto_awesome_rounded,
                    label: 'AI Stylist',
                    bg: AppColors.iconYellowBg,
                    iconColor: const Color(0xFFF59E0B),
                    navIndex: 2,
                  ),
                  _quickAction(
                    context,
                    icon: Icons.person_rounded,
                    label: 'Profile',
                    bg: AppColors.iconTealBg,
                    iconColor: const Color(0xFF0D9488),
                    navIndex: 4,
                  ),
                ],
              ),

              const SizedBox(height: 30),
            ],
          ),
        ),
      ),
    );
  }

  Widget _itemChip(String text) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 5),
      decoration: BoxDecoration(
        color: Colors.white.withValues(alpha: 0.2),
        borderRadius: BorderRadius.circular(30),
        border: Border.all(
            color: Colors.white.withValues(alpha: 0.35), width: 1),
      ),
      child: Text(
        text,
        style: const TextStyle(
          color: Colors.white,
          fontSize: 12,
          fontWeight: FontWeight.w500,
        ),
      ),
    );
  }

  Widget _quickAction(
    BuildContext context, {
    required IconData icon,
    required String label,
    required Color bg,
    required Color iconColor,
    required int navIndex,
  }) {
    return GestureDetector(
      behavior: HitTestBehavior.opaque,
      onTap: () => _navigateToTab(context, navIndex),
      child: Container(
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(20),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withValues(alpha: 0.05),
              blurRadius: 12,
              offset: const Offset(0, 4),
            ),
          ],
        ),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Container(
              width: 48,
              height: 48,
              decoration: BoxDecoration(
                color: bg,
                borderRadius: BorderRadius.circular(14),
              ),
              child: Icon(icon, color: iconColor, size: 24),
            ),
            const SizedBox(height: 10),
            Text(
              label,
              style: const TextStyle(
                fontSize: 13,
                fontWeight: FontWeight.w600,
                color: AppColors.textPrimary,
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildDiscoverFeaturesSection() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Text(
          'DISCOVER INNOVATIVE FEATURES',
          style: TextStyle(
            fontSize: 12,
            fontWeight: FontWeight.w700,
            color: AppColors.textMuted,
            letterSpacing: 1.5,
          ),
        ),
        const SizedBox(height: 16),
        SizedBox(
          height: 130,
          child: ListView.separated(
            clipBehavior: Clip.none,
            scrollDirection: Axis.horizontal,
            itemCount: _innovativeFeatures.length,
            separatorBuilder: (_, __) => const SizedBox(width: 14),
            itemBuilder: (context, index) {
              final feature = _innovativeFeatures[index];
              final color = feature['color'] as Color;
              return GestureDetector(
                onTap: () {
                  Navigator.push(context, MaterialPageRoute(builder: (context) => feature['screen'] as Widget));
                },
                child: Container(
                  width: 110,
                  padding: const EdgeInsets.all(12),
                  decoration: BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.circular(20),
                    boxShadow: [
                      BoxShadow(
                        color: color.withValues(alpha: 0.1),
                        blurRadius: 10,
                        offset: const Offset(0, 4),
                      )
                    ],
                    border: Border.all(
                      color: color.withValues(alpha: 0.2),
                      width: 1,
                    ),
                  ),
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Container(
                        width: 44, height: 44,
                        decoration: BoxDecoration(color: color.withValues(alpha: 0.1), borderRadius: BorderRadius.circular(12)),
                        child: Icon(feature['icon'] as IconData, color: color, size: 24),
                      ),
                      const SizedBox(height: 10),
                      Text(
                        feature['title'] as String,
                        textAlign: TextAlign.center,
                        maxLines: 2,
                        style: const TextStyle(
                          fontSize: 12,
                          fontWeight: FontWeight.w700,
                          color: AppColors.textPrimary,
                          height: 1.2,
                        ),
                      ),
                    ],
                  ),
                ),
              );
            },
          ),
        ),
      ],
    );
  }
}
