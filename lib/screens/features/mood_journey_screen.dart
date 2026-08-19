import 'package:flutter/material.dart';
import 'package:fl_chart/fl_chart.dart';
import '../../constants/app_colors.dart';
import '../../models/mood_entry.dart';
import '../../services/mood_journey_service.dart';

/// Feature #1 – AI Mood Journey: daily mood tracking with color-happiness analytics.
class MoodJourneyScreen extends StatefulWidget {
  const MoodJourneyScreen({super.key});

  @override
  State<MoodJourneyScreen> createState() => _MoodJourneyScreenState();
}

class _MoodJourneyScreenState extends State<MoodJourneyScreen>
    with SingleTickerProviderStateMixin {
  late AnimationController _controller;
  late Animation<double> _fade;
  int _selectedMood = 3;
  String _selectedColor = 'Blue';
  final _noteController = TextEditingController();

  final List<String> _colorOptions = [
    'Blue', 'White', 'Black', 'Pink', 'Green', 'Red', 'Grey', 'Beige', 'Purple', 'Yellow'
  ];

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(vsync: this, duration: const Duration(milliseconds: 600));
    _fade = CurvedAnimation(parent: _controller, curve: Curves.easeOut);
    _controller.forward();
  }

  @override
  void dispose() {
    _controller.dispose();
    _noteController.dispose();
    super.dispose();
  }

  Future<void> _logTodayMood() async {
    final entry = MoodEntry(
      id: 'mood_${DateTime.now().millisecondsSinceEpoch}',
      date: DateTime.now(),
      moodScore: _selectedMood,
      dominantColor: _selectedColor,
      notes: _noteController.text,
      outfitDescription: '$_selectedColor outfit today',
    );
    await MoodJourneyService.instance.logMood(entry);
    if (mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: const Text('Mood logged for today! ✓'),
          backgroundColor: AppColors.primaryPurple,
          behavior: SnackBarBehavior.floating,
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
        ),
      );
      _noteController.clear();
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
        title: const Text(
          'AI Mood Journey',
          style: TextStyle(
            color: AppColors.textPrimary,
            fontWeight: FontWeight.w800,
            fontSize: 20,
          ),
        ),
      ),
      body: FadeTransition(
        opacity: _fade,
        child: ListenableBuilder(
          listenable: MoodJourneyService.instance,
          builder: (context, _) {
            final service = MoodJourneyService.instance;
            final avg = service.averageMoodLast7Days;
            final topColors = service.topMoodColors;
            final now = DateTime.now();
            final monthEntries = service.entriesForMonth(now.year, now.month);

            return SingleChildScrollView(
              padding: const EdgeInsets.symmetric(horizontal: 20),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const SizedBox(height: 8),

                  // ── Weekly Average Card ──
                  _gradientCard(
                    child: Row(
                      children: [
                        Container(
                          width: 64,
                          height: 64,
                          decoration: BoxDecoration(
                            color: Colors.white.withValues(alpha: 0.2),
                            shape: BoxShape.circle,
                          ),
                          child: Center(
                            child: Text(
                              _moodEmoji(avg.round()),
                              style: const TextStyle(fontSize: 32),
                            ),
                          ),
                        ),
                        const SizedBox(width: 16),
                        Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            const Text('7-Day Mood Average',
                                style: TextStyle(color: Colors.white70, fontSize: 13)),
                            Text(
                              avg.toStringAsFixed(1),
                              style: const TextStyle(
                                  color: Colors.white, fontWeight: FontWeight.w900, fontSize: 34),
                            ),
                            Text(
                              _moodLabel(avg.round()),
                              style: const TextStyle(color: Colors.white70, fontSize: 14),
                            ),
                          ],
                        ),
                      ],
                    ),
                  ),

                  const SizedBox(height: 24),

                  // ── Mood Chart ──
                  _sectionLabel('MOOD TREND (30 DAYS)'),
                  const SizedBox(height: 12),
                  Container(
                    height: 180,
                    padding: const EdgeInsets.fromLTRB(8, 16, 16, 8),
                    decoration: BoxDecoration(
                      color: Colors.white,
                      borderRadius: BorderRadius.circular(20),
                      boxShadow: [BoxShadow(color: Colors.black.withValues(alpha: 0.06), blurRadius: 14)],
                    ),
                    child: monthEntries.length < 2
                        ? const Center(child: Text('Log more moods to see the trend!',
                            style: TextStyle(color: AppColors.textMuted)))
                        : LineChart(_buildLineChart(monthEntries)),
                  ),

                  const SizedBox(height: 24),

                  // ── Color Happiness Map ──
                  if (topColors.isNotEmpty) ...[
                    _sectionLabel('COLORS THAT BOOST YOUR MOOD'),
                    const SizedBox(height: 12),
                    ...topColors.map((entry) => _colorMoodTile(entry.key, entry.value)),
                    const SizedBox(height: 24),
                  ],

                  // ── This Month Calendar Dots ──
                  _sectionLabel('THIS MONTH'),
                  const SizedBox(height: 12),
                  _buildMoodCalendar(monthEntries, now),

                  const SizedBox(height: 24),

                  // ── Log Today's Mood ──
                  _sectionLabel("LOG TODAY'S MOOD"),
                  const SizedBox(height: 12),
                  Container(
                    padding: const EdgeInsets.all(20),
                    decoration: BoxDecoration(
                      color: Colors.white,
                      borderRadius: BorderRadius.circular(20),
                      boxShadow: [BoxShadow(color: Colors.black.withValues(alpha: 0.06), blurRadius: 14)],
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const Text('How are you feeling today?',
                            style: TextStyle(fontWeight: FontWeight.w700, color: AppColors.textPrimary)),
                        const SizedBox(height: 16),
                        Row(
                          mainAxisAlignment: MainAxisAlignment.spaceAround,
                          children: List.generate(5, (i) {
                            final score = i + 1;
                            final selected = _selectedMood == score;
                            return GestureDetector(
                              onTap: () => setState(() => _selectedMood = score),
                              child: AnimatedContainer(
                                duration: const Duration(milliseconds: 200),
                                width: 52,
                                height: 52,
                                decoration: BoxDecoration(
                                  color: selected ? AppColors.primaryPurple : AppColors.background,
                                  shape: BoxShape.circle,
                                  border: Border.all(
                                    color: selected ? AppColors.primaryPurple : AppColors.borderLight,
                                    width: selected ? 2 : 1,
                                  ),
                                ),
                                child: Center(
                                  child: Text(_moodEmoji(score), style: const TextStyle(fontSize: 24)),
                                ),
                              ),
                            );
                          }),
                        ),
                        const SizedBox(height: 16),
                        const Text('Main color you wore:', style: TextStyle(fontWeight: FontWeight.w600, color: AppColors.textPrimary, fontSize: 13)),
                        const SizedBox(height: 10),
                        Wrap(
                          spacing: 8,
                          runSpacing: 8,
                          children: _colorOptions.map((c) {
                            final sel = _selectedColor == c;
                            return GestureDetector(
                              onTap: () => setState(() => _selectedColor = c),
                              child: AnimatedContainer(
                                duration: const Duration(milliseconds: 150),
                                padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 6),
                                decoration: BoxDecoration(
                                  color: sel ? AppColors.primaryPurple : Colors.white,
                                  borderRadius: BorderRadius.circular(20),
                                  border: Border.all(color: sel ? AppColors.primaryPurple : AppColors.borderLight),
                                ),
                                child: Text(c,
                                    style: TextStyle(
                                        fontSize: 12,
                                        fontWeight: FontWeight.w600,
                                        color: sel ? Colors.white : AppColors.textSecondary)),
                              ),
                            );
                          }).toList(),
                        ),
                        const SizedBox(height: 14),
                        TextField(
                          controller: _noteController,
                          decoration: InputDecoration(
                            hintText: 'Add a note (optional)...',
                            hintStyle: const TextStyle(color: AppColors.textMuted),
                            filled: true,
                            fillColor: AppColors.background,
                            border: OutlineInputBorder(
                              borderRadius: BorderRadius.circular(12),
                              borderSide: const BorderSide(color: AppColors.borderLight),
                            ),
                            enabledBorder: OutlineInputBorder(
                              borderRadius: BorderRadius.circular(12),
                              borderSide: const BorderSide(color: AppColors.borderLight),
                            ),
                          ),
                        ),
                        const SizedBox(height: 14),
                        SizedBox(
                          width: double.infinity,
                          child: ElevatedButton(
                            onPressed: _logTodayMood,
                            style: ElevatedButton.styleFrom(
                              backgroundColor: AppColors.primaryPurple,
                              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
                              padding: const EdgeInsets.symmetric(vertical: 14),
                            ),
                            child: const Text('Save Today\'s Mood',
                                style: TextStyle(color: Colors.white, fontWeight: FontWeight.w700, fontSize: 15)),
                          ),
                        ),
                      ],
                    ),
                  ),

                  const SizedBox(height: 30),
                ],
              ),
            );
          },
        ),
      ),
    );
  }

  Widget _buildMoodCalendar(List<MoodEntry> entries, DateTime now) {
    final daysInMonth = DateTime(now.year, now.month + 1, 0).day;
    final entryMap = {for (final e in entries) e.date.day: e};

    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(20),
        boxShadow: [BoxShadow(color: Colors.black.withValues(alpha: 0.06), blurRadius: 14)],
      ),
      child: Wrap(
        spacing: 6,
        runSpacing: 6,
        children: List.generate(daysInMonth, (i) {
          final day = i + 1;
          final entry = entryMap[day];
          return Container(
            width: 38,
            height: 38,
            decoration: BoxDecoration(
              color: entry != null ? _moodColor(entry.moodScore).withValues(alpha: 0.15) : AppColors.background,
              borderRadius: BorderRadius.circular(10),
              border: Border.all(
                color: day == now.day ? AppColors.primaryPurple : Colors.transparent,
                width: 2,
              ),
            ),
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Text(
                  '$day',
                  style: TextStyle(
                    fontSize: 10,
                    fontWeight: FontWeight.w600,
                    color: entry != null ? _moodColor(entry.moodScore) : AppColors.textMuted,
                  ),
                ),
                if (entry != null)
                  Text(entry.moodEmoji, style: const TextStyle(fontSize: 12)),
              ],
            ),
          );
        }),
      ),
    );
  }

  LineChartData _buildLineChart(List<MoodEntry> entries) {
    final sorted = entries.toList()..sort((a, b) => a.date.compareTo(b.date));
    final spots = sorted.asMap().entries.map((e) {
      return FlSpot(e.key.toDouble(), e.value.moodScore.toDouble());
    }).toList();

    return LineChartData(
      gridData: const FlGridData(show: false),
      titlesData: const FlTitlesData(show: false),
      borderData: FlBorderData(show: false),
      minY: 0,
      maxY: 6,
      lineBarsData: [
        LineChartBarData(
          spots: spots,
          isCurved: true,
          color: AppColors.primaryPurple,
          barWidth: 3,
          dotData: const FlDotData(show: false),
          belowBarData: BarAreaData(
            show: true,
            color: AppColors.primaryPurple.withValues(alpha: 0.1),
          ),
        ),
      ],
    );
  }

  Widget _colorMoodTile(String color, double avgScore) {
    return Container(
      margin: const EdgeInsets.only(bottom: 10),
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(14),
        boxShadow: [BoxShadow(color: Colors.black.withValues(alpha: 0.04), blurRadius: 8)],
      ),
      child: Row(
        children: [
          Container(
            width: 40,
            height: 40,
            decoration: BoxDecoration(
              color: _nameToColor(color).withValues(alpha: 0.2),
              shape: BoxShape.circle,
            ),
            child: Center(child: Text('👗', style: const TextStyle(fontSize: 18))),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(color, style: const TextStyle(fontWeight: FontWeight.w700, color: AppColors.textPrimary)),
                Text('Avg mood: ${avgScore.toStringAsFixed(1)} / 5.0',
                    style: const TextStyle(fontSize: 12, color: AppColors.textSecondary)),
              ],
            ),
          ),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
            decoration: BoxDecoration(
              color: AppColors.matchGreenBg,
              borderRadius: BorderRadius.circular(20),
            ),
            child: Text(
              '+${((avgScore - 3) * 10).abs().toStringAsFixed(0)}%',
              style: const TextStyle(
                  color: AppColors.matchGreen, fontWeight: FontWeight.w700, fontSize: 12),
            ),
          ),
        ],
      ),
    );
  }

  Color _moodColor(int score) {
    switch (score) {
      case 1: return const Color(0xFFEF4444);
      case 2: return const Color(0xFFF97316);
      case 3: return const Color(0xFFF59E0B);
      case 4: return const Color(0xFF10B981);
      case 5: return const Color(0xFF6366F1);
      default: return AppColors.textMuted;
    }
  }

  String _moodEmoji(int score) {
    switch (score) {
      case 1: return '😞';
      case 2: return '😕';
      case 3: return '😐';
      case 4: return '😊';
      case 5: return '😄';
      default: return '😐';
    }
  }

  String _moodLabel(int score) {
    switch (score) {
      case 1: return 'Very Sad';
      case 2: return 'Sad';
      case 3: return 'Neutral';
      case 4: return 'Happy';
      case 5: return 'Very Happy';
      default: return 'Neutral';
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
      case 'orange': return Colors.orange;
      case 'grey': return Colors.grey;
      case 'beige': return const Color(0xFFD4A574);
      default: return AppColors.primaryPurple;
    }
  }

  Widget _gradientCard({required Widget child}) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        gradient: AppColors.purpleGradient,
        borderRadius: BorderRadius.circular(20),
        boxShadow: [BoxShadow(color: AppColors.primaryPurple.withValues(alpha: 0.3), blurRadius: 16, offset: const Offset(0, 6))],
      ),
      child: child,
    );
  }

  Widget _sectionLabel(String text) {
    return Text(text,
        style: const TextStyle(
            fontSize: 12, fontWeight: FontWeight.w700, color: AppColors.textMuted, letterSpacing: 1.5));
  }
}
