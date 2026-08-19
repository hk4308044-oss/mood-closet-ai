import '../models/clothing_item.dart';

/// Central analytics service powering Closet Health, Fashion DNA,
/// Outfit Lifespan, Risk Detector, Packing Optimizer, and Style Evolution.
class FeaturesService {
  static final FeaturesService instance = FeaturesService._internal();
  FeaturesService._internal();

  // ── CLOSET HEALTH SCORE ──

  /// Compute a 0-100 closet health score from the given wardrobe items.
  ClosetHealthReport computeHealthScore(List<ClothingItem> items) {
    if (items.isEmpty) {
      return ClosetHealthReport(score: 0, issues: ['Your wardrobe is empty. Start adding clothes!'], suggestions: []);
    }

    int score = 100;
    final List<String> issues = [];
    final List<String> suggestions = [];

    // ── Color dominance check ──
    final colorCounts = <String, int>{};
    for (final item in items) {
      final c = item.color.toLowerCase();
      colorCounts[c] = (colorCounts[c] ?? 0) + 1;
    }
    final blackCount = colorCounts['black'] ?? 0;
    if (blackCount > items.length * 0.4) {
      score -= 10;
      issues.add('Too many black clothes (${blackCount} items — ${((blackCount / items.length) * 100).toInt()}%)');
      suggestions.add('Add some color variety: try navy, burgundy, or camel tones.');
    }

    // ── Missing basics check ──
    final hasWhiteShirt = items.any((i) =>
        i.color.toLowerCase() == 'white' && (i.category.toLowerCase().contains('shirt') || i.category.toLowerCase().contains('top')));
    if (!hasWhiteShirt) {
      score -= 8;
      issues.add('Missing a basic white shirt — a wardrobe essential');
      suggestions.add('A crisp white shirt pairs with everything. Consider adding one.');
    }

    final hasDarkJeans = items.any((i) =>
        i.category.toLowerCase().contains('jean') && (i.color.toLowerCase().contains('dark') || i.color.toLowerCase().contains('black') || i.color.toLowerCase().contains('blue')));
    if (!hasDarkJeans) {
      score -= 5;
      issues.add('No dark-wash jeans found — a versatile staple is missing');
      suggestions.add('Dark-wash jeans are the most versatile bottom piece you can own.');
    }

    // ── Unused items check ──
    final unusedCount = items.where((i) => !i.isFavorite).length;
    if (unusedCount > items.length * 0.5) {
      score -= 12;
      issues.add('${unusedCount} items appear rarely worn or unfavorited');
      suggestions.add('Consider donating items you haven\'t worn in 6 months.');
    }

    // ── Seasonal imbalance ──
    final summerCount = items.where((i) => i.season.toLowerCase() == 'summer').length;
    final winterCount = items.where((i) => i.season.toLowerCase() == 'winter').length;
    if (summerCount > 0 && winterCount == 0) {
      score -= 8;
      issues.add('No winter clothes in your wardrobe — seasonal gap detected');
      suggestions.add('Add at least a jacket and warm layers for colder months.');
    } else if (winterCount > 0 && summerCount == 0) {
      score -= 8;
      issues.add('No summer clothes found — seasonal gap detected');
      suggestions.add('Light fabrics and breathable clothes for summer are missing.');
    }

    // ── Category balance ──
    final topCount = items.where((i) => i.mainCategory == 'Tops').length;
    final bottomCount = items.where((i) => i.mainCategory == 'Jeans').length;
    if (topCount > bottomCount * 3 && bottomCount > 0) {
      score -= 6;
      issues.add('Too many tops vs bottoms — outfit combinations are limited');
      suggestions.add('Add more pants and jeans for better outfit variety.');
    }

    final shoeCount = items.where((i) => i.mainCategory == 'Shoes').length;
    if (shoeCount == 0) {
      score -= 10;
      issues.add('No shoes in your wardrobe — please add footwear');
      suggestions.add('Shoes are essential to complete any outfit.');
    }

    return ClosetHealthReport(
      score: score.clamp(0, 100),
      issues: issues,
      suggestions: suggestions,
    );
  }

  // ── FASHION DNA ──

  /// Analyze wardrobe items to determine the user's fashion personality.
  FashionDNA analyzeFashionDNA(List<ClothingItem> items) {
    if (items.isEmpty) {
      return FashionDNA(
        persona: 'Undiscovered',
        tagline: 'Add clothes to reveal your Fashion DNA',
        traits: {},
        topColors: [],
        topCategories: [],
        emoji: '🧬',
      );
    }

    final Map<String, int> categoryScores = {
      'formal': 0, 'casual': 0, 'elegant': 0, 'streetwear': 0, 'minimal': 0,
    };

    for (final item in items) {
      final cat = item.category.toLowerCase();
      final occ = item.occasion.toLowerCase();
      final color = item.color.toLowerCase();

      if (occ.contains('office') || occ.contains('formal') || cat.contains('blazer') || cat.contains('trouser')) {
        categoryScores['formal'] = (categoryScores['formal'] ?? 0) + 2;
      }
      if (occ.contains('casual') || occ.contains('university') || cat.contains('hoodie') || cat.contains('t-shirt')) {
        categoryScores['casual'] = (categoryScores['casual'] ?? 0) + 2;
        categoryScores['streetwear'] = (categoryScores['streetwear'] ?? 0) + 1;
      }
      if (occ.contains('wedding') || occ.contains('romantic') || cat.contains('dress') || cat.contains('gown')) {
        categoryScores['elegant'] = (categoryScores['elegant'] ?? 0) + 3;
      }
      if (color == 'white' || color == 'black' || color == 'grey' || color == 'beige') {
        categoryScores['minimal'] = (categoryScores['minimal'] ?? 0) + 1;
      }
      if (cat.contains('sneaker') || cat.contains('hoodie') || occ.contains('casual')) {
        categoryScores['streetwear'] = (categoryScores['streetwear'] ?? 0) + 1;
      }
    }

    final sorted = categoryScores.entries.toList()
      ..sort((a, b) => b.value.compareTo(a.value));
    final topStyle = sorted.first.key;

    final colorMap = <String, int>{};
    for (final item in items) {
      final c = item.color;
      colorMap[c] = (colorMap[c] ?? 0) + 1;
    }
    final topColors = colorMap.entries.toList()
      ..sort((a, b) => b.value.compareTo(a.value));
    final topColorNames = topColors.take(3).map((e) => e.key).toList();

    final catMap = <String, int>{};
    for (final item in items) {
      catMap[item.mainCategory] = (catMap[item.mainCategory] ?? 0) + 1;
    }
    final topCats = catMap.entries.toList()
      ..sort((a, b) => b.value.compareTo(a.value));
    final topCatNames = topCats.take(3).map((e) => e.key).toList();

    final traits = {
      'Formal': (sorted.firstWhere((e) => e.key == 'formal').value * 10).clamp(0, 100).toDouble(),
      'Casual': (sorted.firstWhere((e) => e.key == 'casual').value * 10).clamp(0, 100).toDouble(),
      'Elegant': (sorted.firstWhere((e) => e.key == 'elegant').value * 10).clamp(0, 100).toDouble(),
      'Minimalist': (sorted.firstWhere((e) => e.key == 'minimal').value * 10).clamp(0, 100).toDouble(),
    };

    final personaMap = {
      'formal': ('Classic Professional', '👔', 'You dress to impress in every boardroom.'),
      'elegant': ('Timeless Elegance', '✨', 'Sophistication flows through your wardrobe.'),
      'casual': ('Effortless Cool', '😎', 'You make laid-back look incredible.'),
      'streetwear': ('Streetwear Lover', '🧢', 'Urban trends are your second language.'),
      'minimal': ('Modern Minimalist', '🤍', 'Less is more — and you prove it daily.'),
    };

    final p = personaMap[topStyle]!;
    return FashionDNA(
      persona: p.$1,
      tagline: p.$3,
      traits: traits,
      topColors: topColorNames,
      topCategories: topCatNames,
      emoji: p.$2,
    );
  }

  // ── OUTFIT LIFESPAN ──

  /// Estimate lifespan health for a clothing item.
  OutfitLifespan estimateLifespan(ClothingItem item, int wearCount) {
    final fabric = _guessFabric(item.category, item.name);
    final maxWears = _maxWearsForFabric(fabric);
    final health = ((maxWears - wearCount) / maxWears * 100).clamp(0, 100).toDouble();

    String status;
    String advice;
    if (health > 70) {
      status = 'Excellent';
      advice = 'This item is in great condition. Keep it up!';
    } else if (health > 40) {
      status = 'Good';
      advice = 'Moderate use detected. Consider occasional fabric care.';
    } else if (health > 15) {
      status = 'Fair';
      advice = 'This item may need repair or professional cleaning soon.';
    } else {
      status = 'Replace Soon';
      advice = 'High wear detected. Consider replacing this item.';
    }

    return OutfitLifespan(
      fabric: fabric,
      wearCount: wearCount,
      maxWears: maxWears,
      healthPercent: health,
      status: status,
      advice: advice,
    );
  }

  String _guessFabric(String category, String name) {
    final n = name.toLowerCase();
    final c = category.toLowerCase();
    if (n.contains('silk') || n.contains('satin')) return 'Silk/Satin';
    if (n.contains('cotton') || c.contains('t-shirt')) return 'Cotton';
    if (n.contains('denim') || c.contains('jean')) return 'Denim';
    if (n.contains('leather') || c.contains('leather')) return 'Leather';
    if (n.contains('wool') || n.contains('knit')) return 'Wool';
    if (n.contains('chiffon') || n.contains('lace')) return 'Delicate Fabric';
    if (c.contains('shoe') || c.contains('sneaker')) return 'Footwear';
    return 'Mixed Fabric';
  }

  int _maxWearsForFabric(String fabric) {
    switch (fabric) {
      case 'Denim': return 200;
      case 'Cotton': return 150;
      case 'Leather': return 300;
      case 'Footwear': return 250;
      case 'Wool': return 100;
      case 'Silk/Satin': return 50;
      case 'Delicate Fabric': return 40;
      default: return 120;
    }
  }

  // ── OUTFIT RISK DETECTOR ──

  /// Analyze an outfit combination for potential issues.
  OutfitRiskReport detectRisks({
    required List<ClothingItem> selectedItems,
    required String currentSeason,
    required String targetOccasion,
    required String weather,
  }) {
    final List<OutfitRisk> risks = [];

    if (selectedItems.length < 2) {
      return OutfitRiskReport(risks: [], overallRisk: 'Low', safeToWear: true);
    }

    // Color clash detection
    final colors = selectedItems.map((i) => i.color.toLowerCase()).toSet().toList();
    final clashPairs = _detectColorClash(colors);
    if (clashPairs.isNotEmpty) {
      risks.add(OutfitRisk(
        type: 'Color Clash',
        severity: 'High',
        icon: '🎨',
        description: 'Colors ${clashPairs.join(' and ')} may clash together.',
        suggestion: 'Try replacing one piece with a neutral (white, beige, grey, black).',
      ));
    }

    // Seasonal mismatch
    final seasons = selectedItems.map((i) => i.season.toLowerCase()).toSet();
    final currentSeasonLower = currentSeason.toLowerCase();
    for (final season in seasons) {
      if (season != 'all seasons' && !season.contains(currentSeasonLower)) {
        risks.add(OutfitRisk(
          type: 'Seasonal Mismatch',
          severity: 'Medium',
          icon: '🌡️',
          description: 'Some items are meant for $season, not $currentSeason.',
          suggestion: 'Switch to items marked for $currentSeason or All Seasons.',
        ));
        break;
      }
    }

    // Formality mismatch
    final occasions = selectedItems.map((i) => i.occasion.toLowerCase()).toSet();
    bool formalMix = occasions.any((o) => o.contains('casual') || o.contains('university'));
    bool casualMix = occasions.any((o) => o.contains('office') || o.contains('formal') || o.contains('wedding'));
    if (formalMix && casualMix) {
      risks.add(OutfitRisk(
        type: 'Formality Mismatch',
        severity: 'Medium',
        icon: '👔',
        description: 'Mixing formal and casual pieces creates an unbalanced look.',
        suggestion: 'Keep all items at the same formality level for a cohesive outfit.',
      ));
    }

    // Weather mismatch
    final weatherLower = weather.toLowerCase();
    if (weatherLower.contains('hot') || weatherLower.contains('sunny') || weatherLower.contains('32')) {
      final heavyItems = selectedItems.where((i) =>
          i.category.toLowerCase().contains('hoodie') ||
          i.category.toLowerCase().contains('wool') ||
          i.season.toLowerCase() == 'winter').toList();
      if (heavyItems.isNotEmpty) {
        risks.add(OutfitRisk(
          type: 'Weather Mismatch',
          severity: 'High',
          icon: '☀️',
          description: 'Heavy or winter items in hot weather will be uncomfortable.',
          suggestion: 'Switch to lightweight, breathable fabrics for this weather.',
        ));
      }
    }

    final overallRisk = risks.any((r) => r.severity == 'High')
        ? 'High'
        : risks.any((r) => r.severity == 'Medium')
            ? 'Medium'
            : 'Low';

    return OutfitRiskReport(
      risks: risks,
      overallRisk: overallRisk,
      safeToWear: risks.isEmpty,
    );
  }

  List<String> _detectColorClash(List<String> colors) {
    final clashes = <String>[];
    const clashMap = {
      'orange': ['pink', 'red', 'purple'],
      'red': ['orange', 'pink', 'green'],
      'green': ['red', 'purple'],
      'purple': ['orange', 'green', 'yellow'],
      'yellow': ['purple', 'green'],
    };
    for (final color in colors) {
      final clashWith = clashMap[color] ?? [];
      for (final other in colors) {
        if (other != color && clashWith.contains(other)) {
          final pair = [color, other]..sort();
          final key = '${pair[0]} & ${pair[1]}';
          if (!clashes.contains(key)) clashes.add(key);
        }
      }
    }
    return clashes;
  }

  // ── PACKING OPTIMIZER ──

  /// Calculate minimum items for maximum outfit combinations.
  PackingPlan optimizePacking({
    required int tripDays,
    required List<String> occasions,
    required String weather,
    required List<ClothingItem> wardrobe,
  }) {
    final tops = wardrobe.where((i) => i.mainCategory == 'Tops').take(4).toList();
    final bottoms = wardrobe.where((i) => i.mainCategory == 'Jeans').take(3).toList();
    final shoes = wardrobe.where((i) => i.mainCategory == 'Shoes').take(2).toList();
    final accessories = wardrobe.where((i) =>
        i.mainCategory == 'Bags' || i.mainCategory == 'Accessories').take(2).toList();

    final allItems = [...tops, ...bottoms, ...shoes, ...accessories];
    final combinations = tops.length * bottoms.length * shoes.length;

    return PackingPlan(
      items: allItems,
      totalItems: allItems.length,
      possibleOutfits: combinations,
      topsCount: tops.length,
      bottomsCount: bottoms.length,
      shoesCount: shoes.length,
      accessoriesCount: accessories.length,
    );
  }

  // ── STYLE EVOLUTION ──

  /// Monthly style breakdown (simulated from wardrobe data).
  StyleEvolutionReport generateMonthlyReport(List<ClothingItem> items, DateTime month) {
    final categoryBreakdown = <String, double>{};
    final colorTrends = <String, int>{};

    for (final item in items) {
      final cat = item.mainCategory;
      categoryBreakdown[cat] = (categoryBreakdown[cat] ?? 0) + 1;
      colorTrends[item.color] = (colorTrends[item.color] ?? 0) + 1;
    }

    final total = items.length.toDouble();
    final percentages = categoryBreakdown.map((k, v) => MapEntry(k, (v / total * 100)));

    final sortedColors = colorTrends.entries.toList()
      ..sort((a, b) => b.value.compareTo(a.value));

    return StyleEvolutionReport(
      month: month,
      categoryPercentages: percentages,
      topColors: sortedColors.take(4).map((e) => e.key).toList(),
      dominantStyle: percentages.entries
          .reduce((a, b) => a.value > b.value ? a : b)
          .key,
    );
  }
}

// ── Result Data Classes ──

class ClosetHealthReport {
  final int score;
  final List<String> issues;
  final List<String> suggestions;
  ClosetHealthReport({required this.score, required this.issues, required this.suggestions});
}

class FashionDNA {
  final String persona;
  final String tagline;
  final String emoji;
  final Map<String, double> traits;
  final List<String> topColors;
  final List<String> topCategories;
  FashionDNA({
    required this.persona,
    required this.tagline,
    required this.emoji,
    required this.traits,
    required this.topColors,
    required this.topCategories,
  });
}

class OutfitLifespan {
  final String fabric;
  final int wearCount;
  final int maxWears;
  final double healthPercent;
  final String status;
  final String advice;
  OutfitLifespan({
    required this.fabric,
    required this.wearCount,
    required this.maxWears,
    required this.healthPercent,
    required this.status,
    required this.advice,
  });
}

class OutfitRisk {
  final String type;
  final String severity; // High, Medium, Low
  final String icon;
  final String description;
  final String suggestion;
  OutfitRisk({
    required this.type,
    required this.severity,
    required this.icon,
    required this.description,
    required this.suggestion,
  });
}

class OutfitRiskReport {
  final List<OutfitRisk> risks;
  final String overallRisk;
  final bool safeToWear;
  OutfitRiskReport({required this.risks, required this.overallRisk, required this.safeToWear});
}

class PackingPlan {
  final List<ClothingItem> items;
  final int totalItems;
  final int possibleOutfits;
  final int topsCount;
  final int bottomsCount;
  final int shoesCount;
  final int accessoriesCount;
  PackingPlan({
    required this.items,
    required this.totalItems,
    required this.possibleOutfits,
    required this.topsCount,
    required this.bottomsCount,
    required this.shoesCount,
    required this.accessoriesCount,
  });
}

class StyleEvolutionReport {
  final DateTime month;
  final Map<String, double> categoryPercentages;
  final List<String> topColors;
  final String dominantStyle;
  StyleEvolutionReport({
    required this.month,
    required this.categoryPercentages,
    required this.topColors,
    required this.dominantStyle,
  });
}
