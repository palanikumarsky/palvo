import 'package:flutter/material.dart';
import 'package:palvo/core/theme/app_colors.dart';

import '../theme/app_text_styles.dart';

class CustomButton extends StatelessWidget {
  final String label;
  final VoidCallback? onPressed;
  final bool isBackgroundColor;

  /// Shows a spinner instead of the label and disables the button.
  final bool isLoading;
  const CustomButton({
    super.key,
    required this.label,
    this.onPressed,
    this.isBackgroundColor = false,
    this.isLoading = false,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      height: 50,
      decoration: BoxDecoration(
        color: isBackgroundColor ? AppColors.primary : AppColors.white,
        borderRadius: BorderRadius.circular(16.0),
      ),
      child: TextButton(
        onPressed: isLoading ? null : onPressed,
        child: isLoading
            ? SizedBox(
                width: 24,
                height: 24,
                child: CircularProgressIndicator(
                  strokeWidth: 2.5,
                  color: isBackgroundColor
                      ? AppColors.white
                      : AppColors.primary,
                ),
              )
            : Text(
                label,
                style: isBackgroundColor
                    ? TextStyles.whiteBold20
                    : TextStyles.primaryBold20,
              ),
      ),
    );
  }
}
