/// Model representing wardrobe category or individual clothing item.
class WardrobeCategory {
  final String id;
  final String name;
  final int itemCount;
  final String imagePath;

  const WardrobeCategory({
    required this.id,
    required this.name,
    required this.itemCount,
    required this.imagePath,
  });

  static List<WardrobeCategory> get dummyCategories => [
        const WardrobeCategory(
          id: '1',
          name: 'Tops',
          itemCount: 42,
          imagePath: 'assets/images/tops.png',
        ),
        const WardrobeCategory(
          id: '2',
          name: 'Jeans',
          itemCount: 28,
          imagePath: 'assets/images/jeans.png',
        ),
        const WardrobeCategory(
          id: '3',
          name: 'Dresses',
          itemCount: 15,
          imagePath: 'assets/images/dresses.png',
        ),
        const WardrobeCategory(
          id: '4',
          name: 'Shoes',
          itemCount: 22,
          imagePath: 'assets/images/shoes.png',
        ),
        const WardrobeCategory(
          id: '5',
          name: 'Bags & Accessories',
          itemCount: 18,
          imagePath: 'assets/images/bags.png',
        ),
      ];
}

class RecommendedItem {
  final String title;
  final String subtitle;
  final String category;

  const RecommendedItem({
    required this.title,
    required this.subtitle,
    required this.category,
  });

  static List<RecommendedItem> get dummyRecommendations => [
        const RecommendedItem(
          title: 'White Shirt',
          subtitle: 'Linen Premium',
          category: 'Tops',
        ),
        const RecommendedItem(
          title: 'Black Jeans',
          subtitle: 'Slim Fit Dark',
          category: 'Jeans',
        ),
        const RecommendedItem(
          title: 'White Shoes',
          subtitle: 'Classic Sneakers',
          category: 'Shoes',
        ),
        const RecommendedItem(
          title: 'Black Bag',
          subtitle: 'Minimalist Leather',
          category: 'Bags',
        ),
      ];
}
