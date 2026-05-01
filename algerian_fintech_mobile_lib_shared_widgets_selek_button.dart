import 'package:flutter/material.dart';
import '../../core/constants/app_colors.dart';
import '../../core/constants/app_typography.dart';

enum SelekButtonVariant { primary, ghost, danger, text }

class SelekButton extends StatelessWidget {
  const SelekButton({
    super.key,
    required this.label,
    required this.onPressed,
    this.variant = SelekButtonVariant.primary,
    this.isLoading = false,
    this.isDisabled = false,
    this.leadingIcon,
    this.width,
  });

  final String label;
  final VoidCallback? onPressed;
  final SelekButtonVariant variant;
  final bool isLoading;
  final bool isDisabled;
  final Widget? leadingIcon;
  final double? width;

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: width ?? double.infinity,
      height: 52,
      child: _buildButton(),
    );
  }

  Widget _buildButton() {
    final disabled = isDisabled || isLoading || onPressed == null;

    return switch (variant) {
      SelekButtonVariant.primary => ElevatedButton(
          onPressed: disabled ? null : onPressed,
          style: ElevatedButton.styleFrom(
            backgroundColor:
                disabled ? AppColors.textDim : AppColors.green,
            foregroundColor: disabled ? AppColors.textSecond : Colors.black,
            disabledBackgroundColor: AppColors.textDim,
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(14),
            ),
            elevation: 0,
          ),
          child: _child(
            textColor: disabled ? AppColors.textSecond : Colors.black,
          ),
        ),
      SelekButtonVariant.ghost => OutlinedButton(
          onPressed: disabled ? null : onPressed,
          style: OutlinedButton.styleFrom(
            foregroundColor: AppColors.textPrimary,
            side: const BorderSide(color: AppColors.border2),
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(14),
            ),
            backgroundColor: AppColors.surface1,
          ),
          child: _child(textColor: AppColors.textPrimary),
        ),
      SelekButtonVariant.danger => ElevatedButton(
          onPressed: disabled ? null : onPressed,
          style: ElevatedButton.styleFrom(
            backgroundColor: AppColors.redDim,
            foregroundColor: AppColors.red,
            side: const BorderSide(color: AppColors.redBorder),
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(14),
            ),
            elevation: 0,
          ),
          child: _child(textColor: AppColors.red),
        ),
      SelekButtonVariant.text => TextButton(
          onPressed: disabled ? null : onPressed,
          child: _child(textColor: AppColors.green),
        ),
    };
  }

  Widget _child({required Color textColor}) {
    if (isLoading) {
      return SizedBox.square(
        dimension: 20,
        child: CircularProgressIndicator(
          strokeWidth: 2,
          valueColor: AlwaysStoppedAnimation<Color>(textColor),
        ),
      );
    }
    if (leadingIcon != null) {
      return Row(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          leadingIcon!,
          const SizedBox(width: 8),
          Text(label, style: AppTypography.headingSm.copyWith(color: textColor)),
        ],
      );
    }
    return Text(
      label,
      style: AppTypography.headingSm.copyWith(color: textColor),
    );
  }
}
