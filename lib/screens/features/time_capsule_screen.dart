import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import '../../constants/app_colors.dart';
import '../../services/outfit_memory_service.dart';

/// Feature #14 — Style Time Capsule: Review past outfits and memorable events.
class TimeCapsuleScreen extends StatefulWidget {
  const TimeCapsuleScreen({super.key});

  @override
  State<TimeCapsuleScreen> createState() => _TimeCapsuleScreenState();
}

class _TimeCapsuleScreenState extends State<TimeCapsuleScreen> {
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
        title: const Text('Style Time Capsule',
            style: TextStyle(color: AppColors.textPrimary, fontWeight: FontWeight.w800, fontSize: 20)),
      ),
      body: ListenableBuilder(
        listenable: OutfitMemoryService.instance,
        builder: (context, _) {
          final memories = OutfitMemoryService.instance.memorableEvents;

          if (memories.isEmpty) {
            return Center(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  const Icon(Icons.hourglass_empty_rounded, size: 60, color: AppColors.textMuted),
                  const SizedBox(height: 16),
                  const Text('No Memorable Events Yet',
                      style: TextStyle(fontWeight: FontWeight.w700, fontSize: 18, color: AppColors.textPrimary)),
                  const SizedBox(height: 8),
                  const Text('Log outfits and mark them as memorable\nto see them here.',
                      textAlign: TextAlign.center, style: TextStyle(color: AppColors.textSecondary)),
                ],
              ),
            );
          }

          return ListView.builder(
            padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 10),
            itemCount: memories.length,
            itemBuilder: (context, i) {
              final log = memories[i];
              return Padding(
                padding: const EdgeInsets.only(bottom: 24),
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    // Timeline
                    Column(
                      children: [
                        Container(
                          width: 12, height: 12,
                          decoration: const BoxDecoration(color: AppColors.primaryPurple, shape: BoxShape.circle),
                        ),
                        if (i != memories.length - 1)
                          Container(width: 2, height: 120, color: AppColors.primaryPurple.withValues(alpha: 0.3)),
                      ],
                    ),
                    const SizedBox(width: 16),
                    Expanded(
                      child: Container(
                        padding: const EdgeInsets.all(16),
                        decoration: BoxDecoration(
                          color: Colors.white,
                          borderRadius: BorderRadius.circular(16),
                          boxShadow: [BoxShadow(color: Colors.black.withValues(alpha: 0.05), blurRadius: 10)],
                        ),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(DateFormat('MMMM d, yyyy').format(log.date),
                                style: const TextStyle(fontWeight: FontWeight.w700, color: AppColors.primaryPurple, fontSize: 12)),
                            const SizedBox(height: 6),
                            Text(log.eventName.isNotEmpty ? log.eventName : log.occasion,
                                style: const TextStyle(fontWeight: FontWeight.w800, fontSize: 18, color: AppColors.textPrimary)),
                            const SizedBox(height: 12),
                            Row(
                              children: [
                                const Icon(Icons.location_on_rounded, size: 14, color: AppColors.textSecondary),
                                const SizedBox(width: 4),
                                Text(log.location.isNotEmpty ? log.location : 'Unknown Location', style: const TextStyle(fontSize: 12, color: AppColors.textSecondary)),
                              ],
                            ),
                            const SizedBox(height: 4),
                            Row(
                              children: [
                                const Icon(Icons.mood_rounded, size: 14, color: AppColors.textSecondary),
                                const SizedBox(width: 4),
                                Text('Felt ${log.mood.isNotEmpty ? log.mood : 'great'}', style: const TextStyle(fontSize: 12, color: AppColors.textSecondary)),
                              ],
                            ),
                          ],
                        ),
                      ),
                    ),
                  ],
                ),
              );
            },
          );
        },
      ),
    );
  }
}
