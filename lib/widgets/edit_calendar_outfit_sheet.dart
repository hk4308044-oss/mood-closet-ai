import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import '../constants/app_colors.dart';
import '../services/calendar_service.dart';
import '../services/wardrobe_service.dart';
import 'clothing_image.dart';

/// Modal bottom sheet to Edit or Create a Calendar Outfit entry.
class EditCalendarOutfitSheet extends StatefulWidget {
  final CalendarOutfitEntry? entryToEdit;
  final DateTime selectedDate;

  const EditCalendarOutfitSheet({
    super.key,
    this.entryToEdit,
    required this.selectedDate,
  });

  static Future<void> show(
    BuildContext context, {
    CalendarOutfitEntry? entryToEdit,
    required DateTime selectedDate,
  }) {
    return showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (context) => EditCalendarOutfitSheet(
        entryToEdit: entryToEdit,
        selectedDate: selectedDate,
      ),
    );
  }

  @override
  State<EditCalendarOutfitSheet> createState() => _EditCalendarOutfitSheetState();
}

class _EditCalendarOutfitSheetState extends State<EditCalendarOutfitSheet> {
  final _formKey = GlobalKey<FormState>();

  late TextEditingController _titleController;
  late TextEditingController _notesController;

  late String _selectedOccasion;
  late List<String> _selectedItems;
  String _imagePath = 'assets/images/calendar_outfit.png';

  final List<String> _occasions = [
    'University', 'Office', 'Wedding', 'Party', 'Casual', 'Formal', 'Romantic'
  ];

  @override
  void initState() {
    super.initState();
    final entry = widget.entryToEdit;
    _titleController = TextEditingController(
      text: entry?.title ?? '${DateFormat('EEEE').format(widget.selectedDate)} Outfit',
    );
    _notesController = TextEditingController(text: entry?.notes ?? '');

    _selectedOccasion = entry?.occasion ?? 'University';
    if (!_occasions.contains(_selectedOccasion)) _selectedOccasion = 'University';

    _selectedItems = List<String>.from(entry?.items ?? []);
    _imagePath = entry?.imagePath ?? 'assets/images/calendar_outfit.png';
  }

  @override
  void dispose() {
    _titleController.dispose();
    _notesController.dispose();
    super.dispose();
  }

  void _onSave() {
    if (_formKey.currentState!.validate()) {
      if (_selectedItems.isEmpty) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('Please select at least 1 clothing item from your wardrobe!'),
            backgroundColor: AppColors.logoutRed,
          ),
        );
        return;
      }

      final isEdit = widget.entryToEdit != null;
      final dateKey = CalendarService.formatDateKey(widget.selectedDate);
      final timeFormatted = 'Recorded at ${DateFormat('h:mm a').format(DateTime.now())}';

      final entry = CalendarOutfitEntry(
        id: isEdit ? widget.entryToEdit!.id : DateTime.now().millisecondsSinceEpoch.toString(),
        dateKey: dateKey,
        title: _titleController.text.trim(),
        tag: _selectedOccasion.toUpperCase(),
        time: isEdit ? widget.entryToEdit!.time : timeFormatted,
        matchScore: widget.entryToEdit?.matchScore ?? '98%',
        imagePath: _imagePath,
        items: _selectedItems,
        occasion: _selectedOccasion,
        notes: _notesController.text.trim(),
        isFavorite: widget.entryToEdit?.isFavorite ?? false,
      );

      if (isEdit) {
        CalendarService.instance.updateEntry(entry);
      } else {
        CalendarService.instance.addEntry(entry);
      }

      Navigator.pop(context);

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(isEdit ? 'Outfit updated successfully!' : 'Outfit saved to calendar!'),
          backgroundColor: AppColors.primaryPurple,
        ),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final isEdit = widget.entryToEdit != null;
    final wardrobeItems = WardrobeService.instance.items;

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
              // Top drag indicator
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
                  Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        isEdit ? 'Edit Outfit' : 'Add Outfit Log',
                        style: const TextStyle(
                          fontSize: 22,
                          fontWeight: FontWeight.w800,
                          color: AppColors.textPrimary,
                        ),
                      ),
                      Text(
                        DateFormat('MMMM d, yyyy').format(widget.selectedDate),
                        style: const TextStyle(fontSize: 13, color: AppColors.textSecondary),
                      ),
                    ],
                  ),
                  IconButton(
                    onPressed: () => Navigator.pop(context),
                    icon: const Icon(Icons.close_rounded, color: AppColors.textMuted),
                  ),
                ],
              ),
              const SizedBox(height: 20),

              // Outfit Title
              _buildLabel('Outfit Title'),
              const SizedBox(height: 6),
              TextFormField(
                controller: _titleController,
                decoration: _inputDecoration('e.g. University Casual Look', Icons.title_rounded),
                validator: (v) => (v == null || v.trim().isEmpty) ? 'Please enter outfit title' : null,
              ),

              const SizedBox(height: 16),

              // Occasion Selector
              _buildLabel('Occasion'),
              const SizedBox(height: 6),
              DropdownButtonFormField<String>(
                initialValue: _selectedOccasion,
                decoration: _inputDecoration('', Icons.event_rounded),
                items: _occasions.map((o) => DropdownMenuItem(value: o, child: Text(o, style: const TextStyle(fontSize: 14)))).toList(),
                onChanged: (v) {
                  if (v != null) setState(() => _selectedOccasion = v);
                },
              ),

              const SizedBox(height: 18),

              // Select Clothes from User's Wardrobe
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  _buildLabel('Select Clothes from Wardrobe (${_selectedItems.length} selected)'),
                ],
              ),
              const SizedBox(height: 8),

              if (wardrobeItems.isEmpty)
                Container(
                  padding: const EdgeInsets.all(16),
                  decoration: BoxDecoration(
                    color: AppColors.primaryPurpleBg,
                    borderRadius: BorderRadius.circular(14),
                  ),
                  child: const Text(
                    'No clothes in wardrobe yet. Please add clothes first!',
                    style: TextStyle(color: AppColors.primaryPurple, fontSize: 13),
                  ),
                )
              else
                ConstrainedBox(
                  constraints: const BoxConstraints(maxHeight: 220),
                  child: Container(
                    decoration: BoxDecoration(
                      color: AppColors.background,
                      borderRadius: BorderRadius.circular(16),
                      border: Border.all(color: AppColors.borderLight),
                    ),
                    child: ListView.separated(
                      shrinkWrap: true,
                      itemCount: wardrobeItems.length,
                      separatorBuilder: (context, index) => const Divider(height: 1, color: AppColors.borderLight),
                      itemBuilder: (context, index) {
                        final item = wardrobeItems[index];
                        final isSelected = _selectedItems.contains(item.name);
                        return CheckboxListTile(
                          value: isSelected,
                          activeColor: AppColors.primaryPurple,
                          title: Text(
                            item.name,
                            style: const TextStyle(fontSize: 14, fontWeight: FontWeight.w600, color: AppColors.textPrimary),
                          ),
                          subtitle: Text('${item.category} • ${item.color}', style: const TextStyle(fontSize: 12, color: AppColors.textMuted)),
                          secondary: ClothingImage(
                            imagePath: item.imagePath,
                            width: 36,
                            height: 36,
                            borderRadius: BorderRadius.circular(8),
                          ),
                          onChanged: (checked) {
                            setState(() {
                              if (checked == true) {
                                if (!_selectedItems.contains(item.name)) _selectedItems.add(item.name);
                                _imagePath = item.imagePath;
                              } else {
                                _selectedItems.remove(item.name);
                              }
                            });
                          },
                        );
                      },
                    ),
                  ),
                ),

              const SizedBox(height: 18),

              // Notes
              _buildLabel('Notes'),
              const SizedBox(height: 6),
              TextFormField(
                controller: _notesController,
                maxLines: 2,
                decoration: _inputDecoration('Special notes for this outfit log', Icons.notes_rounded),
              ),

              const SizedBox(height: 24),

              // Save Button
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
                        isEdit ? 'Save Changes' : 'Save Outfit to Calendar',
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

  Widget _buildLabel(String text) {
    return Text(
      text,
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
