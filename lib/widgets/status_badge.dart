import 'package:flutter/material.dart';

import '../core/theme/app_colors.dart';

class StatusBadge extends StatelessWidget {
  const StatusBadge({
    super.key,
    required this.label,
    this.backgroundColor = AppColors.primaryLight,
    this.textColor = AppColors.primary,
    this.borderColor,
  });

  factory StatusBadge.waiting({String label = 'Menunggu'}) {
    return StatusBadge(
      label: label,
      backgroundColor: AppColors.warningBackground,
      textColor: AppColors.warningText,
    );
  }

  factory StatusBadge.failed({String label = 'Gagal'}) {
    return StatusBadge(
      label: label,
      backgroundColor: AppColors.errorLight,
      textColor: AppColors.error,
    );
  }

  factory StatusBadge.active({String label = 'Aktif'}) {
    return StatusBadge(
      label: label,
      backgroundColor: AppColors.primaryLight,
      textColor: AppColors.primary,
    );
  }

  factory StatusBadge.sold({String label = 'Terjual'}) {
    return StatusBadge(
      label: label,
      backgroundColor: AppColors.background,
      textColor: AppColors.textSecondary,
      borderColor: AppColors.border,
    );
  }

  final String label;
  final Color backgroundColor;
  final Color textColor;
  final Color? borderColor;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
      decoration: BoxDecoration(
        color: backgroundColor,
        borderRadius: BorderRadius.circular(20),
        border: borderColor != null ? Border.all(color: borderColor!) : null,
      ),
      child: Text(
        label,
        style: TextStyle(
          color: textColor,
          fontSize: 12,
          fontWeight: FontWeight.w600,
        ),
      ),
    );
  }
}
