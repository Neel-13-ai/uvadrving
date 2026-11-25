import 'package:flutter/material.dart';
import 'package:uva_admin_app/core/constants/app_colors.dart';
import 'package:uva_admin_app/core/constants/app_dimens.dart';
import 'package:uva_admin_app/core/network/app_exceptions.dart';
import 'package:uva_admin_app/core/network/result.dart';
import 'package:uva_admin_app/core/utils/validators.dart';
import 'package:uva_admin_app/core/widgets/app_button.dart';
import 'package:uva_admin_app/core/widgets/app_text_field.dart';
import 'package:uva_admin_app/features/pricing/models/pricing_model.dart';

class EditPricingDialog extends StatefulWidget {
  final PricingModel pricing;
  final Future<Result<dynamic, AppException>> Function({
    required int id,
    required double pricePerHour,
    String? courseName,
    String? currencySymbol,
  }) onSave;

  const EditPricingDialog({
    super.key,
    required this.pricing,
    required this.onSave,
  });

  @override
  State<EditPricingDialog> createState() => _EditPricingDialogState();
}

class _EditPricingDialogState extends State<EditPricingDialog> {
  final _formKey = GlobalKey<FormState>();
  late final TextEditingController _courseNameController;
  late final TextEditingController _priceController;
  late final TextEditingController _currencyController;
  bool _isLoading = false;

  @override
  void initState() {
    super.initState();
    _courseNameController = TextEditingController(text: widget.pricing.courseName);
    _priceController = TextEditingController(text: widget.pricing.pricePerHour.toString());
    _currencyController = TextEditingController(text: widget.pricing.currencySymbol);
  }

  @override
  void dispose() {
    _courseNameController.dispose();
    _priceController.dispose();
    _currencyController.dispose();
    super.dispose();
  }

  Future<void> _submit() async {
    if (!_formKey.currentState!.validate()) return;

    setState(() => _isLoading = true);

    final result = await widget.onSave(
      id: widget.pricing.pricingId,
      pricePerHour: double.parse(_priceController.text.trim()),
      courseName: _courseNameController.text.trim(),
      currencySymbol: _currencyController.text.trim(),
    );

    if (!mounted) return;
    setState(() => _isLoading = false);

    if (result.isSuccess) {
      Navigator.of(context).pop(true);
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Pricing updated successfully!'),
          backgroundColor: AppColors.success,
          behavior: SnackBarBehavior.floating,
        ),
      );
    } else {
      final message =
          result.errorOrNull?.message ?? 'Failed to update pricing. Please try again.';
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(message),
          backgroundColor: AppColors.error,
          behavior: SnackBarBehavior.floating,
        ),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return Dialog(
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(AppDimens.radiusLg),
      ),
      child: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: 420),
        child: Padding(
          padding: AppDimens.dialogPadding,
          child: Form(
            key: _formKey,
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Row(
                  children: [
                    Container(
                      padding: const EdgeInsets.all(10),
                      decoration: BoxDecoration(
                        color: AppColors.primary.withValues(alpha: 0.1),
                        borderRadius: BorderRadius.circular(10),
                      ),
                      child: const Icon(Icons.attach_money_rounded, color: AppColors.primary),
                    ),
                    const SizedBox(width: 12),
                    const Expanded(
                      child: Text(
                        'Update Course Pricing',
                        style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
                      ),
                    ),
                    IconButton(
                      icon: const Icon(Icons.close),
                      onPressed: () => Navigator.of(context).pop(),
                    ),
                  ],
                ),
                const SizedBox(height: 20),
                AppTextField(
                  controller: _courseNameController,
                  label: 'Course Name',
                  hint: 'e.g. Driving Lesson',
                  validator: (val) => Validators.requiredField(val, 'Course name is required'),
                ),
                const SizedBox(height: 16),
                Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    SizedBox(
                      width: 90,
                      child: AppTextField(
                        controller: _currencyController,
                        label: 'Currency',
                        hint: '\$',
                        validator: (val) => Validators.requiredField(val, 'Required'),
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: AppTextField(
                        controller: _priceController,
                        label: 'Price Per Hour',
                        hint: '50.0',
                        keyboardType: const TextInputType.numberWithOptions(decimal: true),
                        validator: (val) => Validators.positiveNumber(val, 'Enter valid amount'),
                      ),
                    ),
                  ],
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
