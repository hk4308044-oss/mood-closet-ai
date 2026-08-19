import 'package:flutter/material.dart';
import '../constants/app_colors.dart';
import '../models/clothing_item.dart';
import '../services/wardrobe_service.dart';
import '../widgets/add_edit_item_sheet.dart';
import '../widgets/clothing_image.dart';
import '../widgets/custom_button.dart';
import '../widgets/item_detail_sheet.dart';

/// Page 4 – AI Stylist screen with mood, occasion, weather, and dynamic outfit generation from user's wardrobe.
class AiStylistScreen extends StatefulWidget {
  const AiStylistScreen({super.key});

  @override
  State<AiStylistScreen> createState() => _AiStylistScreenState();
}

class _AiStylistScreenState extends State<AiStylistScreen>
    with SingleTickerProviderStateMixin {
  final List<String> _moods = [
    'Happy', 'Confident', 'Casual', 'Romantic', 'Formal'
  ];
  int _selectedMood = 0;

  final List<_OccasionItem> _occasions = [
    _OccasionItem(label: 'University', icon: Icons.school_rounded, color: const Color(0xFF6366F1), bg: const Color(0xFFEEF2FF)),
    _OccasionItem(label: 'Office', icon: Icons.business_center_rounded, color: const Color(0xFF0EA5E9), bg: const Color(0xFFE0F2FE)),
    _OccasionItem(label: 'Wedding', icon: Icons.diamond_rounded, color: AppColors.accentPink, bg: AppColors.accentPinkLight),
    _OccasionItem(label: 'Party', icon: Icons.celebration_rounded, color: const Color(0xFFF59E0B), bg: const Color(0xFFFEF3C7)),
    _OccasionItem(label: 'Casual', icon: Icons.checkroom_rounded, color: const Color(0xFF10B981), bg: const Color(0xFFD1FAE5)),
    _OccasionItem(label: 'Formal', icon: Icons.work_rounded, color: const Color(0xFF8B5CF6), bg: const Color(0xFFEDE9FE)),
    _OccasionItem(label: 'Romantic', icon: Icons.favorite_rounded, color: const Color(0xFFEC4899), bg: const Color(0xFFFCE7F3)),
  ];
  int _selectedOccasion = 0;

  final List<String> _weathers = [
    'Sunny, 32°C', 'Cold, 12°C', 'Rainy, 20°C', 'Pleasant, 25°C'
  ];
  int _selectedWeather = 0;

  bool _hasAttemptedGeneration = false;
  bool _isGenerating = false;
  List<ClothingItem> _generatedOutfit = [];

  late AnimationController _recommendController;
  late Animation<double> _recommendFade;

  @override
  void initState() {
    super.initState();
    _recommendController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 600),
    );
    _recommendFade = CurvedAnimation(
      parent: _recommendController,
      curve: Curves.easeOut,
    );
  }

  @override
  void dispose() {
    _recommendController.dispose();
    super.dispose();
  }

  Future<void> _generateOutfit() async {
    setState(() {
      _isGenerating = true;
      _hasAttemptedGeneration = false;
    });

    await Future.delayed(const Duration(milliseconds: 800));

    if (mounted) {
      final occasionLabel = _occasions[_selectedOccasion].label;
      final moodLabel = _moods[_selectedMood];
      final weatherLabel = _weathers[_selectedWeather];

      final outfit = WardrobeService.instance.generateOutfit(
        occasion: occasionLabel,
        mood: moodLabel,
        weather: weatherLabel,
      );

      setState(() {
        _isGenerating = false;
        _hasAttemptedGeneration = true;
        _generatedOutfit = outfit;
      });

      if (outfit.isNotEmpty) {
        _recommendController.forward(from: 0);
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.symmetric(horizontal: 22),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const SizedBox(height: 22),

              // ── Header ──
              const Text(
                'AI Stylist',
                style: TextStyle(
                  fontSize: 26,
                  fontWeight: FontWeight.w800,
                  color: AppColors.textPrimary,
                  letterSpacing: -0.4,
                ),
              ),
              const SizedBox(height: 4),
              const Text(
                'Let AI curate your perfect look',
                style: TextStyle(
                  fontSize: 14,
                  color: AppColors.textSecondary,
                ),
              ),

              const SizedBox(height: 28),

              // ── Mood Section ──
              _sectionLabel("WHAT'S YOUR MOOD?"),
              const SizedBox(height: 12),
              Wrap(
                spacing: 10,
                runSpacing: 10,
                children: List.generate(_moods.length, (i) {
                  final selected = _selectedMood == i;
                  return GestureDetector(
                    behavior: HitTestBehavior.opaque,
                    onTap: () => setState(() => _selectedMood = i),
                    child: AnimatedContainer(
                      duration: const Duration(milliseconds: 200),
                      padding: const EdgeInsets.symmetric(
                          horizontal: 18, vertical: 10),
                      decoration: BoxDecoration(
                        color: selected
                            ? AppColors.primaryPurple
                            : Colors.white,
                        borderRadius: BorderRadius.circular(30),
                        border: Border.all(
                          color: selected
                              ? AppColors.primaryPurple
                              : AppColors.borderLight,
                        ),
                        boxShadow: selected
                            ? [
                                BoxShadow(
                                  color: AppColors.primaryPurple
                                      .withValues(alpha: 0.3),
                                  blurRadius: 8,
                                  offset: const Offset(0, 3),
                                )
                              ]
                            : [],
                      ),
                      child: Text(
                        _moods[i],
                        style: TextStyle(
                          fontSize: 14,
                          fontWeight: FontWeight.w600,
                          color: selected
                              ? Colors.white
                              : AppColors.textSecondary,
                        ),
                      ),
                    ),
                  );
                }),
              ),

              const SizedBox(height: 28),

              // ── Occasion Section ──
              _sectionLabel('WHERE ARE YOU GOING?'),
              const SizedBox(height: 12),
              GridView.count(
                shrinkWrap: true,
                physics: const NeverScrollableScrollPhysics(),
                crossAxisCount: 2,
                mainAxisSpacing: 12,
                crossAxisSpacing: 12,
                childAspectRatio: 2.0,
                children: List.generate(_occasions.length, (i) {
                  final occ = _occasions[i];
                  final selected = _selectedOccasion == i;
                  return GestureDetector(
                    behavior: HitTestBehavior.opaque,
                    onTap: () => setState(() => _selectedOccasion = i),
                    child: AnimatedContainer(
                      duration: const Duration(milliseconds: 200),
                      decoration: BoxDecoration(
                        color: selected ? occ.color : Colors.white,
                        borderRadius: BorderRadius.circular(16),
                        border: Border.all(
                          color: selected ? occ.color : AppColors.borderLight,
                          width: 1.5,
                        ),
                        boxShadow: selected
                            ? [
                                BoxShadow(
                                  color: occ.color.withValues(alpha: 0.3),
                                  blurRadius: 10,
                                  offset: const Offset(0, 4),
                                )
                              ]
                            : [
                                BoxShadow(
                                  color: Colors.black.withValues(alpha: 0.04),
                                  blurRadius: 6,
                                )
                              ],
                      ),
                      child: Row(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          Container(
                            width: 36,
                            height: 36,
                            decoration: BoxDecoration(
                              color: selected
                                  ? Colors.white.withValues(alpha: 0.2)
                                  : occ.bg,
                              borderRadius: BorderRadius.circular(10),
                            ),
                            child: Icon(
                              occ.icon,
                              color: selected ? Colors.white : occ.color,
                              size: 20,
                            ),
                          ),
                          const SizedBox(width: 10),
                          Text(
                            occ.label,
                            style: TextStyle(
                              fontSize: 13,
                              fontWeight: FontWeight.w700,
                              color: selected
                                  ? Colors.white
                                  : AppColors.textPrimary,
                            ),
                          ),
                        ],
                      ),
                    ),
                  );
                }),
              ),

              const SizedBox(height: 24),

              // ── Weather Sync Card ──
              _sectionLabel('CURRENT WEATHER'),
              const SizedBox(height: 10),
              SizedBox(
                height: 44,
                child: ListView.separated(
                  scrollDirection: Axis.horizontal,
                  itemCount: _weathers.length,
                  separatorBuilder: (context, index) => const SizedBox(width: 10),
                  itemBuilder: (context, index) {
                    final selected = _selectedWeather == index;
                    return GestureDetector(
                      onTap: () => setState(() => _selectedWeather = index),
                      child: AnimatedContainer(
                        duration: const Duration(milliseconds: 200),
                        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
                        decoration: BoxDecoration(
                          color: selected ? Colors.white : AppColors.background,
                          borderRadius: BorderRadius.circular(14),
                          border: Border.all(
                            color: selected ? AppColors.primaryPurple : AppColors.borderLight,
                            width: selected ? 1.8 : 1,
                          ),
                          boxShadow: selected
                              ? [BoxShadow(color: Colors.black.withValues(alpha: 0.05), blurRadius: 8)]
                              : [],
                        ),
                        child: Row(
                          children: [
                            Text(
                              _weathers[index].contains('Sunny')
                                  ? '☀️'
                                  : _weathers[index].contains('Cold')
                                      ? '❄️'
                                      : _weathers[index].contains('Rainy')
                                          ? '🌧️'
                                          : '🌤️',
                              style: const TextStyle(fontSize: 16),
                            ),
                            const SizedBox(width: 8),
                            Text(
                              _weathers[index],
                              style: TextStyle(
                                fontSize: 13,
                                fontWeight: selected ? FontWeight.w700 : FontWeight.w500,
                                color: selected ? AppColors.primaryPurple : AppColors.textPrimary,
                              ),
                            ),
                          ],
                        ),
                      ),
                    );
                  },
                ),
              ),

              const SizedBox(height: 28),

              // ── Generate Button ──
              _isGenerating
                  ? Container(
                      width: double.infinity,
                      height: 54,
                      decoration: BoxDecoration(
                        gradient: AppColors.purpleGradient,
                        borderRadius: BorderRadius.circular(16),
                      ),
                      child: const Center(
                        child: Row(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            SizedBox(
                              width: 20,
                              height: 20,
                              child: CircularProgressIndicator(
                                color: Colors.white,
                                strokeWidth: 2.5,
                              ),
                            ),
                            SizedBox(width: 12),
                            Text(
                              'Generating Outfit...',
                              style: TextStyle(
                                color: Colors.white,
                                fontSize: 16,
                                fontWeight: FontWeight.w600,
                              ),
                            ),
                          ],
                        ),
                      ),
                    )
                  : CustomButton(
                      text: 'Generate Outfit',
                      icon: Icons.auto_awesome_rounded,
                      onPressed: _generateOutfit,
                    ),

              // ── Recommended Section OR No Match Found Message ──
              if (_hasAttemptedGeneration) ...[
                const SizedBox(height: 32),
                if (_generatedOutfit.isEmpty)
                  // ── Error Message when no clothes match criteria ──
                  Container(
                    width: double.infinity,
                    padding: const EdgeInsets.all(24),
                    decoration: BoxDecoration(
                      color: Colors.white,
                      borderRadius: BorderRadius.circular(20),
                      border: Border.all(color: AppColors.accentPink.withValues(alpha: 0.3)),
                      boxShadow: [
                        BoxShadow(
                          color: Colors.black.withValues(alpha: 0.05),
                          blurRadius: 12,
                        ),
                      ],
                    ),
                    child: Column(
                      children: [
                        Container(
                          width: 60,
                          height: 60,
                          decoration: BoxDecoration(
                            color: AppColors.accentPinkLight,
                            shape: BoxShape.circle,
                          ),
                          child: const Icon(Icons.checkroom_outlined, color: AppColors.accentPink, size: 30),
                        ),
                        const SizedBox(height: 14),
                        const Text(
                          'No matching outfit found. Please add more clothes.',
                          textAlign: TextAlign.center,
                          style: TextStyle(
                            fontSize: 16,
                            fontWeight: FontWeight.w700,
                            color: AppColors.textPrimary,
                          ),
                        ),
                        const SizedBox(height: 6),
                        Text(
                          'No items in your wardrobe match "${_occasions[_selectedOccasion].label}" for a full outfit.',
                          textAlign: TextAlign.center,
                          style: const TextStyle(fontSize: 13, color: AppColors.textSecondary),
                        ),
                        const SizedBox(height: 18),
                        ElevatedButton.icon(
                          onPressed: () => AddEditItemSheet.show(context),
                          icon: const Icon(Icons.add_rounded, color: Colors.white),
                          label: const Text('Add Clothes Now', style: TextStyle(color: Colors.white, fontWeight: FontWeight.w700)),
                          style: ElevatedButton.styleFrom(
                            backgroundColor: AppColors.primaryPurple,
                            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
                            padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 12),
                          ),
                        ),
                      ],
                    ),
                  )
                else
                  // ── Valid Generated Outfit Display ──
                  FadeTransition(
                    opacity: _recommendFade,
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            Text(
                              '${_occasions[_selectedOccasion].label} Outfit',
                              style: const TextStyle(
                                fontSize: 18,
                                fontWeight: FontWeight.w700,
                                color: AppColors.textPrimary,
                              ),
                            ),
                            Container(
                              padding: const EdgeInsets.symmetric(
                                  horizontal: 12, vertical: 5),
                              decoration: BoxDecoration(
                                color: AppColors.matchGreenBg,
                                borderRadius: BorderRadius.circular(20),
                              ),
                              child: const Row(
                                mainAxisSize: MainAxisSize.min,
                                children: [
                                  Icon(Icons.star_rounded,
                                      color: AppColors.matchGreen, size: 14),
                                  SizedBox(width: 4),
                                  Text(
                                    '98% Match Score',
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

                        // Render each item generated
                        ..._generatedOutfit.map(
                          (item) => Padding(
                            padding: const EdgeInsets.only(bottom: 10),
                            child: GestureDetector(
                              onTap: () => ItemDetailSheet.show(context, item),
                              child: Container(
                                padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
                                decoration: BoxDecoration(
                                  color: Colors.white,
                                  borderRadius: BorderRadius.circular(14),
                                  boxShadow: [
                                    BoxShadow(
                                      color: Colors.black.withValues(alpha: 0.05),
                                      blurRadius: 8,
                                      offset: const Offset(0, 3),
                                    ),
                                  ],
                                ),
                                child: Row(
                                  children: [
                                    ClothingImage(
                                      imagePath: item.imagePath,
                                      width: 46,
                                      height: 46,
                                      borderRadius: BorderRadius.circular(12),
                                    ),
                                    const SizedBox(width: 14),
                                    Expanded(
                                      child: Column(
                                        crossAxisAlignment: CrossAxisAlignment.start,
                                        children: [
                                          Text(
                                            item.name,
                                            style: const TextStyle(
                                              fontSize: 14,
                                              fontWeight: FontWeight.w600,
                                              color: AppColors.textPrimary,
                                            ),
                                          ),
                                          const SizedBox(height: 2),
                                          Text(
                                            '${item.brand} • ${item.color}',
                                            style: const TextStyle(
                                              fontSize: 12,
                                              color: AppColors.textMuted,
                                            ),
                                          ),
                                        ],
                                      ),
                                    ),
                                    Container(
                                      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                                      decoration: BoxDecoration(
                                        color: AppColors.primaryPurpleBg,
                                        borderRadius: BorderRadius.circular(8),
                                      ),
                                      child: Text(
                                        item.category,
                                        style: const TextStyle(
                                          fontSize: 11,
                                          fontWeight: FontWeight.w600,
                                          color: AppColors.primaryPurple,
                                        ),
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
              ],

              const SizedBox(height: 30),
            ],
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
}

class _OccasionItem {
  final String label;
  final IconData icon;
  final Color color;
  final Color bg;
  const _OccasionItem(
      {required this.label,
      required this.icon,
      required this.color,
      required this.bg});
}
