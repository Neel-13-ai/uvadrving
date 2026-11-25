import 'package:flutter/material.dart';
import 'package:uva_admin_app/core/constants/app_colors.dart';

class StatusBadge extends StatelessWidget {
  final bool isActive;
  final VoidCallback? onToggle;
  final bool isToggling;

  const StatusBadge({
    super.key,
    required this.isActive,
    this.onToggle,
    this.isToggling = false,
  });

  @override
  Widget build(BuildContext context) {
    final bgColor = isActive ? AppColors.successBg : AppColors.errorBg;
    final fgColor = isActive ? AppColors.success : AppColors.error;
    final text = isActive ? 'Active' : 'Inactive';

    final badge = Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
      decoration: BoxDecoration(
        color: bgColor,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(
          color: fgColor.withValues(alpha: 0.3),
        ),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          if (isToggling)
            SizedBox(
              width: 10,
              height: 10,
              child: CircularProgressIndicator(
                strokeWidth: 1.5,
                valueColor: AlwaysStoppedAnimation<Color>(fgColor),
              ),
            )
          else
            Container(
              width: 7,
              height: 7,
              decoration: BoxDecoration(
                color: fgColor,
                shape: BoxShape.circle,
              ),
            ),
          const SizedBox(width: 6),
          Text(
            text,
            style: TextStyle(
              color: fgColor,
              fontWeight: FontWeight.w700,
              fontSize: 12,
            ),
          ),
        ],
      ),
    );

    if (onToggle != null) {
      return InkWell(
        onTap: isToggling ? null : onToggle,
        borderRadius: BorderRadius.circular(12),
        child: badge,
      );
    }

    return badge;
  }
}
