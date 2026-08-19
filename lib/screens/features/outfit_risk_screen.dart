import 'package:flutter/material.dart';
import '../../constants/app_colors.dart';
import '../../models/clothing_item.dart';
import '../../services/features_service.dart';
import '../../services/wardrobe_service.dart';

/// Feature #7 — AI Outfit Risk Detector: analyze outfit combinations for issues.
class OutfitRiskScreen extends StatefulWidget {
  const OutfitRiskScreen({super.key});

  @override
  State<OutfitRiskScreen> createState() => _OutfitRiskScreenState();
}

class _OutfitRiskScreenState extends State<OutfitRiskScreen>
    with SingleTickerProviderStateMixin {
  final List<ClothingItem> _selectedItems = [];
  String _selectedSeason = 'Summer';
  String _selectedOccasion = 'Casual';
  String _selectedWeather = 'Sunny, 32°C';
  OutfitRiskReport? _report;
  bool _analyzed = false;

  late AnimationController _resultController;
  late Animation<double> _resultFade;

  final seasons = ['Summer', 'Winter', 'Spring', 'Autumn'];
  final occasions = ['Casual', 'Office', 'Wedding', 'Party', 'Formal', 'University'];
  final weathers = ['Sunny, 32°C', 'Cold, 12°C', 'Rainy, 20°C', 'Pleasant, 25°C'];

  @override
  void initState() {
    super.initState();
    _resultController = AnimationController(vsync: this, duration: const Duration(milliseconds: 600));
    _resultFade = CurvedAnimation(parent: _resultController, curve: Curves.easeOut);
    // Pre-select first 3 items
    final items = WardrobeService.instance.items;
    if (items.length >= 2) {
      _selectedItems.addAll(items.take(3));
    }
  }

  @override
  void dispose() {
    _resultController.dispose();
    super.dispose();
  }

  void _analyzeRisks() {
    setState(() {
      _report = FeaturesService.instance.detectRisks(
        selectedItems: _selectedItems,
        currentSeason: _selectedSeason,
        targetOccasion: _selectedOccasion,
        weather: _selectedWeather,
      );
      _analyzed = true;
    });
    _resultController.forward(from: 0);
  }

  @override
  Widget build(BuildContext context) {
    final allItems = WardrobeService.instance.items.toList();

    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        backgroundColor: Colors.transparent,
        elevation: 0,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back_ios_rounded, color: AppColors.textPrimary),
          onPressed: () => Navigator.pop(context),
        ),
        title: const Text('Outfit Risk Detector',
            style: TextStyle(color: AppColors.textPrimary, fontWeight: FontWeight.w800, fontSize: 20)),
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.symmetric(horizontal: 20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const SizedBox(height: 8),

            // ── Select Items ──
            _sectionLabel('SELECT OUTFIT ITEMS'),
            const SizedBox(height: 12),
            SizedBox(
              height: 120,
              child: ListView.separated(
                scrollDirection: Axis.horizontal,
                itemCount: allItems.length,
                separatorBuilder: (_, __) => const SizedBox(width: 10),
                itemBuilder: (_, i) {
                  final item = allItems[i];
                  final selected = _selectedItems.any((s) => s.id == item.id);
                  return GestureDetector(
                    onTap: () => setState(() {
                      if (selected) {
                        _selectedItems.removeWhere((s) => s.id == item.id);
                      } else {
                        _selectedItems.add(item);
                      }
                      _analyzed = false;
                    }),
                    child: AnimatedContainer(
                      duration: const Duration(milliseconds: 200),
                      width: 90,
                      decoration: BoxDecoration(
                        color: Colors.white,
                        borderRadius: BorderRadius.circular(16),
                        border: Border.all(
                          color: selected ? AppColors.primaryPurple : AppColors.borderLight,
                          width: selected ? 2 : 1,
                        ),
                        boxShadow: selected
                            ? [BoxShadow(color: AppColors.primaryPurple.withValues(alpha: 0.2), blurRadius: 8)]
                            : [],
                      ),
                      child: Column(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          Icon(Icons.checkroom_rounded,
                              color: selected ? AppColors.primaryPurple : AppColors.textMuted, size: 28),
                          const SizedBox(height: 6),
                          Text(item.name,
                              style: TextStyle(fontSize: 10, fontWeight: FontWeight.w600,
                                  color: selected ? AppColors.primaryPurple : AppColors.textSecondary),
                              textAlign: TextAlign.center,
                              maxLines: 2,
                              overflow: TextOverflow.ellipsis),
                          const SizedBox(height: 4),
                          if (selected)
                            const Icon(Icons.check_circle_rounded, color: AppColors.primaryPurple, size: 16),
                        ],
                      ),
                    ),
                  );
                },
              ),
            ),

            const SizedBox(height: 20),

            // ── Season ──
            _sectionLabel('CURRENT SEASON'),
            const SizedBox(height: 10),
            _chipRow(seasons, _selectedSeason, (v) => setState(() { _selectedSeason = v; _analyzed = false; })),

            const SizedBox(height: 16),
            _sectionLabel('OCCASION'),
            const SizedBox(height: 10),
            _chipRow(occasions, _selectedOccasion, (v) => setState(() { _selectedOccasion = v; _analyzed = false; })),

            const SizedBox(height: 16),
            _sectionLabel('WEATHER'),
            const SizedBox(height: 10),
            _chipRow(weathers, _selectedWeather, (v) => setState(() { _selectedWeather = v; _analyzed = false; })),

            const SizedBox(height: 24),

            // ── Analyze Button ──
            SizedBox(
              width: double.infinity,
              child: ElevatedButton.icon(
                onPressed: _selectedItems.length >= 2 ? _analyzeRisks : null,
                icon: const Icon(Icons.radar_rounded, color: Colors.white),
                label: const Text('Detect Risks', style: TextStyle(color: Colors.white, fontWeight: FontWeight.w700, fontSize: 15)),
                style: ElevatedButton.styleFrom(
                  backgroundColor: AppColors.primaryPurple,
                  disabledBackgroundColor: AppColors.borderLight,
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
                  padding: const EdgeInsets.symmetric(vertical: 16),
                ),
              ),
            ),

            if (_selectedItems.length < 2)
              const Padding(
                padding: EdgeInsets.only(top: 8),
                child: Text('Select at least 2 items to analyze',
                    style: TextStyle(color: AppColors.textMuted, fontSize: 12), textAlign: TextAlign.center),
              ),

            // ── Results ──
            if (_analyzed && _report != null) ...[
              const SizedBox(height: 28),
              FadeTransition(
                opacity: _resultFade,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    _riskSummaryBanner(_report!),
                    const SizedBox(height: 16),
                    if (_report!.risks.isEmpty)
                      _successCard()
                    else
                      ..._report!.risks.map(_riskCard),
                  ],
                ),
              ),
            ],

            const SizedBox(height: 30),
          ],
        ),
      ),
    );
  }

  Widget _riskSummaryBanner(OutfitRiskReport report) {
    final isHigh = report.overallRisk == 'High';
    final isMed = report.overallRisk == 'Medium';
    final color = isHigh ? AppColors.logoutRed : isMed ? const Color(0xFFF59E0B) : AppColors.matchGreen;
    final bgColor = isHigh ? const Color(0xFFFEE2E2) : isMed ? const Color(0xFFFEF3C7) : AppColors.matchGreenBg;
    final emoji = isHigh ? '🚨' : isMed ? '⚠️' : '✅';

    return Container(
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(
        color: bgColor,
        borderRadius: BorderRadius.circular(18),
        border: Border.all(color: color.withValues(alpha: 0.4)),
      ),
      child: Row(
        children: [
          Text(emoji, style: const TextStyle(fontSize: 32)),
          const SizedBox(width: 14),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text('${report.overallRisk} Risk Level',
                    style: TextStyle(fontWeight: FontWeight.w800, fontSize: 16, color: color)),
                Text(
                  report.safeToWear
                      ? 'This outfit looks great! No issues detected.'
                      : '${report.risks.length} issue${report.risks.length == 1 ? '' : 's'} detected with this outfit.',
                  style: TextStyle(fontSize: 13, color: color.withValues(alpha: 0.8)),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _successCard() => Container(
    padding: const EdgeInsets.all(20),
    decoration: BoxDecoration(
      color: Colors.white,
      borderRadius: BorderRadius.circular(18),
      border: Border.all(color: AppColors.matchGreen.withValues(alpha: 0.3)),
    ),
    child: const Column(
      children: [
        Icon(Icons.check_circle_rounded, color: AppColors.matchGreen, size: 48),
        SizedBox(height: 12),
        Text('Perfect Outfit! 🎉', style: TextStyle(fontWeight: FontWeight.w800, fontSize: 18, color: AppColors.textPrimary)),
        SizedBox(height: 6),
        Text('Colors, season, occasion, and weather all match perfectly. Go ahead and wear it!',
            textAlign: TextAlign.center,
            style: TextStyle(color: AppColors.textSecondary, fontSize: 13)),
      ],
    ),
  );

  Widget _riskCard(OutfitRisk risk) {
    final color = risk.severity == 'High' ? AppColors.logoutRed : const Color(0xFFF59E0B);

    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: color.withValues(alpha: 0.3)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Text(risk.icon, style: const TextStyle(fontSize: 24)),
              const SizedBox(width: 10),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(risk.type, style: TextStyle(fontWeight: FontWeight.w700, color: color, fontSize: 14)),
                    Container(
                      margin: const EdgeInsets.only(top: 2),
                      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
                      decoration: BoxDecoration(
                        color: color.withValues(alpha: 0.1),
                        borderRadius: BorderRadius.circular(6),
                      ),
                      child: Text(risk.severity, style: TextStyle(fontSize: 10, fontWeight: FontWeight.w700, color: color)),
                    ),
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: 10),
          Text(risk.description, style: const TextStyle(color: AppColors.textSecondary, fontSize: 13)),
          const SizedBox(height: 8),
          Container(
            padding: const EdgeInsets.all(10),
            decoration: BoxDecoration(
              color: AppColors.primaryPurpleBg,
              borderRadius: BorderRadius.circular(10),
            ),
            child: Row(
              children: [
                const Icon(Icons.lightbulb_rounded, color: AppColors.primaryPurple, size: 16),
                const SizedBox(width: 6),
                Expanded(child: Text(risk.suggestion,
                    style: const TextStyle(fontSize: 12, color: AppColors.primaryPurple))),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _chipRow(List<String> options, String selected, Function(String) onSelect) {
    return Wrap(
      spacing: 8,
      runSpacing: 8,
      children: options.map((o) {
        final sel = selected == o;
        return GestureDetector(
          onTap: () => onSelect(o),
          child: AnimatedContainer(
            duration: const Duration(milliseconds: 150),
            padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 7),
            decoration: BoxDecoration(
              color: sel ? AppColors.primaryPurple : Colors.white,
              borderRadius: BorderRadius.circular(20),
              border: Border.all(color: sel ? AppColors.primaryPurple : AppColors.borderLight),
            ),
            child: Text(o, style: TextStyle(
                fontSize: 12, fontWeight: FontWeight.w600,
                color: sel ? Colors.white : AppColors.textSecondary)),
          ),
        );
      }).toList(),
    );
  }

  Widget _sectionLabel(String text) => Text(text,
      style: const TextStyle(fontSize: 12, fontWeight: FontWeight.w700, color: AppColors.textMuted, letterSpacing: 1.5));
}
