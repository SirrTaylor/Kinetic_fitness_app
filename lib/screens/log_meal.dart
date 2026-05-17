import 'package:flutter/material.dart';
import 'dart:io';
import '../utilities/themes.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import 'package:image_picker/image_picker.dart';

class LogMealScreen extends StatefulWidget {
  final String mealType;
  const LogMealScreen({super.key, required this.mealType});

  @override
  State<LogMealScreen> createState() => _LogMealScreenState();
}

class _LogMealScreenState extends State<LogMealScreen> {
  final TextEditingController _nameController = TextEditingController();
  final TextEditingController _calController = TextEditingController();
  final TextEditingController _proteinController = TextEditingController();
  final TextEditingController _carbsController = TextEditingController();
  final TextEditingController _fatController = TextEditingController();
  final TextEditingController _fiberController = TextEditingController();
  bool _isLoading = false;
  bool _showMacros = true;
  File? _selectedImage;

  Future<void> _pickImage() async {
    final picker = ImagePicker();
    showModalBottomSheet(
      context: context,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (_) => SafeArea(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const SizedBox(height: 12),
            ListTile(
              leading: const Icon(Icons.photo_camera),
              title: const Text('Take a photo'),
              onTap: () async {
                Navigator.pop(context);
                final img = await picker.pickImage(source: ImageSource.camera, imageQuality: 70);
                if (img != null) setState(() => _selectedImage = File(img.path));
              },
            ),
            ListTile(
              leading: const Icon(Icons.photo_library),
              title: const Text('Choose from gallery'),
              onTap: () async {
                Navigator.pop(context);
                final img = await picker.pickImage(source: ImageSource.gallery, imageQuality: 70);
                if (img != null) setState(() => _selectedImage = File(img.path));
              },
            ),
            if (_selectedImage != null)
              ListTile(
                leading: const Icon(Icons.delete_outline, color: Colors.red),
                title: const Text('Remove photo', style: TextStyle(color: Colors.red)),
                onTap: () {
                  Navigator.pop(context);
                  setState(() => _selectedImage = null);
                },
              ),
            const SizedBox(height: 12),
          ],
        ),
      ),
    );
  }

  Future<String?> _uploadImage(String userId) async {
    if (_selectedImage == null) return null;
    try {
      final fileName = '${userId}_${DateTime.now().millisecondsSinceEpoch}.jpg';
      await Supabase.instance.client.storage
          .from('meal-photos')
          .upload(fileName, _selectedImage!);
      return Supabase.instance.client.storage
          .from('meal-photos')
          .getPublicUrl(fileName);
    } catch (e) {
      debugPrint('Image upload failed: $e');
      return null; // Don't block meal save if image fails
    }
  }

  Future<void> _saveMealRecord() async {
    // 1. Validation
    if (_nameController.text.trim().isEmpty || _calController.text.trim().isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Please fill in food name and calories')),
      );
      return;
    }

    // 2. Check user
    final user = Supabase.instance.client.auth.currentUser;
    if (user == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Error: User not logged in')),
      );
      return;
    }

    // 3. Save
    setState(() => _isLoading = true);

    try {
      final photoUrl = await _uploadImage(user.id);

      await Supabase.instance.client.from('nutrition_records').insert({
        'user_id': user.id,
        'meal_type': widget.mealType,
        'food_name': _nameController.text.trim(),
        'calories': double.tryParse(_calController.text) ?? 0,
        'protein_g': double.tryParse(_proteinController.text) ?? 0,
        'carbs_g': double.tryParse(_carbsController.text) ?? 0,
        'fat_g': double.tryParse(_fatController.text) ?? 0,
        'fiber_g': double.tryParse(_fiberController.text) ?? 0,
        'recorded_at': DateTime.now().toIso8601String(),
        if (photoUrl != null) 'photo_url': photoUrl,
      });

      if (mounted) Navigator.pop(context);

    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Error saving meal: $e')),
        );
      }
    } finally {
      if (mounted) setState(() => _isLoading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.offWhite,
      appBar: AppBar(
        backgroundColor: Colors.transparent,
        elevation: 0,
        leading: IconButton(
          icon: const Icon(Icons.close, color: Colors.black),
          onPressed: () => Navigator.pop(context),
        ),
        title: Text('LOG ${widget.mealType.toUpperCase()}',
            style: const TextStyle(color: Colors.black, fontWeight: FontWeight.w900, letterSpacing: 1)),
        centerTitle: true,
        actions: [
          IconButton(
            icon: Icon(_showMacros ? Icons.keyboard_arrow_up : Icons.keyboard_arrow_down, color: AppColors.teal),
            onPressed: () => setState(() => _showMacros = !_showMacros),
            tooltip: _showMacros ? 'Hide Macros' : 'Add Macros',
          ),
        ],
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(25),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            GestureDetector(
              onTap: _pickImage,
              child: Container(
                height: 200,
                width: double.infinity,
                decoration: BoxDecoration(
                  color: Colors.grey.withValues(alpha: 0.1),
                  borderRadius: BorderRadius.circular(30),
                  border: Border.all(color: Colors.grey.withValues(alpha: 0.2)),
                ),
                clipBehavior: Clip.hardEdge,
                child: _selectedImage != null
                    ? Stack(
                        fit: StackFit.expand,
                        children: [
                          Image.file(_selectedImage!, fit: BoxFit.cover),
                          Positioned(
                            top: 10,
                            right: 10,
                            child: GestureDetector(
                              onTap: () => setState(() => _selectedImage = null),
                              child: Container(
                                padding: const EdgeInsets.all(6),
                                decoration: const BoxDecoration(
                                  color: Colors.black54,
                                  shape: BoxShape.circle,
                                ),
                                child: const Icon(Icons.close, color: Colors.white, size: 16),
                              ),
                            ),
                          ),
                        ],
                      )
                    : const Column(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          Icon(Icons.add_a_photo_outlined, size: 40, color: Colors.grey),
                          SizedBox(height: 10),
                          Text('ADD MEAL PHOTO', style: TextStyle(color: Colors.grey, fontWeight: FontWeight.bold, fontSize: 12)),
                          SizedBox(height: 4),
                          Text('Tap to take or choose a photo', style: TextStyle(color: Colors.grey, fontSize: 11)),
                        ],
                      ),
              ),
            ),
            const SizedBox(height: 30),

            const Text('WHAT DID YOU EAT?', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 12, color: AppColors.teal)),
            TextField(
              controller: _nameController,
              style: const TextStyle(fontSize: 24, fontWeight: FontWeight.bold),
              decoration: const InputDecoration(
                hintText: 'e.g. Avocado Toast',
                border: InputBorder.none,
                hintStyle: TextStyle(color: Colors.grey),
              ),
            ),
            const Divider(),
            const SizedBox(height: 20),

            const Text('CALORIES (KCAL)', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 12, color: AppColors.teal)),
            TextField(
              controller: _calController,
              keyboardType: TextInputType.number,
              style: const TextStyle(fontSize: 24, fontWeight: FontWeight.bold),
              decoration: const InputDecoration(
                hintText: '0',
                border: InputBorder.none,
                hintStyle: TextStyle(color: Colors.grey),
              ),
            ),
            const Divider(),

            if (_showMacros) ...[
              const SizedBox(height: 20),
              _buildMacroHeader(),
              const SizedBox(height: 10),
              
              // Protein
              _buildMacroField(
                title: 'PROTEIN',
                controller: _proteinController,
                unit: 'g',
                color: Colors.blue,
                hint: '0',
              ),
              
              // Carbs
              _buildMacroField(
                title: 'CARBS',
                controller: _carbsController,
                unit: 'g',
                color: Colors.white,
                hint: '0',
              ),
              
              // Fat
              _buildMacroField(
                title: 'FAT',
                controller: _fatController,
                unit: 'g',
                color: AppColors.lightGreen,
                hint: '0',
              ),
              
              // Fiber
              _buildMacroField(
                title: 'FIBER',
                controller: _fiberController,
                unit: 'g',
                color: Colors.orange,
                hint: '0',
              ),
              const Divider(),
            ] else ...[
              const SizedBox(height: 20),
              // Quick add hint
              Container(
                padding: const EdgeInsets.all(12),
                decoration: BoxDecoration(
                  color: AppColors.teal.withValues(alpha: 0.1),
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Row(
                  children: [
                    Icon(Icons.info_outline, color: AppColors.teal, size: 18),
                    const SizedBox(width: 8),
                    Expanded(
                      child: Text(
                        'Tap the arrow above to add protein, carbs, fat & fiber',
                        style: TextStyle(color: AppColors.teal, fontSize: 12),
                      ),
                    ),
                  ],
                ),
              ),
            ],

            const SizedBox(height: 40),

            SizedBox(
              width: double.infinity,
              height: 60,
              child: ElevatedButton(
                onPressed: _isLoading ? null : _saveMealRecord,
                style: ElevatedButton.styleFrom(
                  backgroundColor: Colors.black,
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
                ),
                child: _isLoading
                    ? const CircularProgressIndicator(color: Colors.white)
                    : const Text('SAVE LOG', style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold)),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildMacroHeader() {
    return Row(
      children: [
        const Icon(Icons.analytics, size: 16, color: Colors.grey),
        const SizedBox(width: 8),
        const Text(
          'MACRONUTRIENTS (OPTIONAL)',
          style: TextStyle(fontWeight: FontWeight.bold, fontSize: 12, color: Colors.grey),
        ),
        const Spacer(),
        Container(
          padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
          decoration: BoxDecoration(
            color: Colors.grey.withValues(alpha: 0.2),
            borderRadius: BorderRadius.circular(10),
          ),
          child: const Text(
            'For better tracking',
            style: TextStyle(fontSize: 10, color: Colors.grey),
          ),
        ),
      ],
    );
  }
  
  Widget _buildMacroField({
    required String title,
    required TextEditingController controller,
    required String unit,
    required Color color,
    required String hint,
  }) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const SizedBox(height: 16),
        Row(
          children: [
            Container(
              width: 8,
              height: 8,
              decoration: BoxDecoration(
                color: color,
                shape: BoxShape.circle,
              ),
            ),
            const SizedBox(width: 8),
            Text(
              title,
              style: TextStyle(
                fontWeight: FontWeight.bold,
                fontSize: 12,
                color: color == Colors.white ? Colors.grey : color,
              ),
            ),
          ],
        ),
        const SizedBox(height: 8),
        Row(
          children: [
            Expanded(
              child: TextField(
                controller: controller,
                keyboardType: TextInputType.number,
                style: const TextStyle(fontSize: 18, fontWeight: FontWeight.w500),
                decoration: InputDecoration(
                  hintText: hint,
                  suffixText: unit,
                  suffixStyle: const TextStyle(color: Colors.grey, fontSize: 14),
                  border: InputBorder.none,
                  hintStyle: const TextStyle(color: Colors.grey),
                  filled: true,
                  fillColor: Colors.grey.withValues(alpha: 0.05),
                  contentPadding: const EdgeInsets.symmetric(horizontal: 12, vertical: 12),
                ),
              ),
            ),
          ],
        ),
        Container(
          height: 1,
          color: Colors.grey.withValues(alpha: 0.2),
        ),
      ],
    );
  }
}