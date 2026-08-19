import 'package:flutter/material.dart';
import '../constants/app_colors.dart';
import '../models/clothing_item.dart';
import '../models/wardrobe_item.dart';
import '../services/wardrobe_service.dart';
import '../widgets/add_edit_item_sheet.dart';
import '../widgets/category_card.dart';
import '../widgets/clothing_image.dart';
import '../widgets/item_detail_sheet.dart';
import 'category_detail_screen.dart';

/// Page 3 – My Wardrobe screen with category grid, interactive filtering, and CRUD operations.
class WardrobeScreen extends StatefulWidget {
  const WardrobeScreen({super.key});

  @override
  State<WardrobeScreen> createState() => _WardrobeScreenState();
}

class _WardrobeScreenState extends State<WardrobeScreen> {
  final List<String> _filters = ['All Items', 'Seasonal', 'Favorites'];
  int _selectedFilter = 0;
  final TextEditingController _searchController = TextEditingController();
  String _searchQuery = '';

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final filterMode = _filters[_selectedFilter];

    return Scaffold(
      backgroundColor: AppColors.background,
      body: SafeArea(
        child: Column(
          children: [
            // ── Header ──
            Padding(
              padding: const EdgeInsets.fromLTRB(22, 22, 22, 0),
              child: Row(
                children: [
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: const [
                        Text(
                          'My Wardrobe',
                          style: TextStyle(
                            fontSize: 26,
                            fontWeight: FontWeight.w800,
                            color: AppColors.textPrimary,
                            letterSpacing: -0.4,
                          ),
                        ),
                        SizedBox(height: 2),
                        Text(
                          'Your style, organized',
                          style: TextStyle(
                            fontSize: 13,
                            color: AppColors.textSecondary,
                          ),
                        ),
                      ],
                    ),
                  ),
                  // Add New button
                  Container(
                    decoration: BoxDecoration(
                      gradient: AppColors.purpleGradient,
                      borderRadius: BorderRadius.circular(30),
                      boxShadow: [
                        BoxShadow(
                          color: AppColors.primaryPurple.withValues(alpha: 0.3),
                          blurRadius: 14,
                          offset: const Offset(0, 5),
                        ),
                      ],
                    ),
                    child: TextButton.icon(
                      onPressed: () => AddEditItemSheet.show(context),
                      icon: const Icon(Icons.add, color: Colors.white, size: 18),
                      label: const Text(
                        'Add New',
                        style: TextStyle(
                          color: Colors.white,
                          fontWeight: FontWeight.w600,
                          fontSize: 13,
                        ),
                      ),
                      style: TextButton.styleFrom(
                        padding: const EdgeInsets.symmetric(
                            horizontal: 16, vertical: 10),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(30),
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            ),

            const SizedBox(height: 18),

            // ── Search Bar ──
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 22),
              child: TextField(
                controller: _searchController,
                onChanged: (v) => setState(() => _searchQuery = v.trim()),
                decoration: InputDecoration(
                  hintText: 'Search your clothes...',
                  hintStyle: const TextStyle(
                      color: AppColors.textMuted, fontSize: 14),
                  prefixIcon: const Icon(Icons.search_rounded,
                      color: AppColors.textMuted),
                  suffixIcon: _searchQuery.isNotEmpty
                      ? IconButton(
                          icon: const Icon(Icons.clear_rounded, color: AppColors.textMuted),
                          onPressed: () {
                            _searchController.clear();
                            setState(() => _searchQuery = '');
                          },
                        )
                      : null,
                  filled: true,
                  fillColor: Colors.white,
                  contentPadding: const EdgeInsets.symmetric(
                      horizontal: 16, vertical: 14),
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(14),
                    borderSide: const BorderSide(color: AppColors.borderLight),
                  ),
                  enabledBorder: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(14),
                    borderSide: const BorderSide(color: AppColors.borderLight),
                  ),
                  focusedBorder: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(14),
                    borderSide: const BorderSide(
                        color: AppColors.primaryPurple, width: 1.5),
                  ),
                ),
              ),
            ),

            const SizedBox(height: 16),

            // ── Filter chips ──
            SizedBox(
              height: 40,
              child: ListView.separated(
                padding: const EdgeInsets.symmetric(horizontal: 22),
                scrollDirection: Axis.horizontal,
                itemCount: _filters.length,
                separatorBuilder: (context, index) => const SizedBox(width: 10),
                itemBuilder: (context, index) {
                  final selected = _selectedFilter == index;
                  return GestureDetector(
                    behavior: HitTestBehavior.opaque,
                    onTap: () => setState(() => _selectedFilter = index),
                    child: AnimatedContainer(
                      duration: const Duration(milliseconds: 200),
                      padding: const EdgeInsets.symmetric(
                          horizontal: 18, vertical: 9),
                      decoration: BoxDecoration(
                        color: selected
                            ? AppColors.primaryPurple
                            : Colors.white,
                        borderRadius: BorderRadius.circular(30),
                        border: Border.all(
                          color: selected
                              ? AppColors.primaryPurple
                              : AppColors.borderLight,
                        ),
                        boxShadow: selected
                            ? [
                                BoxShadow(
                                  color: AppColors.primaryPurple
                                      .withValues(alpha: 0.3),
                                  blurRadius: 8,
                                  offset: const Offset(0, 3),
                                )
                              ]
                            : [],
                      ),
                      child: Text(
                        _filters[index],
                        style: TextStyle(
                          fontSize: 13,
                          fontWeight: FontWeight.w600,
                          color: selected
                              ? Colors.white
                              : AppColors.textSecondary,
                        ),
                      ),
                    ),
                  );
                },
              ),
            ),

            const SizedBox(height: 20),

            // ── Content Area: Category Grid OR Filtered Items Grid ──
            Expanded(
              child: ListenableBuilder(
                listenable: WardrobeService.instance,
                builder: (context, _) {
                  // If searching or filtering by Favorites/Seasonal, show direct items grid
                  if (_searchQuery.isNotEmpty || filterMode != 'All Items') {
                    final filteredItems = WardrobeService.instance.getFilteredItems(
                      query: _searchQuery,
                      filterMode: filterMode,
                    );

                    if (filteredItems.isEmpty) {
                      return Center(
                        child: Column(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            const Icon(Icons.search_off_rounded, size: 50, color: AppColors.textMuted),
                            const SizedBox(height: 12),
                            Text(
                              _searchQuery.isNotEmpty
                                  ? 'No items matching "$_searchQuery"'
                                  : 'No $filterMode items found',
                              style: const TextStyle(
                                fontSize: 16,
                                fontWeight: FontWeight.w700,
                                color: AppColors.textPrimary,
                              ),
                            ),
                          ],
                        ),
                      );
                    }

                    return GridView.builder(
                      padding: const EdgeInsets.symmetric(horizontal: 22),
                      itemCount: filteredItems.length,
                      gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                        crossAxisCount: 2,
                        mainAxisSpacing: 16,
                        crossAxisSpacing: 16,
                        childAspectRatio: 0.78,
                      ),
                      itemBuilder: (context, index) {
                        final item = filteredItems[index];
                        return _buildItemCard(context, item);
                      },
                    );
                  }

                  // Default View: Categories Grid with live counts for all categories
                  final categories = [
                    WardrobeCategory(
                      id: '1',
                      name: 'Tops',
                      itemCount: WardrobeService.instance.getItemCountForCategory('Tops'),
                      imagePath: 'assets/images/tops.png',
                    ),
                    WardrobeCategory(
                      id: '2',
                      name: 'Shirts',
                      itemCount: WardrobeService.instance.getItemCountForCategory('Shirts'),
                      imagePath: 'assets/images/tops.png',
                    ),
                    WardrobeCategory(
                      id: '3',
                      name: 'T-shirts',
                      itemCount: WardrobeService.instance.getItemCountForCategory('T-shirts'),
                      imagePath: 'assets/images/tops.png',
                    ),
                    WardrobeCategory(
                      id: '4',
                      name: 'Hoodies',
                      itemCount: WardrobeService.instance.getItemCountForCategory('Hoodies'),
                      imagePath: 'assets/images/today_outfit.png',
                    ),
                    WardrobeCategory(
                      id: '5',
                      name: 'Jackets',
                      itemCount: WardrobeService.instance.getItemCountForCategory('Jackets'),
                      imagePath: 'assets/images/tops.png',
                    ),
                    WardrobeCategory(
                      id: '6',
                      name: 'Jeans',
                      itemCount: WardrobeService.instance.getItemCountForCategory('Jeans'),
                      imagePath: 'assets/images/jeans.png',
                    ),
                    WardrobeCategory(
                      id: '7',
                      name: 'Pants',
                      itemCount: WardrobeService.instance.getItemCountForCategory('Pants'),
                      imagePath: 'assets/images/jeans.png',
                    ),
                    WardrobeCategory(
                      id: '8',
                      name: 'Dresses',
                      itemCount: WardrobeService.instance.getItemCountForCategory('Dresses'),
                      imagePath: 'assets/images/dresses.png',
                    ),
                    WardrobeCategory(
                      id: '9',
                      name: 'Shoes',
                      itemCount: WardrobeService.instance.getItemCountForCategory('Shoes'),
                      imagePath: 'assets/images/shoes.png',
                    ),
                    WardrobeCategory(
                      id: '10',
                      name: 'Bags',
                      itemCount: WardrobeService.instance.getItemCountForCategory('Bags'),
                      imagePath: 'assets/images/bags.png',
                    ),
                    WardrobeCategory(
                      id: '11',
                      name: 'Accessories',
                      itemCount: WardrobeService.instance.getItemCountForCategory('Accessories'),
                      imagePath: 'assets/images/bags.png',
                    ),
                    WardrobeCategory(
                      id: '12',
                      name: 'Watches',
                      itemCount: WardrobeService.instance.getItemCountForCategory('Watches'),
                      imagePath: 'assets/images/bags.png',
                    ),
                    WardrobeCategory(
                      id: '13',
                      name: 'Jewelry',
                      itemCount: WardrobeService.instance.getItemCountForCategory('Jewelry'),
                      imagePath: 'assets/images/bags.png',
                    ),
                  ];

                  return Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 22),
                    child: GridView.builder(
                      itemCount: categories.length,
                      gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                        crossAxisCount: 2,
                        mainAxisSpacing: 16,
                        crossAxisSpacing: 16,
                        childAspectRatio: 0.85,
                      ),
                      itemBuilder: (context, index) {
                        final cat = categories[index];
                        return CategoryCard(
                          category: cat,
                          onTap: () => CategoryDetailScreen.navigate(context, cat.name),
                        );
                      },
                    ),
                  );
                },
              ),
            ),

            const SizedBox(height: 10),
          ],
        ),
      ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () => AddEditItemSheet.show(context),
        backgroundColor: AppColors.primaryPurple,
        elevation: 6,
        icon: const Icon(Icons.add_rounded, color: Colors.white, size: 22),
        label: const Text(
          'Add Clothes',
          style: TextStyle(
            color: Colors.white,
            fontWeight: FontWeight.w700,
            fontSize: 14,
          ),
        ),
      ),
    );
  }

  Widget _buildItemCard(BuildContext context, ClothingItem item) {
    return GestureDetector(
      behavior: HitTestBehavior.opaque,
      onTap: () => ItemDetailSheet.show(context, item),
      child: Container(
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(20),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withValues(alpha: 0.06),
              blurRadius: 12,
              offset: const Offset(0, 4),
            ),
          ],
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Expanded(
              child: Stack(
                children: [
                  Positioned.fill(
                    child: ClothingImage(
                      imagePath: item.imagePath,
                      fit: BoxFit.cover,
                      borderRadius: const BorderRadius.vertical(top: Radius.circular(20)),
                    ),
                  ),
                  Positioned(
                    top: 8,
                    right: 8,
                    child: GestureDetector(
                      onTap: () => WardrobeService.instance.toggleFavorite(item.id),
                      child: Container(
                        padding: const EdgeInsets.all(6),
                        decoration: BoxDecoration(
                          color: Colors.white.withValues(alpha: 0.85),
                          shape: BoxShape.circle,
                        ),
                        child: Icon(
                          item.isFavorite ? Icons.favorite_rounded : Icons.favorite_border_rounded,
                          color: item.isFavorite ? AppColors.accentPink : AppColors.textMuted,
                          size: 18,
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            ),
            Padding(
              padding: const EdgeInsets.all(12),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    item.name,
                    style: const TextStyle(
                      fontSize: 14,
                      fontWeight: FontWeight.w700,
                      color: AppColors.textPrimary,
                    ),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                  ),
                  const SizedBox(height: 2),
                  Text(
                    '${item.brand} • ${item.color}',
                    style: const TextStyle(
                      fontSize: 12,
                      color: AppColors.textSecondary,
                    ),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
