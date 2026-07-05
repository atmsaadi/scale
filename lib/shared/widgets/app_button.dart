import 'package:flutter/material.dart';
import 'scale_button.dart';

class AppButton extends StatelessWidget {
  final String text;
  final VoidCallback? onPressed;
  final bool isLoading;
  final IconData? icon;
  final bool showArrow;

  const AppButton({
    super.key,
    required this.text,
    this.onPressed,
    this.isLoading = false,
    this.icon,
    this.showArrow = false,
  });

  @override
  Widget build(BuildContext context) {
    return ScaleButton(
      text: text,
      onPressed: onPressed,
      isLoading: isLoading,
      icon: icon,
      showArrow: showArrow,
    );
  }
}
