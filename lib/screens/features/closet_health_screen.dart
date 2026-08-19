import 'package:flutter/material.dart';
import 'package:percent_indicator/percent_indicator.dart';
import '../../constants/app_colors.dart';
import '../../services/features_service.dart';
import '../../services/wardrobe_service.dart';

/// Feature #3 — Closet Health Score with animated reveal and detailed issue cards.
class ClosetHealthScreen extends StatefulWidget {
  const ClosetHealthScreen({super.key});

  @override
  State<ClosetHealthScreen> createState() => _ClosetHealthScreenState();
}

class _ClosetHealthScreenState extends State<ClosetHealthScreen>
    with SingleTickerProviderStateMixin {
  late AnimationController _controller;
  late Animation<double> _scoreAnim;
  late Animation<double> _fade;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(vsync: this, duration: const Duration(milliseconds: 1200));
    _scoreAnim = CurvedAnimation(parent: _controller, curve: Curves.easeOutCubic);
    _fade = CurvedAnimation(parent: _controller, curve: const Interval(0.4, 1.0, curve: Curves.easeOut));
    _controller.forward();
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final items = WardrobeService.instance.items;
    final report = FeaturesService.instance.computeHealthScore(items.toList());
    final scoreColor = report.score >= 70
        ? AppColors.matchGreen
        : report.score >= 40
            ? const Color(0xFFF59E0B)
            : AppColors.logoutRed;

    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        backgroundColor: Colors.transparent,
        elevation: 0,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back_ios_rounded, color: AppColors.textPrimary),
          onPressed: () => Navigator.pop(context),
        ),
        title: const Text('Closet Health Score',
            style: TextStyle(color: AppColors.textPrimary, fontWeight: FontWeight.w800, fontSize: 20)),
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.symmetric(horizontal: 20),
        child: Column(
          children: [
            const SizedBox(height: 16),

            // ── Animated Score Ring ──
            AnimatedBuilder(
              animation: _scoreAnim,
              builder: (context, _) {
                final animatedPercent = (_scoreAnim.value * report.score / 100).clamp(0.0, 1.0);
                return Container(
                  width: double.infinity,
                  padding: const EdgeInsets.all(28),
                  decoration: BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.circular(24),
                    boxShadow: [BoxShadow(color: Colors.black.withValues(alpha: 0.07), blurRadius: 18, offset: const Offset(0, 6))],
                  ),
                  child: Column(
                    children: [
                      CircularPercentIndicator(
                        radius: 100.0,
                        lineWidth: 14.0,
                        percent: animatedPercent,
                        center: Column(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            Text(
                              '${(animatedPercent * 100).toInt()}',
                              style: TextStyle(
                                  fontSize: 42,
                                  fontWeight: FontWeight.w900,
                                  color: scoreColor),
                            ),
                            const Text('out of 100',
                                style: TextStyle(fontSize: 13, color: AppColors.textSecondary)),
                          ],
                        ),
                        progressColor: scoreColor,
                        backgroundColor: AppColors.borderLight,
                        circularStrokeCap: CircularStrokeCap.round,
                      ),
                      const SizedBox(height: 16),
                      Text(
                        report.score >= 70
                            ? '🌟 Excellent Wardrobe!'
                            : report.score >= 40
                                ? '👍 Good, with room to improve'
                                : '⚠️ Needs Attention',
                        style: TextStyle(
                            fontSize: 18,
                            fontWeight: FontWeight.w800,
                            color: scoreColor),
                      ),
                      const SizedBox(height: 6),
                      Text(
                        '${items.length} items analyzed • ${report.issues.length} issue${report.issues.length == 1 ? '' : 's'} found',
                        style: const TextStyle(color: AppColors.textSecondary, fontSize: 13),
                      ),
                    ],
                  ),
                );
              },
            ),

            const SizedBox(height: 28),

            // ── Issues ──
            if (report.issues.isNotEmpty) ...[
              _sectionLabel('DETECTED ISSUES'),
              const SizedBox(height: 12),
              FadeTransition(
                opacity: _fade,
                child: Column(
                  children: report.issues.asMap().entries.map((entry) {
                    return _issueCard(entry.key, entry.value, report.suggestions.length > entry.key
                        ? report.suggestions[entry.key]
                        : null);
                  }).toList(),
                ),
              ),
            ],

            const SizedBox(height: 20),

            // ── Category Breakdown ──
            _sectionLabel('WARDROBE BREAKDOWN'),
            const SizedBox(height: 12),
            FadeTransition(
              opacity: _fade,
              child: Container(
                padding: const EdgeInsets.all(20),
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(20),
                  boxShadow: [BoxShadow(color: Colors.black.withValues(alpha: 0.05), blurRadius: 12)],
                ),
                child: Column(
                  children: [
                    _statRow('Total Items', '${items.length}', Icons.checkroom_rounded, AppColors.primaryPurple),
                    _statRow('Favorites', '${items.where((i) => i.isFavorite).length}', Icons.favorite_rounded, AppColors.accentPink),
                    _statRow('Summer Items', '${items.where((i) => i.season.toLowerCase() == 'summer').length}', Icons.wb_sunny_rounded, const Color(0xFFF59E0B)),
                    _statRow('Winter Items', '${items.where((i) => i.season.toLowerCase() == 'winter').length}', Icons.ac_unit_rounded, const Color(0xFF0EA5E9)),
                    _statRow('All-Season Items', '${items.where((i) => i.season.toLowerCase() == 'all seasons').length}', Icons.all_inclusive_rounded, AppColors.matchGreen),
                  ],
                ),
              ),
            ),

            const SizedBox(height: 30),
          ],
        ),
      ),
    );
  }

  Widget _issueCard(int index, String issue, String? suggestion) {
    final colors = [AppColors.logoutRed, const Color(0xFFF59E0B), AppColors.primaryPurple, AppColors.accentPink];
    final bgs = [const Color(0xFFFEE2E2), const Color(0xFFFEF3C7), AppColors.primaryPurpleBg, AppColors.accentPinkLight];
    final icons = [Icons.warning_amber_rounded, Icons.info_rounded, Icons.remove_circle_outline_rounded, Icons.error_outline_rounded];
    final color = colors[index % colors.length];
    final bg = bgs[index % bgs.length];
    final icon = icons[index % icons.length];

    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: color.withValues(alpha: 0.3)),
        boxShadow: [BoxShadow(color: Colors.black.withValues(alpha: 0.04), blurRadius: 8)],
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            width: 40, height: 40,
            decoration: BoxDecoration(color: bg, shape: BoxShape.circle),
            child: Icon(icon, color: color, size: 20),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(issue, style: const TextStyle(fontWeight: FontWeight.w700, fontSize: 14, color: AppColors.textPrimary)),
                if (suggestion != null) ...[
                  const SizedBox(height: 4),
                  Text('💡 $suggestion', style: const TextStyle(fontSize: 12, color: AppColors.textSecondary)),
                ],
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _statRow(String label, String value, IconData icon, Color color) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 8),
      child: Row(
        children: [
          Container(
            width: 36, height: 36,
            decoration: BoxDecoration(color: color.withValues(alpha: 0.1), borderRadius: BorderRadius.circular(10)),
            child: Icon(icon, color: color, size: 18),
          ),
          const SizedBox(width: 12),
          Expanded(child: Text(label, style: const TextStyle(color: AppColors.textSecondary, fontSize: 14))),
          Text(value, style: const TextStyle(fontWeight: FontWeight.w800, fontSize: 16, color: AppColors.textPrimary)),
        ],
      ),
    );
  }

  Widget _sectionLabel(String text) => Text(text,
      style: const TextStyle(fontSize: 12, fontWeight: FontWeight.w700, color: AppColors.textMuted, letterSpacing: 1.5));
}
