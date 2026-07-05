import 'package:flutter/material.dart';
import 'package:scale/core/theme/app_colors.dart';
import 'package:scale/core/theme/app_dimensions.dart';

enum ScaleButtonStyle { primary, secondary, text }

class ScaleButton extends StatelessWidget {
  final String text;
  final VoidCallback? onPressed;
  final ScaleButtonStyle style;
  final bool isLoading;
  final IconData? icon;
  final bool showArrow;

  const ScaleButton({
    super.key,
    required this.text,
    this.onPressed,
    this.style = ScaleButtonStyle.primary,
    this.isLoading = false,
    this.icon,
    this.showArrow = false,
  });

  @override
  Widget build(BuildContext context) {
    if (style == ScaleButtonStyle.text) {
      return TextButton(
        onPressed: isLoading ? null : onPressed,
        style: TextButton.styleFrom(
          padding: const EdgeInsets.symmetric(vertical: AppDimensions.m),
        ),
        child: Text(text, style: const TextStyle(fontWeight: FontWeight.w700)),
      );
    }

    final isPrimary = style == ScaleButtonStyle.primary;

    return SizedBox(
      height: AppDimensions.buttonHeight,
      child: ElevatedButton(
        onPressed: isLoading ? null : onPressed,
        style: ElevatedButton.styleFrom(
          backgroundColor: isPrimary ? AppColors.primary : const Color(0xFFF1F5F9),
          foregroundColor: isPrimary ? Colors.white : AppColors.textPrimary,
          elevation: 0,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(AppDimensions.radiusMax),
          ),
        ),
        child: isLoading
            ? const SizedBox(
                height: 20,
                width: 20,
                child: CircularProgressIndicator(strokeWidth: 2, color: Colors.white),
              )
            : Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  if (icon != null) ...[
                    Icon(icon, size: 20),
                    const SizedBox(width: AppDimensions.xs),
                  ],
                  Text(
                    text,
                    style: const TextStyle(
                      fontSize: 15,
                      fontWeight: FontWeight.w800,
                      letterSpacing: 0.2,
                    ),
                  ),
                  if (showArrow) ...[
                    const SizedBox(width: AppDimensions.xs),
                    const Icon(Icons.arrow_forward_rounded, size: 18),
                  ],
                ],
              ),
      ),
    );
  }
}
