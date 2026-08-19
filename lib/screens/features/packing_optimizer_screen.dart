import 'package:flutter/material.dart';
import '../../constants/app_colors.dart';
import '../../services/features_service.dart';
import '../../services/wardrobe_service.dart';
import '../../widgets/clothing_image.dart';

/// Feature #12 — Packing Optimizer: maximize outfits with minimal items.
class PackingOptimizerScreen extends StatefulWidget {
  const PackingOptimizerScreen({super.key});

  @override
  State<PackingOptimizerScreen> createState() => _PackingOptimizerScreenState();
}

class _PackingOptimizerScreenState extends State<PackingOptimizerScreen> {
  int _tripDays = 3;
  String _weather = 'Sunny';
  PackingPlan? _plan;
  bool _isLoading = false;

  final List<String> _weathers = ['Sunny', 'Cold', 'Rainy', 'Pleasant'];

  void _generatePlan() async {
    setState(() => _isLoading = true);
    await Future.delayed(const Duration(milliseconds: 1000));
    if (mounted) {
      setState(() {
        _plan = FeaturesService.instance.optimizePacking(
          tripDays: _tripDays,
          occasions: ['Casual', 'Formal'],
          weather: _weather,
          wardrobe: WardrobeService.instance.items.toList(),
        );
        _isLoading = false;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        backgroundColor: Colors.transparent,
        elevation: 0,
        leading: IconButton(icon: const Icon(Icons.arrow_back_ios_rounded, color: AppColors.textPrimary), onPressed: () => Navigator.pop(context)),
        title: const Text('Packing Optimizer', style: TextStyle(color: AppColors.textPrimary, fontWeight: FontWeight.w800, fontSize: 20)),
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.symmetric(horizontal: 20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const SizedBox(height: 10),
            _sectionLabel('TRIP DETAILS'),
            const SizedBox(height: 12),
            Container(
              padding: const EdgeInsets.all(20),
              decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(20), boxShadow: [BoxShadow(color: Colors.black.withValues(alpha: 0.05), blurRadius: 10)]),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      const Text('Trip Duration', style: TextStyle(fontWeight: FontWeight.w700, color: AppColors.textPrimary)),
                      Text('$_tripDays Days', style: const TextStyle(fontWeight: FontWeight.w800, color: AppColors.primaryPurple, fontSize: 16)),
                    ],
                  ),
                  Slider(
                    value: _tripDays.toDouble(),
                    min: 1, max: 14,
                    activeColor: AppColors.primaryPurple,
                    inactiveColor: AppColors.borderLight,
                    onChanged: (v) => setState(() => _tripDays = v.toInt()),
                  ),
                  const SizedBox(height: 16),
                  const Text('Expected Weather', style: TextStyle(fontWeight: FontWeight.w700, color: AppColors.textPrimary)),
                  const SizedBox(height: 10),
                  Wrap(
                    spacing: 8, runSpacing: 8,
                    children: _weathers.map((w) {
                      final sel = _weather == w;
                      return GestureDetector(
                        onTap: () => setState(() => _weather = w),
                        child: Container(
                          padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
                          decoration: BoxDecoration(
                            color: sel ? AppColors.primaryPurple : Colors.white,
                            borderRadius: BorderRadius.circular(20),
                            border: Border.all(color: sel ? AppColors.primaryPurple : AppColors.borderLight),
                          ),
                          child: Text(w, style: TextStyle(color: sel ? Colors.white : AppColors.textSecondary, fontWeight: FontWeight.w600, fontSize: 12)),
                        ),
                      );
                    }).toList(),
                  ),
                  const SizedBox(height: 20),
                  SizedBox(
                    width: double.infinity,
                    child: ElevatedButton(
                      onPressed: _generatePlan,
                      style: ElevatedButton.styleFrom(
                        backgroundColor: AppColors.primaryPurple,
                        padding: const EdgeInsets.symmetric(vertical: 14),
                        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
                      ),
                      child: _isLoading
                          ? const SizedBox(width: 20, height: 20, child: CircularProgressIndicator(color: Colors.white, strokeWidth: 2))
                          : const Text('Optimize Packing', style: TextStyle(color: Colors.white, fontWeight: FontWeight.w700)),
                    ),
                  ),
                ],
              ),
            ),
            if (_plan != null && !_isLoading) ...[
              const SizedBox(height: 28),
              _sectionLabel('PACKING PLAN'),
              const SizedBox(height: 12),
              Container(
                padding: const EdgeInsets.all(20),
                decoration: BoxDecoration(gradient: AppColors.purpleGradient, borderRadius: BorderRadius.circular(20)),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceAround,
                  children: [
                    _planStat('Items', '${_plan!.totalItems}', Icons.work_outline_rounded),
                    Container(width: 1, height: 40, color: Colors.white.withValues(alpha: 0.3)),
                    _planStat('Outfits', '${_plan!.possibleOutfits}', Icons.auto_awesome_rounded),
                    Container(width: 1, height: 40, color: Colors.white.withValues(alpha: 0.3)),
                    _planStat('Ratio', '1:${(_plan!.possibleOutfits / (_plan!.totalItems > 0 ? _plan!.totalItems : 1)).toStringAsFixed(1)}', Icons.calculate_rounded),
                  ],
                ),
              ),
              const SizedBox(height: 20),
              _sectionLabel('ITEMS TO PACK'),
              const SizedBox(height: 12),
              GridView.builder(
                shrinkWrap: true,
                physics: const NeverScrollableScrollPhysics(),
                gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(crossAxisCount: 3, crossAxisSpacing: 10, mainAxisSpacing: 10, childAspectRatio: 0.8),
                itemCount: _plan!.items.length,
                itemBuilder: (_, i) {
                  final item = _plan!.items[i];
                  return Container(
                    decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(12), border: Border.all(color: AppColors.borderLight)),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        Expanded(child: ClipRRect(borderRadius: const BorderRadius.vertical(top: Radius.circular(12)), child: ClothingImage(imagePath: item.imagePath))),
                        Padding(
                          padding: const EdgeInsets.all(6),
                          child: Text(item.name, style: const TextStyle(fontSize: 10, fontWeight: FontWeight.w600, color: AppColors.textPrimary), maxLines: 1, overflow: TextOverflow.ellipsis, textAlign: TextAlign.center),
                        ),
                      ],
                    ),
                  );
                },
              ),
            ],
            const SizedBox(height: 30),
          ],
        ),
      ),
    );
  }

  Widget _planStat(String label, String value, IconData icon) {
    return Column(
      children: [
        Icon(icon, color: Colors.white70, size: 20),
        const SizedBox(height: 4),
        Text(value, style: const TextStyle(color: Colors.white, fontWeight: FontWeight.w900, fontSize: 20)),
        Text(label, style: const TextStyle(color: Colors.white70, fontSize: 11)),
      ],
    );
  }

  Widget _sectionLabel(String text) => Text(text, style: const TextStyle(fontSize: 12, fontWeight: FontWeight.w700, color: AppColors.textMuted, letterSpacing: 1.5));
}
