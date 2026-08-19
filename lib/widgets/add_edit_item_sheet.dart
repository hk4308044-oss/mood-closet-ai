import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';
import '../constants/app_colors.dart';
import '../models/clothing_item.dart';
import '../services/wardrobe_service.dart';
import 'clothing_image.dart';

/// Modal bottom sheet or dialog to Add or Edit a clothing item.
class AddEditItemSheet extends StatefulWidget {
  final ClothingItem? itemToEdit;
  final String? defaultCategory;

  const AddEditItemSheet({
    super.key,
    this.itemToEdit,
    this.defaultCategory,
  });

  static Future<void> show(BuildContext context, {ClothingItem? itemToEdit, String? defaultCategory}) {
    return showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (context) => AddEditItemSheet(
        itemToEdit: itemToEdit,
        defaultCategory: defaultCategory,
      ),
    );
  }

  @override
  State<AddEditItemSheet> createState() => _AddEditItemSheetState();
}

class _AddEditItemSheetState extends State<AddEditItemSheet> {
  final _formKey = GlobalKey<FormState>();

  late TextEditingController _nameController;
  late TextEditingController _brandController;
  late TextEditingController _sizeController;
  late TextEditingController _notesController;

  late String _selectedCategory;
  late String _selectedColor;
  late String _selectedSeason;
  late String _selectedOccasion;
  late bool _isFavorite;
  String _imagePath = 'assets/images/tops.png';

  final List<String> _categories = [
    'Tops', 'Shirts', 'T-shirts', 'Hoodies', 'Jackets',
    'Jeans', 'Pants', 'Dresses', 'Shoes', 'Bags',
    'Accessories', 'Watches', 'Jewelry'
  ];

  final List<String> _colors = [
    'White', 'Black', 'Blue', 'Red', 'Pink', 'Green', 'Yellow', 'Grey', 'Brown', 'Beige', 'Gold', 'Silver', 'Purple'
  ];

  final List<String> _seasons = [
    'All Seasons', 'Summer', 'Winter', 'Spring', 'Autumn'
  ];

  final List<String> _occasions = [
    'All Occasions', 'University', 'Office', 'Wedding', 'Party', 'Casual', 'Formal'
  ];

  final List<String> _presetImages = [
    'assets/images/tops.png',
    'assets/images/jeans.png',
    'assets/images/dresses.png',
    'assets/images/shoes.png',
    'assets/images/bags.png',
    'assets/images/today_outfit.png',
    'assets/images/calendar_outfit.png',
  ];

  @override
  void initState() {
    super.initState();
    final item = widget.itemToEdit;
    _nameController = TextEditingController(text: item?.name ?? '');
    _brandController = TextEditingController(text: item?.brand ?? '');
    _sizeController = TextEditingController(text: item?.size ?? 'M');
    _notesController = TextEditingController(text: item?.notes ?? '');

    _selectedCategory = item?.category ?? widget.defaultCategory ?? 'Tops';
    if (!_categories.contains(_selectedCategory)) {
      _selectedCategory = 'Tops';
    }

    _selectedColor = item?.color ?? 'White';
    if (!_colors.contains(_selectedColor)) _selectedColor = 'White';

    _selectedSeason = item?.season ?? 'All Seasons';
    _selectedOccasion = item?.occasion ?? 'University';
    _isFavorite = item?.isFavorite ?? false;
    _imagePath = item?.imagePath ?? _imageForCategory(_selectedCategory);
  }

  @override
  void dispose() {
    _nameController.dispose();
    _brandController.dispose();
    _sizeController.dispose();
    _notesController.dispose();
    super.dispose();
  }

  String _imageForCategory(String cat) {
    final lower = cat.toLowerCase();
    if (lower.contains('jean') || lower.contains('pant')) return 'assets/images/jeans.png';
    if (lower.contains('dress')) return 'assets/images/dresses.png';
    if (lower.contains('shoe')) return 'assets/images/shoes.png';
    if (lower.contains('bag')) return 'assets/images/bags.png';
    return 'assets/images/tops.png';
  }

  Future<void> _pickImage(ImageSource source) async {
    try {
      final picker = ImagePicker();
      XFile? image;

      if (source == ImageSource.camera) {
        // Try camera first
        try {
          image = await picker.pickImage(
            source: ImageSource.camera,
            requestFullMetadata: false,
          );
        } catch (cameraError) {
          debugPrint('Camera error: $cameraError');
          // If camera fails, show message and offer gallery instead
          if (mounted) {
            ScaffoldMessenger.of(context).showSnackBar(
              const SnackBar(
                content: Text('Camera not available. Opening gallery instead...'),
                duration: Duration(seconds: 2),
              ),
            );
          }
          image = await picker.pickImage(
            source: ImageSource.gallery,
            requestFullMetadata: false,
          );
        }
      } else {
        // Gallery picker — no size restrictions
        image = await picker.pickImage(
          source: ImageSource.gallery,
          requestFullMetadata: false,
        );
      }

      if (image != null) {
        setState(() {
          _imagePath = image!.path;
        });
      }
    } catch (e) {
      debugPrint('Image pick error: $e');
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Could not select image: $e')),
        );
      }
    }
  }

  void _onSave() {
    if (_formKey.currentState!.validate()) {
      final isEdit = widget.itemToEdit != null;
      final newItem = ClothingItem(
        id: isEdit ? widget.itemToEdit!.id : DateTime.now().millisecondsSinceEpoch.toString(),
        name: _nameController.text.trim(),
        category: _selectedCategory,
        color: _selectedColor,
        brand: _brandController.text.trim().isEmpty ? 'Generic' : _brandController.text.trim(),
        size: _sizeController.text.trim().isEmpty ? 'M' : _sizeController.text.trim(),
        season: _selectedSeason,
        occasion: _selectedOccasion,
        isFavorite: _isFavorite,
        notes: _notesController.text.trim(),
        imagePath: _imagePath,
      );

      if (isEdit) {
        WardrobeService.instance.updateItem(newItem);
      } else {
        WardrobeService.instance.addItem(newItem);
      }

      Navigator.pop(context);

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(isEdit ? 'Item updated successfully!' : 'New item added to wardrobe!'),
          backgroundColor: AppColors.primaryPurple,
        ),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final isEdit = widget.itemToEdit != null;

    return Container(
      decoration: const BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.vertical(top: Radius.circular(28)),
      ),
      padding: EdgeInsets.only(
        top: 20,
        left: 22,
        right: 22,
        bottom: MediaQuery.of(context).viewInsets.bottom + 24,
      ),
      child: SingleChildScrollView(
        child: Form(
          key: _formKey,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            mainAxisSize: MainAxisSize.min,
            children: [
              // Handle indicator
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

              // Title
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text(
                    isEdit ? 'Edit Clothing Item' : 'Add New Clothes',
                    style: const TextStyle(
                      fontSize: 22,
                      fontWeight: FontWeight.w800,
                      color: AppColors.textPrimary,
                    ),
                  ),
                  IconButton(
                    onPressed: () => Navigator.pop(context),
                    icon: const Icon(Icons.close_rounded, color: AppColors.textMuted),
                  ),
                ],
              ),
              const SizedBox(height: 20),

              // ── Image Picker Row ──
              Center(
                child: Column(
                  children: [
                    Container(
                      width: 100,
                      height: 100,
                      decoration: BoxDecoration(
                        borderRadius: BorderRadius.circular(20),
                        color: AppColors.primaryPurpleBg,
                        border: Border.all(color: AppColors.primaryPurple.withValues(alpha: 0.3), width: 2),
                        boxShadow: [
                          BoxShadow(
                            color: Colors.black.withValues(alpha: 0.08),
                            blurRadius: 10,
                          ),
                        ],
                      ),
                      child: ClothingImage(
                        imagePath: _imagePath,
                        fit: BoxFit.cover,
                        borderRadius: BorderRadius.circular(18),
                      ),
                    ),
                    const SizedBox(height: 12),
                    Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        ElevatedButton.icon(
                          onPressed: () => _pickImage(ImageSource.gallery),
                          icon: const Icon(Icons.photo_library_rounded, size: 16),
                          label: const Text('Gallery', style: TextStyle(fontSize: 12)),
                          style: ElevatedButton.styleFrom(
                            backgroundColor: AppColors.primaryPurpleBg,
                            foregroundColor: AppColors.primaryPurple,
                            elevation: 0,
                            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
                          ),
                        ),
                        const SizedBox(width: 10),
                        ElevatedButton.icon(
                          onPressed: () => _pickImage(ImageSource.camera),
                          icon: const Icon(Icons.camera_alt_rounded, size: 16),
                          label: const Text('Camera', style: TextStyle(fontSize: 12)),
                          style: ElevatedButton.styleFrom(
                            backgroundColor: AppColors.iconBlueBg,
                            foregroundColor: AppColors.primaryPurple,
                            elevation: 0,
                            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 10),
                    // Preset Image Selectors
                    SizedBox(
                      height: 36,
                      child: ListView.separated(
                        shrinkWrap: true,
                        scrollDirection: Axis.horizontal,
                        itemCount: _presetImages.length,
                        separatorBuilder: (context, index) => const SizedBox(width: 8),
                        itemBuilder: (context, index) {
                          final img = _presetImages[index];
                          final isSelected = _imagePath == img;
                          return GestureDetector(
                            onTap: () => setState(() => _imagePath = img),
                            child: Container(
                              width: 36,
                              height: 36,
                              decoration: BoxDecoration(
                                borderRadius: BorderRadius.circular(8),
                                border: Border.all(
                                  color: isSelected ? AppColors.primaryPurple : AppColors.borderLight,
                                  width: isSelected ? 2 : 1,
                                ),
                              ),
                              child: ClipRRect(
                                borderRadius: BorderRadius.circular(6),
                                child: Image.asset(img, fit: BoxFit.cover),
                              ),
                            ),
                          );
                        },
                      ),
                    ),
                  ],
                ),
              ),

              const SizedBox(height: 22),

              // ── Item Name ──
              _buildLabel('Item Name'),
              const SizedBox(height: 6),
              TextFormField(
                controller: _nameController,
                decoration: _inputDecoration('e.g. White Oxford Linen Shirt', Icons.checkroom_rounded),
                validator: (v) => (v == null || v.trim().isEmpty) ? 'Please enter item name' : null,
              ),

              const SizedBox(height: 16),

              // ── Category & Color Row ──
              Row(
                children: [
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        _buildLabel('Category'),
                        const SizedBox(height: 6),
                        DropdownButtonFormField<String>(
                          initialValue: _selectedCategory,
                          decoration: _inputDecoration('', Icons.category_rounded),
                          items: _categories.map((c) => DropdownMenuItem(value: c, child: Text(c, style: const TextStyle(fontSize: 13)))).toList(),
                          onChanged: (v) {
                            if (v != null) {
                              setState(() {
                                _selectedCategory = v;
                                if (_imagePath.startsWith('assets/')) {
                                  _imagePath = _imageForCategory(v);
                                }
                              });
                            }
                          },
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(width: 14),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        _buildLabel('Color'),
                        const SizedBox(height: 6),
                        DropdownButtonFormField<String>(
                          initialValue: _selectedColor,
                          decoration: _inputDecoration('', Icons.palette_rounded),
                          items: _colors.map((c) => DropdownMenuItem(value: c, child: Text(c, style: const TextStyle(fontSize: 13)))).toList(),
                          onChanged: (v) {
                            if (v != null) setState(() => _selectedColor = v);
                          },
                        ),
                      ],
                    ),
                  ),
                ],
              ),

              const SizedBox(height: 16),

              // ── Brand & Size Row ──
              Row(
                children: [
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        _buildLabel('Brand'),
                        const SizedBox(height: 6),
                        TextFormField(
                          controller: _brandController,
                          decoration: _inputDecoration('e.g. Zara', Icons.sell_rounded),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(width: 14),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        _buildLabel('Size'),
                        const SizedBox(height: 6),
                        TextFormField(
                          controller: _sizeController,
                          decoration: _inputDecoration('e.g. M / 32', Icons.straighten_rounded),
                        ),
                      ],
                    ),
                  ),
                ],
              ),

              const SizedBox(height: 16),

              // ── Occasion & Season Row ──
              Row(
                children: [
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        _buildLabel('Occasion'),
                        const SizedBox(height: 6),
                        DropdownButtonFormField<String>(
                          initialValue: _selectedOccasion,
                          decoration: _inputDecoration('', Icons.event_rounded),
                          items: _occasions.map((o) => DropdownMenuItem(value: o, child: Text(o, style: const TextStyle(fontSize: 13)))).toList(),
                          onChanged: (v) {
                            if (v != null) setState(() => _selectedOccasion = v);
                          },
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(width: 14),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        _buildLabel('Season'),
                        const SizedBox(height: 6),
                        DropdownButtonFormField<String>(
                          initialValue: _selectedSeason,
                          decoration: _inputDecoration('', Icons.wb_sunny_rounded),
                          items: _seasons.map((s) => DropdownMenuItem(value: s, child: Text(s, style: const TextStyle(fontSize: 13)))).toList(),
                          onChanged: (v) {
                            if (v != null) setState(() => _selectedSeason = v);
                          },
                        ),
                      ],
                    ),
                  ),
                ],
              ),

              const SizedBox(height: 16),

              // ── Favorite Toggle Row ──
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
                decoration: BoxDecoration(
                  color: AppColors.background,
                  borderRadius: BorderRadius.circular(16),
                  border: Border.all(color: AppColors.borderLight),
                ),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    const Row(
                      children: [
                        Icon(Icons.favorite_rounded, color: AppColors.accentPink, size: 22),
                        SizedBox(width: 10),
                        Text(
                          'Mark as Favorite',
                          style: TextStyle(
                            fontSize: 14,
                            fontWeight: FontWeight.w600,
                            color: AppColors.textPrimary,
                          ),
                        ),
                      ],
                    ),
                    Switch(
                      value: _isFavorite,
                      activeThumbColor: Colors.white,
                      activeTrackColor: AppColors.primaryPurple,
                      onChanged: (v) => setState(() => _isFavorite = v),
                    ),
                  ],
                ),
              ),

              const SizedBox(height: 16),

              // ── Notes ──
              _buildLabel('Notes'),
              const SizedBox(height: 6),
              TextFormField(
                controller: _notesController,
                maxLines: 2,
                decoration: _inputDecoration('Any special notes (e.g. dry clean only)', Icons.notes_rounded),
              ),

              const SizedBox(height: 24),

              // ── Submit Button ──
              SizedBox(
                width: double.infinity,
                height: 54,
                child: ElevatedButton(
                  onPressed: _onSave,
                  style: ElevatedButton.styleFrom(
                    padding: EdgeInsets.zero,
                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
                  ),
                  child: Ink(
                    decoration: BoxDecoration(
                      gradient: AppColors.purpleGradient,
                      borderRadius: BorderRadius.circular(16),
                    ),
                    child: Container(
                      alignment: Alignment.center,
                      child: Text(
                        isEdit ? 'Save Changes' : 'Add to Wardrobe',
                        style: const TextStyle(
                          fontSize: 16,
                          fontWeight: FontWeight.w700,
                          color: Colors.white,
                        ),
                      ),
                    ),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildLabel(String label) {
    return Text(
      label,
      style: const TextStyle(
        fontSize: 13,
        fontWeight: FontWeight.w700,
        color: AppColors.textPrimary,
      ),
    );
  }

  InputDecoration _inputDecoration(String hint, IconData icon) {
    return InputDecoration(
      hintText: hint,
      hintStyle: const TextStyle(color: AppColors.textMuted, fontSize: 13),
      prefixIcon: Icon(icon, color: AppColors.textMuted, size: 20),
      filled: true,
      fillColor: AppColors.background,
      contentPadding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
      border: OutlineInputBorder(borderRadius: BorderRadius.circular(14), borderSide: const BorderSide(color: AppColors.borderLight)),
      enabledBorder: OutlineInputBorder(borderRadius: BorderRadius.circular(14), borderSide: const BorderSide(color: AppColors.borderLight)),
      focusedBorder: OutlineInputBorder(borderRadius: BorderRadius.circular(14), borderSide: const BorderSide(color: AppColors.primaryPurple, width: 1.5)),
    );
  }
}
