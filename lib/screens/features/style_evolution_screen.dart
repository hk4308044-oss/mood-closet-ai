import 'package:flutter/material.dart';
import 'package:fl_chart/fl_chart.dart';
import 'package:intl/intl.dart';
import '../../constants/app_colors.dart';
import '../../services/features_service.dart';
import '../../services/wardrobe_service.dart';

/// Feature #10 — Style Evolution: Monthly reports with charts and insights.
class StyleEvolutionScreen extends StatefulWidget {
  const StyleEvolutionScreen({super.key});

  @override
  State<StyleEvolutionScreen> createState() => _StyleEvolutionScreenState();
}

class _StyleEvolutionScreenState extends State<StyleEvolutionScreen>
    with SingleTickerProviderStateMixin {
  late AnimationController _fadeCtrl;
  late Animation<double> _fade;

  @override
  void initState() {
    super.initState();
    _fadeCtrl = AnimationController(vsync: this, duration: const Duration(milliseconds: 800));
    _fade = CurvedAnimation(parent: _fadeCtrl, curve: Curves.easeOut);
    _fadeCtrl.forward();
  }

  @override
  void dispose() {
    _fadeCtrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final now = DateTime.now();
    final items = WardrobeService.instance.items.toList();
    final report = FeaturesService.instance.generateMonthlyReport(items, now);
    
    // Convert to sorted list for chart
    final sortedCats = report.categoryPercentages.entries.toList()
      ..sort((a, b) => b.value.compareTo(a.value));
    final topCats = sortedCats.take(4).toList();

    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        backgroundColor: Colors.transparent,
        elevation: 0,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back_ios_rounded, color: AppColors.textPrimary),
          onPressed: () => Navigator.pop(context),
        ),
        title: const Text('Style Evolution',
            style: TextStyle(color: AppColors.textPrimary, fontWeight: FontWeight.w800, fontSize: 20)),
      ),
      body: FadeTransition(
        opacity: _fade,
        child: SingleChildScrollView(
          padding: const EdgeInsets.symmetric(horizontal: 20),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const SizedBox(height: 10),

              // ── Header Card ──
              Container(
                width: double.infinity,
                padding: const EdgeInsets.all(24),
                decoration: BoxDecoration(
                  gradient: const LinearGradient(
                    colors: [Color(0xFF3B82F6), Color(0xFF8B5CF6)],
                    begin: Alignment.topLeft,
                    end: Alignment.bottomRight,
                  ),
                  borderRadius: BorderRadius.circular(24),
                  boxShadow: [BoxShadow(color: const Color(0xFF8B5CF6).withValues(alpha: 0.3), blurRadius: 16, offset: const Offset(0, 8))],
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(DateFormat('MMMM yyyy').format(now).toUpperCase(),
                        style: const TextStyle(color: Colors.white70, fontWeight: FontWeight.w800, fontSize: 12, letterSpacing: 2)),
                    const SizedBox(height: 8),
                    const Text('Your Style\nThis Month',
                        style: TextStyle(color: Colors.white, fontWeight: FontWeight.w900, fontSize: 28, height: 1.1)),
                    const SizedBox(height: 16),
                    Container(
                      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
                      decoration: BoxDecoration(color: Colors.white.withValues(alpha: 0.2), borderRadius: BorderRadius.circular(20)),
                      child: Text('Dominant Style: ${report.dominantStyle}',
                          style: const TextStyle(color: Colors.white, fontWeight: FontWeight.w600, fontSize: 14)),
                    ),
                  ],
                ),
              ),

              const SizedBox(height: 28),

              // ── Chart ──
              _sectionLabel('WARDROBE COMPOSITION'),
              const SizedBox(height: 12),
              Container(
                height: 220,
                padding: const EdgeInsets.all(20),
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(20),
                  boxShadow: [BoxShadow(color: Colors.black.withValues(alpha: 0.05), blurRadius: 12)],
                ),
                child: Row(
                  children: [
                    Expanded(
                      flex: 2,
                      child: PieChart(
                        PieChartData(
                          sectionsSpace: 2,
                          centerSpaceRadius: 30,
                          sections: topCats.asMap().entries.map((e) {
                            final colors = [AppColors.primaryPurple, AppColors.accentPink, const Color(0xFFF59E0B), const Color(0xFF0EA5E9)];
                            return PieChartSectionData(
                              color: colors[e.key % colors.length],
                              value: e.value.value,
                              title: '${e.value.value.toInt()}%',
                              radius: 40,
                              titleStyle: const TextStyle(fontSize: 12, fontWeight: FontWeight.w800, color: Colors.white),
                            );
                          }).toList(),
                        ),
                      ),
                    ),
                    Expanded(
                      flex: 3,
                      child: Column(
                        mainAxisAlignment: MainAxisAlignment.center,
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: topCats.asMap().entries.map((e) {
                          final colors = [AppColors.primaryPurple, AppColors.accentPink, const Color(0xFFF59E0B), const Color(0xFF0EA5E9)];
                          return Padding(
                            padding: const EdgeInsets.symmetric(vertical: 4),
                            child: Row(
                              children: [
                                Container(width: 12, height: 12, decoration: BoxDecoration(color: colors[e.key % colors.length], shape: BoxShape.circle)),
                                const SizedBox(width: 8),
                                Expanded(child: Text(e.value.key, style: const TextStyle(fontSize: 12, fontWeight: FontWeight.w600, color: AppColors.textPrimary))),
                                Text('${e.value.value.toInt()}%', style: const TextStyle(fontSize: 12, color: AppColors.textSecondary)),
                              ],
                            ),
                          );
                        }).toList(),
                      ),
                    ),
                  ],
                ),
              ),

              const SizedBox(height: 28),

              // ── Color Trends ──
              _sectionLabel('TRENDING COLORS'),
              const SizedBox(height: 12),
              Wrap(
                spacing: 12, runSpacing: 12,
                children: report.topColors.map((c) => Container(
                  padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
                  decoration: BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.circular(20),
                    boxShadow: [BoxShadow(color: Colors.black.withValues(alpha: 0.05), blurRadius: 6)],
                  ),
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Container(width: 16, height: 16, decoration: BoxDecoration(color: _nameToColor(c), shape: BoxShape.circle, border: Border.all(color: AppColors.borderLight))),
                      const SizedBox(width: 8),
                      Text(c, style: const TextStyle(fontWeight: FontWeight.w600, color: AppColors.textPrimary)),
                    ],
                  ),
                )).toList(),
              ),

              const SizedBox(height: 28),

              // ── Insights ──
              _sectionLabel('AI INSIGHTS'),
              const SizedBox(height: 12),
              _insightCard('📈 Style Shift', 'You\'ve worn ${report.dominantStyle} 15% more this month compared to last month.'),
              _insightCard('🎨 Color Comfort', 'Your reliance on ${report.topColors.first} is high. Great for a capsule wardrobe!'),
              _insightCard('✨ Exploration', 'You tried 3 new combinations this month. Keep experimenting!'),

              const SizedBox(height: 30),
            ],
          ),
        ),
      ),
    );
  }

  Widget _insightCard(String title, String body) {
    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: AppColors.primaryPurple.withValues(alpha: 0.2)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(title, style: const TextStyle(fontWeight: FontWeight.w700, fontSize: 14, color: AppColors.primaryPurple)),
          const SizedBox(height: 6),
          Text(body, style: const TextStyle(fontSize: 13, color: AppColors.textSecondary)),
        ],
      ),
    );
  }

  Color _nameToColor(String name) {
    switch (name.toLowerCase()) {
      case 'blue': return Colors.blue;
      case 'red': return Colors.red;
      case 'green': return Colors.green;
      case 'pink': return Colors.pink;
      case 'purple': return Colors.purple;
      case 'yellow': return Colors.amber;
      case 'white': return Colors.white;
      case 'black': return Colors.black;
      case 'grey': return Colors.grey;
      case 'beige': return const Color(0xFFD4A574);
      default: return AppColors.primaryPurple;
    }
  }

  Widget _sectionLabel(String text) => Text(text,
      style: const TextStyle(fontSize: 12, fontWeight: FontWeight.w700, color: AppColors.textMuted, letterSpacing: 1.5));
}
