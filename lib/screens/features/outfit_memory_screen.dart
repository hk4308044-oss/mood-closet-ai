import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import '../../constants/app_colors.dart';
import '../../models/outfit_log.dart';
import '../../services/outfit_memory_service.dart';
import '../../services/wardrobe_service.dart';

/// Feature #2 — Outfit Memory: wear history with smart contextual messages.
class OutfitMemoryScreen extends StatefulWidget {
  const OutfitMemoryScreen({super.key});

  @override
  State<OutfitMemoryScreen> createState() => _OutfitMemoryScreenState();
}

class _OutfitMemoryScreenState extends State<OutfitMemoryScreen>
    with SingleTickerProviderStateMixin {
  late AnimationController _controller;
  late Animation<double> _fade;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(vsync: this, duration: const Duration(milliseconds: 500));
    _fade = CurvedAnimation(parent: _controller, curve: Curves.easeOut);
    _controller.forward();
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  void _showLogSheet(BuildContext context) {
    final occasions = ['University', 'Office', 'Wedding', 'Party', 'Casual', 'Formal', 'Romantic'];
    final moods = ['Happy', 'Confident', 'Casual', 'Romantic', 'Formal', 'Excited'];
    final weathers = ['Sunny', 'Cold', 'Rainy', 'Pleasant'];
    String selectedOccasion = occasions[0];
    String selectedMood = moods[0];
    String selectedWeather = weathers[0];
    final locationCtrl = TextEditingController();
    final eventCtrl = TextEditingController();
    bool isMemorableEvent = false;

    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (_) => StatefulBuilder(
        builder: (ctx, setS) => Container(
          decoration: const BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.vertical(top: Radius.circular(28)),
          ),
          padding: EdgeInsets.fromLTRB(24, 24, 24, MediaQuery.of(ctx).viewInsets.bottom + 24),
          child: SingleChildScrollView(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisSize: MainAxisSize.min,
              children: [
                Container(width: 40, height: 4, margin: const EdgeInsets.only(bottom: 20),
                    decoration: BoxDecoration(color: AppColors.borderLight, borderRadius: BorderRadius.circular(4))),
                const Text('Log This Outfit', style: TextStyle(fontSize: 20, fontWeight: FontWeight.w800, color: AppColors.textPrimary)),
                const SizedBox(height: 20),
                _label('Location'),
                const SizedBox(height: 8),
                TextField(
                  controller: locationCtrl,
                  decoration: _inputDec('Where are you wearing this?'),
                ),
                const SizedBox(height: 14),
                _label('Occasion'),
                const SizedBox(height: 8),
                Wrap(
                  spacing: 8, runSpacing: 8,
                  children: occasions.map((o) => GestureDetector(
                    onTap: () => setS(() => selectedOccasion = o),
                    child: _chip(o, selectedOccasion == o),
                  )).toList(),
                ),
                const SizedBox(height: 14),
                _label('Mood'),
                const SizedBox(height: 8),
                Wrap(
                  spacing: 8, runSpacing: 8,
                  children: moods.map((m) => GestureDetector(
                    onTap: () => setS(() => selectedMood = m),
                    child: _chip(m, selectedMood == m),
                  )).toList(),
                ),
                const SizedBox(height: 14),
                _label('Weather'),
                const SizedBox(height: 8),
                Wrap(
                  spacing: 8, runSpacing: 8,
                  children: weathers.map((w) => GestureDetector(
                    onTap: () => setS(() => selectedWeather = w),
                    child: _chip(w, selectedWeather == w),
                  )).toList(),
                ),
                const SizedBox(height: 14),
                Row(
                  children: [
                    Switch(
                      value: isMemorableEvent,
                      onChanged: (v) => setS(() => isMemorableEvent = v),
                      activeTrackColor: AppColors.primaryPurple,
                      activeThumbColor: Colors.white,
                    ),
                    const SizedBox(width: 8),
                    const Text('Mark as Memorable Event', style: TextStyle(fontWeight: FontWeight.w600, color: AppColors.textPrimary)),
                  ],
                ),
                if (isMemorableEvent) ...[
                  const SizedBox(height: 10),
                  TextField(
                    controller: eventCtrl,
                    decoration: _inputDec('Event name (e.g. Birthday, Eid...)'),
                  ),
                ],
                const SizedBox(height: 20),
                SizedBox(
                  width: double.infinity,
                  child: ElevatedButton(
                    onPressed: () async {
                      final log = OutfitLog(
                        id: 'log_${DateTime.now().millisecondsSinceEpoch}',
                        clothingItemIds: WardrobeService.instance.items.take(3).map((i) => i.id).toList(),
                        date: DateTime.now(),
                        location: locationCtrl.text,
                        occasion: selectedOccasion,
                        mood: selectedMood,
                        weather: selectedWeather,
                        eventName: isMemorableEvent ? eventCtrl.text : '',
                        isMemorableEvent: isMemorableEvent,
                      );
                      await OutfitMemoryService.instance.logOutfit(log);
                      if (ctx.mounted) Navigator.pop(ctx);
                    },
                    style: ElevatedButton.styleFrom(
                      backgroundColor: AppColors.primaryPurple,
                      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
                      padding: const EdgeInsets.symmetric(vertical: 14),
                    ),
                    child: const Text('Save Outfit Memory', style: TextStyle(color: Colors.white, fontWeight: FontWeight.w700)),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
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
        title: const Text('Outfit Memory',
            style: TextStyle(color: AppColors.textPrimary, fontWeight: FontWeight.w800, fontSize: 20)),
        actions: [
          IconButton(
            icon: const Icon(Icons.add_circle_rounded, color: AppColors.primaryPurple, size: 28),
            onPressed: () => _showLogSheet(context),
          ),
        ],
      ),
      body: FadeTransition(
        opacity: _fade,
        child: ListenableBuilder(
          listenable: OutfitMemoryService.instance,
          builder: (context, _) {
            final logs = OutfitMemoryService.instance.logs;
            if (logs.isEmpty) {
              return Center(
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    const Icon(Icons.photo_album_rounded, size: 60, color: AppColors.textMuted),
                    const SizedBox(height: 14),
                    const Text('No outfit memories yet',
                        style: TextStyle(fontSize: 18, fontWeight: FontWeight.w700, color: AppColors.textPrimary)),
                    const SizedBox(height: 8),
                    const Text('Tap + to log your first worn outfit',
                        style: TextStyle(color: AppColors.textSecondary)),
                    const SizedBox(height: 20),
                    ElevatedButton.icon(
                      onPressed: () => _showLogSheet(context),
                      icon: const Icon(Icons.add, color: Colors.white),
                      label: const Text('Log Outfit', style: TextStyle(color: Colors.white)),
                      style: ElevatedButton.styleFrom(backgroundColor: AppColors.primaryPurple,
                          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12))),
                    ),
                  ],
                ),
              );
            }

            return ListView.separated(
              padding: const EdgeInsets.fromLTRB(20, 8, 20, 30),
              itemCount: logs.length,
              separatorBuilder: (_, __) => const SizedBox(height: 12),
              itemBuilder: (context, i) => _buildLogCard(logs[i]),
            );
          },
        ),
      ),
    );
  }

  Widget _buildLogCard(OutfitLog log) {
    final days = log.daysSinceWorn;

    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(20),
        boxShadow: [BoxShadow(color: Colors.black.withValues(alpha: 0.06), blurRadius: 12, offset: const Offset(0, 4))],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                width: 48,
                height: 48,
                decoration: BoxDecoration(
                  gradient: AppColors.purpleGradient,
                  borderRadius: BorderRadius.circular(14),
                ),
                child: const Icon(Icons.checkroom_rounded, color: Colors.white, size: 24),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      log.isMemorableEvent && log.eventName.isNotEmpty ? log.eventName : log.occasion,
                      style: const TextStyle(fontWeight: FontWeight.w700, fontSize: 16, color: AppColors.textPrimary),
                    ),
                    Text(
                      DateFormat('MMM d, yyyy').format(log.date),
                      style: const TextStyle(color: AppColors.textSecondary, fontSize: 13),
                    ),
                  ],
                ),
              ),
              if (log.isMemorableEvent)
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                  decoration: BoxDecoration(
                    color: const Color(0xFFFEF3C7),
                    borderRadius: BorderRadius.circular(8),
                  ),
                  child: const Text('⭐ Memory', style: TextStyle(fontSize: 11, fontWeight: FontWeight.w700, color: Color(0xFFF59E0B))),
                ),
            ],
          ),
          const SizedBox(height: 12),

          // ── Smart Memory Messages ──
          _memoryMessageRow(Icons.schedule_rounded,
              days == 0 ? 'Worn today' : 'Worn $days days ago', AppColors.primaryPurple),
          if (log.location.isNotEmpty)
            _memoryMessageRow(Icons.location_on_rounded, log.location, AppColors.accentPink),
          if (log.mood.isNotEmpty)
            _memoryMessageRow(Icons.mood_rounded, 'Felt ${log.mood}', AppColors.matchGreen),
          if (log.weather.isNotEmpty)
            _memoryMessageRow(Icons.wb_sunny_rounded, log.weather, const Color(0xFFF59E0B)),

          const SizedBox(height: 12),
          Row(
            children: [
              Expanded(
                child: OutlinedButton.icon(
                  onPressed: () {},
                  icon: const Icon(Icons.shuffle_rounded, size: 16),
                  label: const Text('Fresh Variation'),
                  style: OutlinedButton.styleFrom(
                    foregroundColor: AppColors.primaryPurple,
                    side: const BorderSide(color: AppColors.primaryPurple),
                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
                    padding: const EdgeInsets.symmetric(vertical: 10),
                  ),
                ),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: ElevatedButton.icon(
                  onPressed: () => OutfitMemoryService.instance.toggleWashing(log.id),
                  icon: Icon(log.needsWashing ? Icons.local_laundry_service_rounded : Icons.check_circle_rounded, size: 16),
                  label: Text(log.needsWashing ? 'Needs Wash' : 'Mark Worn'),
                  style: ElevatedButton.styleFrom(
                    backgroundColor: log.needsWashing ? const Color(0xFFFEE2E2) : AppColors.primaryPurple,
                    foregroundColor: log.needsWashing ? AppColors.logoutRed : Colors.white,
                    elevation: 0,
                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
                    padding: const EdgeInsets.symmetric(vertical: 10),
                  ),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _memoryMessageRow(IconData icon, String text, Color color) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 4),
      child: Row(
        children: [
          Icon(icon, size: 14, color: color),
          const SizedBox(width: 6),
          Text(text, style: TextStyle(fontSize: 13, color: AppColors.textSecondary)),
        ],
      ),
    );
  }

  Widget _label(String text) => Text(text,
      style: const TextStyle(fontWeight: FontWeight.w700, fontSize: 13, color: AppColors.textPrimary));

  Widget _chip(String label, bool selected) => Container(
    padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 7),
    decoration: BoxDecoration(
      color: selected ? AppColors.primaryPurple : Colors.white,
      borderRadius: BorderRadius.circular(20),
      border: Border.all(color: selected ? AppColors.primaryPurple : AppColors.borderLight),
    ),
    child: Text(label, style: TextStyle(
      fontSize: 12, fontWeight: FontWeight.w600,
      color: selected ? Colors.white : AppColors.textSecondary,
    )),
  );

  InputDecoration _inputDec(String hint) => InputDecoration(
    hintText: hint,
    hintStyle: const TextStyle(color: AppColors.textMuted),
    filled: true,
    fillColor: AppColors.background,
    contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
    border: OutlineInputBorder(borderRadius: BorderRadius.circular(12), borderSide: const BorderSide(color: AppColors.borderLight)),
    enabledBorder: OutlineInputBorder(borderRadius: BorderRadius.circular(12), borderSide: const BorderSide(color: AppColors.borderLight)),
    focusedBorder: OutlineInputBorder(borderRadius: BorderRadius.circular(12), borderSide: const BorderSide(color: AppColors.primaryPurple, width: 1.5)),
  );
}
