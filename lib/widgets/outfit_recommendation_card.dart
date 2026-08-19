import 'package:flutter/material.dart';
import '../constants/app_colors.dart';
import '../models/wardrobe_item.dart';

/// Card row displaying a recommended outfit item with icon and description.
class OutfitRecommendationCard extends StatelessWidget {
  final RecommendedItem item;

  const OutfitRecommendationCard({super.key, required this.item});

  IconData _iconForCategory(String category) {
    switch (category) {
      case 'Tops':
        return Icons.checkroom_rounded;
      case 'Jeans':
        return Icons.style_rounded;
      case 'Shoes':
        return Icons.do_not_step_rounded;
      case 'Bags':
        return Icons.shopping_bag_rounded;
      default:
        return Icons.star_rounded;
    }
  }

  Color _colorForCategory(String category) {
    switch (category) {
      case 'Tops':
        return AppColors.primaryPurple;
      case 'Jeans':
        return const Color(0xFF2563EB);
      case 'Shoes':
        return const Color(0xFF0891B2);
      case 'Bags':
        return const Color(0xFF7C3AED);
      default:
        return AppColors.primaryPurple;
    }
  }

  Color _bgForCategory(String category) {
    switch (category) {
      case 'Tops':
        return AppColors.primaryPurpleBg;
      case 'Jeans':
        return const Color(0xFFEFF6FF);
      case 'Shoes':
        return const Color(0xFFE0F2FE);
      case 'Bags':
        return const Color(0xFFF3E8FF);
      default:
        return AppColors.primaryPurpleBg;
    }
  }

  @override
  Widget build(BuildContext context) {
    final color = _colorForCategory(item.category);
    final bg = _bgForCategory(item.category);
    final icon = _iconForCategory(item.category);

    return Container(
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
          Container(
            width: 42,
            height: 42,
            decoration: BoxDecoration(
              color: bg,
              borderRadius: BorderRadius.circular(12),
            ),
            child: Icon(icon, color: color, size: 22),
          ),
          const SizedBox(width: 14),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  item.title,
                  style: const TextStyle(
                    fontSize: 14,
                    fontWeight: FontWeight.w600,
                    color: AppColors.textPrimary,
                  ),
                ),
                const SizedBox(height: 2),
                Text(
                  item.subtitle,
                  style: const TextStyle(
                    fontSize: 12,
                    color: AppColors.textMuted,
                  ),
                ),
              ],
            ),
          ),
          Container(
            padding:
                const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
            decoration: BoxDecoration(
              color: bg,
              borderRadius: BorderRadius.circular(8),
            ),
            child: Text(
              item.category,
              style: TextStyle(
                fontSize: 11,
                fontWeight: FontWeight.w600,
                color: color,
              ),
            ),
          ),
        ],
      ),
    );
  }
}
