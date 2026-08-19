import 'package:flutter/material.dart';
import '../../constants/app_colors.dart';
import '../../services/outfit_memory_service.dart';

/// Feature #6 — Smart Laundry Assistant: clean/dirty tracking with wash instructions.
class LaundryAssistantScreen extends StatefulWidget {
  const LaundryAssistantScreen({super.key});

  @override
  State<LaundryAssistantScreen> createState() => _LaundryAssistantScreenState();
}

class _LaundryAssistantScreenState extends State<LaundryAssistantScreen>
    with SingleTickerProviderStateMixin {
  late TabController _tabController;
  late AnimationController _fadeCtrl;
  late Animation<double> _fade;

  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: 2, vsync: this);
    _fadeCtrl = AnimationController(vsync: this, duration: const Duration(milliseconds: 500));
    _fade = CurvedAnimation(parent: _fadeCtrl, curve: Curves.easeOut);
    _fadeCtrl.forward();
  }

  @override
  void dispose() {
    _tabController.dispose();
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
        title: const Text('Laundry Assistant',
            style: TextStyle(color: AppColors.textPrimary, fontWeight: FontWeight.w800, fontSize: 20)),
        bottom: TabBar(
          controller: _tabController,
          labelColor: AppColors.primaryPurple,
          unselectedLabelColor: AppColors.textSecondary,
          indicatorColor: AppColors.primaryPurple,
          indicatorWeight: 3,
          labelStyle: const TextStyle(fontWeight: FontWeight.w700, fontSize: 14),
          tabs: const [
            Tab(icon: Icon(Icons.local_laundry_service_rounded), text: 'Needs Washing'),
            Tab(icon: Icon(Icons.check_circle_rounded), text: 'Clean'),
          ],
        ),
      ),
      body: FadeTransition(
        opacity: _fade,
        child: ListenableBuilder(
          listenable: OutfitMemoryService.instance,
          builder: (context, _) {
            final dirty = OutfitMemoryService.instance.dirtyOutfits;
            final clean = OutfitMemoryService.instance.cleanOutfits;

            return TabBarView(
              controller: _tabController,
              children: [
                _buildList(dirty, isDirty: true),
                _buildList(clean, isDirty: false),
              ],
            );
          },
        ),
      ),
    );
  }

  Widget _buildList(List logs, {required bool isDirty}) {
    if (logs.isEmpty) {
      return Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(
              isDirty ? Icons.local_laundry_service_rounded : Icons.check_circle_outline_rounded,
              size: 60,
              color: AppColors.textMuted,
            ),
            const SizedBox(height: 14),
            Text(
              isDirty ? 'No items need washing 🎉' : 'No clean items tracked yet',
              style: const TextStyle(fontSize: 16, fontWeight: FontWeight.w700, color: AppColors.textPrimary),
            ),
          ],
        ),
      );
    }

    return ListView.separated(
      padding: const EdgeInsets.all(20),
      itemCount: logs.length,
      separatorBuilder: (_, __) => const SizedBox(height: 12),
      itemBuilder: (_, i) {
        final log = logs[i];
        return _laundryCard(log, isDirty: isDirty);
      },
    );
  }

  Widget _laundryCard(dynamic log, {required bool isDirty}) {
    final tips = _washTips(log.occasion ?? 'Casual');

    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(18),
        border: isDirty
            ? Border.all(color: AppColors.logoutRed.withValues(alpha: 0.3))
            : Border.all(color: AppColors.matchGreen.withValues(alpha: 0.3)),
        boxShadow: [BoxShadow(color: Colors.black.withValues(alpha: 0.05), blurRadius: 10)],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                width: 44, height: 44,
                decoration: BoxDecoration(
                  color: isDirty
                      ? AppColors.logoutRed.withValues(alpha: 0.1)
                      : AppColors.matchGreen.withValues(alpha: 0.1),
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Icon(
                  isDirty ? Icons.local_laundry_service_rounded : Icons.check_circle_rounded,
                  color: isDirty ? AppColors.logoutRed : AppColors.matchGreen,
                  size: 22,
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      log.occasion.isNotEmpty ? '${log.occasion} Outfit' : 'Outfit',
                      style: const TextStyle(fontWeight: FontWeight.w700, fontSize: 15, color: AppColors.textPrimary),
                    ),
                    Text('${log.wearCount} wear${log.wearCount == 1 ? '' : 's'} • ${log.daysSinceWorn}d ago',
                        style: const TextStyle(fontSize: 12, color: AppColors.textSecondary)),
                  ],
                ),
              ),
              GestureDetector(
                onTap: () => OutfitMemoryService.instance.toggleWashing(log.id),
                child: Container(
                  padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                  decoration: BoxDecoration(
                    color: isDirty ? AppColors.matchGreen : AppColors.logoutRed,
                    borderRadius: BorderRadius.circular(10),
                  ),
                  child: Text(
                    isDirty ? 'Mark Clean' : 'Dirty',
                    style: const TextStyle(color: Colors.white, fontSize: 12, fontWeight: FontWeight.w700),
                  ),
                ),
              ),
            ],
          ),
          if (isDirty && tips.isNotEmpty) ...[
            const SizedBox(height: 12),
            Container(
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                color: const Color(0xFFFEF3C7),
                borderRadius: BorderRadius.circular(10),
              ),
              child: Row(
                children: [
                  const Text('🧺', style: TextStyle(fontSize: 16)),
                  const SizedBox(width: 8),
                  Expanded(
                    child: Text(tips, style: const TextStyle(fontSize: 12, color: Color(0xFF92400E))),
                  ),
                ],
              ),
            ),
          ],
        ],
      ),
    );
  }

  String _washTips(String occasion) {
    switch (occasion.toLowerCase()) {
      case 'wedding': return 'Dry clean recommended for formal attire and delicate fabrics.';
      case 'party': return 'Hand wash or gentle cycle for party wear. Avoid high heat.';
      case 'office': return 'Iron after washing. Use cold water for formal shirts.';
      case 'casual': return 'Machine wash on regular cycle at 30°C.';
      default: return 'Follow garment label instructions for best results.';
    }
  }
}
