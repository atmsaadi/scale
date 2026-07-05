import 'package:flutter/material.dart';
import 'scale_text_field.dart';

class AppTextField extends StatelessWidget {
  final TextEditingController? controller;
  final String hintText;
  final IconData? prefixIcon;
  final Widget? prefix;
  final bool isPassword;
  final String? Function(String?)? validator;
  final TextInputType keyboardType;
  final Widget? suffixIcon;
  final Function(String)? onChanged;
  final int maxLines;
  final bool enabled;
  final TextAlign textAlign;

  const AppTextField({
    super.key,
    this.controller,
    required this.hintText,
    this.prefixIcon,
    this.prefix,
    this.isPassword = false,
    this.validator,
    this.keyboardType = TextInputType.text,
    this.suffixIcon,
    this.onChanged,
    this.maxLines = 1,
    this.enabled = true,
    this.textAlign = TextAlign.start,
  });

  @override
  Widget build(BuildContext context) {
    return ScaleTextField(
      label: hintText.toUpperCase(),
      hintText: hintText,
      controller: controller,
      isPassword: isPassword,
      keyboardType: keyboardType,
      maxLines: maxLines,
      prefixIcon: prefixIcon,
      onChanged: onChanged,
      textAlign: textAlign,
    );
  }
}
