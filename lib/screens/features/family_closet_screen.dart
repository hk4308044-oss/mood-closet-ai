import 'package:flutter/material.dart';
import '../../constants/app_colors.dart';
import '../../services/outfit_memory_service.dart';

/// Feature #9 — Family Closet: multi-profile wardrobe management.
class FamilyClosetScreen extends StatefulWidget {
  const FamilyClosetScreen({super.key});

  @override
  State<FamilyClosetScreen> createState() => _FamilyClosetScreenState();
}

class _FamilyClosetScreenState extends State<FamilyClosetScreen> {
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
        title: const Text('Family Closet',
            style: TextStyle(color: AppColors.textPrimary, fontWeight: FontWeight.w800, fontSize: 20)),
        actions: [
          IconButton(
            icon: const Icon(Icons.person_add_alt_1_rounded, color: AppColors.primaryPurple),
            onPressed: () {
              ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Add family member coming soon')));
            },
          )
        ],
      ),
      body: ListenableBuilder(
        listenable: OutfitMemoryService.instance,
        builder: (context, _) {
          final members = OutfitMemoryService.instance.familyMembers;
          final active = OutfitMemoryService.instance.activeMember;

          return Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // ── Member Switcher ──
              Container(
                height: 100,
                padding: const EdgeInsets.symmetric(vertical: 10),
                decoration: BoxDecoration(
                  color: Colors.white,
                  border: const Border(bottom: BorderSide(color: AppColors.borderLight)),
                  boxShadow: [BoxShadow(color: Colors.black.withValues(alpha: 0.02), blurRadius: 4, offset: const Offset(0, 2))],
                ),
                child: ListView.separated(
                  padding: const EdgeInsets.symmetric(horizontal: 20),
                  scrollDirection: Axis.horizontal,
                  itemCount: members.length,
                  separatorBuilder: (_, __) => const SizedBox(width: 16),
                  itemBuilder: (_, i) {
                    final m = members[i];
                    final isActive = active?.id == m.id;
                    return GestureDetector(
                      onTap: () => OutfitMemoryService.instance.setActiveMember(m.id),
                      child: Column(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          Container(
                            width: 56, height: 56,
                            decoration: BoxDecoration(
                              color: Color(m.avatarColorValue).withValues(alpha: 0.2),
                              shape: BoxShape.circle,
                              border: Border.all(
                                color: isActive ? Color(m.avatarColorValue) : Colors.transparent,
                                width: 2,
                              ),
                            ),
                            child: Center(child: Text(m.avatarEmoji, style: const TextStyle(fontSize: 28))),
                          ),
                          const SizedBox(height: 6),
                          Text(
                            m.name.split(' ').first,
                            style: TextStyle(
                              fontSize: 12,
                              fontWeight: isActive ? FontWeight.w800 : FontWeight.w600,
                              color: isActive ? AppColors.textPrimary : AppColors.textSecondary,
                            ),
                          ),
                        ],
                      ),
                    );
                  },
                ),
              ),

              const SizedBox(height: 20),

              // ── Sharing Banner ──
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 20),
                child: Container(
                  padding: const EdgeInsets.all(16),
                  decoration: BoxDecoration(
                    color: AppColors.matchGreenBg,
                    borderRadius: BorderRadius.circular(16),
                    border: Border.all(color: AppColors.matchGreen.withValues(alpha: 0.3)),
                  ),
                  child: Row(
                    children: [
                      const Text('🤝', style: TextStyle(fontSize: 28)),
                      const SizedBox(width: 12),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            const Text('Outfit Sharing Active', style: TextStyle(fontWeight: FontWeight.w700, color: AppColors.matchGreen, fontSize: 14)),
                            Text('You can borrow items from ${members.where((m) => m.id != 'me').map((m) => m.name.split(' ').first).join(' & ')}.',
                                style: const TextStyle(fontSize: 12, color: Color(0xFF065F46))),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),
              ),

              const SizedBox(height: 24),

              // ── Content ──
              Expanded(
                child: Center(
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Text(active?.avatarEmoji ?? '', style: const TextStyle(fontSize: 80)),
                      const SizedBox(height: 16),
                      Text('${active?.name ?? ''}\'s Closet',
                          style: const TextStyle(fontWeight: FontWeight.w800, fontSize: 24, color: AppColors.textPrimary)),
                      const SizedBox(height: 8),
                      Text('${active?.wardrobeItemIds.length ?? 0} items managed in this profile',
                          style: const TextStyle(color: AppColors.textSecondary, fontSize: 14)),
                      const SizedBox(height: 24),
                      ElevatedButton(
                        onPressed: () {},
                        style: ElevatedButton.styleFrom(
                          backgroundColor: AppColors.primaryPurple,
                          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
                          padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 12),
                        ),
                        child: const Text('Manage Wardrobe', style: TextStyle(color: Colors.white, fontWeight: FontWeight.w700)),
                      ),
                    ],
                  ),
                ),
              ),
            ],
          );
        },
      ),
    );
  }
}
