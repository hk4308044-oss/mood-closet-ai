import 'package:flutter/material.dart';
import '../../constants/app_colors.dart';
import '../../models/clothing_item.dart';
import '../../services/wardrobe_service.dart';
import '../../widgets/clothing_image.dart';
import '../../widgets/item_detail_sheet.dart';

/// Feature #8 — Emergency Style Mode: one-tap instant outfits.
class EmergencyStyleScreen extends StatefulWidget {
  const EmergencyStyleScreen({super.key});

  @override
  State<EmergencyStyleScreen> createState() => _EmergencyStyleScreenState();
}

class _EmergencyStyleScreenState extends State<EmergencyStyleScreen>
    with SingleTickerProviderStateMixin {
  late AnimationController _revealCtrl;
  late Animation<double> _scaleAnim;
  late Animation<double> _fadeAnim;

  bool _isGenerating = false;
  List<ClothingItem> _generatedOutfit = [];
  String _currentEmergency = '';

  final List<Map<String, String>> _emergencies = [
    {'title': 'Late for Work', 'icon': '🏃‍♀️', 'occ': 'Office', 'mood': 'Formal', 'weather': 'Sunny'},
    {'title': 'Unexpected Meeting', 'icon': '💼', 'occ': 'Office', 'mood': 'Confident', 'weather': 'Pleasant'},
    {'title': 'Surprise Party', 'icon': '🎉', 'occ': 'Party', 'mood': 'Happy', 'weather': 'Warm'},
    {'title': 'Emergency Travel', 'icon': '✈️', 'occ': 'Casual', 'mood': 'Casual', 'weather': 'Pleasant'},
    {'title': 'Last-Minute Date', 'icon': '🍷', 'occ': 'Romantic', 'mood': 'Romantic', 'weather': 'Pleasant'},
  ];

  @override
  void initState() {
    super.initState();
    _revealCtrl = AnimationController(vsync: this, duration: const Duration(milliseconds: 800));
    _scaleAnim = Tween<double>(begin: 0.8, end: 1.0).animate(CurvedAnimation(parent: _revealCtrl, curve: Curves.elasticOut));
    _fadeAnim = CurvedAnimation(parent: _revealCtrl, curve: Curves.easeIn);
  }

  @override
  void dispose() {
    _revealCtrl.dispose();
    super.dispose();
  }

  Future<void> _triggerEmergency(Map<String, String> emergency) async {
    setState(() {
      _isGenerating = true;
      _currentEmergency = emergency['title']!;
      _generatedOutfit = [];
    });
    _revealCtrl.reset();

    // Simulate intense fast AI generation
    await Future.delayed(const Duration(milliseconds: 1500));

    if (mounted) {
      final outfit = WardrobeService.instance.generateOutfit(
        occasion: emergency['occ']!,
        mood: emergency['mood']!,
        weather: emergency['weather']!,
      );
      setState(() {
        _isGenerating = false;
        _generatedOutfit = outfit;
      });
      _revealCtrl.forward();
    }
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
        title: const Text('Emergency Style',
            style: TextStyle(color: AppColors.textPrimary, fontWeight: FontWeight.w800, fontSize: 20)),
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.symmetric(horizontal: 20),
        child: Column(
          children: [
            const SizedBox(height: 10),
            const Text('Need an outfit RIGHT NOW? Tap your emergency.',
                style: TextStyle(color: AppColors.textSecondary, fontSize: 14)),
            const SizedBox(height: 24),

            if (!_isGenerating && _generatedOutfit.isEmpty)
              ..._emergencies.map((e) => _emergencyButton(e)),

            if (_isGenerating)
              SizedBox(
                height: 300,
                child: Center(
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      const CircularProgressIndicator(color: AppColors.logoutRed),
                      const SizedBox(height: 20),
                      Text('Generating $_currentEmergency Outfit...',
                          style: const TextStyle(fontWeight: FontWeight.w700, fontSize: 16, color: AppColors.textPrimary)),
                      const SizedBox(height: 8),
                      const Text('Scanning wardrobe at lightning speed ⚡',
                          style: TextStyle(color: AppColors.textSecondary, fontSize: 13)),
                    ],
                  ),
                ),
              ),

            if (!_isGenerating && _generatedOutfit.isNotEmpty)
              ScaleTransition(
                scale: _scaleAnim,
                child: FadeTransition(
                  opacity: _fadeAnim,
                  child: Column(
                    children: [
                      Container(
                        width: double.infinity,
                        padding: const EdgeInsets.all(24),
                        decoration: BoxDecoration(
                          gradient: const LinearGradient(colors: [AppColors.logoutRed, Color(0xFF991B1B)]),
                          borderRadius: BorderRadius.circular(24),
                          boxShadow: [BoxShadow(color: AppColors.logoutRed.withValues(alpha: 0.4), blurRadius: 20, offset: const Offset(0, 8))],
                        ),
                        child: Column(
                          children: [
                            const Text('🚨 EMERGENCY SOLVED', style: TextStyle(color: Colors.white70, fontWeight: FontWeight.w800, fontSize: 12, letterSpacing: 2)),
                            const SizedBox(height: 8),
                            Text(_currentEmergency, style: const TextStyle(color: Colors.white, fontWeight: FontWeight.w900, fontSize: 28)),
                            const SizedBox(height: 24),
                            ..._generatedOutfit.map((item) => Padding(
                                  padding: const EdgeInsets.only(bottom: 12),
                                  child: GestureDetector(
                                    onTap: () => ItemDetailSheet.show(context, item),
                                    child: Container(
                                      padding: const EdgeInsets.all(12),
                                      decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(16)),
                                      child: Row(
                                        children: [
                                          ClothingImage(imagePath: item.imagePath, width: 50, height: 50, borderRadius: BorderRadius.circular(10)),
                                          const SizedBox(width: 12),
                                          Expanded(
                                            child: Column(
                                              crossAxisAlignment: CrossAxisAlignment.start,
                                              children: [
                                                Text(item.name, style: const TextStyle(fontWeight: FontWeight.w700, color: AppColors.textPrimary, fontSize: 14)),
                                                Text(item.category, style: const TextStyle(color: AppColors.textSecondary, fontSize: 12)),
                                              ],
                                            ),
                                          ),
                                        ],
                                      ),
                                    ),
                                  ),
                                )),
                          ],
                        ),
                      ),
                      const SizedBox(height: 24),
                      Row(
                        children: [
                          Expanded(
                            child: OutlinedButton(
                              onPressed: () => setState(() => _generatedOutfit = []),
                              style: OutlinedButton.styleFrom(
                                foregroundColor: AppColors.textPrimary,
                                side: const BorderSide(color: AppColors.borderLight),
                                padding: const EdgeInsets.symmetric(vertical: 16),
                                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
                              ),
                              child: const Text('Cancel', style: TextStyle(fontWeight: FontWeight.w700)),
                            ),
                          ),
                          const SizedBox(width: 12),
                          Expanded(
                            child: ElevatedButton(
                              onPressed: () {
                                ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Go get dressed! 🏃‍♀️')));
                                Navigator.pop(context);
                              },
                              style: ElevatedButton.styleFrom(
                                backgroundColor: AppColors.matchGreen,
                                padding: const EdgeInsets.symmetric(vertical: 16),
                                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
                              ),
                              child: const Text('Wear This', style: TextStyle(fontWeight: FontWeight.w700, color: Colors.white)),
                            ),
                          ),
                        ],
                      ),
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

  Widget _emergencyButton(Map<String, String> e) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 12),
      child: InkWell(
        onTap: () => _triggerEmergency(e),
        borderRadius: BorderRadius.circular(20),
        child: Container(
          padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 16),
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(20),
            border: Border.all(color: AppColors.logoutRed.withValues(alpha: 0.3)),
            boxShadow: [BoxShadow(color: AppColors.logoutRed.withValues(alpha: 0.05), blurRadius: 10)],
          ),
          child: Row(
            children: [
              Container(
                width: 50, height: 50,
                decoration: const BoxDecoration(color: AppColors.logoutRedBg, shape: BoxShape.circle),
                child: Center(child: Text(e['icon']!, style: const TextStyle(fontSize: 24))),
              ),
              const SizedBox(width: 16),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(e['title']!, style: const TextStyle(fontWeight: FontWeight.w800, fontSize: 16, color: AppColors.textPrimary)),
                    const SizedBox(height: 2),
                    Text('1-Tap Generate', style: TextStyle(fontSize: 12, color: AppColors.logoutRed.withValues(alpha: 0.8), fontWeight: FontWeight.w600)),
                  ],
                ),
              ),
              const Icon(Icons.arrow_forward_ios_rounded, color: AppColors.textMuted, size: 16),
            ],
          ),
        ),
      ),
    );
  }
}
