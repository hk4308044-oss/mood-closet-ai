import 'package:flutter/material.dart';
import '../../constants/app_colors.dart';

/// Feature #13 — Outfit Rescue: Quick fixes for common wardrobe malfunctions.
class OutfitRescueScreen extends StatefulWidget {
  const OutfitRescueScreen({super.key});

  @override
  State<OutfitRescueScreen> createState() => _OutfitRescueScreenState();
}

class _OutfitRescueScreenState extends State<OutfitRescueScreen> {
  final List<Map<String, String>> _rescues = [
    {
      'title': 'Coffee Stain',
      'icon': '☕',
      'solution': 'Blot (don\'t rub) with cold water immediately. If available, use a bit of club soda or a stain remover pen. Avoid hot water as it sets the stain.'
    },
    {
      'title': 'Wrinkled Shirt',
      'icon': '👕',
      'solution': 'No iron? Hang it in the bathroom while you take a hot shower (steam works magic). Alternatively, lightly mist with water and blow-dry on medium heat.'
    },
    {
      'title': 'Static Cling',
      'icon': '⚡',
      'solution': 'Rub a dryer sheet over the clothing. If you don\'t have one, lightly mist your hands with water or apply a tiny bit of lotion and gently smooth over the fabric.'
    },
    {
      'title': 'Deodorant Marks',
      'icon': '🧴',
      'solution': 'Rub the stain vigorously with another part of the same fabric, or use a dry sponge/makeup wipe to buff it out.'
    },
    {
      'title': 'Stuck Zipper',
      'icon': '🤐',
      'solution': 'Rub a bar of soap, lip balm, or a graphite pencil over the teeth of the zipper to lubricate it, then gently pull.'
    },
  ];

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
        title: const Text('Outfit Rescue',
            style: TextStyle(color: AppColors.textPrimary, fontWeight: FontWeight.w800, fontSize: 20)),
      ),
      body: ListView.separated(
        padding: const EdgeInsets.all(20),
        itemCount: _rescues.length,
        separatorBuilder: (_, __) => const SizedBox(height: 16),
        itemBuilder: (_, i) {
          final r = _rescues[i];
          return Container(
            padding: const EdgeInsets.all(20),
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(20),
              border: Border.all(color: AppColors.borderLight),
              boxShadow: [BoxShadow(color: Colors.black.withValues(alpha: 0.04), blurRadius: 10)],
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Text(r['icon']!, style: const TextStyle(fontSize: 24)),
                    const SizedBox(width: 12),
                    Expanded(child: Text(r['title']!, style: const TextStyle(fontWeight: FontWeight.w700, fontSize: 16, color: AppColors.textPrimary))),
                  ],
                ),
                const SizedBox(height: 12),
                Container(
                  padding: const EdgeInsets.all(12),
                  decoration: BoxDecoration(
                    color: AppColors.primaryPurpleBg,
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Icon(Icons.build_circle_rounded, color: AppColors.primaryPurple, size: 20),
                      const SizedBox(width: 10),
                      Expanded(child: Text(r['solution']!, style: const TextStyle(fontSize: 13, color: AppColors.textPrimary, height: 1.4))),
                    ],
                  ),
                ),
              ],
            ),
          );
        },
      ),
    );
  }
}
