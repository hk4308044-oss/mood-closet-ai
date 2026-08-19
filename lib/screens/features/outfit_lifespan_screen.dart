import 'package:flutter/material.dart';
import 'package:percent_indicator/percent_indicator.dart';
import '../../constants/app_colors.dart';
import '../../models/clothing_item.dart';
import '../../services/features_service.dart';
import '../../services/wardrobe_service.dart';

/// Feature #5 — Outfit Lifespan Predictor: per-item health tracking.
class OutfitLifespanScreen extends StatefulWidget {
  const OutfitLifespanScreen({super.key});

  @override
  State<OutfitLifespanScreen> createState() => _OutfitLifespanScreenState();
}

class _OutfitLifespanScreenState extends State<OutfitLifespanScreen>
    with SingleTickerProviderStateMixin {
  late AnimationController _controller;
  late Animation<double> _fade;
  // Simulated wear counts per item (in a full app, sourced from OutfitMemoryService)
  final Map<String, int> _wearCounts = {};

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(vsync: this, duration: const Duration(milliseconds: 600));
    _fade = CurvedAnimation(parent: _controller, curve: Curves.easeOut);
    _controller.forward();
    _seedWearCounts();
  }

  void _seedWearCounts() {
    final items = WardrobeService.instance.items;
    for (int i = 0; i < items.length; i++) {
      _wearCounts[items[i].id] = (i % 5) * 10 + 5;
    }
  }

  @override
  void dispose() {
    _controller.dispose();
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
        title: const Text('Outfit Lifespan',
            style: TextStyle(color: AppColors.textPrimary, fontWeight: FontWeight.w800, fontSize: 20)),
      ),
      body: FadeTransition(
        opacity: _fade,
        child: ListenableBuilder(
          listenable: WardrobeService.instance,
          builder: (context, _) {
            final items = WardrobeService.instance.items.toList();
            if (items.isEmpty) {
              return const Center(child: Text('No items in wardrobe'));
            }

            // Group by status
            final reports = items.map((item) {
              final wears = _wearCounts[item.id] ?? 5;
              return MapEntry(item, FeaturesService.instance.estimateLifespan(item, wears));
            }).toList();

            final needsAttention = reports.where((e) => e.value.status == 'Replace Soon' || e.value.status == 'Fair').toList();
            final goodCondition = reports.where((e) => e.value.status == 'Good' || e.value.status == 'Excellent').toList();

            return SingleChildScrollView(
              padding: const EdgeInsets.symmetric(horizontal: 20),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const SizedBox(height: 8),

                  // ── Summary Banner ──
                  Container(
                    padding: const EdgeInsets.all(20),
                    decoration: BoxDecoration(
                      gradient: AppColors.purpleGradient,
                      borderRadius: BorderRadius.circular(20),
                    ),
                    child: Row(
                      children: [
                        const Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text('Lifespan Tracker', style: TextStyle(color: Colors.white70, fontSize: 13)),
                              SizedBox(height: 4),
                              Text('Monitor clothing health', style: TextStyle(color: Colors.white, fontWeight: FontWeight.w800, fontSize: 18)),
                            ],
                          ),
                        ),
                        Text('${items.length}', style: const TextStyle(color: Colors.white, fontSize: 40, fontWeight: FontWeight.w900)),
                        const SizedBox(width: 4),
                        const Text('items', style: TextStyle(color: Colors.white70, fontSize: 13)),
                      ],
                    ),
                  ),

                  const SizedBox(height: 24),

                  if (needsAttention.isNotEmpty) ...[
                    _sectionLabel('⚠️ NEEDS ATTENTION (${needsAttention.length})'),
                    const SizedBox(height: 12),
                    ...needsAttention.map((e) => _lifespanCard(e.key, e.value)),
                    const SizedBox(height: 20),
                  ],

                  _sectionLabel('✅ GOOD CONDITION (${goodCondition.length})'),
                  const SizedBox(height: 12),
                  ...goodCondition.map((e) => _lifespanCard(e.key, e.value)),

                  const SizedBox(height: 30),
                ],
              ),
            );
          },
        ),
      ),
    );
  }

  Widget _lifespanCard(ClothingItem item, OutfitLifespan lifespan) {
    final statusColor = lifespan.status == 'Excellent'
        ? AppColors.matchGreen
        : lifespan.status == 'Good'
            ? const Color(0xFF0EA5E9)
            : lifespan.status == 'Fair'
                ? const Color(0xFFF59E0B)
                : AppColors.logoutRed;

    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(18),
        boxShadow: [BoxShadow(color: Colors.black.withValues(alpha: 0.05), blurRadius: 10)],
      ),
      child: Column(
        children: [
          Row(
            children: [
              Container(
                width: 48, height: 48,
                decoration: BoxDecoration(
                  color: AppColors.primaryPurpleBg,
                  borderRadius: BorderRadius.circular(14),
                ),
                child: const Icon(Icons.checkroom_rounded, color: AppColors.primaryPurple, size: 24),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(item.name, style: const TextStyle(fontWeight: FontWeight.w700, fontSize: 14, color: AppColors.textPrimary), overflow: TextOverflow.ellipsis),
                    Text('${item.brand} • ${lifespan.fabric}', style: const TextStyle(fontSize: 12, color: AppColors.textSecondary)),
                  ],
                ),
              ),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                decoration: BoxDecoration(
                  color: statusColor.withValues(alpha: 0.1),
                  borderRadius: BorderRadius.circular(20),
                ),
                child: Text(lifespan.status,
                    style: TextStyle(fontSize: 11, fontWeight: FontWeight.w700, color: statusColor)),
              ),
            ],
          ),
          const SizedBox(height: 12),
          LinearPercentIndicator(
            lineHeight: 10,
            percent: (lifespan.healthPercent / 100).clamp(0.0, 1.0),
            progressColor: statusColor,
            backgroundColor: AppColors.borderLight,
            barRadius: const Radius.circular(8),
            padding: EdgeInsets.zero,
          ),
          const SizedBox(height: 8),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text('${lifespan.wearCount} / ${lifespan.maxWears} wears',
                  style: const TextStyle(fontSize: 12, color: AppColors.textSecondary)),
              Text('${lifespan.healthPercent.toInt()}% health',
                  style: TextStyle(fontSize: 12, fontWeight: FontWeight.w600, color: statusColor)),
            ],
          ),
          const SizedBox(height: 8),
          Text(lifespan.advice,
              style: const TextStyle(fontSize: 12, color: AppColors.textSecondary, fontStyle: FontStyle.italic)),
        ],
      ),
    );
  }

  Widget _sectionLabel(String text) => Text(text,
      style: const TextStyle(fontSize: 12, fontWeight: FontWeight.w700, color: AppColors.textMuted, letterSpacing: 1.2));
}
