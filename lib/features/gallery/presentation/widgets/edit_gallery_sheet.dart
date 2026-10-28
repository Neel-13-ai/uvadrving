import 'package:flutter/material.dart';
import 'package:uva_admin_app/core/constants/app_colors.dart';
import 'package:uva_admin_app/core/constants/app_dimens.dart';
import 'package:uva_admin_app/core/utils/validators.dart';
import 'package:uva_admin_app/core/widgets/app_button.dart';
import 'package:uva_admin_app/core/widgets/app_text_field.dart';
import 'package:uva_admin_app/features/gallery/models/gallery_model.dart';

class EditGallerySheet extends StatefulWidget {
  final GalleryItem item;
  final Future<bool> Function({
    required int id,
    String? title,
    String? description,
    required bool isActive,
    required int displayOrder,
  }) onSave;

  const EditGallerySheet({
    super.key,
    required this.item,
    required this.onSave,
  });

  @override
  State<EditGallerySheet> createState() => _EditGallerySheetState();
}

class _EditGallerySheetState extends State<EditGallerySheet> {
  final _formKey = GlobalKey<FormState>();
  late final TextEditingController _titleController;
  late final TextEditingController _descController;
  late final TextEditingController _orderController;
  late bool _isActive;
  bool _isLoading = false;

  @override
  void initState() {
    super.initState();
    _titleController = TextEditingController(text: widget.item.title ?? '');
    _descController = TextEditingController(text: widget.item.description ?? '');
    _orderController = TextEditingController(text: widget.item.displayOrder.toString());
    _isActive = widget.item.isActive;
  }

  @override
  void dispose() {
    _titleController.dispose();
    _descController.dispose();
    _orderController.dispose();
    super.dispose();
  }

  Future<void> _submit() async {
    if (!_formKey.currentState!.validate()) return;

    setState(() => _isLoading = true);

    final success = await widget.onSave(
      id: widget.item.galleryId,
      title: _titleController.text.trim(),
      description: _descController.text.trim(),
      isActive: _isActive,
      displayOrder: int.tryParse(_orderController.text.trim()) ?? 0,
    );

    if (!mounted) return;
    setState(() => _isLoading = false);

    if (success) {
      Navigator.of(context).pop(true);
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Gallery updated successfully!'),
          backgroundColor: AppColors.success,
          behavior: SnackBarBehavior.floating,
        ),
      );
    } else {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Failed to update gallery. Please try again.'),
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
                      'Edit Gallery Details',
                      style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
                    ),
                    IconButton(
                      icon: const Icon(Icons.close),
                      onPressed: () => Navigator.of(context).pop(),
                    ),
                  ],
                ),
                const SizedBox(height: 16),
                AppTextField(
                  controller: _titleController,
                  label: 'Title',
                  hint: 'Photo Title',
                  validator: (val) => Validators.requiredField(val, 'Title is required'),
                ),
                const SizedBox(height: 12),
                AppTextField(
                  controller: _descController,
                  label: 'Description',
                  hint: 'Description / Caption',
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
                const SizedBox(height: 16),
                SwitchListTile(
                  contentPadding: EdgeInsets.zero,
                  title: const Text(
                    'Active on Public Website',
                    style: TextStyle(fontWeight: FontWeight.w600, fontSize: 14),
                  ),
                  subtitle: const Text(
                    'Visible to students and visitors',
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
}
