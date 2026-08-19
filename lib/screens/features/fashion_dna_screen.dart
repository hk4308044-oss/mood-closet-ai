import 'package:flutter/material.dart';
import '../../constants/app_colors.dart';
import '../../services/features_service.dart';
import '../../services/wardrobe_service.dart';

/// Feature #4 — AI Fashion DNA: personality analysis and style profile reveal.
class FashionDnaScreen extends StatefulWidget {
  const FashionDnaScreen({super.key});

  @override
  State<FashionDnaScreen> createState() => _FashionDnaScreenState();
}

class _FashionDnaScreenState extends State<FashionDnaScreen>
    with TickerProviderStateMixin {
  late AnimationController _revealController;
  late AnimationController _traitController;
  late Animation<double> _revealAnim;
  late Animation<double> _scaleAnim;
  bool _revealed = false;

  @override
  void initState() {
    super.initState();
    _revealController = AnimationController(vsync: this, duration: const Duration(milliseconds: 1000));
    _traitController = AnimationController(vsync: this, duration: const Duration(milliseconds: 1500));
    _revealAnim = CurvedAnimation(parent: _revealController, curve: Curves.easeOut);
    _scaleAnim = Tween<double>(begin: 0.5, end: 1.0).animate(
        CurvedAnimation(parent: _revealController, curve: Curves.elasticOut));

    Future.delayed(const Duration(milliseconds: 300), () {
      if (mounted) {
        _revealController.forward();
        _traitController.forward();
        setState(() => _revealed = true);
      }
    });
  }

  @override
  void dispose() {
    _revealController.dispose();
    _traitController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final items = WardrobeService.instance.items.toList();
    final dna = FeaturesService.instance.analyzeFashionDNA(items);

    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        backgroundColor: Colors.transparent,
        elevation: 0,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back_ios_rounded, color: AppColors.textPrimary),
          onPressed: () => Navigator.pop(context),
        ),
        title: const Text('AI Fashion DNA',
            style: TextStyle(color: AppColors.textPrimary, fontWeight: FontWeight.w800, fontSize: 20)),
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.symmetric(horizontal: 20),
        child: Column(
          children: [
            const SizedBox(height: 16),

            // ── DNA Reveal Card ──
            ScaleTransition(
              scale: _scaleAnim,
              child: FadeTransition(
                opacity: _revealAnim,
                child: Container(
                  width: double.infinity,
                  padding: const EdgeInsets.all(28),
                  decoration: BoxDecoration(
                    gradient: const LinearGradient(
                      begin: Alignment.topLeft,
                      end: Alignment.bottomRight,
                      colors: [Color(0xFF6B21A8), Color(0xFF8B5CF6), Color(0xFFEC4899)],
                    ),
                    borderRadius: BorderRadius.circular(28),
                    boxShadow: [BoxShadow(
                        color: AppColors.primaryPurple.withValues(alpha: 0.4),
                        blurRadius: 24, offset: const Offset(0, 10))],
                  ),
                  child: Column(
                    children: [
                      Text(dna.emoji, style: const TextStyle(fontSize: 60)),
                      const SizedBox(height: 12),
                      const Text('Your Fashion DNA',
                          style: TextStyle(color: Colors.white70, fontSize: 14, letterSpacing: 1.2)),
                      const SizedBox(height: 8),
                      Text(dna.persona,
                          style: const TextStyle(
                              color: Colors.white,
                              fontSize: 28,
                              fontWeight: FontWeight.w900,
                              letterSpacing: -0.5)),
                      const SizedBox(height: 10),
                      Container(
                        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                        decoration: BoxDecoration(
                          color: Colors.white.withValues(alpha: 0.2),
                          borderRadius: BorderRadius.circular(20),
                        ),
                        child: Text(dna.tagline,
                            textAlign: TextAlign.center,
                            style: const TextStyle(color: Colors.white, fontSize: 13)),
                      ),
                    ],
                  ),
                ),
              ),
            ),

            const SizedBox(height: 28),

            // ── Style Traits ──
            _sectionLabel('STYLE TRAITS'),
            const SizedBox(height: 12),
            Container(
              padding: const EdgeInsets.all(20),
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(20),
                boxShadow: [BoxShadow(color: Colors.black.withValues(alpha: 0.05), blurRadius: 12)],
              ),
              child: Column(
                children: dna.traits.entries.map((entry) {
                  return _traitBar(entry.key, entry.value, _traitController);
                }).toList(),
              ),
            ),

            const SizedBox(height: 24),

            // ── Top Colors ──
            _sectionLabel('YOUR SIGNATURE COLORS'),
            const SizedBox(height: 12),
            FadeTransition(
              opacity: _revealAnim,
              child: Row(
                children: dna.topColors.map((color) {
                  return Expanded(
                    child: Container(
                      margin: const EdgeInsets.symmetric(horizontal: 4),
                      padding: const EdgeInsets.symmetric(vertical: 14),
                      decoration: BoxDecoration(
                        color: Colors.white,
                        borderRadius: BorderRadius.circular(16),
                        boxShadow: [BoxShadow(color: Colors.black.withValues(alpha: 0.05), blurRadius: 8)],
                      ),
                      child: Column(
                        children: [
                          Container(
                            width: 40, height: 40,
                            decoration: BoxDecoration(
                              color: _nameToColor(color).withValues(alpha: 0.3),
                              shape: BoxShape.circle,
                            ),
                            child: Center(child: Text('🎨', style: const TextStyle(fontSize: 18))),
                          ),
                          const SizedBox(height: 8),
                          Text(color, style: const TextStyle(
                              fontSize: 12, fontWeight: FontWeight.w700, color: AppColors.textPrimary),
                              textAlign: TextAlign.center),
                        ],
                      ),
                    ),
                  );
                }).toList(),
              ),
            ),

            const SizedBox(height: 24),

            // ── Inspiration Board ──
            _sectionLabel('STYLE INSPIRATION'),
            const SizedBox(height: 12),
            FadeTransition(
              opacity: _revealAnim,
              child: _inspirationBoard(dna.persona),
            ),

            const SizedBox(height: 30),
          ],
        ),
      ),
    );
  }

  Widget _traitBar(String label, double percent, AnimationController ctrl) {
    final p = (percent / 100).clamp(0.0, 1.0);
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 8),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(label, style: const TextStyle(fontWeight: FontWeight.w600, fontSize: 14, color: AppColors.textPrimary)),
              Text('${percent.toInt()}%', style: const TextStyle(fontWeight: FontWeight.w700, color: AppColors.primaryPurple)),
            ],
          ),
          const SizedBox(height: 6),
          AnimatedBuilder(
            animation: ctrl,
            builder: (_, __) => ClipRRect(
              borderRadius: BorderRadius.circular(8),
              child: LinearProgressIndicator(
                value: ctrl.value * p,
                minHeight: 8,
                backgroundColor: AppColors.borderLight,
                valueColor: const AlwaysStoppedAnimation<Color>(AppColors.primaryPurple),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _inspirationBoard(String persona) {
    final inspirations = _getInspirations(persona);
    return GridView.builder(
      shrinkWrap: true,
      physics: const NeverScrollableScrollPhysics(),
      gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
        crossAxisCount: 2,
        crossAxisSpacing: 12,
        mainAxisSpacing: 12,
        childAspectRatio: 1.1,
      ),
      itemCount: inspirations.length,
      itemBuilder: (_, i) {
        final insp = inspirations[i];
        return Container(
          padding: const EdgeInsets.all(16),
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(18),
            boxShadow: [BoxShadow(color: Colors.black.withValues(alpha: 0.05), blurRadius: 8)],
          ),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Text(insp['emoji']!, style: const TextStyle(fontSize: 36)),
              const SizedBox(height: 8),
              Text(insp['style']!, style: const TextStyle(fontWeight: FontWeight.w700, fontSize: 13, color: AppColors.textPrimary), textAlign: TextAlign.center),
              const SizedBox(height: 4),
              Text(insp['tip']!, style: const TextStyle(fontSize: 11, color: AppColors.textSecondary), textAlign: TextAlign.center),
            ],
          ),
        );
      },
    );
  }

  List<Map<String, String>> _getInspirations(String persona) {
    if (persona.contains('Professional')) {
      return [
        {'emoji': '👔', 'style': 'Tailored Blazer', 'tip': 'Classic power move'},
        {'emoji': '👞', 'style': 'Oxford Shoes', 'tip': 'Always polished'},
        {'emoji': '⌚', 'style': 'Dress Watch', 'tip': 'Refined accessory'},
        {'emoji': '🎽', 'style': 'Crisp Shirt', 'tip': 'Timeless essential'},
      ];
    } else if (persona.contains('Elegant')) {
      return [
        {'emoji': '👗', 'style': 'Silk Dress', 'tip': 'Effortless grace'},
        {'emoji': '👠', 'style': 'Stiletto Heels', 'tip': 'Elevate any look'},
        {'emoji': '💍', 'style': 'Fine Jewelry', 'tip': 'Subtle luxury'},
        {'emoji': '👜', 'style': 'Designer Clutch', 'tip': 'Statement piece'},
      ];
    } else if (persona.contains('Streetwear')) {
      return [
        {'emoji': '👟', 'style': 'Limited Sneakers', 'tip': 'The foundation'},
        {'emoji': '🧢', 'style': 'Streetwear Cap', 'tip': 'Urban essential'},
        {'emoji': '🧥', 'style': 'Oversized Jacket', 'tip': 'Bold silhouette'},
        {'emoji': '👖', 'style': 'Cargo Pants', 'tip': 'Functional style'},
      ];
    } else {
      return [
        {'emoji': '🤍', 'style': 'White Basics', 'tip': 'Clean & fresh'},
        {'emoji': '🖤', 'style': 'Black Staples', 'tip': 'Always chic'},
        {'emoji': '👕', 'style': 'Quality Tee', 'tip': 'Invest in basics'},
        {'emoji': '👟', 'style': 'Clean Sneakers', 'tip': 'Casual elegance'},
      ];
    }
  }

  Color _nameToColor(String name) {
    switch (name.toLowerCase()) {
      case 'blue': return Colors.blue;
      case 'red': return Colors.red;
      case 'green': return Colors.green;
      case 'pink': return Colors.pink;
      case 'purple': return Colors.purple;
      case 'yellow': return Colors.amber;
      case 'grey': return Colors.grey;
      default: return AppColors.primaryPurple;
    }
  }

  Widget _sectionLabel(String text) => Text(text,
      style: const TextStyle(fontSize: 12, fontWeight: FontWeight.w700, color: AppColors.textMuted, letterSpacing: 1.5));
}
