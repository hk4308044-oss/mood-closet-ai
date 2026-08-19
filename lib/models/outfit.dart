/// Model representing an outfit curation or calendar log entry.
class Outfit {
  final String title;
  final String tag;
  final String date;
  final String time;
  final String matchScore;
  final String imagePath;
  final List<String> items;

  const Outfit({
    required this.title,
    required this.tag,
    required this.date,
    required this.time,
    required this.matchScore,
    required this.imagePath,
    required this.items,
  });

  static Outfit get todaysOutfit => const Outfit(
        title: 'Casual Chic',
        tag: 'CASUAL CHIC',
        date: 'May 8, 2024',
        time: '8:45 AM',
        matchScore: '98%',
        imagePath: 'assets/images/today_outfit.png',
        items: ['Blue Jeans', 'White Shirt', 'White Sneakers'],
      );

  static Outfit get calendarOutfit => const Outfit(
        title: 'University Outfit',
        tag: 'CASUAL CHIC',
        date: 'May 8',
        time: 'Recorded at 8:45 AM',
        matchScore: '98%',
        imagePath: 'assets/images/calendar_outfit.png',
        items: ['White Shirt', 'Blue Jeans', 'White Sneakers'],
      );
}
