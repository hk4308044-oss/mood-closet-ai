import 'package:flutter/material.dart';
import '../constants/app_colors.dart';
import '../models/clothing_item.dart';
import '../services/wardrobe_service.dart';
import 'add_edit_item_sheet.dart';
import 'clothing_image.dart';

/// Modal sheet displaying full details of a clothing item with edit/delete/favorite actions.
class ItemDetailSheet extends StatelessWidget {
  final ClothingItem item;

  const ItemDetailSheet({super.key, required this.item});

  static Future<void> show(BuildContext context, ClothingItem item) {
    return showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (context) => ItemDetailSheet(item: item),
    );
  }

  void _confirmDelete(BuildContext context) {
    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
        title: const Text('Delete Item', style: TextStyle(fontWeight: FontWeight.w700)),
        content: Text('Are you sure you want to remove "${item.name}" from your wardrobe?'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx),
            child: const Text('Cancel', style: TextStyle(color: AppColors.textSecondary)),
          ),
          ElevatedButton(
            onPressed: () {
              WardrobeService.instance.deleteItem(item.id);
              Navigator.pop(ctx); // Close dialog
              Navigator.pop(context); // Close sheet
              ScaffoldMessenger.of(context).showSnackBar(
                const SnackBar(
                  content: Text('Item deleted from wardrobe.'),
                  backgroundColor: AppColors.logoutRed,
                ),
              );
            },
            style: ElevatedButton.styleFrom(
              backgroundColor: AppColors.logoutRed,
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
            ),
            child: const Text('Delete', style: TextStyle(color: Colors.white, fontWeight: FontWeight.w700)),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: WardrobeService.instance,
      builder: (context, _) {
        // Fetch fresh copy from service
        final freshItem = WardrobeService.instance.items.firstWhere(
          (e) => e.id == item.id,
          orElse: () => item,
        );

        return Container(
          decoration: const BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.vertical(top: Radius.circular(28)),
          ),
          padding: const EdgeInsets.fromLTRB(22, 16, 22, 28),
          child: SingleChildScrollView(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisSize: MainAxisSize.min,
              children: [
                // Top handle
                Center(
                  child: Container(
                    width: 44,
                    height: 5,
                    decoration: BoxDecoration(
                      color: AppColors.borderLight,
                      borderRadius: BorderRadius.circular(10),
                    ),
                  ),
                ),
                const SizedBox(height: 16),

                // Top Bar: Close, Edit, Favorite, Delete
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    IconButton(
                      onPressed: () => Navigator.pop(context),
                      icon: const Icon(Icons.close_rounded, color: AppColors.textMuted),
                    ),
                    Row(
                      children: [
                        IconButton(
                          onPressed: () => WardrobeService.instance.toggleFavorite(freshItem.id),
                          icon: Icon(
                            freshItem.isFavorite ? Icons.favorite_rounded : Icons.favorite_border_rounded,
                            color: freshItem.isFavorite ? AppColors.accentPink : AppColors.textMuted,
                          ),
                        ),
                        IconButton(
                          onPressed: () {
                            Navigator.pop(context);
                            AddEditItemSheet.show(context, itemToEdit: freshItem);
                          },
                          icon: const Icon(Icons.edit_outlined, color: AppColors.primaryPurple),
                        ),
                        IconButton(
                          onPressed: () => _confirmDelete(context),
                          icon: const Icon(Icons.delete_outline_rounded, color: AppColors.logoutRed),
                        ),
                      ],
                    ),
                  ],
                ),

                const SizedBox(height: 12),

                // Image Hero preview
                Center(
                  child: Container(
                    width: 220,
                    height: 200,
                    decoration: BoxDecoration(
                      borderRadius: BorderRadius.circular(24),
                      color: AppColors.primaryPurpleBg,
                      boxShadow: [
                        BoxShadow(
                          color: Colors.black.withValues(alpha: 0.1),
                          blurRadius: 18,
                          offset: const Offset(0, 6),
                        ),
                      ],
                    ),
                    child: ClothingImage(
                      imagePath: freshItem.imagePath,
                      fit: BoxFit.cover,
                      borderRadius: BorderRadius.circular(24),
                    ),
                  ),
                ),

                const SizedBox(height: 24),

                // Title & Favorite badge
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            freshItem.name,
                            style: const TextStyle(
                              fontSize: 22,
                              fontWeight: FontWeight.w800,
                              color: AppColors.textPrimary,
                            ),
                          ),
                          const SizedBox(height: 4),
                          Text(
                            '${freshItem.brand} • ${freshItem.color}',
                            style: const TextStyle(
                              fontSize: 14,
                              color: AppColors.textSecondary,
                              fontWeight: FontWeight.w500,
                            ),
                          ),
                        ],
                      ),
                    ),
                    Container(
                      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 6),
                      decoration: BoxDecoration(
                        color: AppColors.primaryPurpleBg,
                        borderRadius: BorderRadius.circular(20),
                      ),
                      child: Text(
                        freshItem.category,
                        style: const TextStyle(
                          color: AppColors.primaryPurple,
                          fontWeight: FontWeight.w700,
                          fontSize: 12,
                        ),
                      ),
                    ),
                  ],
                ),

                const SizedBox(height: 20),

                // Details grid capsules
                Wrap(
                  spacing: 10,
                  runSpacing: 10,
                  children: [
                    _infoCapsule('Size', freshItem.size, Icons.straighten_rounded, AppColors.iconBlueBg, AppColors.primaryPurple),
                    _infoCapsule('Occasion', freshItem.occasion, Icons.event_rounded, AppColors.iconYellowBg, const Color(0xFFD97706)),
                    _infoCapsule('Season', freshItem.season, Icons.wb_sunny_rounded, AppColors.iconPinkBg, AppColors.accentPink),
                    _infoCapsule('Color', freshItem.color, Icons.palette_rounded, AppColors.iconTealBg, const Color(0xFF0D9488)),
                  ],
                ),

                if (freshItem.notes.isNotEmpty) ...[
                  const SizedBox(height: 20),
                  const Text(
                    'Notes',
                    style: TextStyle(
                      fontSize: 13,
                      fontWeight: FontWeight.w700,
                      color: AppColors.textMuted,
                      letterSpacing: 1.0,
                    ),
                  ),
                  const SizedBox(height: 6),
                  Container(
                    width: double.infinity,
                    padding: const EdgeInsets.all(14),
                    decoration: BoxDecoration(
                      color: AppColors.background,
                      borderRadius: BorderRadius.circular(14),
                      border: Border.all(color: AppColors.borderLight),
                    ),
                    child: Text(
                      freshItem.notes,
                      style: const TextStyle(
                        fontSize: 13,
                        color: AppColors.textPrimary,
                        height: 1.4,
                      ),
                    ),
                  ),
                ],

                const SizedBox(height: 24),

                // Edit Button
                SizedBox(
                  width: double.infinity,
                  height: 50,
                  child: OutlinedButton.icon(
                    onPressed: () {
                      Navigator.pop(context);
                      AddEditItemSheet.show(context, itemToEdit: freshItem);
                    },
                    icon: const Icon(Icons.edit_rounded, size: 18),
                    label: const Text('Edit Item Details', style: TextStyle(fontWeight: FontWeight.w700)),
                    style: OutlinedButton.styleFrom(
                      foregroundColor: AppColors.primaryPurple,
                      side: const BorderSide(color: AppColors.primaryPurple, width: 1.5),
                      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
                    ),
                  ),
                ),
              ],
            ),
          ),
        );
      },
    );
  }

  Widget _infoCapsule(String label, String value, IconData icon, Color bg, Color iconColor) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
      decoration: BoxDecoration(
        color: bg,
        borderRadius: BorderRadius.circular(14),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, size: 16, color: iconColor),
          const SizedBox(width: 8),
          Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(
                label,
                style: TextStyle(
                  fontSize: 10,
                  fontWeight: FontWeight.w600,
                  color: AppColors.textMuted,
                ),
              ),
              Text(
                value,
                style: const TextStyle(
                  fontSize: 12,
                  fontWeight: FontWeight.w700,
                  color: AppColors.textPrimary,
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}
