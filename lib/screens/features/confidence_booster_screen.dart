import 'package:flutter/material.dart';
import '../../constants/app_colors.dart';
import '../../services/wardrobe_service.dart';

/// Feature #11 — Confidence Booster: Affirmations and pep talks for specific outfits.
class ConfidenceBoosterScreen extends StatefulWidget {
  const ConfidenceBoosterScreen({super.key});

  @override
  State<ConfidenceBoosterScreen> createState() => _ConfidenceBoosterScreenState();
}

class _ConfidenceBoosterScreenState extends State<ConfidenceBoosterScreen>
    with SingleTickerProviderStateMixin {
  late AnimationController _fadeCtrl;
  late Animation<double> _fade;

  final List<Map<String, String>> _affirmations = [
    {'mood': 'Formal', 'text': 'You are completely prepared for this. This outfit screams competence and power.'},
    {'mood': 'Casual', 'text': 'Effortless and cool. You carry yourself with natural ease.'},
    {'mood': 'Romantic', 'text': 'You look absolutely stunning. Your confidence is your best accessory today.'},
    {'mood': 'Party', 'text': 'You are the life of the party! This look is bold, fun, and entirely you.'},
    {'mood': 'Confident', 'text': 'You own the room. Step out there and show them what you\'re made of!'},
  ];

  @override
  void initState() {
    super.initState();
    _fadeCtrl = AnimationController(vsync: this, duration: const Duration(milliseconds: 1000));
    _fade = CurvedAnimation(parent: _fadeCtrl, curve: Curves.easeIn);
    _fadeCtrl.forward();
  }

  @override
  void dispose() {
    _fadeCtrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        backgroundColor: Colors.transparent,
        elevation: 0,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back_ios_rounded, color: AppColors.textPrimary),
          onPressed: () => Navigator.pop(context),
        ),
        title: const Text('Confidence Booster',
            style: TextStyle(color: AppColors.textPrimary, fontWeight: FontWeight.w800, fontSize: 20)),
      ),
      body: FadeTransition(
        opacity: _fade,
        child: Padding(
          padding: const EdgeInsets.all(20),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Text('Select your vibe for today to get a quick pep talk before you step out.',
                  style: TextStyle(color: AppColors.textSecondary, fontSize: 14)),
              const SizedBox(height: 24),
              Expanded(
                child: ListView.separated(
                  itemCount: _affirmations.length,
                  separatorBuilder: (_, __) => const SizedBox(height: 16),
                  itemBuilder: (_, i) {
                    final aff = _affirmations[i];
                    return _boosterCard(aff['mood']!, aff['text']!, i);
                  },
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _boosterCard(String mood, String text, int index) {
    final colors = [AppColors.primaryPurple, AppColors.accentPink, const Color(0xFFF59E0B), const Color(0xFF10B981), const Color(0xFF0EA5E9)];
    final color = colors[index % colors.length];

    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: color.withValues(alpha: 0.3)),
        boxShadow: [BoxShadow(color: color.withValues(alpha: 0.05), blurRadius: 10, offset: const Offset(0, 4))],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Icon(Icons.star_rounded, color: color, size: 20),
              const SizedBox(width: 8),
              Text(mood.toUpperCase(), style: TextStyle(fontWeight: FontWeight.w800, color: color, fontSize: 12, letterSpacing: 1.5)),
            ],
          ),
          const SizedBox(height: 12),
          Text('"$text"', style: const TextStyle(fontSize: 16, fontWeight: FontWeight.w600, color: AppColors.textPrimary, fontStyle: FontStyle.italic)),
        ],
      ),
    );
  }
}
