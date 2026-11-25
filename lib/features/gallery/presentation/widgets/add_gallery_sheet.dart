import 'dart:io';
import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';
import 'package:uva_admin_app/core/constants/app_colors.dart';
import 'package:uva_admin_app/core/constants/app_dimens.dart';
import 'package:uva_admin_app/core/network/app_exceptions.dart';
import 'package:uva_admin_app/core/network/result.dart';
import 'package:uva_admin_app/core/utils/validators.dart';
import 'package:uva_admin_app/core/widgets/app_button.dart';
import 'package:uva_admin_app/core/widgets/app_text_field.dart';

class AddGallerySheet extends StatefulWidget {
  final Future<Result<dynamic, AppException>> Function({
    required String title,
    required String description,
    required int displayOrder,
    required String imagePath,
  }) onUpload;

  const AddGallerySheet({
    super.key,
    required this.onUpload,
  });

  @override
  State<AddGallerySheet> createState() => _AddGallerySheetState();
}

class _AddGallerySheetState extends State<AddGallerySheet> {
  final _formKey = GlobalKey<FormState>();
  final _titleController = TextEditingController();
  final _descController = TextEditingController();
  final _orderController = TextEditingController(text: '0');
  final _picker = ImagePicker();
  String? _selectedImagePath;
  bool _isLoading = false;

  @override
  void dispose() {
    _titleController.dispose();
    _descController.dispose();
    _orderController.dispose();
    super.dispose();
  }

  Future<void> _pickImage(ImageSource source) async {
    final picked = await _picker.pickImage(
      source: source,
      maxWidth: 1920,
      maxHeight: 1080,
      imageQuality: 85,
    );
    if (picked != null) {
      setState(() {
        _selectedImagePath = picked.path;
      });
    }
  }

  Future<void> _submit() async {
    if (_selectedImagePath == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Please select an image first'),
          backgroundColor: AppColors.error,
          behavior: SnackBarBehavior.floating,
        ),
      );
      return;
    }

    if (!_formKey.currentState!.validate()) return;

    setState(() => _isLoading = true);

    final result = await widget.onUpload(
      title: _titleController.text.trim(),
      description: _descController.text.trim(),
      displayOrder: int.tryParse(_orderController.text.trim()) ?? 0,
      imagePath: _selectedImagePath!,
    );

    if (!mounted) return;
    setState(() => _isLoading = false);

    if (result.isSuccess) {
      Navigator.of(context).pop(true);
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Gallery photo uploaded successfully!'),
          backgroundColor: AppColors.success,
          behavior: SnackBarBehavior.floating,
        ),
      );
    } else {
      final errorMsg =
          result.errorOrNull?.message ?? 'Failed to upload image. Please try again.';
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(errorMsg),
          backgroundColor: AppColors.error,
          behavior: SnackBarBehavior.floating,
        ),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: EdgeInsets.only(
        bottom: MediaQuery.of(context).viewInsets.bottom,
      ),
      child: Material(
        color: Theme.of(context).scaffoldBackgroundColor,
        borderRadius: const BorderRadius.vertical(top: Radius.circular(AppDimens.radiusXl)),
        clipBehavior: Clip.antiAlias,
        child: Padding(
          padding: AppDimens.dialogPadding,
          child: SingleChildScrollView(
            child: Form(
              key: _formKey,
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    const Text(
                      'Add Gallery',
                      style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
                    ),
                    IconButton(
                      icon: const Icon(Icons.close),
                      onPressed: () => Navigator.of(context).pop(),
                    ),
                  ],
                ),
                const SizedBox(height: 16),

                // Image Picker Preview Box
                GestureDetector(
                  onTap: () => _showImageSourcePicker(),
                  child: Container(
                    height: 160,
                    decoration: BoxDecoration(
                      color: Theme.of(context).colorScheme.surfaceContainerHighest,
                      borderRadius: BorderRadius.circular(AppDimens.radiusLg),
                      border: Border.all(
                        color: _selectedImagePath != null ? AppColors.primary : AppColors.borderLight,
                        width: 1.5,
                      ),
                    ),
                    child: _selectedImagePath != null
                        ? ClipRRect(
                            borderRadius: BorderRadius.circular(AppDimens.radiusLg),
                            child: Image.file(
                              File(_selectedImagePath!),
                              fit: BoxFit.cover,
                              width: double.infinity,
                            ),
                          )
                        : const Column(
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: [
                              Icon(Icons.add_photo_alternate_outlined, size: 40, color: AppColors.primary),
                              SizedBox(height: 8),
                              Text(
                                'Tap to choose photo (Gallery or Camera)',
                                style: TextStyle(
                                  color: AppColors.primary,
                                  fontWeight: FontWeight.w600,
                                  fontSize: 13,
                                ),
                              ),
                            ],
                          ),
                  ),
                ),
                const SizedBox(height: 16),

                AppTextField(
                  controller: _titleController,
                  label: 'Title',
                  hint: 'e.g. Student Driving Practice',
                  validator: (val) => Validators.requiredField(val, 'Title is required'),
                ),
                const SizedBox(height: 12),

                AppTextField(
                  controller: _descController,
                  label: 'Description',
                  hint: 'Brief caption or note',
                  maxLines: 2,
                ),
                const SizedBox(height: 12),

                AppTextField(
                  controller: _orderController,
                  label: 'Display Order',
                  hint: '0',
                  keyboardType: TextInputType.number,
                  validator: (val) => Validators.integerNumber(val, 'Enter valid number'),
                ),
                const SizedBox(height: 24),

                AppButton(
                  text: 'Add Gallery',
                  isLoading: _isLoading,
                  onPressed: _submit,
                  icon: Icons.cloud_upload_outlined,
                ),
              ],
            ),
          ),
        ),
      ),
    ),
  );
}

  void _showImageSourcePicker() {
    showModalBottomSheet(
      context: context,
      builder: (ctx) => SafeArea(
        child: Wrap(
          children: [
            ListTile(
              leading: const Icon(Icons.photo_library_outlined),
              title: const Text('Choose from Gallery'),
              onTap: () {
                Navigator.of(ctx).pop();
                _pickImage(ImageSource.gallery);
              },
            ),
            ListTile(
              leading: const Icon(Icons.camera_alt_outlined),
              title: const Text('Take a Photo'),
              onTap: () {
                Navigator.of(ctx).pop();
                _pickImage(ImageSource.camera);
              },
            ),
          ],
        ),
      ),
    );
  }
}
