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
import 'package:uva_admin_app/core/widgets/cached_image_view.dart';
import 'package:uva_admin_app/features/students/models/student_model.dart';

class StudentFormSheet extends StatefulWidget {
  final StudentItem? initialItem;
  final Future<Result<dynamic, AppException>> Function({
    int? id,
    required String studentName,
    required String description,
    required int displayOrder,
    bool isActive,
    String? photoPath,
  }) onSave;

  const StudentFormSheet({
    super.key,
    this.initialItem,
    required this.onSave,
  });

  bool get isEditing => initialItem != null;

  @override
  State<StudentFormSheet> createState() => _StudentFormSheetState();
}

class _StudentFormSheetState extends State<StudentFormSheet> {
  final _formKey = GlobalKey<FormState>();
  late final TextEditingController _nameController;
  late final TextEditingController _descController;
  late final TextEditingController _orderController;
  late bool _isActive;
  final _picker = ImagePicker();
  String? _selectedPhotoPath;
  bool _isLoading = false;

  @override
  void initState() {
    super.initState();
    final item = widget.initialItem;
    _nameController = TextEditingController(text: item?.studentName ?? '');
    _descController = TextEditingController(text: item?.description ?? '');
    _orderController = TextEditingController(text: (item?.displayOrder ?? 0).toString());
    _isActive = item?.isActive ?? true;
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
      setState(() => _selectedPhotoPath = picked.path);
    }
  }

  void _showSourcePicker() {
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
                _pickPhoto(ImageSource.gallery);
              },
            ),
            ListTile(
              leading: const Icon(Icons.camera_alt_outlined),
              title: const Text('Take a Photo'),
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

  void _showEditPhotoNotice() {
    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Row(
          children: [
            Icon(Icons.info_outline, color: AppColors.primary),
            SizedBox(width: 8),
            Text('Photo Replacement', style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold)),
          ],
        ),
        content: const Text(
          'The server currently only supports editing text details on existing profiles.\n\nTo change the student photo, please add a new profile with the updated photo.',
          style: TextStyle(fontSize: 14),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(ctx).pop(),
            child: const Text('Understood'),
          ),
        ],
      ),
    );
  }

  Future<void> _submit() async {
    if (!_formKey.currentState!.validate()) return;

    setState(() => _isLoading = true);

    final result = await widget.onSave(
      id: widget.initialItem?.studentId,
      studentName: _nameController.text.trim(),
      description: _descController.text.trim(),
      displayOrder: int.tryParse(_orderController.text.trim()) ?? 0,
      isActive: _isActive,
      photoPath: _selectedPhotoPath,
    );

    if (!mounted) return;
    setState(() => _isLoading = false);

    if (result.isSuccess) {
      Navigator.of(context).pop(true);
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            widget.isEditing
                ? 'Student profile updated successfully!'
                : 'Student profile created successfully!',
          ),
          backgroundColor: AppColors.success,
          behavior: SnackBarBehavior.floating,
        ),
      );
    } else {
      final errorMsg = result.errorOrNull?.message ??
          (widget.isEditing
              ? 'Failed to update student profile.'
              : 'Failed to create student profile.');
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
              autovalidateMode: AutovalidateMode.onUserInteraction,
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Text(
                        widget.isEditing ? 'Edit Student Profile' : 'Add Student Profile',
                        style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
                      ),
                      IconButton(
                        icon: const Icon(Icons.close),
                        onPressed: () => Navigator.of(context).pop(),
                      ),
                    ],
                  ),
                  const SizedBox(height: 16),

                  // Avatar / Photo Section
                  Center(
                    child: GestureDetector(
                      onTap: widget.isEditing ? _showEditPhotoNotice : _showSourcePicker,
                      child: Stack(
                        children: [
                          ClipOval(
                            child: SizedBox(
                              width: 88,
                              height: 88,
                              child: _selectedPhotoPath != null
                                  ? Image.file(
                                      File(_selectedPhotoPath!),
                                      fit: BoxFit.cover,
                                    )
                                  : CachedImageView(
                                      imageUrl: widget.initialItem?.photoUrl,
                                      width: 88,
                                      height: 88,
                                      borderRadius: 44,
                                      placeholderIcon: Icons.person_rounded,
                                    ),
                            ),
                          ),
                          Positioned(
                            bottom: 0,
                            right: 0,
                            child: Container(
                              padding: const EdgeInsets.all(7),
                              decoration: BoxDecoration(
                                color: widget.isEditing ? AppColors.textSecondary : AppColors.primary,
                                shape: BoxShape.circle,
                              ),
                              child: Icon(
                                widget.isEditing ? Icons.info_outline : Icons.camera_alt,
                                color: Colors.white,
                                size: 16,
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                  const SizedBox(height: 8),
                  Center(
                    child: Text(
                      widget.isEditing
                          ? 'Photo locked on server (details editable)'
                          : (_selectedPhotoPath != null ? 'Photo selected' : 'Tap to select photo (optional)'),
                      style: const TextStyle(fontSize: 12, color: AppColors.textSecondary),
                    ),
                  ),
                  const SizedBox(height: 16),

                  // Form Fields
                  AppTextField(
                    controller: _nameController,
                    label: 'Student Name',
                    hint: 'Enter full student name',
                    validator: (val) => Validators.requiredField(val, 'Student name is required'),
                  ),
                  const SizedBox(height: 16),

                  AppTextField(
                    controller: _descController,
                    label: 'Description / Testimonial',
                    hint: 'Course completed, feedback, or test passed',
                    maxLines: 3,
                    validator: (val) =>
                        Validators.requiredField(val, 'Description / review is required'),
                  ),
                  const SizedBox(height: 16),

                  AppTextField(
                    controller: _orderController,
                    label: 'Display Order',
                    hint: '0',
                    keyboardType: TextInputType.number,
                    validator: (val) => Validators.integerNumber(val, 'Must be a valid number'),
                  ),

                  if (widget.isEditing) ...[
                    const SizedBox(height: 16),
                    Container(
                      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                      decoration: BoxDecoration(
                        color: Theme.of(context).cardTheme.color,
                        borderRadius: BorderRadius.circular(AppDimens.radiusMd),
                        border: Border.all(color: AppColors.border),
                      ),
                      child: Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          const Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text('Active Status', style: TextStyle(fontWeight: FontWeight.w600)),
                              Text(
                                'Visible on public website',
                                style: TextStyle(fontSize: 12, color: AppColors.textSecondary),
                              ),
                            ],
                          ),
                          Switch(
                            value: _isActive,
                            activeTrackColor: AppColors.primary.withValues(alpha: 0.45),
                            thumbColor: WidgetStateProperty.resolveWith((states) {
                              if (states.contains(WidgetState.selected)) {
                                return AppColors.primary;
                              }
                              return null;
                            }),
                            onChanged: (val) => setState(() => _isActive = val),
                          ),
                        ],
                      ),
                    ),
                  ],

                  const SizedBox(height: 24),

                  AppButton(
                    text: widget.isEditing ? 'Save Changes' : 'Create Profile',
                    icon: widget.isEditing ? Icons.save_rounded : Icons.check_rounded,
                    isLoading: _isLoading,
                    onPressed: _submit,
                  ),
                  const SizedBox(height: 12),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}
