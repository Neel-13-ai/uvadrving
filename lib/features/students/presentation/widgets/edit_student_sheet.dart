import 'dart:io';
import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';
import 'package:uva_admin_app/core/constants/app_colors.dart';
import 'package:uva_admin_app/core/constants/app_dimens.dart';
import 'package:uva_admin_app/core/utils/url_helper.dart';
import 'package:uva_admin_app/core/utils/validators.dart';
import 'package:uva_admin_app/core/widgets/app_button.dart';
import 'package:uva_admin_app/core/widgets/app_text_field.dart';
import 'package:uva_admin_app/features/students/models/student_model.dart';

class EditStudentSheet extends StatefulWidget {
  final StudentItem item;
  final Future<bool> Function({
    required int id,
    required String studentName,
    required String description,
    required bool isActive,
    required int displayOrder,
    String? photoPath,
  }) onSave;

  const EditStudentSheet({
    super.key,
    required this.item,
    required this.onSave,
  });

  @override
  State<EditStudentSheet> createState() => _EditStudentSheetState();
}

class _EditStudentSheetState extends State<EditStudentSheet> {
  final _formKey = GlobalKey<FormState>();
  late final TextEditingController _nameController;
  late final TextEditingController _descController;
  late final TextEditingController _orderController;
  late bool _isActive;
  final _picker = ImagePicker();
  String? _newPhotoPath;
  bool _isLoading = false;

  @override
  void initState() {
    super.initState();
    _nameController = TextEditingController(text: widget.item.studentName);
    _descController = TextEditingController(text: widget.item.description ?? '');
    _orderController = TextEditingController(text: widget.item.displayOrder.toString());
    _isActive = widget.item.isActive;
  }

  @override
  void dispose() {
    _nameController.dispose();
    _descController.dispose();
    _orderController.dispose();
    super.dispose();
  }

  Future<void> _pickPhoto(ImageSource source) async {
    final picked = await _picker.pickImage(
      source: source,
      maxWidth: 1024,
      maxHeight: 1024,
      imageQuality: 85,
    );
    if (picked != null) {
      setState(() {
        _newPhotoPath = picked.path;
      });
    }
  }

  Future<void> _submit() async {
    if (!_formKey.currentState!.validate()) return;

    setState(() => _isLoading = true);

    final success = await widget.onSave(
      id: widget.item.studentId,
      studentName: _nameController.text.trim(),
      description: _descController.text.trim(),
      isActive: _isActive,
      displayOrder: int.tryParse(_orderController.text.trim()) ?? 0,
      photoPath: _newPhotoPath,
    );

    if (!mounted) return;
    setState(() => _isLoading = false);

    if (success) {
      Navigator.of(context).pop(true);
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Student profile updated successfully!'),
          backgroundColor: AppColors.success,
          behavior: SnackBarBehavior.floating,
        ),
      );
    } else {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Failed to update student profile.'),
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
      child: Container(
        padding: AppDimens.dialogPadding,
        decoration: BoxDecoration(
          color: Theme.of(context).scaffoldBackgroundColor,
          borderRadius: const BorderRadius.vertical(top: Radius.circular(AppDimens.radiusXl)),
        ),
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
                      'Edit Student Profile',
                      style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
                    ),
                    IconButton(
                      icon: const Icon(Icons.close),
                      onPressed: () => Navigator.of(context).pop(),
                    ),
                  ],
                ),
                const SizedBox(height: 16),

                // Avatar with change photo action
                Center(
                  child: GestureDetector(
                    onTap: _showSourcePicker,
                    child: Stack(
                      children: [
                        CircleAvatar(
                          radius: 46,
                          backgroundColor: Theme.of(context).colorScheme.surfaceContainerHighest,
                          backgroundImage: _newPhotoPath != null
                              ? FileImage(File(_newPhotoPath!))
                              : NetworkImage(UrlHelper.buildImageUrl(widget.item.photoUrl)) as ImageProvider,
                        ),
                        Positioned(
                          bottom: 0,
                          right: 0,
                          child: Container(
                            padding: const EdgeInsets.all(7),
                            decoration: const BoxDecoration(
                              color: AppColors.primary,
                              shape: BoxShape.circle,
                            ),
                            child: const Icon(Icons.edit, color: Colors.white, size: 16),
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
                const SizedBox(height: 20),

                AppTextField(
                  controller: _nameController,
                  label: 'Student Name',
                  hint: 'Student Name',
                  validator: (val) => Validators.requiredField(val, 'Student name is required'),
                ),
                const SizedBox(height: 12),

                AppTextField(
                  controller: _descController,
                  label: 'Review / Description',
                  hint: 'Testimonial text',
                  maxLines: 3,
                ),
                const SizedBox(height: 12),

                AppTextField(
                  controller: _orderController,
                  label: 'Display Order',
                  hint: '0',
                  keyboardType: TextInputType.number,
                  validator: (val) => Validators.integerNumber(val, 'Enter valid number'),
                ),
                const SizedBox(height: 16),

                SwitchListTile(
                  contentPadding: EdgeInsets.zero,
                  title: const Text(
                    'Active on Public Website',
                    style: TextStyle(fontWeight: FontWeight.w600, fontSize: 14),
                  ),
                  subtitle: const Text(
                    'Display testimonial to prospective students',
                    style: TextStyle(fontSize: 12, color: AppColors.textSecondaryLight),
                  ),
                  value: _isActive,
                  activeThumbColor: AppColors.success,
                  onChanged: (val) => setState(() => _isActive = val),
                ),
                const SizedBox(height: 24),

                AppButton(
                  text: 'Save Changes',
                  isLoading: _isLoading,
                  onPressed: _submit,
                  icon: Icons.check_circle_outline_rounded,
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  void _showSourcePicker() {
    showModalBottomSheet(
      context: context,
      builder: (ctx) => SafeArea(
        child: Wrap(
          children: [
            ListTile(
              leading: const Icon(Icons.photo_library_outlined),
              title: const Text('Choose New from Gallery'),
              onTap: () {
                Navigator.of(ctx).pop();
                _pickPhoto(ImageSource.gallery);
              },
            ),
            ListTile(
              leading: const Icon(Icons.camera_alt_outlined),
              title: const Text('Take New Photo'),
              onTap: () {
                Navigator.of(ctx).pop();
                _pickPhoto(ImageSource.camera);
              },
            ),
          ],
        ),
      ),
    );
  }
}
